using System;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace E_Accounting.Client
{
    public partial class Notifications : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                int clientId = ResolveClientId();
                if (clientId <= 0 && Session["UserId"] == null && Request.Cookies["EAccounting_Client_User"] == null)
                {
                    Response.Redirect("Login.aspx?ReturnUrl=Notifications.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                LoadClientAccounts(clientId);
                LoadNotifications(clientId);
            }
        }

        protected void ddlSwitchAccount_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (int.TryParse(ddlSwitchAccount.SelectedValue, out int selectedId) && selectedId > 0)
            {
                string uType = Session["UserType"]?.ToString() ?? "";
                if (!uType.Equals("CLIENT", StringComparison.OrdinalIgnoreCase))
                {
                    Session["UserId"] = selectedId;
                    Session["ClientId"] = selectedId;
                }
                Response.Redirect("Notifications.aspx?client=" + selectedId);
            }
        }

        private int ResolveClientId()
        {
            // 1. Explicit query string override (e.g. from account switch dropdown)
            string qClient = Request.QueryString["client"];
            if (int.TryParse(qClient, out int qId) && qId > 0)
            {
                return qId;
            }

            // 2. Logged-in session if user is a CLIENT
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int sId) && sId > 0)
            {
                string uType = Session["UserType"]?.ToString() ?? "";
                if (uType.Equals("CLIENT", StringComparison.OrdinalIgnoreCase))
                {
                    return sId;
                }
            }

            // 3. Persistent Client Cookie
            HttpCookie authCookie = Request.Cookies["EAccounting_Client_User"];
            if (authCookie != null && int.TryParse(authCookie.Value, out int cCookieId) && cCookieId > 0)
            {
                return cCookieId;
            }

            // 4. Fallback: first active CLIENT from database (prevents CA user_id from yielding 0 notifications)
            try
            {
                object firstClient = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CLIENT' ORDER BY user_id ASC");
                if (firstClient != null && firstClient != DBNull.Value)
                {
                    return Convert.ToInt32(firstClient);
                }
            }
            catch { }

            return 0;
        }

        private void LoadClientAccounts(int activeClientId)
        {
            try
            {
                string sql = @"
                    SELECT u.user_id, u.full_name, u.email,
                           ISNULL(cp.business_name, '') AS business_name
                    FROM dbo.users u
                    LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                    WHERE u.user_type = 'CLIENT'
                    ORDER BY u.user_id ASC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);
                ddlSwitchAccount.Items.Clear();

                bool matched = false;
                if (dt != null)
                {
                    foreach (DataRow r in dt.Rows)
                    {
                        int uid = Convert.ToInt32(r["user_id"]);
                        string name = r["full_name"].ToString();
                        string bName = r["business_name"].ToString();
                        string email = r["email"].ToString();

                        string display = !string.IsNullOrEmpty(bName) ? $"{name} ({bName})" : name;
                        ListItem item = new ListItem(display, uid.ToString());
                        if (uid == activeClientId)
                        {
                            item.Selected = true;
                            matched = true;
                            litActiveClientName.Text = Server.HtmlEncode(display);
                            litActiveClientEmail.Text = Server.HtmlEncode(email);
                        }
                        ddlSwitchAccount.Items.Add(item);
                    }

                    if (!matched && dt.Rows.Count > 0)
                    {
                        ddlSwitchAccount.SelectedIndex = 0;
                        DataRow firstRow = dt.Rows[0];
                        string name = firstRow["full_name"].ToString();
                        string bName = firstRow["business_name"].ToString();
                        string display = !string.IsNullOrEmpty(bName) ? $"{name} ({bName})" : name;
                        litActiveClientName.Text = Server.HtmlEncode(display);
                        litActiveClientEmail.Text = Server.HtmlEncode(firstRow["email"].ToString());
                    }
                }
            }
            catch
            {
            }
        }

        private void LoadNotifications(int clientId)
        {
            try
            {
                if (clientId <= 0)
                {
                    rptClientNotifications.Visible = false;
                    pnlNoNotifications.Visible = true;
                    lblNotifBadge.Text = "0 Alerts";
                    return;
                }

                // Query notifications that are:
                // 1) Specifically sent to this client (nr.user_id = @cid)
                // 2) Or broadcasted to ALL_CLIENTS
                // 3) Or pending/historical document requests from dbo.document_requests without a notification row
                string sql = @"
                    SELECT * FROM (
                        SELECT ISNULL(nr.recipient_id, 0) AS recipient_id, 
                               ISNULL(nr.delivery_status, 'DELIVERED') AS delivery_status, 
                               ISNULL(nr.delivered_at, ISNULL(n.sent_at, n.created_at)) AS delivered_at, 
                               nr.read_at,
                               n.notification_id, n.notification_title, n.notification_message, 
                               n.notification_type, n.created_at, n.sent_at
                        FROM dbo.notifications n
                        LEFT JOIN dbo.notification_recipients nr ON n.notification_id = nr.notification_id AND nr.user_id = @cid
                        WHERE n.notification_status = 'SENT'
                          AND (
                              (n.target_audience = 'SELECTED_CLIENTS' AND nr.user_id = @cid)
                              OR (n.target_audience = 'ALL_CLIENTS')
                              OR (nr.user_id = @cid)
                          )

                        UNION ALL

                        SELECT CAST(0 AS BIGINT) AS recipient_id,
                               N'DELIVERED' AS delivery_status,
                               dr.requested_at AS delivered_at,
                               CAST(NULL AS DATETIME2(0)) AS read_at,
                               dr.document_request_id AS notification_id,
                               N'Document Requested: ' + dr.requested_document_name AS notification_title,
                               N'Your CA has requested you to upload ' + dr.requested_document_name +
                                   CASE WHEN NULLIF(LTRIM(RTRIM(dr.purpose_description)), N'') IS NOT NULL
                                        THEN N'. ' + dr.purpose_description
                                        ELSE N'' END +
                                   N' (Status: ' + REPLACE(dr.request_status, N'_', N' ') + N')' AS notification_message,
                               N'DOCUMENT' AS notification_type,
                               dr.requested_at AS created_at,
                               dr.requested_at AS sent_at
                        FROM dbo.document_requests dr
                        WHERE dr.client_user_id = @cid
                          AND NOT EXISTS (
                              SELECT 1
                              FROM dbo.notifications n2
                              INNER JOIN dbo.notification_recipients nr2 ON n2.notification_id = nr2.notification_id
                              WHERE nr2.user_id = @cid
                                AND n2.notification_type = N'DOCUMENT'
                                AND n2.notification_title = N'Document Requested: ' + dr.requested_document_name
                          )

                        UNION ALL

                        SELECT CAST(0 AS BIGINT) AS recipient_id,
                               N'DELIVERED' AS delivery_status,
                               d.uploaded_at AS delivered_at,
                               CAST(NULL AS DATETIME2(0)) AS read_at,
                               d.document_id AS notification_id,
                               N'Shared Document: ' + d.document_title AS notification_title,
                               N'Your CA has shared ''' + d.document_title + N''' (' + d.original_file_name + N') with you. You can view and download it under Received Documents.' AS notification_message,
                               N'DOCUMENT' AS notification_type,
                               d.uploaded_at AS created_at,
                               d.uploaded_at AS sent_at
                        FROM dbo.documents d
                        WHERE d.client_user_id = @cid
                          AND d.document_source = N'CA_SHARED'
                          AND NOT EXISTS (
                              SELECT 1
                              FROM dbo.notifications n3
                              LEFT JOIN dbo.notification_recipients nr3 ON n3.notification_id = nr3.notification_id AND nr3.user_id = @cid
                              WHERE n3.notification_type = N'DOCUMENT'
                                AND n3.notification_title = N'Shared Document: ' + d.document_title
                                AND (nr3.user_id = @cid OR n3.target_audience = N'ALL_CLIENTS')
                          )
                    ) AS all_notifications
                    ORDER BY delivered_at DESC, notification_id DESC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@cid", clientId));

                int totalAlerts = dt != null ? dt.Rows.Count : 0;
                lblNotifBadge.Text = totalAlerts == 1 ? "1 Alert" : totalAlerts + " Alerts";

                if (dt != null && dt.Rows.Count > 0)
                {
                    rptClientNotifications.DataSource = dt;
                    rptClientNotifications.DataBind();
                    rptClientNotifications.Visible = true;
                    pnlNoNotifications.Visible = false;

                    // Mark as read in background for this client
                    DatabaseConnection.ExecuteNonQuery(
                        "UPDATE dbo.notification_recipients SET read_at = SYSDATETIME() WHERE user_id = @cid AND read_at IS NULL",
                        new SqlParameter("@cid", clientId)
                    );
                }
                else
                {
                    rptClientNotifications.Visible = false;
                    pnlNoNotifications.Visible = true;
                }
            }
            catch
            {
                rptClientNotifications.Visible = false;
                pnlNoNotifications.Visible = true;
            }
        }

        public string GetIconClass(object typeObj)
        {
            string t = (typeObj != null && typeObj != DBNull.Value) ? typeObj.ToString().ToUpperInvariant() : "GENERAL";
            switch (t)
            {
                case "TICKET": return "ticket";
                case "APPOINTMENT": return "appointment";
                default: return "";
            }
        }

        public string GetIconSvg(object typeObj)
        {
            string t = (typeObj != null && typeObj != DBNull.Value) ? typeObj.ToString().ToUpperInvariant() : "GENERAL";
            switch (t)
            {
                case "DOCUMENT":
                    return @"<svg width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7z'></path><path d='M14 2v4a2 2 0 0 0 2 2h4'></path><path d='M10 9H8'></path><path d='M16 13H8'></path><path d='M16 17H8'></path></svg>";
                case "SERVICE":
                    return @"<svg width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M3 21h18'></path><path d='M5 21V10'></path><path d='M9 21V10'></path><path d='M15 21V10'></path><path d='M19 21V10'></path><path d='M12 3 2 9h20z'></path></svg>";
                case "PAYMENT":
                    return @"<svg width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='2' y='6' width='20' height='12' rx='2'></rect><circle cx='12' cy='12' r='2'></circle><path d='M6 12h.01'></path><path d='M18 12h.01'></path></svg>";
                case "APPOINTMENT":
                    return @"<svg width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='4' width='18' height='18' rx='2' ry='2'></rect><line x1='16' y1='2' x2='16' y2='6'></line><line x1='8' y1='2' x2='8' y2='6'></line><line x1='3' y1='10' x2='21' y2='10'></line></svg>";
                case "TICKET":
                    return @"<svg width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z'></path><polyline points='14 2 14 8 20 8'></polyline><line x1='16' y1='13' x2='8' y2='13'></line><line x1='16' y1='17' x2='8' y2='17'></line></svg>";
                default:
                    return @"<svg width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9'></path><path d='M13.73 21a2 2 0 0 1-3.46 0'></path></svg>";
            }
        }

        public string FormatTime(object dtObj)
        {
            if (dtObj == null || dtObj == DBNull.Value) return "";
            if (DateTime.TryParse(dtObj.ToString(), out DateTime dt))
            {
                TimeSpan diff = DateTime.Now - dt;
                if (diff.TotalMinutes < 1) return "Just now";
                if (diff.TotalMinutes < 60) return $"{(int)diff.TotalMinutes}m ago";
                if (diff.TotalHours < 24) return $"{(int)diff.TotalHours}h ago";
                if (diff.TotalDays < 7) return $"{(int)diff.TotalDays}d ago";
                return dt.ToString("dd MMM yyyy, hh:mm tt");
            }
            return dtObj.ToString();
        }

        public string GetActionUrl(object typeObj)
        {
            string t = (typeObj != null && typeObj != DBNull.Value) ? typeObj.ToString().ToUpperInvariant() : "GENERAL";
            switch (t)
            {
                case "DOCUMENT": return "Documents.aspx";
                case "SERVICE": return "Services.aspx";
                case "PAYMENT": return "NewPayment.aspx";
                case "APPOINTMENT": return "Appointment.aspx";
                case "TICKET": return "TicketRaise.aspx";
                default: return "Services.aspx";
            }
        }

        public string GetActionText(object typeObj)
        {
            string t = (typeObj != null && typeObj != DBNull.Value) ? typeObj.ToString().ToUpperInvariant() : "GENERAL";
            switch (t)
            {
                case "DOCUMENT": return "VIEW DOCUMENTS";
                case "SERVICE": return "VIEW SERVICES";
                case "PAYMENT": return "VIEW PAYMENTS";
                case "APPOINTMENT": return "VIEW APPOINTMENTS";
                case "TICKET": return "VIEW TICKETS";
                default: return "VIEW DETAILS";
            }
        }
    }
}
