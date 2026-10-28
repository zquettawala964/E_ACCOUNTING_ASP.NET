using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class Appointment : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
                LoadClients();
        }

        private void LoadClients()
        {
            try
            {
                string sql = @"SELECT u.user_id, u.full_name, cp.business_name, cp.business_type,
                                      (SELECT COUNT(*) FROM dbo.appointments WHERE client_user_id = u.user_id AND appointment_status = 'REQUESTED') AS pending_requests
                               FROM dbo.users u
                               LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                               WHERE u.user_type = 'CLIENT'
                               ORDER BY pending_requests DESC, u.full_name ASC";
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);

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

        public string GetPendingBadge(object pendingObj)
        {
            if (pendingObj != null && pendingObj != DBNull.Value)
            {
                int count = Convert.ToInt32(pendingObj);
                if (count > 0)
                {
                    return $"<span style='background:#FFFAEB; color:#B54708; border:1px solid #FEDF89; padding:3px 10px; border-radius:12px; font-size:11px; font-weight:700; margin-right:8px;'>{count} New Request</span>";
                }
            }
            return "";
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