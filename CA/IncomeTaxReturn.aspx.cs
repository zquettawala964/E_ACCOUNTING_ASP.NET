using System;
using System.Data;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class IncomeTaxReturn : Page
    {
        private DataTable _clientsTable;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadITRServices();
            }
        }

        protected void rptITRServices_ItemDataBound(object sender, System.Web.UI.WebControls.RepeaterItemEventArgs e)
        {
            if (_clientsTable == null) _clientsTable = ServiceSendHelper.GetClientsDataTable();
            ServiceSendHelper.HandleRepeaterItemDataBound(e, _clientsTable);
        }

        protected void rptITRServices_ItemCommand(object source, System.Web.UI.WebControls.RepeaterCommandEventArgs e)
        {
            ServiceSendHelper.HandleRepeaterCommand(e, Session["UserId"], lblAlert);
        }

        private void LoadITRServices()
        {
            try
            {
                string sql = @"SELECT s.service_id, s.category_id, s.service_code, s.service_name, s.description, s.base_fee
                               FROM dbo.services s
                               WHERE (s.category_id = 4 OR s.service_code LIKE 'ITR%') AND s.is_active = 1
                               ORDER BY s.service_id ASC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);

                if (dt == null || dt.Rows.Count == 0)
                {
                    EnsureDefaultITR();
                    dt = DatabaseConnection.ExecuteDataTable(sql);
                }

                rptITRServices.DataSource = dt;
                rptITRServices.DataBind();
            }
            catch
            {
                DataTable dtFallback = new DataTable();
                dtFallback.Columns.Add("service_id", typeof(int));
                dtFallback.Columns.Add("service_name", typeof(string));
                dtFallback.Columns.Add("description", typeof(string));
                dtFallback.Columns.Add("base_fee", typeof(decimal));

                dtFallback.Rows.Add(1, "ITR - 1", "For individuals being a resident having total income up to ₹50 lakh.", 500m);
                dtFallback.Rows.Add(2, "ITR - 2", "For individuals and HUFs not having income from business.", 1000m);
                dtFallback.Rows.Add(3, "ITR - 3", "For individuals and HUFs having income from business.", 1500m);
                dtFallback.Rows.Add(4, "ITR - 4", "For eligible individuals, HUFs and firms opting for presumptive scheme.", 2000m);
                dtFallback.Rows.Add(5, "ITR - 5", "For eligible entities such as firms, LLPs and other entities.", 2500m);
                dtFallback.Rows.Add(6, "ITR - 6", "For companies other than companies claiming exemption under section 11.", 3000m);

                rptITRServices.DataSource = dtFallback;
                rptITRServices.DataBind();
            }
        }

        private void EnsureDefaultITR()
        {
            try
            {
                string seed = @"
                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE category_id = 4)
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active) VALUES
                        (4, 'ITR_1', 'ITR - 1', 'For individuals being a resident having total income up to ₹50 lakh.', 500.00, 1),
                        (4, 'ITR_2', 'ITR - 2', 'For individuals and HUFs not having income from business.', 1000.00, 1),
                        (4, 'ITR_3', 'ITR - 3', 'For individuals and HUFs having income from business.', 1500.00, 1),
                        (4, 'ITR_4', 'ITR - 4', 'For eligible individuals, HUFs and firms opting for presumptive scheme.', 2000.00, 1),
                        (4, 'ITR_5', 'ITR - 5', 'For eligible entities such as firms, LLPs and other entities.', 2500.00, 1),
                        (4, 'ITR_6', 'ITR - 6', 'For companies other than companies claiming exemption under section 11.', 3000.00, 1)
                    END
                ";
                DatabaseConnection.ExecuteNonQuery(seed);
            }
            catch
            {
            }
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
