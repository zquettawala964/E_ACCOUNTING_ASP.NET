using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class GSTReturn : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["UserId"] == null)
                {
                    Response.Redirect("Login.aspx?ReturnUrl=GSTReturn.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                LoadGSTServices();
                LoadClientAssignedServices();
            }
        }

        private void LoadGSTServices()
        {
            try
            {
                string sql = @"SELECT s.service_id, s.category_id, s.service_code, s.service_name, s.description, s.base_fee,
                                      sc.category_name
                               FROM dbo.services s
                               JOIN dbo.service_categories sc ON s.category_id = sc.category_id
                               WHERE (s.category_id = 5 OR sc.category_name = 'GST Return') AND s.is_active = 1
                               ORDER BY s.service_id ASC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);

                if (dt == null || dt.Rows.Count == 0)
                {
                    EnsureDefaultGSTServices();
                    dt = DatabaseConnection.ExecuteDataTable(sql);
                }

                rptGST.DataSource = dt;
                rptGST.DataBind();
            }
            catch (Exception)
            {
                DataTable dtFallback = GetFallbackGSTServices();
                rptGST.DataSource = dtFallback;
                rptGST.DataBind();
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
                               WHERE (s.category_id = 5 OR s.service_code LIKE 'GSTR%')
                                 AND (sr.client_user_id = @cid OR @cid = 0)
                               ORDER BY sr.requested_at DESC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@cid", clientId));
                if (dt != null && dt.Rows.Count > 0)
                {
                    pnlAssignedGST.Visible = true;
                    rptAssignedGST.DataSource = dt;
                    rptAssignedGST.DataBind();
                }
                else
                {
                    pnlAssignedGST.Visible = false;
                }
            }
            catch
            {
                pnlAssignedGST.Visible = false;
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

        private void EnsureDefaultGSTServices()
        {
            try
            {
                string seedSql = @"
                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE service_name LIKE '%GSTR%1%' OR service_code = 'GSTR_1')
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active)
                        VALUES (5, 'GSTR_1', 'GSTR - 1', 'Monthly or quarterly return for outward supplies of goods or services.', 500.00, 1)
                    END

                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE service_name LIKE '%GSTR%2B%' OR service_code = 'GSTR_2B')
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active)
                        VALUES (5, 'GSTR_2B', 'GSTR - 2B', 'Static auto-drafted statement for Input Tax Credit (ITC) details.', 800.00, 1)
                    END

                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE service_name LIKE '%GSTR%3B%' OR service_code = 'GSTR_3B')
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active)
                        VALUES (5, 'GSTR_3B', 'GSTR - 3B', 'Self-declared summary return for sales, purchases, and tax payment.', 1000.00, 1)
                    END

                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE service_name LIKE '%ITC%04%' OR service_code = 'ITC_04')
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active)
                        VALUES (5, 'ITC_04', 'ITC - 04', 'Quarterly statement for goods sent to or received from job workers.', 1200.00, 1)
                    END

                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE service_name LIKE '%GSTR%9%' AND service_name NOT LIKE '%9C%' OR service_code = 'GSTR_9')
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active)
                        VALUES (5, 'GSTR_9', 'GSTR - 9', 'Annual return to be filed by regular taxpayers once a year.', 2500.00, 1)
                    END

                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE service_name LIKE '%GSTR%9C%' OR service_code = 'GSTR_9C')
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active)
                        VALUES (5, 'GSTR_9C', 'GSTR - 9C', 'Reconciliation statement between the annual return and audited accounts, where applicable.', 3500.00, 1)
                    END
                ";
                DatabaseConnection.ExecuteNonQuery(seedSql);
            }
            catch
            {
            }
        }

        private DataTable GetFallbackGSTServices()
        {
            DataTable dt = new DataTable();
            dt.Columns.Add("service_id", typeof(int));
            dt.Columns.Add("category_id", typeof(int));
            dt.Columns.Add("service_code", typeof(string));
            dt.Columns.Add("service_name", typeof(string));
            dt.Columns.Add("description", typeof(string));
            dt.Columns.Add("base_fee", typeof(decimal));
            dt.Columns.Add("category_name", typeof(string));

            dt.Rows.Add(501, 5, "GSTR_1", "GSTR - 1", "Monthly or quarterly return for outward supplies of goods or services.", 500m, "GST Return");
            dt.Rows.Add(502, 5, "GSTR_2B", "GSTR - 2B", "Static auto-drafted statement for Input Tax Credit (ITC) details.", 800m, "GST Return");
            dt.Rows.Add(503, 5, "GSTR_3B", "GSTR - 3B", "Self-declared summary return for sales, purchases, and tax payment.", 1000m, "GST Return");
            dt.Rows.Add(504, 5, "ITC_04", "ITC - 04", "Quarterly statement for goods sent to or received from job workers.", 1200m, "GST Return");
            dt.Rows.Add(505, 5, "GSTR_9", "GSTR - 9", "Annual return to be filed by regular taxpayers once a year.", 2500m, "GST Return");
            dt.Rows.Add(506, 5, "GSTR_9C", "GSTR - 9C", "Reconciliation statement between the annual return and audited accounts, where applicable.", 3500m, "GST Return");

            return dt;
        }

        public string GetServiceIcon(object codeObj, object nameObj)
        {
            return @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1d3b67' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                        <rect x='3' y='3' width='18' height='18' rx='2'></rect>
                        <path d='M3 9h18M9 21V9'></path>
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
