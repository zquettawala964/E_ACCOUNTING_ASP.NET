using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class TicketRaise : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadClients();
            }
        }

        private void LoadClients()
        {
            try
            {
                int caUserId = 0;
                if (Session["UserId"] != null)
                {
                    int.TryParse(Session["UserId"].ToString(), out caUserId);
                }

                // Query clients linked to this CA in ca_clients, or all active clients
                string sql = @"SELECT u.user_id, u.full_name, cp.business_name, cp.business_type
                               FROM dbo.users u
                               LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                               WHERE u.user_type = 'CLIENT'
                               ORDER BY u.full_name ASC";
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);

                if (dt.Rows.Count > 0)
                {
                    rptClientCards.DataSource = dt;
                    rptClientCards.DataBind();
                    pnlNoClients.Visible = false;
                }
                else
                {
                    rptClientCards.DataSource = null;
                    rptClientCards.DataBind();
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
            string bName = businessNameObj != null && businessNameObj != DBNull.Value ? businessNameObj.ToString().Trim() : "";
            if (!string.IsNullOrEmpty(bName) && !bName.Equals("CLIENT", StringComparison.OrdinalIgnoreCase))
            {
                return bName;
            }

            string bType = businessTypeObj != null && businessTypeObj != DBNull.Value ? businessTypeObj.ToString().Trim() : "";
            if (!string.IsNullOrEmpty(bType) && !bType.Equals("CLIENT", StringComparison.OrdinalIgnoreCase))
            {
                return bType;
            }

            return "Private Client";
        }
    }
}
