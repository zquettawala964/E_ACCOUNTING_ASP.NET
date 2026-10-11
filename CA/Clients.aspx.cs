using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class Clients : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadClients();
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            string searchTerm = txtSearch.Text.Trim();
            LoadClients(searchTerm);
        }

        protected void btnResetSearch_Click(object sender, EventArgs e)
        {
            txtSearch.Text = string.Empty;
            LoadClients();
        }

        private void LoadClients(string search = null)
        {
            try
            {
                string query = @"SELECT u.user_id, u.full_name, u.email, u.phone, 
                                        cp.business_name, cp.business_type, cp.city, cp.business_address
                                 FROM dbo.users u
                                 LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                                 WHERE u.user_type = 'CLIENT'";

                DataTable dt;
                if (!string.IsNullOrWhiteSpace(search))
                {
                    query += @" AND (u.full_name LIKE @search 
                                 OR cp.business_name LIKE @search 
                                 OR u.email LIKE @search 
                                 OR u.phone LIKE @search 
                                 OR cp.city LIKE @search 
                                 OR cp.business_type LIKE @search)";
                    query += " ORDER BY u.user_id DESC";
                    dt = DatabaseConnection.ExecuteDataTable(query, new SqlParameter("@search", "%" + search.Trim() + "%"));
                }
                else
                {
                    query += " ORDER BY u.user_id DESC";
                    dt = DatabaseConnection.ExecuteDataTable(query);
                }

                int totalCount = dt != null ? dt.Rows.Count : 0;
                lblClientCount.Text = totalCount == 1 ? "1 Client" : totalCount + " Clients";

                if (dt != null && dt.Rows.Count > 0)
                {
                    rptClients.DataSource = dt;
                    rptClients.DataBind();
                    rptClients.Visible = true;
                    pnlNoClients.Visible = false;
                }
                else
                {
                    rptClients.Visible = false;
                    pnlNoClients.Visible = true;
                    if (!string.IsNullOrWhiteSpace(search))
                    {
                        litNoClientsMessage.Text = "No clients matched your search: <strong>" + Server.HtmlEncode(search) + "</strong>";
                    }
                    else
                    {
                        litNoClientsMessage.Text = "No clients registered yet in the database.";
                    }
                }
            }
            catch (Exception ex)
            {
                rptClients.Visible = false;
                pnlNoClients.Visible = true;
                litNoClientsMessage.Text = "Error loading clients: " + Server.HtmlEncode(ex.Message);
            }
        }

        public string GetClientDisplayName(object bNameObj, object fullNameObj)
        {
            string bName = (bNameObj != null && bNameObj != DBNull.Value) ? bNameObj.ToString().Trim() : "";
            string fName = (fullNameObj != null && fullNameObj != DBNull.Value) ? fullNameObj.ToString().Trim() : "Client";
            return !string.IsNullOrEmpty(bName) ? bName : fName;
        }

        public string GetClientSubtitle(object bNameObj, object bTypeObj, object fullNameObj, object emailObj, object phoneObj)
        {
            string bName = (bNameObj != null && bNameObj != DBNull.Value) ? bNameObj.ToString().Trim() : "";
            string bType = (bTypeObj != null && bTypeObj != DBNull.Value) ? bTypeObj.ToString().Trim() : "";
            string fName = (fullNameObj != null && fullNameObj != DBNull.Value) ? fullNameObj.ToString().Trim() : "";
            string email = (emailObj != null && emailObj != DBNull.Value) ? emailObj.ToString().Trim() : "";
            string phone = (phoneObj != null && phoneObj != DBNull.Value) ? phoneObj.ToString().Trim() : "";

            System.Collections.Generic.List<string> parts = new System.Collections.Generic.List<string>();

            if (!string.IsNullOrEmpty(fName) && !string.IsNullOrEmpty(bName))
            {
                parts.Add(fName);
            }

            if (!string.IsNullOrEmpty(bType))
            {
                parts.Add(bType);
            }
            else
            {
                parts.Add("Client");
            }

            if (!string.IsNullOrEmpty(email))
            {
                parts.Add(email);
            }

            if (!string.IsNullOrEmpty(phone))
            {
                parts.Add(phone);
            }

            return string.Join(" • ", parts);
        }

        public string GetClientLocation(object cityObj, object addressObj)
        {
            string city = (cityObj != null && cityObj != DBNull.Value) ? cityObj.ToString().Trim() : "";
            string address = (addressObj != null && addressObj != DBNull.Value) ? addressObj.ToString().Trim() : "";

            if (!string.IsNullOrEmpty(city))
            {
                return city + (!string.IsNullOrEmpty(address) ? " - " + address : ", India");
            }
            return !string.IsNullOrEmpty(address) ? address : "India";
        }

        public string GetClientIcon(object bTypeObj, object bNameObj)
        {
            string t = (bTypeObj != null && bTypeObj != DBNull.Value) ? bTypeObj.ToString().ToUpperInvariant() : "";
            string n = (bNameObj != null && bNameObj != DBNull.Value) ? bNameObj.ToString().ToUpperInvariant() : "";
            string combined = t + " " + n;

            // If business/company is detected, display building icon
            if (combined.Contains("PRIVATE") || combined.Contains("CORP") || combined.Contains("LTD")
                || combined.Contains("PVT") || combined.Contains("LIMITED") || combined.Contains("ENTERPRISES")
                || combined.Contains("INFOTECH") || combined.Contains("INDUSTRIES") || combined.Contains("SOLUTIONS")
                || combined.Contains("PROPRIETORSHIP") || combined.Contains("COMPANY") || combined.Contains("PARTNERSHIP")
                || combined.Contains("STUDIO") || combined.Contains("AGENCY"))
            {
                return @"<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                            <rect x='4' y='2' width='16' height='20' rx='1'></rect>
                            <path d='M9 22v-4h6v4M8 6h.01M12 6h.01M16 6h.01M8 10h.01M12 10h.01M16 10h.01M8 14h.01M12 14h.01M16 14h.01'></path>
                        </svg>";
            }

            // Otherwise, personal client display person icon
            return @"<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                        <circle cx='12' cy='8' r='4'></circle>
                        <path d='M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1z'></path>
                    </svg>";
        }
    }
}
