using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class TCSReturns : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["UserId"] == null)
                {
                    Response.Redirect("Login.aspx?ReturnUrl=TCSReturns.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                LoadTCSServices();
                LoadClientAssignedServices();
            }
        }

        private void LoadTCSServices()
        {
            try
            {
                // Category 7 = TCS Return
                string sql = @"SELECT s.service_id, s.category_id, s.service_code, s.service_name, s.description, s.base_fee,
                                      sc.category_name
                               FROM dbo.services s
                               JOIN dbo.service_categories sc ON s.category_id = sc.category_id
                               WHERE (s.category_id = 7 OR sc.category_name = 'TCS Return') AND s.is_active = 1
                               ORDER BY s.service_id ASC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);

                if (dt == null || dt.Rows.Count == 0)
                {
                    EnsureDefaultTCSServices();
                    dt = DatabaseConnection.ExecuteDataTable(sql);
                }

                rptTCS.DataSource = dt;
                rptTCS.DataBind();
            }
            catch (Exception)
            {
                DataTable dtFallback = GetFallbackTCSServices();
                rptTCS.DataSource = dtFallback;
                rptTCS.DataBind();
            }
        }

        private void LoadClientAssignedServices()
        {
            try
            {
                int clientId = ResolveClientId();
                string sql = @"SELECT sr.service_request_id, sr.request_title, sr.financial_year, sr.request_status, sr.requested_at,
                                      ISNULL(uca.full_name, 'Assigned CA') AS ca_name
                               FROM dbo.service_requests sr
                               JOIN dbo.services s ON sr.service_id = s.service_id
                               LEFT JOIN dbo.users uca ON sr.ca_user_id = uca.user_id
                               WHERE (s.category_id = 7 OR s.service_code LIKE 'TCS%')
                                 AND (sr.client_user_id = @cid OR @cid = 0)
                               ORDER BY sr.requested_at DESC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@cid", clientId));
                if (dt != null && dt.Rows.Count > 0)
                {
                    pnlAssignedTCS.Visible = true;
                    rptAssignedTCS.DataSource = dt;
                    rptAssignedTCS.DataBind();
                }
                else
                {
                    pnlAssignedTCS.Visible = false;
                }
            }
            catch
            {
                pnlAssignedTCS.Visible = false;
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

        private void EnsureDefaultTCSServices()
        {
            try
            {
                string seedSql = @"
                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE category_id = 7 OR service_code = 'TCS_RETURN')
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active)
                        VALUES (7, 'TCS_RETURN', 'TCS Return Filing', 'Quarterly filing and correction services for tax collected at source.', 1500.00, 1)
                    END
                ";
                DatabaseConnection.ExecuteNonQuery(seedSql);
            }
            catch
            {
            }
        }

        private DataTable GetFallbackTCSServices()
        {
            DataTable dt = new DataTable();
            dt.Columns.Add("service_id", typeof(int));
            dt.Columns.Add("category_id", typeof(int));
            dt.Columns.Add("service_code", typeof(string));
            dt.Columns.Add("service_name", typeof(string));
            dt.Columns.Add("description", typeof(string));
            dt.Columns.Add("base_fee", typeof(decimal));
            dt.Columns.Add("category_name", typeof(string));

            dt.Rows.Add(701, 7, "TCS_RETURN", "TCS Return Filing", "Quarterly filing and correction services for tax collected at source.", 1500m, "TCS Return");

            return dt;
        }

        public string GetServiceIcon(object codeObj, object nameObj)
        {
            return @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1d3b67' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                        <rect x='2' y='6' width='20' height='12' rx='2'></rect>
                        <circle cx='12' cy='12' r='2.5'></circle>
                        <path d='M6 12h.01M18 12h.01'></path>
                     </svg>";
        }

        public string FormatPrice(object feeObj)
        {
            decimal fee = 0;
            if (feeObj != null && feeObj != DBNull.Value)
            {
                decimal.TryParse(feeObj.ToString(), out fee);
            }
            string num = string.Format("{0:N0}", fee);
            return @"<svg class='rupee-icon' viewBox='0 0 24 24' width='12' height='12' fill='none' stroke='currentColor' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round' style='display:inline-block;vertical-align:-1px;margin-right:2px;' aria-hidden='true'><path d='M6 3h12M6 8h12M6 3v10h3a5 5 0 0 0 0-10M6 13l8 8'/></svg>" + num;
        }
    }
}
