using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace E_Accounting.Client
{
    public partial class Appointment : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["UserId"] == null)
                {
                    Response.Redirect("Login.aspx?ReturnUrl=Appointment.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                PopulateClientDropdown();
                int clientId = ResolveClientId();
                if (clientId <= 0)
                {
                    Response.Redirect("Login.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }
                
                if (ddlSwitchAccount.Items.FindByValue(clientId.ToString()) != null)
                {
                    ddlSwitchAccount.SelectedValue = clientId.ToString();
                }

                LoadClientHeader(clientId);
                LoadAppointments(clientId);
            }
        }

        private void PopulateClientDropdown()
        {
            try
            {
                string sql = @"SELECT u.user_id, u.full_name, ISNULL(cp.business_name, '') AS business_name
                               FROM dbo.users u
                               LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                               WHERE u.user_type = 'CLIENT'
                               ORDER BY u.user_id ASC";
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);
                ddlSwitchAccount.Items.Clear();

                foreach (DataRow row in dt.Rows)
                {
                    int uid = Convert.ToInt32(row["user_id"]);
                    string name = row["full_name"].ToString().Trim();
                    string biz = row["business_name"].ToString().Trim();
                    string text = !string.IsNullOrEmpty(biz) ? $"{name} ({biz})" : name;
                    ddlSwitchAccount.Items.Add(new ListItem(text, uid.ToString()));
                }
            }
            catch
            {
            }
        }

        private int ResolveClientId()
        {
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int sessId) && sessId > 0)
            {
                string uType = Session["UserType"]?.ToString() ?? "";
                if (uType.Equals("CLIENT", StringComparison.OrdinalIgnoreCase))
                {
                    return sessId;
                }

                string q = Request.QueryString["client"] ?? Request.QueryString["client_id"];
                if (int.TryParse(q, out int qid) && qid > 0)
                {
                    DataTable dtQ = DatabaseConnection.ExecuteDataTable(
                        "SELECT user_id, full_name, email FROM dbo.users WHERE user_id = @id AND user_type = 'CLIENT'",
                        new SqlParameter("@id", qid)
                    );
                    if (dtQ.Rows.Count > 0)
                    {
                        return qid;
                    }
                }

                return sessId;
            }

            return 0;
        }

        private void LoadClientHeader(int clientId)
        {
            try
            {
                string sql = @"SELECT u.full_name, u.email, ISNULL(cp.business_name, '') AS business_name, ISNULL(cp.business_type, '') AS business_type
                               FROM dbo.users u
                               LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                               WHERE u.user_id = @cid";
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@cid", clientId));
                if (dt.Rows.Count > 0)
                {
                    string fullName = dt.Rows[0]["full_name"].ToString();
                    string email = dt.Rows[0]["email"].ToString();
                    string biz = dt.Rows[0]["business_name"].ToString().Trim();
                    string btype = dt.Rows[0]["business_type"].ToString().Trim();

                    lblCurrentClientName.Text = fullName;

                    if (!string.IsNullOrEmpty(biz))
                    {
                        lblCurrentClientSubtitle.Text = $"{biz} • {email}";
                    }
                    else if (!string.IsNullOrEmpty(btype))
                    {
                        lblCurrentClientSubtitle.Text = $"{btype} • {email}";
                    }
                    else
                    {
                        lblCurrentClientSubtitle.Text = $"Private Client • {email}";
                    }

                    // Set icon
                    string combined = (biz + " " + btype).ToUpperInvariant();
                    if (combined.Contains("PRIVATE") || combined.Contains("CORP") || combined.Contains("LTD")
                        || combined.Contains("PVT") || combined.Contains("LIMITED") || combined.Contains("ENTERPRISES")
                        || combined.Contains("INFOTECH") || combined.Contains("INDUSTRIES") || combined.Contains("SOLUTIONS")
                        || combined.Contains("PROPRIETORSHIP") || combined.Contains("COMPANY"))
                    {
                        // Building Icon
                        litClientIcon.Text = @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                            <rect x='4' y='2' width='16' height='20' rx='1'></rect>
                            <path d='M9 22v-4h6v4M8 6h.01M12 6h.01M16 6h.01M8 10h.01M12 10h.01M16 10h.01M8 14h.01M12 14h.01M16 14h.01'></path>
                        </svg>";
                    }
                    else
                    {
                        // Person Icon
                        litClientIcon.Text = @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                            <circle cx='12' cy='8' r='4'></circle>
                            <path d='M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1z'></path>
                        </svg>";
                    }
                }
            }
            catch
            {
            }
        }

        protected void ddlSwitchAccount_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (int.TryParse(ddlSwitchAccount.SelectedValue, out int selectedId) && selectedId > 0)
            {
                Session["UserId"] = selectedId;
                Session["UserType"] = "CLIENT";

                LoadClientHeader(selectedId);
                LoadAppointments(selectedId);
                lblAppointmentMessage.Visible = false;
            }
        }

        private void LoadAppointments(int clientId)
        {
            try
            {
                string sql = @"SELECT a.appointment_id, 
                                      a.appointment_type, 
                                      a.appointment_date, 
                                      a.start_time, 
                                      a.meeting_mode, 
                                      a.appointment_status, 
                                      a.reason,
                                      ISNULL(u.full_name, 'Assigned CA') AS ca_name
                               FROM dbo.appointments a
                               LEFT JOIN dbo.users u ON a.ca_user_id = u.user_id
                               WHERE a.client_user_id = @cid
                               ORDER BY a.appointment_date DESC, a.start_time DESC";
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@cid", clientId));

                if (dt.Rows.Count > 0)
                {
                    rptAppointments.DataSource = null;
                    rptAppointments.DataBind();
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

        protected void btnRequestAppointment_Click(object sender, EventArgs e)
        {
            string type = ddlConsultationType.SelectedValue;
            string dateStr = txtPreferredDate.Text.Trim();
            string timeStr = txtPreferredTime.Text.Trim();
            string mode = ddlMeetingMode.SelectedValue;
            string notes = txtAppointmentNotes.Text.Trim();

            if (string.IsNullOrEmpty(type) || string.IsNullOrEmpty(dateStr) || string.IsNullOrEmpty(timeStr))
            {
                ShowMessage("Please fill in all required fields (Service type, date, and time).", false);
                return;
            }

            if (!DateTime.TryParseExact(dateStr, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime apptDate))
            {
                ShowMessage("Please enter a valid appointment date.", false);
                return;
            }

            if (!TimeSpan.TryParse(timeStr, out TimeSpan apptTime))
            {
                ShowMessage("Please enter a valid appointment time.", false);
                return;
            }

            if (apptDate.Date < DateTime.Today)
            {
                ShowMessage("Appointment date cannot be in the past.", false);
                return;
            }

            int clientId = 0;
            if (ddlSwitchAccount.SelectedItem != null && int.TryParse(ddlSwitchAccount.SelectedValue, out int selId) && selId > 0)
            {
                clientId = selId;
            }
            else
            {
                clientId = ResolveClientId();
            }

            try
            {
                // Find assigned CA from ca_clients
                object caObj = DatabaseConnection.ExecuteScalar(
                    "SELECT TOP 1 ca_user_id FROM dbo.ca_clients WHERE client_user_id = @cid AND assignment_status = 'ACTIVE'",
                    new SqlParameter("@cid", clientId)
                );
                object caUserId = (caObj != null && caObj != DBNull.Value) ? caObj : DBNull.Value;

                // Fallback to first active CA
                if (caUserId == DBNull.Value)
                {
                    object defaultCa = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id ASC");
                    if (defaultCa != null && defaultCa != DBNull.Value)
                    {
                        caUserId = defaultCa;
                    }
                }

                string upsertSql = @"
                    IF EXISTS (
                        SELECT 1 FROM dbo.appointments
                        WHERE client_user_id = @cid
                          AND appointment_type = @type
                          AND appointment_date = @date
                          AND start_time = @time
                          AND appointment_status NOT IN ('CANCELLED', 'REJECTED')
                    )
                    BEGIN
                        UPDATE dbo.appointments
                        SET reason = @reason,
                            meeting_mode = @mode,
                            updated_at = SYSDATETIME()
                        WHERE appointment_id = (
                            SELECT TOP 1 appointment_id
                            FROM dbo.appointments
                            WHERE client_user_id = @cid
                              AND appointment_type = @type
                              AND appointment_date = @date
                              AND start_time = @time
                              AND appointment_status NOT IN ('CANCELLED', 'REJECTED')
                            ORDER BY appointment_id DESC
                        );
                    END
                    ELSE
                    BEGIN
                        INSERT INTO dbo.appointments 
                            (client_user_id, ca_user_id, appointment_type, appointment_date, start_time, reason, meeting_mode, appointment_status, created_at, updated_at)
                        VALUES 
                            (@cid, @caId, @type, @date, @time, @reason, @mode, 'REQUESTED', SYSDATETIME(), SYSDATETIME());
                    END";

                SqlParameter[] p = {
                    new SqlParameter("@cid", SqlDbType.BigInt) { Value = clientId },
                    new SqlParameter("@caId", SqlDbType.BigInt) { Value = caUserId },
                    new SqlParameter("@type", SqlDbType.NVarChar, 200) { Value = type },
                    new SqlParameter("@date", SqlDbType.Date) { Value = apptDate.Date },
                    new SqlParameter("@time", SqlDbType.Time) { Value = apptTime },
                    new SqlParameter("@reason", SqlDbType.NVarChar, 500) { Value = string.IsNullOrEmpty(notes) ? (object)DBNull.Value : notes },
                    new SqlParameter("@mode", SqlDbType.NVarChar, 30) { Value = mode }
                };

                DatabaseConnection.ExecuteNonQuery(upsertSql, p);

                string clientName = lblCurrentClientName.Text;
                ShowMessage($"Appointment request for '{type}' submitted successfully for {clientName}! It has been sent to your Chartered Accountant and is now pending approval.", true);

                // Reset inputs
                ddlConsultationType.SelectedIndex = 0;
                txtPreferredDate.Text = "";
                txtPreferredTime.Text = "";
                txtAppointmentNotes.Text = "";

                // Reload appointments list for this exact client
                LoadAppointments(clientId);
            }
            catch (Exception ex)
            {
                ShowMessage("Error booking appointment: " + ex.Message, false);
            }
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            lblAppointmentMessage.Text = message;
            lblAppointmentMessage.Visible = true;
            if (isSuccess)
            {
                lblAppointmentMessage.BackColor = ColorTranslator.FromHtml("#ECFDF3");
                lblAppointmentMessage.ForeColor = ColorTranslator.FromHtml("#027A48");
                lblAppointmentMessage.BorderColor = ColorTranslator.FromHtml("#A6F4C5");
                lblAppointmentMessage.BorderStyle = BorderStyle.Solid;
                lblAppointmentMessage.BorderWidth = 1;
            }
            else
            {
                lblAppointmentMessage.BackColor = ColorTranslator.FromHtml("#FEF3F2");
                lblAppointmentMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblAppointmentMessage.BorderColor = ColorTranslator.FromHtml("#FECDCA");
                lblAppointmentMessage.BorderStyle = BorderStyle.Solid;
                lblAppointmentMessage.BorderWidth = 1;
            }
        }

        public string GetStatusClass(object statusObj)
        {
            if (statusObj == null || statusObj == DBNull.Value) return "status-upcoming";
            string s = statusObj.ToString().ToUpperInvariant();
            switch (s)
            {
                case "CONFIRMED":   return "status-confirmed";
                case "REQUESTED":   return "status-requested";
                case "RESCHEDULED": return "status-requested";
                case "UPCOMING":    return "status-upcoming";
                case "REJECTED":    return "status-rejected";
                case "COMPLETED":   return "status-completed";
                default:            return "status-upcoming";
            }
        }

        public string FormatAppointmentDate(object dateObj, object timeObj)
        {
            if (dateObj == null || dateObj == DBNull.Value) return "TBD";
            DateTime d = Convert.ToDateTime(dateObj);
            string result = d.ToString("dd MMM yyyy");

            if (timeObj != null && timeObj != DBNull.Value)
            {
                if (TimeSpan.TryParse(timeObj.ToString(), out TimeSpan ts))
                {
                    DateTime dummy = DateTime.Today.Add(ts);
                    result += " at " + dummy.ToString("hh:mm tt");
                }
            }
            return result;
        }
    }
}
