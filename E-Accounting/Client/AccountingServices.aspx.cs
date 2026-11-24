using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class AccountingServices : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["UserId"] == null)
                {
                    Response.Redirect("Login.aspx?ReturnUrl=AccountingServices.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                LoadAccountingServices();
                LoadClientAssignedServices();
            }
        }

        private void LoadAccountingServices()
        {
            try
            {
                string sql = @"SELECT s.service_id, s.category_id, s.service_code, s.service_name, s.description, s.base_fee,
                                      sc.category_name
                               FROM dbo.services s
                               JOIN dbo.service_categories sc ON s.category_id = sc.category_id
                               WHERE s.category_id IN (1, 2, 3) AND s.is_active = 1
                               ORDER BY s.category_id ASC, s.service_id ASC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);

                if (dt == null || dt.Rows.Count == 0)
                {
                    EnsureDefaultAccountingServices();
                    dt = DatabaseConnection.ExecuteDataTable(sql);
                }

                rptServices.DataSource = dt;
                rptServices.DataBind();
            }
            catch (Exception)
            {
                DataTable dtFallback = GetFallbackAccountingServices();
                rptServices.DataSource = dtFallback;
                rptServices.DataBind();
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
                               WHERE s.category_id IN (1, 2, 3)
                                 AND (sr.client_user_id = @cid OR @cid = 0)
                               ORDER BY sr.requested_at DESC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@cid", clientId));
                if (dt != null && dt.Rows.Count > 0)
                {
                    pnlAssignedAccounting.Visible = true;
                    rptAssignedAccounting.DataSource = dt;
                    rptAssignedAccounting.DataBind();
                }
                else
                {
                    pnlAssignedAccounting.Visible = false;
                }
            }
            catch
            {
                pnlAssignedAccounting.Visible = false;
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

        private void EnsureDefaultAccountingServices()
        {
            try
            {
                string seedSql = @"
                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE service_code = 'PAN_CARD' OR (category_id = 1 AND service_name LIKE '%PAN%'))
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active)
                        VALUES (1, 'PAN_CARD', 'PAN Card', 'Quick and hassle-free PAN card application and correction services.', 500.00, 1)
                    END

                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE service_code = 'MSME_REG' OR (category_id = 2 AND service_name LIKE '%MSME%'))
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active)
                        VALUES (2, 'MSME_REG', 'MSME Registration', 'Register your business under MSME to avail government benefits and subsidies.', 1500.00, 1)
                    END

                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE service_code = 'ACC_MGMT' OR (category_id = 3 AND service_name LIKE '%Account%'))
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active)
                        VALUES (3, 'ACC_MGMT', 'Account Management', 'Professional bookkeeping and financial management for your business growth.', 2000.00, 1)
                    END
                ";
                DatabaseConnection.ExecuteNonQuery(seedSql);
            }
            catch
            {
            }
        }

        private DataTable GetFallbackAccountingServices()
        {
            DataTable dt = new DataTable();
            dt.Columns.Add("service_id", typeof(int));
            dt.Columns.Add("category_id", typeof(int));
            dt.Columns.Add("service_code", typeof(string));
            dt.Columns.Add("service_name", typeof(string));
            dt.Columns.Add("description", typeof(string));
            dt.Columns.Add("base_fee", typeof(decimal));
            dt.Columns.Add("category_name", typeof(string));

            dt.Rows.Add(1, 1, "PAN_CARD", "PAN Card", "Quick and hassle-free PAN card application and correction services.", 500m, "PAN Card");
            dt.Rows.Add(2, 2, "MSME_REG", "MSME Registration", "Register your business under MSME to avail government benefits and subsidies.", 1500m, "MSME Registration");
            dt.Rows.Add(3, 3, "ACC_MGMT", "Account Management", "Professional bookkeeping and financial management for your business growth.", 2000m, "Account Management");

            return dt;
        }

        public string GetServiceIcon(object codeObj, object nameObj, object catIdObj)
        {
            string code = codeObj != null ? codeObj.ToString().ToUpperInvariant() : "";
            string name = nameObj != null ? nameObj.ToString().ToUpperInvariant() : "";
            int catId = 0;
            if (catIdObj != null && catIdObj != DBNull.Value)
            {
                int.TryParse(catIdObj.ToString(), out catId);
            }

            if (code.Contains("PAN") || name.Contains("PAN") || catId == 1)
            {
                return @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1d3b67' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                            <rect x='3' y='4' width='18' height='16' rx='2'></rect>
                            <circle cx='9' cy='11' r='2'></circle>
                            <path d='M6 17c0-2 1.5-3 3-3s3 1 3 3M15 9h3M15 13h3'></path>
                         </svg>";
            }

            if (code.Contains("MSME") || name.Contains("MSME") || catId == 2)
            {
                return @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1d3b67' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                            <rect x='3' y='3' width='18' height='18' rx='1'></rect>
                            <path d='M8 8h3M8 12h3M8 16h3M15 8h2M15 12h2M15 16h2'></path>
                         </svg>";
            }

            if (code.Contains("ACC") || name.Contains("ACCOUNT") || catId == 3)
            {
                return @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1d3b67' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                            <path d='M20 12V8a2 2 0 0 0-2-2H5a2 2 0 0 1 0-4h12v4'></path>
                            <path d='M3 5v14a2 2 0 0 0 2 2h13a2 2 0 0 0 2-2v-4'></path>
                         </svg>";
            }

            return @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1d3b67' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                        <path d='M3 9h18L12 4 3 9Z'></path>
                        <path d='M5 10v8M9 10v8M15 10v8M19 10v8M3 19h18'></path>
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
