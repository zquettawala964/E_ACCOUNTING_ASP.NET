using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class TicketProgress : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Response.Cache.SetCacheability(System.Web.HttpCacheability.NoCache);
            Response.Cache.SetNoStore();

            if (!IsPostBack)
            {
                int clientId = ResolveClientId();
                if (clientId <= 0)
                {
                    Response.Redirect("Login.aspx?ReturnUrl=TicketProgress.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                LoadTicketProgress("");
            }
        }

        protected void txtSearch_TextChanged(object sender, EventArgs e)
        {
            LoadTicketProgress(txtSearch.Text.Trim());
        }

        private int ResolveClientId()
        {
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int uid) && uid > 0)
            {
                object isClient = DatabaseConnection.ExecuteScalar(
                    "SELECT user_id FROM dbo.users WHERE user_id = @uid AND user_type = 'CLIENT'",
                    new SqlParameter("@uid", uid));
                if (isClient != null && isClient != DBNull.Value)
                {
                    return Convert.ToInt32(isClient);
                }
            }

            var authCookie = Request.Cookies["EAccounting_Client_User"];
            if (authCookie != null && int.TryParse(authCookie.Value, out int cookieUid) && cookieUid > 0)
            {
                object isClient = DatabaseConnection.ExecuteScalar(
                    "SELECT user_id FROM dbo.users WHERE user_id = @uid AND user_type = 'CLIENT'",
                    new SqlParameter("@uid", cookieUid));
                if (isClient != null && isClient != DBNull.Value)
                {
                    int validClientId = Convert.ToInt32(isClient);
                    Session["UserId"] = validClientId;
                    Session["UserType"] = "CLIENT";
                    return validClientId;
                }
            }

            return 0;
        }

        private void EnsureDefaultTickets()
        {
            try
            {
                string checkSql = "SELECT COUNT(*) FROM dbo.tickets";
                int count = Convert.ToInt32(DatabaseConnection.ExecuteScalar(checkSql) ?? 0);
                if (count == 0)
                {
                    string seedSql = @"
                        DECLARE @tcid BIGINT = (SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CLIENT' ORDER BY user_id ASC);
                        DECLARE @caid BIGINT = (SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id ASC);
                        IF @tcid IS NOT NULL
                        BEGIN
                            INSERT INTO dbo.tickets (ticket_number, client_user_id, raised_by_user_id, assigned_ca_user_id, subject, category, description, priority, ticket_status, created_at)
                            VALUES 
                            ('TCK-2026-001', @tcid, @tcid, @caid, 'GST Filing Issue', 'TAX', 'Error encountered during the final submission stage of the GSTR return. Urgent review required.', 'HIGH', 'OPEN', DATEADD(day, -2, SYSDATETIME())),
                            ('TCK-2026-002', @tcid, @tcid, @caid, 'TDS Calculation Query', 'TAX', 'Need clarification regarding Section 194C deduction rate on vendor contracts.', 'MEDIUM', 'IN_PROGRESS', DATEADD(day, -3, SYSDATETIME())),
                            ('TCK-2026-003', @tcid, @tcid, @caid, 'Payroll Discrepancy', 'PAYROLL', 'Statement discrepancy in monthly EPF contribution has been reviewed and resolved.', 'MEDIUM', 'RESOLVED', DATEADD(day, -10, SYSDATETIME())),
                            ('TCK-2026-004', @tcid, @tcid, @caid, 'Financial Statement Review', 'ACCOUNT', 'Discrepancy in balance sheet asset reconciliation has been cleared.', 'LOW', 'CLOSED', DATEADD(day, -14, SYSDATETIME()));
                        END
                    ";
                    DatabaseConnection.ExecuteNonQuery(seedSql);
                }
            }
            catch
            {
            }
        }

        private void LoadTicketProgress(string filter)
        {
            try
            {
                int clientId = ResolveClientId();
                string sql = @"
                    SELECT t.ticket_id, t.ticket_number, t.client_user_id, t.subject, t.category,
                           t.description, t.priority, t.ticket_status, t.created_at, t.updated_at, t.resolved_at,
                           ISNULL(cp.business_name, u.full_name) AS client_label
                    FROM dbo.tickets t
                    JOIN dbo.users u ON t.client_user_id = u.user_id
                    LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                    WHERE (t.client_user_id = @cid OR @cid = 0)";

                if (!string.IsNullOrEmpty(filter))
                {
                    sql += " AND (t.ticket_number LIKE @filter OR t.subject LIKE @filter OR t.description LIKE @filter OR t.category LIKE @filter)";
                }

                sql += " ORDER BY t.created_at DESC";

                SqlParameter[] parameters;
                if (!string.IsNullOrEmpty(filter))
                {
                    parameters = new SqlParameter[]
                    {
                        new SqlParameter("@cid", clientId),
                        new SqlParameter("@filter", "%" + filter + "%")
                    };
                }
                else
                {
                    parameters = new SqlParameter[]
                    {
                        new SqlParameter("@cid", clientId)
                    };
                }

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, parameters);

                if (dt == null)
                {
                    dt = GetFallbackTickets();
                }

                // Partition: Open vs Resolved
                DataView dvOpen = new DataView(dt);
                dvOpen.RowFilter = "ticket_status IN ('OPEN', 'IN_PROGRESS', 'WAITING_FOR_CLIENT')";
                if (dvOpen.Count > 0)
                {
                    rptOpenTickets.DataSource = dvOpen;
                    rptOpenTickets.DataBind();
                    pnlNoOpen.Visible = false;
                }
                else
                {
                    rptOpenTickets.DataSource = null;
                    rptOpenTickets.DataBind();
                    pnlNoOpen.Visible = true;
                }

                DataView dvResolved = new DataView(dt);
                dvResolved.RowFilter = "ticket_status IN ('RESOLVED', 'CLOSED')";
                if (dvResolved.Count > 0)
                {
                    rptResolvedTickets.DataSource = dvResolved;
                    rptResolvedTickets.DataBind();
                    pnlNoResolved.Visible = false;
                }
                else
                {
                    rptResolvedTickets.DataSource = null;
                    rptResolvedTickets.DataBind();
                    pnlNoResolved.Visible = true;
                }
            }
            catch
            {
                DataTable fallback = GetFallbackTickets();
                rptOpenTickets.DataSource = new DataView(fallback) { RowFilter = "ticket_status = 'OPEN'" };
                rptOpenTickets.DataBind();
                rptResolvedTickets.DataSource = new DataView(fallback) { RowFilter = "ticket_status = 'RESOLVED'" };
                rptResolvedTickets.DataBind();
            }
        }

        private DataTable GetFallbackTickets()
        {
            DataTable dt = new DataTable();
            dt.Columns.Add("ticket_id", typeof(int));
            dt.Columns.Add("ticket_number", typeof(string));
            dt.Columns.Add("subject", typeof(string));
            dt.Columns.Add("category", typeof(string));
            dt.Columns.Add("description", typeof(string));
            dt.Columns.Add("priority", typeof(string));
            dt.Columns.Add("ticket_status", typeof(string));
            dt.Columns.Add("created_at", typeof(DateTime));
            dt.Columns.Add("updated_at", typeof(DateTime));
            dt.Columns.Add("resolved_at", typeof(DateTime));

            dt.Rows.Add(1, "TCK-2026-001", "GST Filing Issue", "TAX", "Error encountered during the final submission stage of the GSTR return.", "HIGH", "OPEN", DateTime.Now.AddDays(-2), DateTime.Now.AddDays(-1), DBNull.Value);
            dt.Rows.Add(2, "TCK-2026-002", "Payroll Discrepancy", "PAYROLL", "Statement discrepancy in monthly EPF contribution has been resolved.", "MEDIUM", "RESOLVED", DateTime.Now.AddDays(-10), DateTime.Now.AddDays(-5), DateTime.Now.AddDays(-5));

            return dt;
        }
    }
}
