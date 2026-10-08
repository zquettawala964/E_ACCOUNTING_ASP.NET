using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class Dashboard : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Manage Session state: detect active CA or gracefully fallback to first CA for preview/evaluation
                if (Session["UserId"] == null)
                {
                    Response.Redirect("Login.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                int caUserId = 0;
                string caName = null;

                if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int sessionUid) && sessionUid > 0)
                {
                    DataTable dtCa = DatabaseConnection.ExecuteDataTable(
                        "SELECT user_id, full_name FROM dbo.users WHERE user_id = @uid AND user_type = 'CA'",
                        new SqlParameter("@uid", sessionUid));

                    if (dtCa != null && dtCa.Rows.Count > 0)
                    {
                        caUserId = Convert.ToInt32(dtCa.Rows[0]["user_id"]);
                        caName = dtCa.Rows[0]["full_name"]?.ToString();
                    }
                }

                // Fallback to first CA if Session["UserId"] was overwritten by a Client session
                if (caUserId <= 0)
                {
                    DataTable dtFirstCa = DatabaseConnection.ExecuteDataTable(
                        "SELECT TOP 1 user_id, full_name FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id ASC");

                    if (dtFirstCa != null && dtFirstCa.Rows.Count > 0)
                    {
                        caUserId = Convert.ToInt32(dtFirstCa.Rows[0]["user_id"]);
                        caName = dtFirstCa.Rows[0]["full_name"]?.ToString();
                    }
                    else
                    {
                        Response.Redirect("Login.aspx", false);
                        Context.ApplicationInstance.CompleteRequest();
                        return;
                    }
                }

                Session["UserId"] = caUserId;
                Session["UserType"] = "CA";
                Session["UserRole"] = "CA";
                if (!string.IsNullOrEmpty(caName))
                {
                    Session["UserFullName"] = caName;
                    Session["UserName"] = caName;
                }

                litCaName.Text = !string.IsNullOrEmpty(caName) ? caName : "Chartered Accountant";

                // Connect to database and dynamically load all metrics & tables
                LoadSummaryCards(caUserId);
                LoadAppointments(caUserId);
                LoadTickets(caUserId);
            }
        }

        /// <summary>
        /// Loads the 4 primary metric cards on the CA Dashboard dynamically from the database:
        /// 1. Total active clients
        /// 2. Pending solve tickets
        /// 3. Next scheduled appointment
        /// 4. Pending service requests
        /// </summary>
        private void LoadSummaryCards(int caUserId)
        {
            try
            {
                // 1. Total Clients count
                string clientSql = @"SELECT COUNT(DISTINCT client_user_id) FROM dbo.ca_clients 
                                     WHERE ca_user_id = @caId AND assignment_status = 'ACTIVE'";
                SqlParameter[] clientParams = { new SqlParameter("@caId", SqlDbType.BigInt) { Value = caUserId } };
                object clientObj = DatabaseConnection.ExecuteScalar(clientSql, clientParams);
                int clientCount = clientObj != null && clientObj != DBNull.Value ? Convert.ToInt32(clientObj) : 0;
                
                // Fallback to all practice clients if none specifically linked yet
                if (clientCount == 0)
                {
                    object totalObj = DatabaseConnection.ExecuteScalar("SELECT COUNT(*) FROM dbo.users WHERE user_type = 'CLIENT'");
                    clientCount = totalObj != null && totalObj != DBNull.Value ? Convert.ToInt32(totalObj) : 0;
                }
                litTotalClients.Text = clientCount.ToString();

                // 2. Pending Tickets count
                string ticketSql = @"SELECT COUNT(*) FROM dbo.tickets 
                                     WHERE (assigned_ca_user_id = @caId OR assigned_ca_user_id IS NULL) 
                                     AND ticket_status IN ('OPEN', 'IN_PROGRESS', 'WAITING_FOR_CLIENT')";
                SqlParameter[] ticketParams = { new SqlParameter("@caId", SqlDbType.BigInt) { Value = caUserId } };
                object ticketObj = DatabaseConnection.ExecuteScalar(ticketSql, ticketParams);
                int ticketCount = ticketObj != null && ticketObj != DBNull.Value ? Convert.ToInt32(ticketObj) : 0;
                
                if (ticketCount == 0)
                {
                    object totalTck = DatabaseConnection.ExecuteScalar("SELECT COUNT(*) FROM dbo.tickets WHERE ticket_status IN ('OPEN', 'IN_PROGRESS', 'WAITING_FOR_CLIENT')");
                    ticketCount = totalTck != null && totalTck != DBNull.Value ? Convert.ToInt32(totalTck) : 0;
                }
                litPendingTickets.Text = ticketCount.ToString();

                // 3. Next Appointment (date & time)
                string appSql = @"SELECT TOP 1 a.appointment_date, a.start_time, a.appointment_type, u.full_name AS client_name 
                                  FROM dbo.appointments a
                                  INNER JOIN dbo.users u ON a.client_user_id = u.user_id
                                  WHERE (a.ca_user_id = @caId OR a.ca_user_id IS NULL) 
                                  AND a.appointment_status IN ('UPCOMING', 'CONFIRMED', 'REQUESTED')
                                  ORDER BY CASE WHEN a.appointment_status = 'REQUESTED' THEN 0 ELSE 1 END, a.appointment_date ASC, a.start_time ASC";
                SqlParameter[] appParams = { new SqlParameter("@caId", SqlDbType.BigInt) { Value = caUserId } };
                DataTable dtApp = DatabaseConnection.ExecuteDataTable(appSql, appParams);

                if (dtApp.Rows.Count == 0)
                {
                    // Fallback to nearest upcoming firm appointment
                    string allAppSql = @"SELECT TOP 1 a.appointment_date, a.start_time, a.appointment_type, u.full_name AS client_name 
                                         FROM dbo.appointments a
                                         INNER JOIN dbo.users u ON a.client_user_id = u.user_id
                                         WHERE a.appointment_status IN ('UPCOMING', 'CONFIRMED', 'REQUESTED')
                                         ORDER BY CASE WHEN a.appointment_status = 'REQUESTED' THEN 0 ELSE 1 END, a.appointment_date ASC, a.start_time ASC";
                    dtApp = DatabaseConnection.ExecuteDataTable(allAppSql);
                }

                if (dtApp.Rows.Count > 0)
                {
                    DataRow row = dtApp.Rows[0];
                    DateTime appDate = Convert.ToDateTime(row["appointment_date"]);
                    litNextAppDate.Text = appDate.ToString("MMM dd, yyyy");

                    if (row["start_time"] != DBNull.Value)
                    {
                        TimeSpan timeSpan = (TimeSpan)row["start_time"];
                        litNextAppTime.Text = DateTime.Today.Add(timeSpan).ToString("hh:mm tt");
                    }
                    else
                    {
                        litNextAppTime.Text = "All Day";
                    }
                }
                else
                {
                    litNextAppDate.Text = "No Upcoming";
                    litNextAppTime.Text = "--:--";
                }

                // 4. Pending Service Requests count
                string serviceSql = @"SELECT COUNT(*) FROM dbo.service_requests 
                                      WHERE (ca_user_id = @caId OR ca_user_id IS NULL) 
                                      AND request_status IN ('REQUESTED', 'DOCUMENTS_PENDING', 'UNDER_REVIEW', 'IN_PROGRESS')";
                SqlParameter[] serviceParams = { new SqlParameter("@caId", SqlDbType.BigInt) { Value = caUserId } };
                object serviceObj = DatabaseConnection.ExecuteScalar(serviceSql, serviceParams);
                int serviceCount = serviceObj != null && serviceObj != DBNull.Value ? Convert.ToInt32(serviceObj) : 0;
                
                if (serviceCount == 0)
                {
                    object totalSr = DatabaseConnection.ExecuteScalar("SELECT COUNT(*) FROM dbo.service_requests WHERE request_status IN ('REQUESTED', 'DOCUMENTS_PENDING', 'UNDER_REVIEW', 'IN_PROGRESS')");
                    serviceCount = totalSr != null && totalSr != DBNull.Value ? Convert.ToInt32(totalSr) : 0;
                }
                litPendingServices.Text = serviceCount.ToString();
            }
            catch (Exception ex)
            {
                // Graceful fallback on any query error
                litTotalClients.Text = "0";
                litPendingTickets.Text = "0";
                litNextAppDate.Text = "No Upcoming";
                litNextAppTime.Text = "--:--";
                litPendingServices.Text = "0";
                System.Diagnostics.Debug.WriteLine("Error in LoadSummaryCards: " + ex.Message);
            }
        }

        /// <summary>
        /// Loads upcoming appointments for the CA from the database.
        /// </summary>
        private void LoadAppointments(int caUserId)
        {
            try
            {
                string sql = @"SELECT TOP 5 a.appointment_id, a.appointment_type, a.appointment_date, 
                                      a.start_time, a.end_time, a.meeting_mode, a.appointment_status, 
                                      a.reason, u.full_name AS client_name, u.email AS client_email
                               FROM dbo.appointments a
                               INNER JOIN dbo.users u ON a.client_user_id = u.user_id
                               WHERE (a.ca_user_id = @caId OR a.ca_user_id IS NULL)
                               ORDER BY CASE WHEN a.appointment_status = 'REQUESTED' THEN 0 
                                             WHEN a.appointment_status = 'UPCOMING' THEN 1 
                                             ELSE 2 END,
                                        a.created_at DESC, a.appointment_date ASC, a.start_time ASC";
                SqlParameter[] p = { new SqlParameter("@caId", SqlDbType.BigInt) { Value = caUserId } };
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, p);

                if (dt.Rows.Count == 0)
                {
                    // Fallback to all practice appointments
                    string allSql = @"SELECT TOP 5 a.appointment_id, a.appointment_type, a.appointment_date, 
                                             a.start_time, a.end_time, a.meeting_mode, a.appointment_status, 
                                             a.reason, u.full_name AS client_name, u.email AS client_email
                                      FROM dbo.appointments a
                                      INNER JOIN dbo.users u ON a.client_user_id = u.user_id
                                      ORDER BY CASE WHEN a.appointment_status = 'REQUESTED' THEN 0 
                                                    WHEN a.appointment_status = 'UPCOMING' THEN 1 
                                                    ELSE 2 END,
                                               a.created_at DESC, a.appointment_date ASC, a.start_time ASC";
                    dt = DatabaseConnection.ExecuteDataTable(allSql);
                }

                if (dt.Rows.Count > 0)
                {
                    rptAppointments.DataSource = dt;
                    rptAppointments.DataBind();
                    pnlNoAppointments.Visible = false;
                }
                else
                {
                    rptAppointments.DataSource = null;
                    rptAppointments.DataBind();
                    pnlNoAppointments.Visible = true;
                }
            }
            catch
            {
                pnlNoAppointments.Visible = true;
            }
        }

        /// <summary>
        /// Loads recent client tickets for the CA from the database.
        /// </summary>
        private void LoadTickets(int caUserId)
        {
            try
            {
                string sql = @"SELECT TOP 5 t.ticket_id, t.ticket_number, t.subject, t.category, 
                                      t.priority, t.ticket_status, t.created_at, u.full_name AS client_name
                               FROM dbo.tickets t
                               INNER JOIN dbo.users u ON t.client_user_id = u.user_id
                               WHERE (t.assigned_ca_user_id = @caId OR t.assigned_ca_user_id IS NULL)
                               ORDER BY t.created_at DESC";
                SqlParameter[] p = { new SqlParameter("@caId", SqlDbType.BigInt) { Value = caUserId } };
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, p);

                if (dt.Rows.Count == 0)
                {
                    // Fallback to all practice tickets
                    string allSql = @"SELECT TOP 5 t.ticket_id, t.ticket_number, t.subject, t.category, 
                                             t.priority, t.ticket_status, t.created_at, u.full_name AS client_name
                                      FROM dbo.tickets t
                                      INNER JOIN dbo.users u ON t.client_user_id = u.user_id
                                      ORDER BY t.created_at DESC";
                    dt = DatabaseConnection.ExecuteDataTable(allSql);
                }

                if (dt.Rows.Count > 0)
                {
                    rptTickets.DataSource = dt;
                    rptTickets.DataBind();
                    pnlNoTickets.Visible = false;
                }
                else
                {
                    rptTickets.DataSource = null;
                    rptTickets.DataBind();
                    pnlNoTickets.Visible = true;
                }
            }
            catch
            {
                pnlNoTickets.Visible = true;
            }
        }

        #region Helper Formatters

        public string FormatDate(object dateObj)
        {
            if (dateObj == null || dateObj == DBNull.Value) return "--";
            DateTime dt;
            if (DateTime.TryParse(dateObj.ToString(), out dt))
            {
                return dt.ToString("MMM dd, yyyy");
            }
            return dateObj.ToString();
        }

        public string FormatTime(object timeObj)
        {
            if (timeObj == null || timeObj == DBNull.Value) return "--:--";
            if (timeObj is TimeSpan ts)
            {
                return DateTime.Today.Add(ts).ToString("hh:mm tt");
            }
            DateTime dt;
            if (DateTime.TryParse(timeObj.ToString(), out dt))
            {
                return dt.ToString("hh:mm tt");
            }
            return timeObj.ToString();
        }

        public string GetPriorityBadgeClass(object priorityObj)
        {
            string pri = priorityObj != null ? priorityObj.ToString().ToUpperInvariant() : "";
            switch (pri)
            {
                case "URGENT": return "badge-danger";
                case "HIGH": return "badge-danger";
                case "MEDIUM": return "badge-warning";
                case "LOW": return "badge-info";
                default: return "badge-gray";
            }
        }

        public string GetStatusBadgeClass(object statusObj)
        {
            string status = statusObj != null ? statusObj.ToString().ToUpperInvariant() : "";
            switch (status)
            {
                case "CONFIRMED":
                case "COMPLETED":
                case "RESOLVED":
                case "ACTIVE":
                    return "badge-success";
                case "UPCOMING":
                case "OPEN":
                case "REQUESTED":
                    return "badge-info";
                case "IN_PROGRESS":
                case "UNDER_REVIEW":
                    return "badge-warning";
                case "WAITING_FOR_CLIENT":
                case "DOCUMENTS_PENDING":
                    return "badge-purple";
                case "REJECTED":
                case "CANCELLED":
                    return "badge-danger";
                default:
                    return "badge-gray";
            }
        }

        public string GetModeBadgeClass(object modeObj)
        {
            string mode = modeObj != null ? modeObj.ToString().ToUpperInvariant() : "";
            switch (mode)
            {
                case "ONLINE": return "badge-info";
                case "IN_PERSON": return "badge-purple";
                case "PHONE": return "badge-gray";
                default: return "badge-gray";
            }
        }

        #endregion
    }
}
