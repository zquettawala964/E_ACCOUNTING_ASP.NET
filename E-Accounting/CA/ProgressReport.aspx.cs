using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class ProgressReport : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
                LoadClients("");
        }

        protected void txtSearch_TextChanged(object sender, EventArgs e)
        {
            LoadClients(txtSearch.Text.Trim());
        }

        private void LoadClients(string filter)
        {
            try
            {
                string sql = @"SELECT u.user_id, u.full_name, cp.business_name, cp.business_type
                               FROM dbo.users u
                               LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                               WHERE u.user_type = 'CLIENT'";

                if (!string.IsNullOrEmpty(filter))
                {
                    sql += " AND (u.full_name LIKE @filter OR cp.business_name LIKE @filter OR cp.business_type LIKE @filter)";
                }

                sql += " ORDER BY u.full_name ASC";

                SqlParameter[] parameters;
                if (!string.IsNullOrEmpty(filter))
                {
                    parameters = new SqlParameter[] { new SqlParameter("@filter", "%" + filter + "%") };
                }
                else
                {
                    parameters = new SqlParameter[0];
                }

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, parameters);

                if (dt.Rows.Count > 0)
                {
                    rptClients.DataSource = dt;
                    rptClients.DataBind();
                    pnlNoClients.Visible = false;
                }
                else
                {
                    rptClients.DataSource = null;
                    rptClients.DataBind();
                    pnlNoClients.Visible = true;
                }
            }
            catch
            {
                pnlNoClients.Visible = true;
            }
        }

        public string GetIconClass(object bType, object bName)
        {
            string t = (bType != null && bType != DBNull.Value) ? bType.ToString().ToUpperInvariant() : "";
            string n = (bName != null && bName != DBNull.Value) ? bName.ToString().ToUpperInvariant() : "";
            string combined = t + " " + n;

            // Company/corporate entities → building icon
            if (combined.Contains("PRIVATE") || combined.Contains("CORP") || combined.Contains("LTD")
                || combined.Contains("PVT") || combined.Contains("LIMITED") || combined.Contains("ENTERPRISES")
                || combined.Contains("INFOTECH") || combined.Contains("INDUSTRIES") || combined.Contains("SOLUTIONS")
                || combined.Contains("PROPRIETORSHIP") || combined.Contains("COMPANY"))
                return "icon-building";

            // Shop / retail / partnership → shop icon
            if (combined.Contains("SHOP") || combined.Contains("RETAIL") || combined.Contains("PARTNER")
                || combined.Contains("TRADERS") || combined.Contains("TEXTILE") || combined.Contains("STORE"))
                return "icon-shop";

            return "icon-person";
        }

        public string GetClientSubtitle(object businessNameObj, object businessTypeObj)
        {
            string bName = (businessNameObj != null && businessNameObj != DBNull.Value) ? businessNameObj.ToString().Trim() : "";
            if (!string.IsNullOrEmpty(bName) && !bName.Equals("CLIENT", StringComparison.OrdinalIgnoreCase))
            {
                return bName;
            }

            string bType = (businessTypeObj != null && businessTypeObj != DBNull.Value) ? businessTypeObj.ToString().Trim() : "";
            if (!string.IsNullOrEmpty(bType) && !bType.Equals("CLIENT", StringComparison.OrdinalIgnoreCase))
            {
                return bType;
            }

            return "Private Client";
        }
    }
}