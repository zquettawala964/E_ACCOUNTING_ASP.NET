using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class ServicesProgress : Page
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
                LoadServices(clientId, "");
            }
        }

        protected void txtSearch_TextChanged(object sender, EventArgs e)
        {
            int clientId = ResolveClientId();
            LoadServices(clientId, txtSearch.Text.Trim());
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

        private void LoadServices(int clientId, string filter)
        {
            try
            {
                string sql = @"
                    SELECT sr.service_request_id,
                           ISNULL(sr.request_title, s.service_name) AS service_title,
                           ISNULL(s.description, 'Professional compliance service') AS description,
                           sr.financial_year,
                           sr.request_status,
                           sr.requested_at,
                           ISNULL(sr.completed_at, sr.requested_at) AS completion_date
                    FROM dbo.service_requests sr
                    JOIN dbo.services s ON sr.service_id = s.service_id
                    WHERE (sr.client_user_id = @cid OR @cid = 0)";

                if (!string.IsNullOrEmpty(filter))
                {
                    sql += " AND (s.service_name LIKE @filter OR sr.request_title LIKE @filter OR s.description LIKE @filter)";
                }

                sql += " ORDER BY sr.requested_at DESC";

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

                DataView dvActive = new DataView(dt);
                dvActive.RowFilter = "request_status <> 'COMPLETED'";
                if (dvActive.Count > 0)
                {
                    rptActiveServices.DataSource = dvActive;
                    rptActiveServices.DataBind();
                    pnlNoActive.Visible = false;
                }
                else
                {
                    rptActiveServices.DataSource = null;
                    rptActiveServices.DataBind();
                    pnlNoActive.Visible = true;
                }

                DataView dvCompleted = new DataView(dt);
                dvCompleted.RowFilter = "request_status = 'COMPLETED'";
                if (dvCompleted.Count > 0)
                {
                    rptCompletedServices.DataSource = dvCompleted;
                    rptCompletedServices.DataBind();
                    pnlNoCompleted.Visible = false;
                }
                else
                {
                    rptCompletedServices.DataSource = null;
                    rptCompletedServices.DataBind();
                    pnlNoCompleted.Visible = true;
                }
            }
            catch
            {
                pnlNoActive.Visible = true;
                pnlNoCompleted.Visible = true;
            }
        }
    }
}
