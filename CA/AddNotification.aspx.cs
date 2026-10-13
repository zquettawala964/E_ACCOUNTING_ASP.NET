using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace E_Accounting.CA
{
    public partial class AddNotification : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadClients();
            }
        }

        private void LoadClients()
        {
            try
            {
                string sql = @"
                    SELECT u.user_id, u.full_name, u.email,
                           ISNULL(cp.business_name, '') AS business_name,
                           ISNULL(cp.city, '') AS city
                    FROM dbo.users u
                    LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                    WHERE u.user_type = 'CLIENT'
                    ORDER BY u.user_id DESC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);
                chkClients.Items.Clear();

                if (dt != null)
                {
                    foreach (DataRow r in dt.Rows)
                    {
                        string id = r["user_id"].ToString();
                        string name = r["full_name"].ToString();
                        string bName = r["business_name"].ToString();
                        string city = r["city"].ToString();

                        string display = !string.IsNullOrEmpty(bName) ? $"{bName} ({name})" : name;
                        if (!string.IsNullOrEmpty(city)) display += $" • {city}";

                        chkClients.Items.Add(new ListItem(display, id));
                    }
                }
            }
            catch
            {
            }
        }

        protected void ddlRecipient_SelectedIndexChanged(object sender, EventArgs e)
        {
            pnlSpecificClients.Visible = (ddlRecipient.SelectedValue == "SELECTED_CLIENTS");
        }

        protected void btnAddNotification_Click(object sender, EventArgs e)
        {
            Page.Validate("NotifyGroup");
            if (!Page.IsValid)
            {
                ShowMessage("Please correct highlighted form errors.", false);
                return;
            }

            string title = txtTitle.Text.Trim();
            string message = txtMessage.Text.Trim();
            string notifType = ddlService.SelectedValue;
            string audience = ddlRecipient.SelectedValue;

            if (string.IsNullOrWhiteSpace(title) || string.IsNullOrWhiteSpace(message))
            {
                ShowMessage("Notification title and message are required.", false);
                return;
            }

            List<long> targetClientIds = new List<long>();

            if (audience == "SELECTED_CLIENTS")
            {
                foreach (ListItem item in chkClients.Items)
                {
                    if (item.Selected && long.TryParse(item.Value, out long cid))
                    {
                        targetClientIds.Add(cid);
                    }
                }

                if (targetClientIds.Count == 0)
                {
                    ShowMessage("Please select at least one client to send this notification.", false);
                    return;
                }
            }
            else
            {
                // ALL_CLIENTS: query all registered clients
                DataTable dt = DatabaseConnection.ExecuteDataTable("SELECT user_id FROM dbo.users WHERE user_type = 'CLIENT'");
                if (dt != null)
                {
                    foreach (DataRow r in dt.Rows)
                    {
                        targetClientIds.Add(Convert.ToInt64(r["user_id"]));
                    }
                }
            }

            try
            {
                long caUserId = GetCurrentCaId();

                string insNotifSql = @"
                    INSERT INTO dbo.notifications (created_by_user_id, notification_title, notification_message, notification_type, target_audience, notification_status, created_at, sent_at)
                    OUTPUT INSERTED.notification_id
                    VALUES (@caId, @title, @msg, @type, @audience, 'SENT', SYSDATETIME(), SYSDATETIME())";

                SqlParameter[] p = {
                    new SqlParameter("@caId", caUserId),
                    new SqlParameter("@title", title),
                    new SqlParameter("@msg", message),
                    new SqlParameter("@type", notifType),
                    new SqlParameter("@audience", audience)
                };

                object newIdObj = DatabaseConnection.ExecuteScalar(insNotifSql, p);
                if (newIdObj != null && newIdObj != DBNull.Value)
                {
                    long notificationId = Convert.ToInt64(newIdObj);

                    // Insert recipients
                    foreach (long cid in targetClientIds)
                    {
                        string insRecSql = @"
                            IF NOT EXISTS (SELECT 1 FROM dbo.notification_recipients WHERE notification_id = @nid AND user_id = @uid)
                            BEGIN
                                INSERT INTO dbo.notification_recipients (notification_id, user_id, delivery_status, delivered_at)
                                VALUES (@nid, @uid, 'DELIVERED', SYSDATETIME());
                            END";

                        DatabaseConnection.ExecuteNonQuery(insRecSql,
                            new SqlParameter("@nid", notificationId),
                            new SqlParameter("@uid", cid)
                        );
                    }

                    string successHtml = $"Notification '<strong>{Server.HtmlEncode(title)}</strong>' broadcasted successfully to {targetClientIds.Count} client(s)!";

                    ShowMessage(successHtml, true);

                    txtTitle.Text = string.Empty;
                    txtMessage.Text = string.Empty;
                    chkClients.ClearSelection();
                }
                else
                {
                    ShowMessage("Failed to create notification. Please try again.", false);
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Database error: " + ex.Message, false);
            }
        }

        private long GetCurrentCaId()
        {
            if (Session["UserId"] != null)
            {
                object isCa = DatabaseConnection.ExecuteScalar("SELECT user_id FROM dbo.users WHERE user_id = @uid AND user_type = 'CA'", new SqlParameter("@uid", Session["UserId"]));
                if (isCa != null && isCa != DBNull.Value)
                {
                    return Convert.ToInt64(isCa);
                }
            }
            object firstCa = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id ASC");
            return (firstCa != null && firstCa != DBNull.Value) ? Convert.ToInt64(firstCa) : 2;
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            lblMessage.Visible = true;
            lblMessage.Style["display"] = "block";
            lblMessage.Style["margin-bottom"] = "14px";
            lblMessage.Style["font-size"] = "13px";
            lblMessage.Style["font-weight"] = "600";
            if (isSuccess)
            {
                lblMessage.ForeColor = ColorTranslator.FromHtml("#027A48");
                lblMessage.Style["background"] = "#ECFDF3";
                lblMessage.Style["border"] = "1px solid #A6F4C5";
                lblMessage.Style["padding"] = "12px 16px";
                lblMessage.Style["border-radius"] = "6px";
            }
            else
            {
                lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblMessage.Style["background"] = "#FEF3F2";
                lblMessage.Style["border"] = "1px solid #FECDCA";
                lblMessage.Style["padding"] = "12px 16px";
                lblMessage.Style["border-radius"] = "6px";
            }
            lblMessage.Text = message;
        }
    }
}
