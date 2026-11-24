using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class NotificationPush : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                EnsureDefaultNotificationsSeeded();
                LoadNotifications();
            }
        }

        protected void rptNotifications_ItemCommand(object source, System.Web.UI.WebControls.RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "PushToAll")
            {
                if (long.TryParse(e.CommandArgument.ToString(), out long notifId) && notifId > 0)
                {
                    try
                    {
                        object titleObj = DatabaseConnection.ExecuteScalar(
                            "SELECT notification_title FROM dbo.notifications WHERE notification_id = @nid",
                            new SqlParameter("@nid", notifId)
                        );
                        string title = titleObj != null ? titleObj.ToString() : "Notification";

                        DataTable dtClients = DatabaseConnection.ExecuteDataTable("SELECT user_id FROM dbo.users WHERE user_type = 'CLIENT'");
                        int sentCount = 0;

                        if (dtClients != null && dtClients.Rows.Count > 0)
                        {
                            foreach (DataRow r in dtClients.Rows)
                            {
                                long uid = Convert.ToInt64(r["user_id"]);
                                string insRecSql = @"
                                    IF NOT EXISTS (SELECT 1 FROM dbo.notification_recipients WHERE notification_id = @nid AND user_id = @uid)
                                    BEGIN
                                        INSERT INTO dbo.notification_recipients (notification_id, user_id, delivery_status, delivered_at)
                                        VALUES (@nid, @uid, 'DELIVERED', SYSDATETIME());
                                    END
                                    ELSE
                                    BEGIN
                                        UPDATE dbo.notification_recipients 
                                        SET delivery_status = 'DELIVERED', delivered_at = SYSDATETIME()
                                        WHERE notification_id = @nid AND user_id = @uid;
                                    END";

                                DatabaseConnection.ExecuteNonQuery(insRecSql,
                                    new SqlParameter("@nid", notifId),
                                    new SqlParameter("@uid", uid)
                                );
                                sentCount++;
                            }
                        }

                        DatabaseConnection.ExecuteNonQuery(
                            "UPDATE dbo.notifications SET sent_at = SYSDATETIME(), notification_status = 'SENT', target_audience = 'ALL_CLIENTS' WHERE notification_id = @nid",
                            new SqlParameter("@nid", notifId)
                        );

                        lblAlertMessage.Visible = true;
                        lblAlertMessage.ForeColor = System.Drawing.ColorTranslator.FromHtml("#027A48");
                        lblAlertMessage.Style["background"] = "#ECFDF3";
                        lblAlertMessage.Style["border"] = "1px solid #A6F4C5";
                        lblAlertMessage.Style["display"] = "block";
                        lblAlertMessage.Text = $"Notification '<strong>{Server.HtmlEncode(title)}</strong>' successfully dispatched to {sentCount} client(s)!";

                        LoadNotifications();
                    }
                    catch (Exception ex)
                    {
                        lblAlertMessage.Visible = true;
                        lblAlertMessage.ForeColor = System.Drawing.ColorTranslator.FromHtml("#B42318");
                        lblAlertMessage.Style["background"] = "#FEF3F2";
                        lblAlertMessage.Style["border"] = "1px solid #FECDCA";
                        lblAlertMessage.Style["display"] = "block";
                        lblAlertMessage.Text = "Error dispatching notification: " + ex.Message;
                    }
                }
            }
        }

        private void EnsureDefaultNotificationsSeeded()
        {
            try
            {
                object countObj = DatabaseConnection.ExecuteScalar("SELECT COUNT(*) FROM dbo.notifications");
                int count = (countObj != null && countObj != DBNull.Value) ? Convert.ToInt32(countObj) : 0;

                if (count == 0)
                {
                    // Find first CA user id
                    object caObj = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id ASC");
                    long caId = (caObj != null && caObj != DBNull.Value) ? Convert.ToInt64(caObj) : 2;

                    string seedSql = @"
                        INSERT INTO dbo.notifications (created_by_user_id, notification_title, notification_message, notification_type, target_audience, notification_status, created_at, sent_at)
                        VALUES 
                        (@caId, 'Income Tax Return Filing', 'Reminder: Please submit your Form 16 and investment proofs for annual income tax return filing.', 'DOCUMENT', 'ALL_CLIENTS', 'SENT', DATEADD(hour, -5, SYSDATETIME()), DATEADD(hour, -5, SYSDATETIME())),
                        (@caId, 'GST Return Reminder', 'Reminder: File your monthly GSTR-1 and GSTR-3B before the due date to avoid penalty.', 'SERVICE', 'ALL_CLIENTS', 'SENT', DATEADD(hour, -3, SYSDATETIME()), DATEADD(hour, -3, SYSDATETIME())),
                        (@caId, 'Audit Document Request', 'Please upload required financial audit books, bank statements, and ledger accounts.', 'DOCUMENT', 'ALL_CLIENTS', 'SENT', DATEADD(hour, -2, SYSDATETIME()), DATEADD(hour, -2, SYSDATETIME())),
                        (@caId, 'TDS Payment Reminder', 'Complete your pending TDS payment for the current assessment period.', 'PAYMENT', 'ALL_CLIENTS', 'SENT', DATEADD(minute, -30, SYSDATETIME()), DATEADD(minute, -30, SYSDATETIME()));
                        
                        -- Seed delivery to existing clients for initial broadcast
                        INSERT INTO dbo.notification_recipients (notification_id, user_id, delivery_status, delivered_at)
                        SELECT n.notification_id, u.user_id, 'DELIVERED', n.sent_at
                        FROM dbo.notifications n
                        CROSS JOIN dbo.users u
                        WHERE u.user_type = 'CLIENT' AND NOT EXISTS (
                            SELECT 1 FROM dbo.notification_recipients nr WHERE nr.notification_id = n.notification_id AND nr.user_id = u.user_id
                        );";

                    DatabaseConnection.ExecuteNonQuery(seedSql, new SqlParameter("@caId", caId));
                }
            }
            catch
            {
            }
        }

        private void LoadNotifications()
        {
            try
            {
                string sql = @"
                    SELECT n.notification_id, n.notification_title, n.notification_message, 
                           n.notification_type, n.target_audience, n.notification_status, n.created_at, n.sent_at,
                           (SELECT COUNT(*) FROM dbo.notification_recipients nr WHERE nr.notification_id = n.notification_id) AS recipient_count
                    FROM dbo.notifications n
                    ORDER BY n.created_at DESC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);

                int totalCount = dt != null ? dt.Rows.Count : 0;
                lblNotificationCount.Text = totalCount == 1 ? "1 Notification" : totalCount + " Notifications";

                if (dt != null && dt.Rows.Count > 0)
                {
                    rptNotifications.DataSource = dt;
                    rptNotifications.DataBind();
                    rptNotifications.Visible = true;
                    pnlNoNotifications.Visible = false;
                }
                else
                {
                    rptNotifications.Visible = false;
                    pnlNoNotifications.Visible = true;
                }
            }
            catch
            {
                rptNotifications.Visible = false;
                pnlNoNotifications.Visible = true;
            }
        }

        public string GetNotificationIcon(object typeObj)
        {
            string t = (typeObj != null && typeObj != DBNull.Value) ? typeObj.ToString().ToUpperInvariant() : "GENERAL";

            switch (t)
            {
                case "DOCUMENT":
                    return @"<svg viewBox='0 0 24 24'><path d='M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7z'></path><path d='M14 2v4a2 2 0 0 0 2 2h4'></path><path d='M10 9H8'></path><path d='M16 13H8'></path><path d='M16 17H8'></path></svg>";

                case "SERVICE":
                    return @"<svg viewBox='0 0 24 24'><path d='M3 21h18'></path><path d='M5 21V10'></path><path d='M9 21V10'></path><path d='M15 21V10'></path><path d='M19 21V10'></path><path d='M12 3 2 9h20z'></path></svg>";

                case "PAYMENT":
                    return @"<svg viewBox='0 0 24 24'><rect x='2' y='6' width='20' height='12' rx='2'></rect><circle cx='12' cy='12' r='2'></circle><path d='M6 12h.01'></path><path d='M18 12h.01'></path></svg>";

                case "APPOINTMENT":
                    return @"<svg viewBox='0 0 24 24'><rect x='3' y='4' width='18' height='18' rx='2' ry='2'></rect><line x1='16' y1='2' x2='16' y2='6'></line><line x1='8' y1='2' x2='8' y2='6'></line><line x1='3' y1='10' x2='21' y2='10'></line></svg>";

                case "TICKET":
                    return @"<svg viewBox='0 0 24 24'><path d='M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z'></path><polyline points='14 2 14 8 20 8'></polyline><line x1='16' y1='13' x2='8' y2='13'></line><line x1='16' y1='17' x2='8' y2='17'></line><polyline points='10 9 9 9 8 9'></polyline></svg>";

                default:
                    return @"<svg viewBox='0 0 24 24'><path d='M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9'></path><path d='M13.73 21a2 2 0 0 1-3.46 0'></path></svg>";
            }
        }

        public string FormatAudience(object audienceObj, object countObj)
        {
            string audience = (audienceObj != null && audienceObj != DBNull.Value) ? audienceObj.ToString() : "ALL_CLIENTS";
            int count = (countObj != null && countObj != DBNull.Value) ? Convert.ToInt32(countObj) : 0;

            if (audience == "ALL_CLIENTS")
            {
                return count > 0 ? $"All Clients ({count})" : "All Clients";
            }
            return count > 0 ? $"{count} Clients" : "Selected Clients";
        }

        public string FormatDate(object dtObj)
        {
            if (dtObj == null || dtObj == DBNull.Value) return "";
            if (DateTime.TryParse(dtObj.ToString(), out DateTime dt))
            {
                return dt.ToString("dd MMM yyyy, hh:mm tt");
            }
            return dtObj.ToString();
        }
    }
}
