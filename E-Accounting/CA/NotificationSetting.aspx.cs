using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class NotificationSetting : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                int caId = ResolveCaId();
                LoadNotificationSettings(caId);
            }
        }

        private int ResolveCaId()
        {
            if (int.TryParse(Request.QueryString["ca"], out int qid) && qid > 0)
            {
                DataTable dtQ = DatabaseConnection.ExecuteDataTable("SELECT user_id FROM dbo.users WHERE user_id = @id AND user_type = 'CA'", new SqlParameter("@id", qid));
                if (dtQ.Rows.Count > 0) return qid;
            }

            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int uid) && uid > 0)
            {
                DataTable dtS = DatabaseConnection.ExecuteDataTable("SELECT user_id FROM dbo.users WHERE user_id = @id AND user_type = 'CA'", new SqlParameter("@id", uid));
                if (dtS.Rows.Count > 0) return uid;
            }

            object obj = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id ASC");
            return (obj != null && obj != DBNull.Value) ? Convert.ToInt32(obj) : 2;
        }

        private void LoadNotificationSettings(int caId)
        {
            try
            {
                string sql = "SELECT document_alerts, ticket_updates, appointment_reminders FROM dbo.notification_settings WHERE user_id = @uid";
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@uid", caId));

                if (dt != null && dt.Rows.Count > 0)
                {
                    DataRow r = dt.Rows[0];
                    DocumentAlerts.Checked = r["document_alerts"] != DBNull.Value && Convert.ToBoolean(r["document_alerts"]);
                    TicketUpdates.Checked = r["ticket_updates"] != DBNull.Value && Convert.ToBoolean(r["ticket_updates"]);
                    AppointmentReminders.Checked = r["appointment_reminders"] != DBNull.Value && Convert.ToBoolean(r["appointment_reminders"]);
                }
                else
                {
                    DocumentAlerts.Checked = true;
                    TicketUpdates.Checked = true;
                    AppointmentReminders.Checked = false;

                    // Seed default row
                    string seedSql = @"
                        IF NOT EXISTS (SELECT 1 FROM dbo.notification_settings WHERE user_id = @uid)
                        BEGIN
                            INSERT INTO dbo.notification_settings (user_id, document_alerts, ticket_updates, appointment_reminders, payment_alerts, service_updates, email_notifications, updated_at)
                            VALUES (@uid, 1, 1, 0, 1, 1, 1, SYSDATETIME());
                        END";
                    DatabaseConnection.ExecuteNonQuery(seedSql, new SqlParameter("@uid", caId));
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading preferences: " + ex.Message, false);
            }
        }

        protected void SaveNotificationsButton_Click(object sender, EventArgs e)
        {
            int caId = ResolveCaId();

            bool doc = DocumentAlerts.Checked;
            bool ticket = TicketUpdates.Checked;
            bool appt = AppointmentReminders.Checked;

            try
            {
                string sql = @"
                    IF EXISTS (SELECT 1 FROM dbo.notification_settings WHERE user_id = @uid)
                    BEGIN
                        UPDATE dbo.notification_settings
                        SET document_alerts = @doc,
                            ticket_updates = @ticket,
                            appointment_reminders = @appt,
                            updated_at = SYSDATETIME()
                        WHERE user_id = @uid;
                    END
                    ELSE
                    BEGIN
                        INSERT INTO dbo.notification_settings 
                        (user_id, document_alerts, ticket_updates, appointment_reminders, payment_alerts, service_updates, email_notifications, updated_at)
                        VALUES (@uid, @doc, @ticket, @appt, 1, 1, 1, SYSDATETIME());
                    END";

                SqlParameter[] parameters = new SqlParameter[]
                {
                    new SqlParameter("@uid", SqlDbType.BigInt) { Value = caId },
                    new SqlParameter("@doc", SqlDbType.Bit) { Value = doc },
                    new SqlParameter("@ticket", SqlDbType.Bit) { Value = ticket },
                    new SqlParameter("@appt", SqlDbType.Bit) { Value = appt }
                };

                DatabaseConnection.ExecuteNonQuery(sql, parameters);
                ShowMessage("Notification preferences have been saved successfully to the database!", true);
            }
            catch (Exception ex)
            {
                ShowMessage("Error saving preferences: " + ex.Message, false);
            }
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            NotificationMessage.Text = message;
            NotificationMessage.Visible = true;
            if (isSuccess)
            {
                NotificationMessage.ForeColor = ColorTranslator.FromHtml("#027A48");
                NotificationMessage.Style["background"] = "#ECFDF3";
                NotificationMessage.Style["border"] = "1px solid #A6F4C5";
                NotificationMessage.Style["padding"] = "8px 12px";
                NotificationMessage.Style["border-radius"] = "4px";
                NotificationMessage.Style["display"] = "block";
                NotificationMessage.Style["margin-top"] = "12px";
            }
            else
            {
                NotificationMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                NotificationMessage.Style["background"] = "#FEF3F2";
                NotificationMessage.Style["border"] = "1px solid #FECDCA";
                NotificationMessage.Style["padding"] = "8px 12px";
                NotificationMessage.Style["border-radius"] = "4px";
                NotificationMessage.Style["display"] = "block";
                NotificationMessage.Style["margin-top"] = "12px";
            }
        }
    }
}
