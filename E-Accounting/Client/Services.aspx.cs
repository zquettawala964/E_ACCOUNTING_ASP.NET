using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace E_Accounting.Client
{
    public partial class Services : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["UserId"] == null)
                {
                    Response.Redirect("Login.aspx?ReturnUrl=Services.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                PopulateClientDropdown();
                int clientId = ResolveClientId();
                if (clientId <= 0)
                {
                    Response.Redirect("Login.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                if (ddlSwitchAccount.Items.FindByValue(clientId.ToString()) != null)
                {
                    ddlSwitchAccount.SelectedValue = clientId.ToString();
                }

                LoadClientHeader(clientId);
                LoadClientActiveServices(clientId);

                int catFilter = 0;
                int.TryParse(Request.QueryString["cat"], out catFilter);
                LoadCatalogServices(catFilter);
            }
        }

        private void PopulateClientDropdown()
        {
            try
            {
                string sql = @"SELECT u.user_id, u.full_name, ISNULL(cp.business_name, '') AS business_name
                               FROM dbo.users u
                               LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                               WHERE u.user_type = 'CLIENT'
                               ORDER BY u.user_id ASC";
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);
                ddlSwitchAccount.Items.Clear();

                foreach (DataRow row in dt.Rows)
                {
                    int uid = Convert.ToInt32(row["user_id"]);
                    string name = row["full_name"].ToString().Trim();
                    string biz = row["business_name"].ToString().Trim();
                    string text = !string.IsNullOrEmpty(biz) ? $"{name} ({biz})" : name;
                    ddlSwitchAccount.Items.Add(new ListItem(text, uid.ToString()));
                }
            }
            catch
            {
            }
        }

        private int ResolveClientId()
        {
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int sessId) && sessId > 0)
            {
                string uType = Session["UserType"]?.ToString() ?? "";
                if (uType.Equals("CLIENT", StringComparison.OrdinalIgnoreCase))
                {
                    return sessId;
                }

                string q = Request.QueryString["client"] ?? Request.QueryString["client_id"];
                if (int.TryParse(q, out int qid) && qid > 0)
                {
                    DataTable dtQ = DatabaseConnection.ExecuteDataTable(
                        "SELECT user_id, full_name, email FROM dbo.users WHERE user_id = @id AND user_type = 'CLIENT'",
                        new SqlParameter("@id", qid)
                    );
                    if (dtQ.Rows.Count > 0)
                    {
                        return qid;
                    }
                }

                return sessId;
            }

            return 0;
        }

        private void LoadClientHeader(int clientId)
        {
            try
            {
                string sql = @"SELECT u.full_name, u.email, ISNULL(cp.business_name, '') AS business_name, ISNULL(cp.business_type, '') AS business_type
                               FROM dbo.users u
                               LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                               WHERE u.user_id = @cid";
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@cid", clientId));
                if (dt.Rows.Count > 0)
                {
                    string fullName = dt.Rows[0]["full_name"].ToString();
                    string email = dt.Rows[0]["email"].ToString();
                    string biz = dt.Rows[0]["business_name"].ToString().Trim();
                    string btype = dt.Rows[0]["business_type"].ToString().Trim();

                    lblCurrentClientName.Text = fullName;

                    if (!string.IsNullOrEmpty(biz))
                        lblCurrentClientSubtitle.Text = $"{biz} • {email}";
                    else if (!string.IsNullOrEmpty(btype))
                        lblCurrentClientSubtitle.Text = $"{btype} • {email}";
                    else
                        lblCurrentClientSubtitle.Text = $"Private Client • {email}";

                    string combined = (biz + " " + btype).ToUpperInvariant();
                    if (combined.Contains("PRIVATE") || combined.Contains("CORP") || combined.Contains("LTD")
                        || combined.Contains("PVT") || combined.Contains("LIMITED") || combined.Contains("ENTERPRISES")
                        || combined.Contains("INFOTECH") || combined.Contains("INDUSTRIES") || combined.Contains("SOLUTIONS")
                        || combined.Contains("PROPRIETORSHIP") || combined.Contains("COMPANY"))
                    {
                        litClientIcon.Text = @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                            <rect x='4' y='2' width='16' height='20' rx='1'></rect>
                            <path d='M9 22v-4h6v4M8 6h.01M12 6h.01M16 6h.01M8 10h.01M12 10h.01M16 10h.01M8 14h.01M12 14h.01M16 14h.01'></path>
                        </svg>";
                    }
                    else
                    {
                        litClientIcon.Text = @"<svg width='22' height='22' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                            <circle cx='12' cy='8' r='4'></circle>
                            <path d='M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1z'></path>
                        </svg>";
                    }
                }
            }
            catch
            {
            }
        }

        protected void ddlSwitchAccount_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (int.TryParse(ddlSwitchAccount.SelectedValue, out int selectedId) && selectedId > 0)
            {
                Session["UserId"] = selectedId;
                Session["UserType"] = "CLIENT";
                LoadClientHeader(selectedId);
                LoadClientActiveServices(selectedId);
            }
        }

        private void LoadClientActiveServices(int clientId)
        {
            try
            {
                string sql = @"SELECT sr.service_request_id, sr.request_title, sr.request_description,
                                      sr.financial_year, sr.assessment_year, sr.request_status, sr.requested_at,
                                      sc.category_name, ISNULL(uca.full_name, 'Assigned Chartered Accountant') AS ca_name
                               FROM dbo.service_requests sr
                               JOIN dbo.services s ON sr.service_id = s.service_id
                               JOIN dbo.service_categories sc ON s.category_id = sc.category_id
                               LEFT JOIN dbo.users uca ON sr.ca_user_id = uca.user_id
                               WHERE sr.client_user_id = @cid
                               ORDER BY sr.requested_at DESC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@cid", clientId));
                if (dt.Rows.Count > 0)
                {
                    rptActiveServices.DataSource = dt;
                    rptActiveServices.DataBind();
                    pnlNoActiveServices.Visible = false;
                }
                else
                {
                    rptActiveServices.DataSource = null;
                    rptActiveServices.DataBind();
                    pnlNoActiveServices.Visible = true;
                }
            }
            catch
            {
                pnlNoActiveServices.Visible = true;
            }
        }

        private void LoadCatalogServices(int categoryId)
        {
            try
            {
                string sql = @"SELECT s.service_id, s.category_id, s.service_code, s.service_name, s.description, s.base_fee,
                                      c.category_name
                               FROM dbo.services s
                               JOIN dbo.service_categories c ON s.category_id = c.category_id
                               WHERE s.is_active = 1 ";

                if (categoryId > 0)
                {
                    sql += "AND s.category_id = @catId ";
                }

                sql += "ORDER BY s.category_id ASC, s.service_id ASC";

                DataTable dt = categoryId > 0
                    ? DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@catId", categoryId))
                    : DatabaseConnection.ExecuteDataTable(sql);

                rptCatalogServices.DataSource = dt;
                rptCatalogServices.DataBind();
            }
            catch
            {
            }
        }

        public string FormatStatus(object statusObj)
        {
            string status = (statusObj != null && statusObj != DBNull.Value) ? statusObj.ToString().ToUpperInvariant() : "IN_PROGRESS";
            switch (status)
            {
                case "IN_PROGRESS": return "In Progress";
                case "UNDER_REVIEW": return "Under Review";
                case "DOCUMENTS_PENDING": return "Documents Pending";
                case "COMPLETED": return "Completed";
                case "REQUESTED": return "Requested";
                default: return status.Replace('_', ' ');
            }
        }

        public string GetCatalogIcon(object catIdObj)
        {
            int id = (catIdObj != null && catIdObj != DBNull.Value) ? Convert.ToInt32(catIdObj) : 0;
            switch (id)
            {
                case 4: // ITR
                    return @"<svg width='20' height='20' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                                <path d='M5 3h14v18H5z'></path>
                                <path d='M9 8h6M9 12h6M9 16h3'></path>
                            </svg>";
                case 5: // GST
                    return @"<svg width='20' height='20' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                                <path d='M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z'></path>
                                <path d='M14 2v6h6M8 13h8M8 17h8'></path>
                            </svg>";
                case 6: // TDS
                case 7: // TCS
                    return @"<svg width='20' height='20' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                                <rect x='2' y='6' width='20' height='12' rx='2'></rect>
                                <circle cx='12' cy='12' r='2.5'></circle>
                                <path d='M6 12h.01M18 12h.01'></path>
                            </svg>";
                default:
                    return @"<svg width='20' height='20' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                                <path d='M3 9h18L12 4 3 9Z'></path>
                                <path d='M5 10v8M9 10v8M15 10v8M19 10v8M3 19h18'></path>
                            </svg>";
            }
        }

        public string FormatPrice(object feeObj)
        {
            decimal fee = 0;
            if (feeObj != null && feeObj != DBNull.Value)
            {
                decimal.TryParse(feeObj.ToString(), out fee);
            }
            if (fee <= 0) return "Standard Compliance";
            string num = string.Format("{0:N0}", fee);
            return @"<svg class='rupee-icon' viewBox='0 0 24 24' width='11' height='11' fill='none' stroke='currentColor' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round' style='display:inline-block;vertical-align:-1px;margin-right:2px;' aria-hidden='true'><path d='M6 3h12M6 8h12M6 3v10h3a5 5 0 0 0 0-10M6 13l8 8'/></svg>" + num;
        }
    }
}
