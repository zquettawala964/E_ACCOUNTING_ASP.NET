using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class NotificationSetting : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["UserId"] == null)
                {
                    Response.Redirect("Login.aspx?ReturnUrl=NotificationSetting.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                int clientId = ResolveClientId();
                LoadNotificationSettings(clientId);
            }
        }

        private int ResolveClientId()
        {
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int uid) && uid > 0)
            {
                return uid;
            }
            return 0;
        }

        private void LoadNotificationSettings(int clientId)
        {
            try
            {
                string sql = @"SELECT document_alerts, ticket_updates, appointment_reminders, 
                                      payment_alerts, service_updates, email_notifications 
                               FROM dbo.notification_settings 
                               WHERE user_id = @uid";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@uid", clientId));
                if (dt != null && dt.Rows.Count > 0)
                {
                    DataRow r = dt.Rows[0];
                    chkDocumentAlerts.Checked = r["document_alerts"] != DBNull.Value && Convert.ToBoolean(r["document_alerts"]);
                    chkTicketUpdates.Checked = r["ticket_updates"] != DBNull.Value && Convert.ToBoolean(r["ticket_updates"]);
                    chkAppointmentReminders.Checked = r["appointment_reminders"] != DBNull.Value && Convert.ToBoolean(r["appointment_reminders"]);
                    chkPaymentAlerts.Checked = r["payment_alerts"] != DBNull.Value && Convert.ToBoolean(r["payment_alerts"]);
                    chkServiceUpdates.Checked = r["service_updates"] != DBNull.Value && Convert.ToBoolean(r["service_updates"]);
                    chkEmailNotifications.Checked = r["email_notifications"] != DBNull.Value && Convert.ToBoolean(r["email_notifications"]);
                }
                else
                {
                    // Default values
                    chkDocumentAlerts.Checked = true;
                    chkTicketUpdates.Checked = true;
                    chkAppointmentReminders.Checked = true;
                    chkPaymentAlerts.Checked = true;
                    chkServiceUpdates.Checked = true;
                    chkEmailNotifications.Checked = true;

                    // Seed default row
                    string seedSql = @"
                        IF NOT EXISTS (SELECT 1 FROM dbo.notification_settings WHERE user_id = @uid)
                        BEGIN
                            INSERT INTO dbo.notification_settings (user_id, document_alerts, ticket_updates, appointment_reminders, payment_alerts, service_updates, email_notifications, updated_at)
                            VALUES (@uid, 1, 1, 1, 1, 1, 1, SYSDATETIME());
                        END";
                    DatabaseConnection.ExecuteNonQuery(seedSql, new SqlParameter("@uid", clientId));
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading notification preferences: " + ex.Message, false);
            }
        }

        protected void btnSaveNotifications_Click(object sender, EventArgs e)
        {
            int clientId = ResolveClientId();

            bool doc = chkDocumentAlerts.Checked;
            bool ticket = chkTicketUpdates.Checked;
            bool appt = chkAppointmentReminders.Checked;
            bool pay = chkPaymentAlerts.Checked;
            bool srv = chkServiceUpdates.Checked;
            bool email = chkEmailNotifications.Checked;

            try
            {
                string sql = @"
                    IF EXISTS (SELECT 1 FROM dbo.notification_settings WHERE user_id = @uid)
                    BEGIN
                        UPDATE dbo.notification_settings
                        SET document_alerts = @doc,
                            ticket_updates = @ticket,
                            appointment_reminders = @appt,
                            payment_alerts = @pay,
                            service_updates = @srv,
                            email_notifications = @email,
                            updated_at = SYSDATETIME()
                        WHERE user_id = @uid;
                    END
                    ELSE
                    BEGIN
                        INSERT INTO dbo.notification_settings 
                        (user_id, document_alerts, ticket_updates, appointment_reminders, payment_alerts, service_updates, email_notifications, updated_at)
                        VALUES (@uid, @doc, @ticket, @appt, @pay, @srv, @email, SYSDATETIME());
                    END";

                SqlParameter[] parameters = new SqlParameter[]
                {
                    new SqlParameter("@uid", SqlDbType.BigInt) { Value = clientId },
                    new SqlParameter("@doc", SqlDbType.Bit) { Value = doc },
                    new SqlParameter("@ticket", SqlDbType.Bit) { Value = ticket },
                    new SqlParameter("@appt", SqlDbType.Bit) { Value = appt },
                    new SqlParameter("@pay", SqlDbType.Bit) { Value = pay },
                    new SqlParameter("@srv", SqlDbType.Bit) { Value = srv },
                    new SqlParameter("@email", SqlDbType.Bit) { Value = email }
                };

                DatabaseConnection.ExecuteNonQuery(sql, parameters);
                ShowMessage("Your notification preferences have been saved successfully to the database!", true);
            }
            catch (Exception ex)
            {
                ShowMessage("Error saving notification preferences: " + ex.Message, false);
            }
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            lblNotificationMessage.Text = message;
            lblNotificationMessage.Visible = true;
            if (isSuccess)
            {
                lblNotificationMessage.ForeColor = ColorTranslator.FromHtml("#027A48");
                lblNotificationMessage.Style["background"] = "#ECFDF3";
                lblNotificationMessage.Style["border"] = "1px solid #A6F4C5";
            }
            else
            {
                lblNotificationMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblNotificationMessage.Style["background"] = "#FEF3F2";
                lblNotificationMessage.Style["border"] = "1px solid #FECDCA";
            }
        }
    }
}
