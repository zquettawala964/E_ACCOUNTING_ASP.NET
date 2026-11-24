using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace E_Accounting.CA
{
    public partial class NotificationClient : Page
    {
        private long NotificationId
        {
            get
            {
                if (ViewState["NotificationId"] != null)
                    return Convert.ToInt64(ViewState["NotificationId"]);

                string idStr = Request.QueryString["id"];
                if (long.TryParse(idStr, out long id) && id > 0)
                {
                    ViewState["NotificationId"] = id;
                    return id;
                }
                return 0;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadNotificationAndClients();
            }
        }

        private void LoadNotificationAndClients()
        {
            long notifId = NotificationId;

            try
            {
                string title = "Notification Broadcast";
                string audience = "";

                if (notifId > 0)
                {
                    string notifSql = "SELECT notification_title, notification_message, notification_type, target_audience FROM dbo.notifications WHERE notification_id = @nid";
                    DataTable dtNotif = DatabaseConnection.ExecuteDataTable(notifSql, new SqlParameter("@nid", notifId));

                    if (dtNotif != null && dtNotif.Rows.Count > 0)
                    {
                        DataRow r = dtNotif.Rows[0];
                        title = r["notification_title"]?.ToString() ?? "Notification Broadcast";
                        audience = r["target_audience"]?.ToString() ?? "";
                    }
                }

                lblNotificationTitle.Text = title;
                lblSideTitle.Text = title;

                // Load all registered clients
                string clientsSql = @"
                    SELECT u.user_id, u.full_name, u.email,
                           ISNULL(cp.business_name, '') AS business_name,
                           ISNULL(cp.city, '') AS city
                    FROM dbo.users u
                    LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                    WHERE u.user_type = 'CLIENT'
                    ORDER BY u.user_id DESC";

                DataTable dtClients = DatabaseConnection.ExecuteDataTable(clientsSql);

                // Fetch currently assigned recipients for this notification if it was specifically targeted to selected clients
                HashSet<long> existingRecipientIds = new HashSet<long>();
                if (notifId > 0 && audience.Equals("SELECTED_CLIENTS", StringComparison.OrdinalIgnoreCase))
                {
                    DataTable dtRecipients = DatabaseConnection.ExecuteDataTable(
                        "SELECT user_id FROM dbo.notification_recipients WHERE notification_id = @nid",
                        new SqlParameter("@nid", notifId)
                    );
                    if (dtRecipients != null)
                    {
                        foreach (DataRow row in dtRecipients.Rows)
                        {
                            existingRecipientIds.Add(Convert.ToInt64(row["user_id"]));
                        }
                    }
                }

                chkClients.Items.Clear();

                if (dtClients != null)
                {
                    foreach (DataRow r in dtClients.Rows)
                    {
                        long uid = Convert.ToInt64(r["user_id"]);
                        string name = r["full_name"].ToString();
                        string bName = r["business_name"].ToString();
                        string city = r["city"].ToString();

                        string label = !string.IsNullOrEmpty(bName) ? $"{bName} ({name})" : name;
                        if (!string.IsNullOrEmpty(city)) label += $" • {city}";

                        ListItem item = new ListItem(label, uid.ToString());
                        // Only pre-select if this notification was already specifically sent to selected clients and this client was one of them
                        if (audience.Equals("SELECTED_CLIENTS", StringComparison.OrdinalIgnoreCase) && existingRecipientIds.Contains(uid))
                        {
                            item.Selected = true;
                        }
                        chkClients.Items.Add(item);
                    }
                }
            }
            catch (Exception ex)
            {
                lblMessage.Visible = true;
                lblMessage.Text = "Error loading notification details: " + ex.Message;
            }
        }

        protected void btnSend_Click(object sender, EventArgs e)
        {
            long notifId = NotificationId;
            if (notifId <= 0)
            {
                // Fallback: create notification if none selected
                string fallbackTitle = lblNotificationTitle.Text.Trim();
                if (string.IsNullOrEmpty(fallbackTitle) || fallbackTitle == "Notification Broadcast")
                {
                    fallbackTitle = "Important Notification";
                }
                object firstCa = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id ASC");
                long caId = (firstCa != null && firstCa != DBNull.Value) ? Convert.ToInt64(firstCa) : 1;

                object newId = DatabaseConnection.ExecuteScalar(
                    "INSERT INTO dbo.notifications (created_by_user_id, notification_title, notification_message, notification_type, target_audience, notification_status, created_at, sent_at) OUTPUT INSERTED.notification_id VALUES (@caId, @title, @title, 'GENERAL', 'SELECTED_CLIENTS', 'SENT', SYSDATETIME(), SYSDATETIME())",
                    new SqlParameter("@caId", caId),
                    new SqlParameter("@title", fallbackTitle)
                );
                notifId = Convert.ToInt64(newId);
                ViewState["NotificationId"] = notifId;
            }

            List<long> selectedUids = new List<long>();
            foreach (ListItem item in chkClients.Items)
            {
                if (item.Selected && long.TryParse(item.Value, out long uid))
                {
                    selectedUids.Add(uid);
                }
            }

            if (selectedUids.Count == 0)
            {
                lblMessage.Visible = true;
                lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblMessage.Style["background"] = "#FEF3F2";
                lblMessage.Style["border"] = "1px solid #FECDCA";
                lblMessage.Style["display"] = "block";
                lblMessage.Text = "Please select at least one client to send this notification.";
                return;
            }

            try
            {
                // Fetch notification title
                object titleObj = DatabaseConnection.ExecuteScalar(
                    "SELECT notification_title FROM dbo.notifications WHERE notification_id = @nid",
                    new SqlParameter("@nid", notifId)
                );
                string title = titleObj != null ? titleObj.ToString() : "Notification";

                // Count total registered clients to determine audience type
                object totalClientsObj = DatabaseConnection.ExecuteScalar("SELECT COUNT(*) FROM dbo.users WHERE user_type = 'CLIENT'");
                int totalClients = (totalClientsObj != null && totalClientsObj != DBNull.Value) ? Convert.ToInt32(totalClientsObj) : 0;
                string audience = (totalClients > 0 && selectedUids.Count == totalClients) ? "ALL_CLIENTS" : "SELECTED_CLIENTS";

                // 1. Update notification record
                DatabaseConnection.ExecuteNonQuery(
                    "UPDATE dbo.notifications SET sent_at = SYSDATETIME(), notification_status = 'SENT', target_audience = @aud WHERE notification_id = @nid",
                    new SqlParameter("@aud", audience),
                    new SqlParameter("@nid", notifId)
                );

                // 2. Remove any unselected client recipients for this notification
                string inClause = string.Join(",", selectedUids);
                DatabaseConnection.ExecuteNonQuery(
                    $"DELETE FROM dbo.notification_recipients WHERE notification_id = @nid AND user_id NOT IN ({inClause})",
                    new SqlParameter("@nid", notifId)
                );

                // 3. Upsert recipient delivery records for all selected clients
                int count = 0;
                foreach (long uid in selectedUids)
                {
                    string sql = @"
                        IF NOT EXISTS (SELECT 1 FROM dbo.notification_recipients WHERE notification_id = @nid AND user_id = @uid)
                        BEGIN
                            INSERT INTO dbo.notification_recipients (notification_id, user_id, delivery_status, delivered_at, read_at)
                            VALUES (@nid, @uid, 'DELIVERED', SYSDATETIME(), NULL);
                        END
                        ELSE
                        BEGIN
                            UPDATE dbo.notification_recipients 
                            SET delivery_status = 'DELIVERED', delivered_at = SYSDATETIME(), read_at = NULL
                            WHERE notification_id = @nid AND user_id = @uid;
                        END";

                    DatabaseConnection.ExecuteNonQuery(sql,
                        new SqlParameter("@nid", notifId),
                        new SqlParameter("@uid", uid)
                    );
                    count++;
                }

                lblMessage.Visible = true;
                lblMessage.ForeColor = ColorTranslator.FromHtml("#027A48");
                lblMessage.Style["background"] = "#ECFDF3";
                lblMessage.Style["border"] = "1px solid #A6F4C5";
                lblMessage.Style["display"] = "block";
                lblMessage.Text = $"Notification '<strong>{Server.HtmlEncode(title)}</strong>' successfully dispatched to {count} selected client(s)!";
            }
            catch (Exception ex)
            {
                lblMessage.Visible = true;
                lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblMessage.Style["background"] = "#FEF3F2";
                lblMessage.Style["border"] = "1px solid #FECDCA";
                lblMessage.Style["display"] = "block";
                lblMessage.Text = "Database error: " + ex.Message;
            }
        }
    }
}
