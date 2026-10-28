using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace E_Accounting.CA
{
    public partial class CalendarClient : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                string eventTitle = Request.QueryString["event"];
                if (string.IsNullOrWhiteSpace(eventTitle))
                    eventTitle = "Statutory Due Date";

                lblEventTitle.Text = Server.HtmlEncode(eventTitle) + " Assignment";
                LoadClients();
            }
        }

        private void LoadClients()
        {
            try
            {
                string sql = @"SELECT u.user_id, u.full_name, cp.business_name, cp.business_type
                               FROM dbo.users u
                               LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                               WHERE u.user_type = 'CLIENT'
                               ORDER BY u.full_name ASC";
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);

                if (dt != null && dt.Rows.Count > 0)
                {
                    rptClients.DataSource = dt;
                    rptClients.DataBind();
                    pnlNoClients.Visible = false;
                }
                else
                {
                    rptClients.DataSource = null;
                    rptClients.DataBind();
                    pnlNoClients.Visible = true;
                }
            }
            catch
            {
                pnlNoClients.Visible = true;
            }
        }

        protected void btnSend_Click(object sender, EventArgs e)
        {
            List<int> selectedClientIds = new List<int>();
            List<string> selectedNames = new List<string>();

            foreach (RepeaterItem item in rptClients.Items)
            {
                CheckBox chk = item.FindControl("chkSelectClient") as CheckBox;
                HiddenField hf = item.FindControl("hfClientId") as HiddenField;

                if (chk != null && chk.Checked && hf != null)
                {
                    if (int.TryParse(hf.Value, out int cid))
                    {
                        selectedClientIds.Add(cid);
                    }
                }
            }

            if (selectedClientIds.Count == 0)
            {
                lblMessage.ForeColor = System.Drawing.ColorTranslator.FromHtml("#C62828");
                lblMessage.Text = "Please select at least one client from the list.";
                return;
            }

            string eventTitle = Request.QueryString["event"] ?? "Scheduled Deadline";
            int caUserId = ResolveCaId();
            int eventId = 0;
            int.TryParse(Request.QueryString["event_id"], out eventId);

            int savedCount = 0;
            try
            {
                foreach (int cid in selectedClientIds)
                {
                    string insertSql = @"
                        INSERT INTO dbo.calendar_events (owner_user_id, client_user_id, event_title, event_type, event_description, start_datetime, end_datetime, event_status)
                        VALUES (@owner, @client, @title, 'TAX_DUE_DATE', 'Scheduled compliance deadline assigned by your CA.', DATEADD(day, 7, SYSDATETIME()), DATEADD(day, 7, SYSDATETIME()), 'SCHEDULED');
                        DECLARE @nid BIGINT;
                        INSERT INTO dbo.notifications (sender_user_id, title, message, notification_type, priority)
                        VALUES (@owner, @ntitle, @nmsg, 'SYSTEM', 'HIGH');
                        SET @nid = SCOPE_IDENTITY();
                        INSERT INTO dbo.notification_recipients (notification_id, recipient_user_id, is_read)
                        VALUES (@nid, @client, 0);";

                    SqlParameter[] parameters = new SqlParameter[]
                    {
                        new SqlParameter("@owner", caUserId),
                        new SqlParameter("@client", cid),
                        new SqlParameter("@title", eventTitle),
                        new SqlParameter("@ntitle", "New Calendar Deadline: " + eventTitle),
                        new SqlParameter("@nmsg", $"Your CA has assigned an upcoming deadline '{eventTitle}' to your calendar.")
                    };

                    DatabaseConnection.ExecuteNonQuery(insertSql, parameters);
                    savedCount++;
                }

                lblMessage.ForeColor = System.Drawing.ColorTranslator.FromHtml("#027A48");
                lblMessage.Text = $"✓ Calendar event '{eventTitle}' successfully assigned and notification sent to {savedCount} client(s).";
            }
            catch (Exception ex)
            {
                lblMessage.ForeColor = System.Drawing.ColorTranslator.FromHtml("#C62828");
                lblMessage.Text = "Error saving calendar assignments: " + ex.Message;
            }
        }

        private int ResolveCaId()
        {
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int uid) && uid > 0)
            {
                return uid;
            }
            try
            {
                object obj = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id ASC");
                if (obj != null && obj != DBNull.Value) return Convert.ToInt32(obj);
            }
            catch { }
            return 1;
        }

        public string GetClientIconSvg(object typeObj)
        {
            string t = typeObj != null ? typeObj.ToString().ToUpperInvariant() : "";
            if (t.Contains("PRIVATE") || t.Contains("CORP") || t.Contains("LTD"))
            {
                return @"<svg viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                            <rect x='4' y='2' width='16' height='20' rx='1'></rect>
                            <path d='M9 22v-4h6v4M8 6h.01M12 6h.01M16 6h.01M8 10h.01M12 10h.01M16 10h.01M8 14h.01M12 14h.01M16 14h.01'></path>
                         </svg>";
            }
            if (t.Contains("PARTNER") || t.Contains("SHOP") || t.Contains("RETAIL"))
            {
                return @"<svg viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                            <path d='M3 9l1-5h16l1 5M3 9v11h18V9M3 9h18M9 20v-6h6v6'></path>
                         </svg>";
            }
            return @"<svg viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                        <circle cx='12' cy='8' r='4'></circle>
                        <path d='M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1z'></path>
                     </svg>";
        }
    }
}
