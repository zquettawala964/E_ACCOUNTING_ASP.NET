using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class ServicesProgress : Page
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
                    Response.Redirect("Login.aspx?ReturnUrl=ServicesProgress.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                LoadServicesProgress("");
            }
        }

        protected void txtSearch_TextChanged(object sender, EventArgs e)
        {
            LoadServicesProgress(txtSearch.Text.Trim());
        }

        private void LoadServicesProgress(string filter)
        {
            try
            {
                int clientId = ResolveClientId();

                string sql = @"
                    SELECT sr.service_request_id,
                           ISNULL(sr.request_title, s.service_name) AS service_title,
                           ISNULL(cp.business_name, u.full_name) AS client_label,
                           sr.request_status,
                           sr.requested_at,
                           ISNULL(sr.completed_at, sr.requested_at) AS completion_date,
                           CASE 
                               WHEN sr.request_status = 'COMPLETED' THEN 100
                               WHEN sr.request_status = 'UNDER_REVIEW' THEN 85
                               WHEN sr.request_status = 'IN_PROGRESS' THEN 65
                               WHEN sr.request_status = 'DOCUMENTS_PENDING' THEN 35
                               ELSE 50
                           END AS progress_percent
                    FROM dbo.service_requests sr
                    JOIN dbo.services s ON sr.service_id = s.service_id
                    JOIN dbo.users u ON sr.client_user_id = u.user_id
                    LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                    WHERE (sr.client_user_id = @cid OR @cid = 0) ";

                if (!string.IsNullOrEmpty(filter))
                {
                    sql += "AND (s.service_name LIKE @filter OR sr.request_title LIKE @filter OR cp.business_name LIKE @filter) ";
                }

                sql += "ORDER BY sr.requested_at DESC";

                SqlParameter[] p = new SqlParameter[]
                {
                    new SqlParameter("@cid", clientId),
                    new SqlParameter("@filter", "%" + filter + "%")
                };

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, p);

                if (dt != null && dt.Rows.Count > 0)
                {
                    DataView dvActive = new DataView(dt);
                    dvActive.RowFilter = "request_status <> 'COMPLETED'";
                    rptActiveServices.DataSource = dvActive;
                    rptActiveServices.DataBind();
                    pnlNoActive.Visible = (dvActive.Count == 0);

                    DataView dvCompleted = new DataView(dt);
                    dvCompleted.RowFilter = "request_status = 'COMPLETED'";
                    rptCompletedServices.DataSource = dvCompleted;
                    rptCompletedServices.DataBind();
                    pnlNoCompleted.Visible = (dvCompleted.Count == 0);
                }
                else
                {
                    rptActiveServices.DataSource = null;
                    rptActiveServices.DataBind();
                    pnlNoActive.Visible = true;

                    rptCompletedServices.DataSource = null;
                    rptCompletedServices.DataBind();
                    pnlNoCompleted.Visible = true;
                }
            }
            catch
            {
                rptActiveServices.DataSource = null;
                rptActiveServices.DataBind();
                pnlNoActive.Visible = true;

                rptCompletedServices.DataSource = null;
                rptCompletedServices.DataBind();
                pnlNoCompleted.Visible = true;
            }
        }

        private void LoadFallbackServicesProgress()
        {
            DataTable dtActive = new DataTable();
            dtActive.Columns.Add("service_title", typeof(string));
            dtActive.Columns.Add("client_label", typeof(string));
            dtActive.Columns.Add("progress_percent", typeof(int));

            dtActive.Rows.Add("Tax Compliance Q3", "Bluebird Logistics", 90);
            dtActive.Rows.Add("Annual Audit FY25", "Horizon Logistics", 68);

            rptActiveServices.DataSource = dtActive;
            rptActiveServices.DataBind();
            pnlNoActive.Visible = false;

            DataTable dtComp = new DataTable();
            dtComp.Columns.Add("service_title", typeof(string));
            dtComp.Columns.Add("client_label", typeof(string));
            dtComp.Columns.Add("completion_date", typeof(DateTime));

            dtComp.Rows.Add("GST Filing Q2", "Vertex Media Ltd.", new DateTime(2025, 9, 30));
            dtComp.Rows.Add("Payroll Setup", "Bluefield Retail", new DateTime(2025, 10, 10));

            rptCompletedServices.DataSource = dtComp;
            rptCompletedServices.DataBind();
            pnlNoCompleted.Visible = false;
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
    }
}
