using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class Notifications : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadNotifications();
            }
        }

        protected void ddlFilterType_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadNotifications();
        }

        private long ResolveCaUserId()
        {
            if (Session["UserId"] != null && long.TryParse(Session["UserId"].ToString(), out long sId) && sId > 0)
            {
                object isCa = DatabaseConnection.ExecuteScalar(
                    "SELECT user_id FROM dbo.users WHERE user_id = @uid AND user_type = 'CA'",
                    new SqlParameter("@uid", sId));
                if (isCa != null && isCa != DBNull.Value)
                {
                    return Convert.ToInt64(isCa);
                }
            }

            object firstCa = DatabaseConnection.ExecuteScalar(
                "SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id ASC");
            return (firstCa != null && firstCa != DBNull.Value) ? Convert.ToInt64(firstCa) : 0;
        }

        private void LoadNotifications()
        {
            lblError.Visible = false;

            try
            {
                long caId = ResolveCaUserId();
                string filterType = ddlFilterType.SelectedValue ?? "ALL";

                string sql = @"
                    SELECT TOP 50 *
                    FROM (
                        -- 1. Client Document Uploads / Updates
                        SELECT
                            'DOCUMENT' AS notification_type,
                            CASE
                                WHEN d.document_status = 'VERIFIED' THEN COALESCE(NULLIF(cp.business_name, ''), u.full_name) + ' document verified: ' + d.document_title
                                WHEN d.document_status = 'REJECTED' THEN COALESCE(NULLIF(cp.business_name, ''), u.full_name) + ' document rejected: ' + d.document_title
                                ELSE COALESCE(NULLIF(cp.business_name, ''), u.full_name) + ' uploaded ' + d.document_title
                            END AS title,
                            'Status: ' + REPLACE(d.document_status, '_', ' ') + ' (' + d.original_file_name + ')' AS detail,
                            ISNULL(d.verified_at, d.uploaded_at) AS activity_date,
                            '~/CA/DocumentsVerification.aspx' AS action_url
                        FROM dbo.documents d
                        INNER JOIN dbo.users u ON d.client_user_id = u.user_id
                        LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                        WHERE d.document_source = 'CLIENT_UPLOAD'
                          AND (@caId = 0 OR EXISTS (
                              SELECT 1 FROM dbo.ca_clients cc
                              WHERE cc.client_user_id = d.client_user_id AND cc.ca_user_id = @caId AND cc.assignment_status = 'ACTIVE'
                          ) OR NOT EXISTS (
                              SELECT 1 FROM dbo.ca_clients cc2 WHERE cc2.ca_user_id = @caId AND cc2.assignment_status = 'ACTIVE'
                          ))

                        UNION ALL

                        -- 2. Client Support Tickets
                        SELECT
                            'TICKET' AS notification_type,
                            CASE
                                WHEN t.ticket_status IN ('RESOLVED', 'CLOSED') THEN COALESCE(NULLIF(cp.business_name, ''), u.full_name) + ' resolved Support Ticket #' + t.ticket_number
                                ELSE COALESCE(NULLIF(cp.business_name, ''), u.full_name) + ' raised Support Ticket #' + t.ticket_number
                            END AS title,
                            t.subject + ' (' + REPLACE(t.ticket_status, '_', ' ') + ')' AS detail,
                            ISNULL(t.resolved_at, t.updated_at) AS activity_date,
                            '~/CA/TicketProgress.aspx' AS action_url
                        FROM dbo.tickets t
                        INNER JOIN dbo.users u ON t.client_user_id = u.user_id
                        LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                        WHERE (@caId = 0 OR t.assigned_ca_user_id = @caId OR t.assigned_ca_user_id IS NULL)

                        UNION ALL

                        -- 3. Client Appointments
                        SELECT
                            'APPOINTMENT' AS notification_type,
                            COALESCE(NULLIF(cp.business_name, ''), u.full_name) + ' ' +
                            CASE a.appointment_status
                                WHEN 'REQUESTED' THEN 'requested'
                                WHEN 'CONFIRMED' THEN 'confirmed'
                                WHEN 'COMPLETED' THEN 'completed'
                                WHEN 'CANCELLED' THEN 'cancelled'
                                WHEN 'RESCHEDULED' THEN 'rescheduled'
                                ELSE 'scheduled'
                            END + ' ' + a.appointment_type AS title,
                            'Scheduled for ' + CONVERT(VARCHAR(11), a.appointment_date, 106) + ' (' + REPLACE(a.meeting_mode, '_', ' ') + ')' AS detail,
                            a.updated_at AS activity_date,
                            '~/CA/Appointment.aspx' AS action_url
                        FROM dbo.appointments a
                        INNER JOIN dbo.users u ON a.client_user_id = u.user_id
                        LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                        WHERE (@caId = 0 OR a.ca_user_id = @caId OR a.ca_user_id IS NULL)

                        UNION ALL

                        -- 4. Client Payments
                        SELECT
                            'PAYMENT' AS notification_type,
                            COALESCE(NULLIF(cp.business_name, ''), u.full_name) + ' ' +
                            CASE p.payment_status
                                WHEN 'COMPLETED' THEN 'completed'
                                WHEN 'FAILED' THEN 'failed'
                                WHEN 'REFUNDED' THEN 'refunded'
                                ELSE 'initiated'
                            END + ' Payment #' + p.payment_number AS title,
                            'Amount: ' + LTRIM(RTRIM(p.currency)) + ' ' + CONVERT(VARCHAR(20), p.total_amount) + ' via ' + REPLACE(p.payment_method, '_', ' ') AS detail,
                            ISNULL(p.payment_date, p.created_at) AS activity_date,
                            CASE WHEN p.payment_status = 'COMPLETED' THEN '~/CA/PaymentCompleted.aspx' ELSE '~/CA/PaymentPending.aspx' END AS action_url
                        FROM dbo.payments p
                        INNER JOIN dbo.users u ON p.client_user_id = u.user_id
                        LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                        WHERE (@caId = 0 OR p.ca_user_id = @caId OR p.ca_user_id IS NULL)

                        UNION ALL

                        -- 5. Client Service Requests
                        SELECT
                            'SERVICE' AS notification_type,
                            COALESCE(NULLIF(cp.business_name, ''), u.full_name) + ' ' +
                            CASE sr.request_status
                                WHEN 'COMPLETED' THEN 'completed'
                                WHEN 'IN_PROGRESS' THEN 'is processing'
                                WHEN 'CANCELLED' THEN 'cancelled'
                                ELSE 'requested'
                            END + ' ' + s.service_name AS title,
                            ISNULL(sr.request_title, '') AS detail,
                            ISNULL(sr.completed_at, sr.requested_at) AS activity_date,
                            '~/CA/ServicesProgress.aspx' AS action_url
                        FROM dbo.service_requests sr
                        INNER JOIN dbo.services s ON sr.service_id = s.service_id
                        INNER JOIN dbo.users u ON sr.client_user_id = u.user_id
                        LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                        WHERE (@caId = 0 OR sr.ca_user_id = @caId OR sr.ca_user_id IS NULL)

                        UNION ALL

                        -- 6. Direct CA / System Notifications from dbo.notifications
                        SELECT
                            CASE
                                WHEN n.notification_type IN ('GENERAL', 'SYSTEM') THEN 'SYSTEM'
                                ELSE n.notification_type
                            END AS notification_type,
                            n.notification_title AS title,
                            n.notification_message AS detail,
                            ISNULL(nr.delivered_at, ISNULL(n.sent_at, n.created_at)) AS activity_date,
                            '~/CA/NotificationPush.aspx' AS action_url
                        FROM dbo.notifications n
                        LEFT JOIN dbo.notification_recipients nr ON n.notification_id = nr.notification_id AND nr.user_id = @caId
                        WHERE n.notification_status = 'SENT'
                          AND (
                              n.target_audience = 'ALL_CA'
                              OR nr.user_id = @caId
                          )
                    ) AS feed
                    WHERE (@filterType = 'ALL' OR feed.notification_type = @filterType)
                    ORDER BY feed.activity_date DESC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(
                    sql,
                    new SqlParameter("@caId", SqlDbType.BigInt) { Value = caId },
                    new SqlParameter("@filterType", SqlDbType.NVarChar, 20) { Value = filterType }
                );

                int count = dt != null ? dt.Rows.Count : 0;
                lblNotifCount.Text = count == 1 ? "1 Update" : count + " Updates";

                if (dt != null && dt.Rows.Count > 0)
                {
                    rptNotifications.DataSource = dt;
                    rptNotifications.DataBind();
                    rptNotifications.Visible = true;
                    pnlNoNotifications.Visible = false;
                }
                else
                {
                    rptNotifications.DataSource = null;
                    rptNotifications.DataBind();
                    rptNotifications.Visible = false;
                    pnlNoNotifications.Visible = true;
                }

                if (caId > 0)
                {
                    DatabaseConnection.ExecuteNonQuery(
                        "UPDATE dbo.notification_recipients SET read_at = SYSDATETIME() WHERE user_id = @caId AND read_at IS NULL",
                        new SqlParameter("@caId", SqlDbType.BigInt) { Value = caId }
                    );
                }
            }
            catch (Exception ex)
            {
                rptNotifications.Visible = false;
                pnlNoNotifications.Visible = true;
                lblNotifCount.Text = "0 Updates";
                lblError.Text = "Unable to load notifications from the database: " + Server.HtmlEncode(ex.Message);
                lblError.Visible = true;
            }
        }

        public string GetIconSvg(object typeObj)
        {
            string t = (typeObj != null && typeObj != DBNull.Value) ? typeObj.ToString().ToUpperInvariant() : "SYSTEM";
            switch (t)
            {
                case "DOCUMENT":
                    return "<svg viewBox='0 0 24 24'><path d='M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7z'/><path d='M14 2v4a2 2 0 0 0 2 2h4'/><path d='M10 9H8'/><path d='M16 13H8'/><path d='M16 17H8'/></svg>";
                case "TICKET":
                    return "<svg viewBox='0 0 24 24'><path d='M2 9a3 3 0 0 1 0 6v2a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-2a3 3 0 0 1 0-6V7a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2z'/><path d='M13 5v2'/><path d='M13 11v2'/><path d='M13 17v2'/></svg>";
                case "PAYMENT":
                    return "<svg viewBox='0 0 24 24'><rect x='2' y='6' width='20' height='12' rx='2'/><circle cx='12' cy='12' r='2'/><path d='M6 12h.01'/><path d='M18 12h.01'/></svg>";
                case "APPOINTMENT":
                    return "<svg viewBox='0 0 24 24'><path d='M8 2v4'/><path d='M16 2v4'/><rect x='3' y='4' width='18' height='18' rx='2'/><path d='M3 10h18'/><path d='M16 16h.01'/></svg>";
                case "SERVICE":
                    return "<svg viewBox='0 0 24 24'><path d='M3 21h18'/><path d='M5 21V10'/><path d='M9 21V10'/><path d='M15 21V10'/><path d='M19 21V10'/><path d='M12 3 2 9h20z'/></svg>";
                default:
                    return "<svg viewBox='0 0 24 24'><path d='M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9'/><path d='M13.73 21a2 2 0 0 1-3.46 0'/></svg>";
            }
        }

        public string FormatTime(object dtObj)
        {
            if (dtObj == null || dtObj == DBNull.Value) return "";
            if (DateTime.TryParse(dtObj.ToString(), out DateTime dt))
            {
                DateTime now = DateTime.Now;
                TimeSpan diff = now - dt;

                if (diff.TotalMinutes >= 0 && diff.TotalMinutes < 1) return "Just now";
                if (diff.TotalMinutes >= 0 && diff.TotalMinutes < 60) return $"{(int)diff.TotalMinutes}m ago";
                if (dt.Date == now.Date) return "Today, " + dt.ToString("hh:mm tt");
                if (dt.Date == now.Date.AddDays(-1)) return "Yesterday, " + dt.ToString("hh:mm tt");
                return dt.ToString("MMM dd, yyyy");
            }
            return dtObj.ToString();
        }
    }
}
