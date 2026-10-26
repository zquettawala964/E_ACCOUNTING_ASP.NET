using System;
using System.Data;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class GSTReturns : Page
    {
        private DataTable _clientsTable;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadGSTServices();
            }
        }

        protected void rptGSTServices_ItemDataBound(object sender, System.Web.UI.WebControls.RepeaterItemEventArgs e)
        {
            if (_clientsTable == null) _clientsTable = ServiceSendHelper.GetClientsDataTable();
            ServiceSendHelper.HandleRepeaterItemDataBound(e, _clientsTable);
        }

        protected void rptGSTServices_ItemCommand(object source, System.Web.UI.WebControls.RepeaterCommandEventArgs e)
        {
            ServiceSendHelper.HandleRepeaterCommand(e, Session["UserId"], lblAlert);
        }

        private void LoadGSTServices()
        {
            try
            {
                string sql = @"SELECT s.service_id, s.category_id, s.service_code, s.service_name, s.description, s.base_fee
                               FROM dbo.services s
                               WHERE (s.category_id = 5 OR s.service_code LIKE 'GSTR%') AND s.is_active = 1
                               ORDER BY s.service_id ASC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);

                if (dt == null || dt.Rows.Count == 0)
                {
                    EnsureDefaultGST();
                    dt = DatabaseConnection.ExecuteDataTable(sql);
                }

                rptGSTServices.DataSource = dt;
                rptGSTServices.DataBind();
            }
            catch
            {
                DataTable dtFallback = new DataTable();
                dtFallback.Columns.Add("service_id", typeof(int));
                dtFallback.Columns.Add("service_name", typeof(string));
                dtFallback.Columns.Add("description", typeof(string));
                dtFallback.Columns.Add("base_fee", typeof(decimal));

                dtFallback.Rows.Add(1, "GSTR - 1", "Details of outward supplies of goods and services.", 500m);
                dtFallback.Rows.Add(2, "GSTR - 2B", "View your auto-drafted input tax credit statement.", 800m);
                dtFallback.Rows.Add(3, "GSTR - 3B", "Summary return for declaring tax liabilities.", 1000m);
                dtFallback.Rows.Add(4, "GSTR - 4", "Applicable annual return for composition taxpayers.", 1200m);
                dtFallback.Rows.Add(5, "GSTR - 9", "Applicable annual GST return.", 2500m);
                dtFallback.Rows.Add(6, "GSTR - 9C", "Reconciliation statement between return and audited accounts.", 3500m);

                rptGSTServices.DataSource = dtFallback;
                rptGSTServices.DataBind();
            }
        }

        private void EnsureDefaultGST()
        {
            try
            {
                string seed = @"
                    IF NOT EXISTS (SELECT 1 FROM dbo.services WHERE category_id = 5)
                    BEGIN
                        INSERT INTO dbo.services (category_id, service_code, service_name, description, base_fee, is_active) VALUES
                        (5, 'GSTR_1', 'GSTR - 1', 'Details of outward supplies of goods and services.', 500.00, 1),
                        (5, 'GSTR_2B', 'GSTR - 2B', 'View your auto-drafted input tax credit statement.', 800.00, 1),
                        (5, 'GSTR_3B', 'GSTR - 3B', 'Summary return for declaring tax liabilities.', 1000.00, 1),
                        (5, 'GSTR_4', 'GSTR - 4', 'Applicable annual return for composition taxpayers.', 1200.00, 1),
                        (5, 'GSTR_9', 'GSTR - 9', 'Applicable annual GST return.', 2500.00, 1),
                        (5, 'GSTR_9C', 'GSTR - 9C', 'Reconciliation statement between return and audited accounts.', 3500.00, 1)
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
