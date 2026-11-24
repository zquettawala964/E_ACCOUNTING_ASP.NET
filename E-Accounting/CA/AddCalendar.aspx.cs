using System;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace E_Accounting.CA
{
    public partial class AddCalendar : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                PopulateClients();
            }
        }

        private void PopulateClients()
        {
            try
            {
                string sql = @"SELECT u.user_id, u.full_name, ISNULL(cp.business_name, '') AS business_name
                               FROM dbo.users u
                               LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                               WHERE u.user_type = 'CLIENT'
                               ORDER BY u.full_name ASC";
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);
                if (dt != null)
                {
                    foreach (DataRow row in dt.Rows)
                    {
                        string name = row["full_name"].ToString().Trim();
                        string biz = row["business_name"].ToString().Trim();
                        string text = !string.IsNullOrEmpty(biz) ? $"{name} ({biz})" : name;
                        ddlClient.Items.Add(new ListItem(text, row["user_id"].ToString()));
                    }
                }
            }
            catch { }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string title = txtTitle.Text.Trim();
            string eventType = ddlEventType.SelectedValue;
            string desc = txtDescription.Text.Trim();
            int selectedClientId = 0;
            int.TryParse(ddlClient.SelectedValue, out selectedClientId);

            if (string.IsNullOrEmpty(title))
            {
                lblMessage.ForeColor = System.Drawing.ColorTranslator.FromHtml("#C62828");
                lblMessage.Text = "Please enter an event title.";
                return;
            }

            if (!DateTime.TryParseExact(
                txtDate.Text,
                "yyyy-MM-dd",
                CultureInfo.InvariantCulture,
                DateTimeStyles.None,
                out DateTime eventDate))
            {
                lblMessage.ForeColor = System.Drawing.ColorTranslator.FromHtml("#C62828");
                lblMessage.Text = "Please select a valid calendar date.";
                return;
            }

            int ownerId = ResolveCaId();

            try
            {
                string insertSql = @"
                    INSERT INTO dbo.calendar_events (owner_user_id, client_user_id, event_title, event_type, event_description, start_datetime, end_datetime, event_status)
                    VALUES (@owner, @client, @title, @type, @desc, @start, @end, 'SCHEDULED');
                    SELECT SCOPE_IDENTITY();";

                SqlParameter[] parameters = new SqlParameter[]
                {
                    new SqlParameter("@owner", ownerId),
                    new SqlParameter("@client", selectedClientId > 0 ? (object)selectedClientId : DBNull.Value),
                    new SqlParameter("@title", title),
                    new SqlParameter("@type", eventType),
                    new SqlParameter("@desc", !string.IsNullOrEmpty(desc) ? (object)desc : DBNull.Value),
                    new SqlParameter("@start", eventDate.Date.AddHours(9)),
                    new SqlParameter("@end", eventDate.Date.AddHours(18))
                };

                object newId = DatabaseConnection.ExecuteScalar(insertSql, parameters);

                // Push notification to client if assigned
                if (selectedClientId > 0)
                {
                    try
                    {
                        string notifSql = @"
                            INSERT INTO dbo.notifications (sender_user_id, title, message, notification_type, priority)
                            VALUES (@sender, @ntitle, @nmsg, 'SYSTEM', 'MEDIUM');
                            DECLARE @nid BIGINT = SCOPE_IDENTITY();
                            INSERT INTO dbo.notification_recipients (notification_id, recipient_user_id, is_read)
                            VALUES (@nid, @recipient, 0);";

                        SqlParameter[] notifParams = new SqlParameter[]
                        {
                            new SqlParameter("@sender", ownerId),
                            new SqlParameter("@ntitle", "New Calendar Event: " + title),
                            new SqlParameter("@nmsg", $"A new deadline '{title}' has been scheduled for {eventDate:dd MMM yyyy}."),
                            new SqlParameter("@recipient", selectedClientId)
                        };
                        DatabaseConnection.ExecuteNonQuery(notifSql, notifParams);
                    }
                    catch { }
                }

                Response.Redirect("Calendar.aspx?year=" + eventDate.Year + "&month=" + eventDate.Month);
            }
            catch (Exception ex)
            {
                lblMessage.ForeColor = System.Drawing.ColorTranslator.FromHtml("#C62828");
                lblMessage.Text = "Error saving calendar event: " + ex.Message;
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
    }
}
