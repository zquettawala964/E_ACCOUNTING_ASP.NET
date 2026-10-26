using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class AccountingServices : Page
    {
        public int CurrentCatId { get; set; }
        private DataTable _clientsTable;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (int.TryParse(Request.QueryString["cat"], out int catId) && catId > 0)
                {
                    CurrentCatId = catId;
                    LoadSubServices(catId);
                }
                else
                {
                    CurrentCatId = 0;
                    LoadMainCategories();
                }
            }
        }

        protected void rptSubServices_ItemDataBound(object sender, System.Web.UI.WebControls.RepeaterItemEventArgs e)
        {
            if (_clientsTable == null)
            {
                _clientsTable = ServiceSendHelper.GetClientsDataTable();
            }
            ServiceSendHelper.HandleRepeaterItemDataBound(e, _clientsTable);
        }

        protected void rptSubServices_ItemCommand(object source, System.Web.UI.WebControls.RepeaterCommandEventArgs e)
        {
            ServiceSendHelper.HandleRepeaterCommand(e, Session["UserId"], lblAlert);
        }

        private void LoadMainCategories()
        {
            try
            {
                pnlMainServices.Visible = true;
                pnlSubServices.Visible = false;

                string sql = @"SELECT c.category_id, c.category_name, c.description,
                                      (SELECT COUNT(*) FROM dbo.services WHERE category_id = c.category_id AND is_active = 1) AS sub_service_count
                               FROM dbo.service_categories c
                               WHERE c.is_active = 1
                               ORDER BY c.category_id ASC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);
                rptMainCategories.DataSource = dt;
                rptMainCategories.DataBind();
            }
            catch
            {
            }
        }

        private void LoadSubServices(int categoryId)
        {
            try
            {
                pnlMainServices.Visible = false;
                pnlSubServices.Visible = true;

                // Load category header
                string catSql = "SELECT category_name, description FROM dbo.service_categories WHERE category_id = @id";
                DataTable dtCat = DatabaseConnection.ExecuteDataTable(catSql, new SqlParameter("@id", categoryId));
                if (dtCat.Rows.Count > 0)
                {
                    string catName = dtCat.Rows[0]["category_name"].ToString();
                    lblCategoryHeading = lblCategoryHeading ?? new System.Web.UI.WebControls.Label();
                    lblCategoryHeading.Text = catName + " Sub-Services";
                    lblCategorySubtitle.Text = $"Select any {catName} sub-service below to view your clients and assign or send the service.";
                }

                // Load sub services
                string subSql = @"SELECT service_id, category_id, service_code, service_name, description, base_fee
                                  FROM dbo.services
                                  WHERE category_id = @id AND is_active = 1
                                  ORDER BY service_id ASC";

                DataTable dtSub = DatabaseConnection.ExecuteDataTable(subSql, new SqlParameter("@id", categoryId));
                rptSubServices.DataSource = dtSub;
                rptSubServices.DataBind();
            }
            catch
            {
            }
        }

        public string GetCategoryIcon(object catIdObj)
        {
            int id = (catIdObj != null && catIdObj != DBNull.Value) ? Convert.ToInt32(catIdObj) : 0;
            switch (id)
            {
                case 1: // PAN
                    return @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                                <rect x='3' y='4' width='18' height='16' rx='2'></rect>
                                <circle cx='9' cy='11' r='2'></circle>
                                <path d='M6 17c0-2 1.5-3 3-3s3 1 3 3M15 9h3M15 13h3'></path>
                            </svg>";
                case 2: // MSME
                    return @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                                <rect x='3' y='3' width='18' height='18' rx='1'></rect>
                                <path d='M8 8h3M8 12h3M8 16h3M15 8h2M15 12h2M15 16h2'></path>
                            </svg>";
                case 3: // Account Mgmt
                    return @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                                <path d='M20 12V8a2 2 0 0 0-2-2H5a2 2 0 0 1 0-4h12v4'></path>
                                <path d='M3 5v14a2 2 0 0 0 2 2h13a2 2 0 0 0 2-2v-4'></path>
                            </svg>";
                case 4: // ITR
                    return @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                                <path d='M5 3h14v18H5z'></path>
                                <path d='M9 8h6M9 12h6M9 16h3'></path>
                            </svg>";
                case 5: // GST
                    return @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                                <path d='M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z'></path>
                                <path d='M14 2v6h6M8 13h8M8 17h8'></path>
                            </svg>";
                case 6: // TDS
                    return @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                                <path d='M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z'></path>
                                <path d='M14 2v6h6M12 11v7M10 13h3a1.5 1.5 0 0 1 0 3h-3'></path>
                            </svg>";
                case 7: // TCS
                    return @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                                <rect x='2' y='6' width='20' height='12' rx='2'></rect>
                                <circle cx='12' cy='12' r='2.5'></circle>
                                <path d='M6 12h.01M18 12h.01'></path>
                            </svg>";
                default:
                    return @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                                <path d='M12 2L2 7l10 5 10-5-10-5zM2 17l10 5 10-5M2 12l10 5 10-5'></path>
                            </svg>";
            }
        }

        public string GetServiceIcon(object codeObj)
        {
            return @"<svg width='20' height='20' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                        <polyline points='9 11 12 14 22 4'></polyline>
                        <path d='M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11'></path>
                    </svg>";
        }

        public string FormatPrice(object feeObj)
        {
            decimal fee = 0;
            if (feeObj != null && feeObj != DBNull.Value)
            {
                decimal.TryParse(feeObj.ToString(), out fee);
            }
            if (fee <= 0) return "Standard Fee";
            string num = string.Format("{0:N0}", fee);
            return @"<svg class='rupee-icon' viewBox='0 0 24 24' width='12' height='12' fill='none' stroke='currentColor' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round' style='display:inline-block;vertical-align:-1px;margin-right:2px;' aria-hidden='true'><path d='M6 3h12M6 8h12M6 3v10h3a5 5 0 0 0 0-10M6 13l8 8'/></svg>" + num;
        }
    }
}
