using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class TicketProgress : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Response.Cache.SetCacheability(System.Web.HttpCacheability.NoCache);
            Response.Cache.SetNoStore();

            int clientId = ResolveClientId();
            string q = "?client=" + clientId;

            lnkDocuments.NavigateUrl = "DocumentProgress.aspx" + q;
            lnkTickets.NavigateUrl = "TicketProgress.aspx" + q;
            lnkAppointments.NavigateUrl = "AppointmentProgress.aspx" + q;
            lnkServices.NavigateUrl = "ServicesProgress.aspx" + q;

            if (!IsPostBack)
            {
                LoadClientHeader(clientId);
                LoadTickets(clientId, "");
            }
        }

        protected void txtSearch_TextChanged(object sender, EventArgs e)
        {
            int clientId = ResolveClientId();
            LoadTickets(clientId, txtSearch.Text.Trim());
        }

        private int ResolveClientId()
        {
            if (int.TryParse(Request.QueryString["client"], out int cid) && cid > 0)
            {
                return cid;
            }

            try
            {
                object obj = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CLIENT' ORDER BY user_id ASC");
                if (obj != null && obj != DBNull.Value) return Convert.ToInt32(obj);
            }
            catch { }

            return 1;
        }

        private void LoadClientHeader(int clientId)
        {
            try
            {
                string sql = @"SELECT u.full_name, ISNULL(cp.business_name, '') AS business_name
                               FROM dbo.users u
                               LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                               WHERE u.user_id = @id";
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@id", clientId));
                if (dt != null && dt.Rows.Count > 0)
                {
                    string biz = dt.Rows[0]["business_name"].ToString().Trim();
                    string name = dt.Rows[0]["full_name"].ToString().Trim();
                    string display = !string.IsNullOrEmpty(biz) ? biz : name;
                    lblClientName.Text = Server.HtmlEncode(display.ToUpper());
                }
                else
                {
                    lblClientName.Text = "CLIENT #" + clientId;
                }
            }
            catch
            {
                lblClientName.Text = "CLIENT PROFILE";
            }
        }

        private void LoadTickets(int clientId, string filter)
        {
            try
            {
                string sql = @"
                    SELECT t.ticket_id, t.ticket_number, t.client_user_id, t.subject, t.category,
                           t.description, t.priority, t.ticket_status, t.created_at, t.updated_at, t.resolved_at
                    FROM dbo.tickets t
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
                    dt = new DataTable();
                }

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
                pnlNoOpen.Visible = true;
                pnlNoResolved.Visible = true;
            }
        }
    }
}
