using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class IncomeTaxReturn : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["UserId"] == null)
                {
                    Response.Redirect("Login.aspx?ReturnUrl=IncomeTaxReturn.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                LoadITRServices();
                LoadClientAssignedServices();
            }
        }

        private void LoadITRServices()
        {
            try
            {
                string sql = @"SELECT s.service_id, s.category_id, s.service_code, s.service_name, s.description, s.base_fee,
                                      sc.category_name
                               FROM dbo.services s
                               JOIN dbo.service_categories sc ON s.category_id = sc.category_id
                               WHERE (s.category_id = 4 OR sc.category_name = 'Income Tax Return') AND s.is_active = 1
                               ORDER BY s.service_id ASC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);

                if (dt == null || dt.Rows.Count == 0)
                {
                    EnsureDefaultITRServices();
                    dt = DatabaseConnection.ExecuteDataTable(sql);
                }

                rptITR.DataSource = dt;
                rptITR.DataBind();
            }
            catch (Exception)
            {
                DataTable dtFallback = GetFallbackITRServices();
                rptITR.DataSource = dtFallback;
                rptITR.DataBind();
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
                               WHERE (s.category_id = 4 OR s.service_code LIKE 'ITR%')
                                 AND (sr.client_user_id = @cid OR @cid = 0)
                               ORDER BY sr.requested_at DESC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@cid", clientId));
                if (dt != null && dt.Rows.Count > 0)
                {
                    pnlAssignedITR.Visible = true;
                    rptAssignedITR.DataSource = dt;
                    rptAssignedITR.DataBind();
                }
                else
                {
                    pnlAssignedITR.Visible = false;
                }
            }
            catch
            {
                pnlAssignedITR.Visible = false;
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

        private void EnsureDefaultITRServices()
        {
            try
            {
                string seedSql = @"
                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE service_name LIKE '%ITR%1%' OR service_code = 'ITR_1')
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active)
                        VALUES (4, 'ITR_1', 'ITR - 1', 'For individuals being a resident having total income up to ₹50 lakh.', 500.00, 1)
                    END

                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE service_name LIKE '%ITR%2%' OR service_code = 'ITR_2')
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active)
                        VALUES (4, 'ITR_2', 'ITR - 2', 'For individuals and HUFs not having income from profits and gains of business or profession.', 1000.00, 1)
                    END

                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE service_name LIKE '%ITR%3%' OR service_code = 'ITR_3')
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active)
                        VALUES (4, 'ITR_3', 'ITR - 3', 'For individuals and HUFs having income from profits and gains of business or profession.', 1500.00, 1)
                    END

                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE service_name LIKE '%ITR%4%' OR service_code = 'ITR_4')
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active)
                        VALUES (4, 'ITR_4', 'ITR - 4', 'For eligible individuals, HUFs and firms opting for the presumptive taxation scheme.', 2000.00, 1)
                    END

                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE service_name LIKE '%ITR%5%' OR service_code = 'ITR_5')
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active)
                        VALUES (4, 'ITR_5', 'ITR - 5', 'For eligible entities such as firms, LLPs and other entities required to file ITR-5.', 2500.00, 1)
                    END

                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE service_name LIKE '%ITR%6%' OR service_code = 'ITR_6')
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active)
                        VALUES (4, 'ITR_6', 'ITR - 6', 'For companies other than companies claiming exemption under section 11.', 3000.00, 1)
                    END
                ";
                DatabaseConnection.ExecuteNonQuery(seedSql);
            }
            catch
            {
            }
        }

        private DataTable GetFallbackITRServices()
        {
            DataTable dt = new DataTable();
            dt.Columns.Add("service_id", typeof(int));
            dt.Columns.Add("category_id", typeof(int));
            dt.Columns.Add("service_code", typeof(string));
            dt.Columns.Add("service_name", typeof(string));
            dt.Columns.Add("description", typeof(string));
            dt.Columns.Add("base_fee", typeof(decimal));
            dt.Columns.Add("category_name", typeof(string));

            dt.Rows.Add(401, 4, "ITR_1", "ITR - 1", "For individuals being a resident having total income up to ₹50 lakh.", 500m, "Income Tax Return");
            dt.Rows.Add(402, 4, "ITR_2", "ITR - 2", "For individuals and HUFs not having income from profits and gains of business or profession.", 1000m, "Income Tax Return");
            dt.Rows.Add(403, 4, "ITR_3", "ITR - 3", "For individuals and HUFs having income from profits and gains of business or profession.", 1500m, "Income Tax Return");
            dt.Rows.Add(404, 4, "ITR_4", "ITR - 4", "For eligible individuals, HUFs and firms opting for the presumptive taxation scheme.", 2000m, "Income Tax Return");
            dt.Rows.Add(405, 4, "ITR_5", "ITR - 5", "For eligible entities such as firms, LLPs and other entities required to file ITR-5.", 2500m, "Income Tax Return");
            dt.Rows.Add(406, 4, "ITR_6", "ITR - 6", "For companies other than companies claiming exemption under section 11.", 3000m, "Income Tax Return");

            return dt;
        }

        public string GetServiceIcon(object codeObj, object nameObj)
        {
            return @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1d3b67' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                        <path d='M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z'></path>
                        <polyline points='14 2 14 8 20 8'></polyline>
                        <line x1='16' y1='13' x2='8' y2='13'></line>
                        <line x1='16' y1='17' x2='8' y2='17'></line>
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
