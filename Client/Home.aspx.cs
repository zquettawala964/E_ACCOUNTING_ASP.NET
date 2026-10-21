using System;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class Home : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                long clientUserId = ResolveClientUserId();
                if (clientUserId <= 0)
                {
                    Response.Redirect("Login.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                LoadClientDashboard(clientUserId);
            }
        }

        private long ResolveClientUserId()
        {
            if (Session["UserId"] != null && long.TryParse(Session["UserId"].ToString(), out long sId) && sId > 0)
            {
                object isClient = DatabaseConnection.ExecuteScalar(
                    "SELECT user_id FROM dbo.users WHERE user_id = @uid AND user_type = 'CLIENT'",
                    new SqlParameter("@uid", sId));
                if (isClient != null && isClient != DBNull.Value)
                {
                    return Convert.ToInt64(isClient);
                }
            }

            HttpCookie authCookie = Request.Cookies["EAccounting_Client_User"];
            if (authCookie != null && long.TryParse(authCookie.Value, out long cId) && cId > 0)
            {
                object isClient = DatabaseConnection.ExecuteScalar(
                    "SELECT user_id FROM dbo.users WHERE user_id = @uid AND user_type = 'CLIENT'",
                    new SqlParameter("@uid", cId));
                if (isClient != null && isClient != DBNull.Value)
                {
                    Session["UserId"] = Convert.ToInt64(isClient);
                    Session["UserType"] = "CLIENT";
                    return Convert.ToInt64(isClient);
                }
            }

            return 0;
        }

        private void LoadClientDashboard(long clientUserId)
        {
            // 1. Load Client Greeting Name & Profile
            try
            {
                string userQuery = @"SELECT u.full_name, cp.business_name 
                                    FROM dbo.users u 
                                    LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id 
                                    WHERE u.user_id = @UserId";

                DataTable dtUser = DatabaseConnection.ExecuteDataTable(userQuery, new SqlParameter("@UserId", clientUserId));
                if (dtUser != null && dtUser.Rows.Count > 0)
                {
                    string businessName = dtUser.Rows[0]["business_name"]?.ToString();
                    string fullName = dtUser.Rows[0]["full_name"]?.ToString();
                    string displayName = !string.IsNullOrWhiteSpace(businessName) ? businessName : (!string.IsNullOrWhiteSpace(fullName) ? fullName : "Client");
                    litClientName.Text = Server.HtmlEncode(displayName);
                }
            }
            catch { }

            // 2. Load Documents Count (using document_status from dbo.documents)
            try
            {
                string docQuery = @"SELECT COUNT(*) AS total_docs,
                                           ISNULL(SUM(CASE WHEN document_status IN ('PENDING', 'UNDER_REVIEW', 'REQUESTED') THEN 1 ELSE 0 END), 0) AS pending_docs
                                    FROM dbo.documents 
                                    WHERE client_user_id = @UserId";
                DataTable dtDocs = DatabaseConnection.ExecuteDataTable(docQuery, new SqlParameter("@UserId", clientUserId));
                if (dtDocs != null && dtDocs.Rows.Count > 0)
                {
                    int totalDocs = Convert.ToInt32(dtDocs.Rows[0]["total_docs"]);
                    int pendingDocs = Convert.ToInt32(dtDocs.Rows[0]["pending_docs"]);
                    litDocumentCount.Text = totalDocs.ToString();
                    litDocStatusLabel.Text = pendingDocs > 0 ? $"{pendingDocs} PENDING" : "TOTAL";
                }
            }
            catch { }

            // 3. Load Active Support Tickets
            try
            {
                string ticketQuery = @"SELECT COUNT(*) AS active_tickets 
                                       FROM dbo.tickets 
                                       WHERE client_user_id = @UserId AND ticket_status IN ('OPEN', 'IN_PROGRESS', 'WAITING_FOR_CLIENT')";
                object ticketObj = DatabaseConnection.ExecuteScalar(ticketQuery, new SqlParameter("@UserId", clientUserId));
                int activeTickets = ticketObj != null && ticketObj != DBNull.Value ? Convert.ToInt32(ticketObj) : 0;
                litActiveTicketsCount.Text = activeTickets.ToString();
            }
            catch { }

            // 4. Load Next Upcoming Appointment (using appointment_status from dbo.appointments)
            try
            {
                string apptQuery = @"SELECT TOP 1 appointment_date, start_time, appointment_type, appointment_status 
                                     FROM dbo.appointments 
                                     WHERE client_user_id = @UserId 
                                       AND appointment_status IN ('REQUESTED', 'UPCOMING', 'CONFIRMED', 'RESCHEDULED')
                                       AND appointment_date >= CAST(GETDATE() AS DATE)
                                     ORDER BY appointment_date ASC, start_time ASC";
                DataTable dtAppt = DatabaseConnection.ExecuteDataTable(apptQuery, new SqlParameter("@UserId", clientUserId));
                if (dtAppt != null && dtAppt.Rows.Count > 0)
                {
                    DateTime apptDate = Convert.ToDateTime(dtAppt.Rows[0]["appointment_date"]);
                    string apptStatus = dtAppt.Rows[0]["appointment_status"]?.ToString() ?? "UPCOMING";

                    litAppointmentDate.Text = apptDate.ToString("dd MMM yyyy");
                    if (dtAppt.Rows[0]["start_time"] != DBNull.Value)
                    {
                        TimeSpan apptTime = (TimeSpan)dtAppt.Rows[0]["start_time"];
                        DateTime dummyDateTime = DateTime.Today.Add(apptTime);
                        litAppointmentTime.Text = "&#9719; " + dummyDateTime.ToString("hh:mm tt");
                    }
                    else
                    {
                        litAppointmentTime.Text = "&#9719; Scheduled";
                    }
                    litApptStatusLabel.Text = Server.HtmlEncode(apptStatus.Replace("_", " ").ToUpperInvariant());
                }
                else
                {
                    litAppointmentDate.Text = "None Scheduled";
                    litAppointmentTime.Text = "&#9719; Book anytime";
                    litApptStatusLabel.Text = "SCHEDULE";
                }
            }
            catch { }

            // 5. Load Pending Payment Dues
            try
            {
                string payQuery = @"SELECT ISNULL(SUM(total_amount), 0) AS total_due,
                                           COUNT(*) AS due_count
                                    FROM dbo.payments 
                                    WHERE client_user_id = @UserId AND payment_status = 'PENDING'";
                DataTable dtPay = DatabaseConnection.ExecuteDataTable(payQuery, new SqlParameter("@UserId", clientUserId));
                if (dtPay != null && dtPay.Rows.Count > 0)
                {
                    decimal totalDue = Convert.ToDecimal(dtPay.Rows[0]["total_due"]);
                    int dueCount = Convert.ToInt32(dtPay.Rows[0]["due_count"]);

                    litPendingAmount.Text = "&#8377;" + totalDue.ToString("N2");
                    litPayStatusLabel.Text = dueCount > 0 ? $"{dueCount} PENDING" : "CLEAR";
                }
            }
            catch { }

            // 6. Recent Documents (Top 4)
            try
            {
                string recentDocsQuery = @"SELECT TOP 4
                                                  document_title AS document_name,
                                                  REPLACE(document_status, '_', ' ') AS verification_status,
                                                  uploaded_at AS created_at,
                                                  CASE 
                                                    WHEN ISNULL(file_size_bytes, 0) >= 1048576 THEN CAST(CAST(ROUND(file_size_bytes / 1048576.0, 1) AS DECIMAL(10,1)) AS VARCHAR(15)) + ' MB'
                                                    WHEN ISNULL(file_size_bytes, 0) >= 1024 THEN CAST(CAST(ROUND(file_size_bytes / 1024.0, 0) AS INT) AS VARCHAR(15)) + ' KB'
                                                    ELSE CAST(ISNULL(file_size_bytes, 0) AS VARCHAR(15)) + ' B'
                                                  END AS file_size
                                           FROM dbo.documents 
                                           WHERE client_user_id = @UserId 
                                           ORDER BY document_id DESC";
                DataTable dtRecentDocs = DatabaseConnection.ExecuteDataTable(recentDocsQuery, new SqlParameter("@UserId", clientUserId));
                if (dtRecentDocs != null && dtRecentDocs.Rows.Count > 0)
                {
                    rptRecentDocs.DataSource = dtRecentDocs;
                    rptRecentDocs.DataBind();
                    rptRecentDocs.Visible = true;
                    pnlNoDocs.Visible = false;
                }
                else
                {
                    rptRecentDocs.Visible = false;
                    pnlNoDocs.Visible = true;
                }
            }
            catch
            {
                rptRecentDocs.Visible = false;
                pnlNoDocs.Visible = true;
            }

            // 7. Recent Tickets (Top 4)
            try
            {
                string recentTicketsQuery = @"SELECT TOP 4 ticket_number, subject, REPLACE(ticket_status, '_', ' ') AS ticket_status, created_at 
                                              FROM dbo.tickets 
                                              WHERE client_user_id = @UserId 
                                              ORDER BY ticket_id DESC";
                DataTable dtRecentTickets = DatabaseConnection.ExecuteDataTable(recentTicketsQuery, new SqlParameter("@UserId", clientUserId));
                if (dtRecentTickets != null && dtRecentTickets.Rows.Count > 0)
                {
                    rptRecentTickets.DataSource = dtRecentTickets;
                    rptRecentTickets.DataBind();
                    rptRecentTickets.Visible = true;
                    pnlNoTickets.Visible = false;
                }
                else
                {
                    rptRecentTickets.Visible = false;
                    pnlNoTickets.Visible = true;
                }
            }
            catch
            {
                rptRecentTickets.Visible = false;
                pnlNoTickets.Visible = true;
            }
        }

        public string GetStatusBadgeClass(object statusObj)
        {
            string s = (statusObj != null && statusObj != DBNull.Value) ? statusObj.ToString().ToUpperInvariant() : "";
            switch (s)
            {
                case "VERIFIED":
                case "COMPLETED":
                case "RESOLVED":
                case "CLOSED":
                    return "badge-completed";
                case "OPEN":
                case "IN PROGRESS":
                case "UNDER REVIEW":
                    return "badge-open";
                default:
                    return "badge-pending";
            }
        }
    }
}
