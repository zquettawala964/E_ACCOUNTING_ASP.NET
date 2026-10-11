using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class ClientProfile : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadClientProfile();
            }
        }

        private void LoadClientProfile()
        {
            string idParam = Request.QueryString["id"];
            long userId = 0;

            if (!string.IsNullOrEmpty(idParam) && long.TryParse(idParam, out long parsedId) && parsedId > 0)
            {
                userId = parsedId;
            }
            else
            {
                // Fallback to first registered client
                object firstId = DatabaseConnection.ExecuteScalar(
                    "SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CLIENT' ORDER BY user_id ASC"
                );
                if (firstId != null && firstId != DBNull.Value)
                {
                    userId = Convert.ToInt64(firstId);
                }
            }

            if (userId == 0)
            {
                Response.Redirect("Clients.aspx");
                return;
            }

            try
            {
                string sql = @"SELECT u.user_id, u.full_name, u.email, u.phone, u.account_status, u.created_at,
                                      cp.business_name, cp.business_type, cp.contact_person, cp.business_email,
                                      cp.business_phone, cp.gstin, cp.pan_number, cp.business_address,
                                      cp.city, cp.state, cp.postal_code, cp.country,
                                      (SELECT COUNT(*) FROM dbo.service_requests sr WHERE sr.client_user_id = u.user_id) AS total_services,
                                      (SELECT COUNT(*) FROM dbo.tickets t WHERE t.client_user_id = u.user_id) AS total_tickets,
                                      (SELECT COUNT(*) FROM dbo.appointments a WHERE a.client_user_id = u.user_id) AS total_appointments
                               FROM dbo.users u
                               LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                               WHERE u.user_id = @UserId AND u.user_type = 'CLIENT'";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@UserId", userId));
                if (dt != null && dt.Rows.Count > 0)
                {
                    DataRow r = dt.Rows[0];

                    string fullName = r["full_name"] != DBNull.Value ? r["full_name"].ToString().Trim() : "Client";
                    string bName = r["business_name"] != DBNull.Value ? r["business_name"].ToString().Trim() : "";
                    string bType = r["business_type"] != DBNull.Value ? r["business_type"].ToString().Trim() : "";
                    string contactPerson = r["contact_person"] != DBNull.Value ? r["contact_person"].ToString().Trim() : fullName;
                    string email = r["email"] != DBNull.Value ? r["email"].ToString().Trim() : "";
                    string bEmail = r["business_email"] != DBNull.Value ? r["business_email"].ToString().Trim() : email;
                    string phone = r["phone"] != DBNull.Value ? r["phone"].ToString().Trim() : "";
                    string bPhone = r["business_phone"] != DBNull.Value ? r["business_phone"].ToString().Trim() : phone;
                    string gstin = r["gstin"] != DBNull.Value ? r["gstin"].ToString().Trim() : "";
                    string pan = r["pan_number"] != DBNull.Value ? r["pan_number"].ToString().Trim() : "";
                    string address = r["business_address"] != DBNull.Value ? r["business_address"].ToString().Trim() : "";
                    string city = r["city"] != DBNull.Value ? r["city"].ToString().Trim() : "";
                    string state = r["state"] != DBNull.Value ? r["state"].ToString().Trim() : "";
                    string country = r["country"] != DBNull.Value ? r["country"].ToString().Trim() : "India";
                    int totalServices = Convert.ToInt32(r["total_services"]);
                    int totalTickets = Convert.ToInt32(r["total_tickets"]);
                    int totalAppointments = Convert.ToInt32(r["total_appointments"]);

                    string displayName = !string.IsNullOrEmpty(bName) ? bName : fullName;

                    litSideName.Text = Server.HtmlEncode(displayName.ToUpperInvariant());
                    litProfileTitle.Text = Server.HtmlEncode(displayName + "'s Profile");
                    litContactName.Text = Server.HtmlEncode(!string.IsNullOrEmpty(contactPerson) ? contactPerson : fullName);
                    litDesignation.Text = Server.HtmlEncode(!string.IsNullOrEmpty(bType) ? $"{bType} Client" : "Personal Client");

                    litFullName.Text = RenderValue(fullName);
                    litEmail.Text = RenderValue(!string.IsNullOrEmpty(email) ? email : bEmail);
                    litPhone.Text = RenderValue(!string.IsNullOrEmpty(phone) ? phone : bPhone);

                    string fullAddress = address;
                    if (!string.IsNullOrEmpty(city)) fullAddress += (string.IsNullOrEmpty(fullAddress) ? "" : ", ") + city;
                    if (!string.IsNullOrEmpty(state)) fullAddress += (string.IsNullOrEmpty(fullAddress) ? "" : ", ") + state;
                    if (!string.IsNullOrEmpty(country)) fullAddress += (string.IsNullOrEmpty(fullAddress) ? "" : ", ") + country;
                    litAddress.Text = RenderValue(fullAddress);

                    litBusinessName.Text = RenderValue(!string.IsNullOrEmpty(bName) ? bName : "Individual / Personal");
                    litBusinessType.Text = RenderValue(!string.IsNullOrEmpty(bType) ? bType : "Proprietorship / Individual");
                    litIndustry.Text = RenderValue(!string.IsNullOrEmpty(bType) ? bType + " Services" : "General");
                    litGST.Text = RenderValue(!string.IsNullOrEmpty(gstin) ? gstin : (!string.IsNullOrEmpty(pan) ? "PAN: " + pan : "Not Applicable / Unregistered"));
                    litClientId.Text = RenderValue("CL" + userId.ToString("D4"));

                    // Dynamic company building vs person icon
                    litBusinessPhotoIcon.Text = GetClientAvatarSvg(bType, bName);

                    // Dynamic stat badges
                    litStatTags.Text = $"<span class='profile-tag' style='background:#E0F2FE; color:#0369A1;'>{totalServices} Services</span>" +
                                       $"<span class='profile-tag' style='background:#FEF3C7; color:#B45309;'>{totalTickets} Tickets</span>" +
                                       $"<span class='profile-tag' style='background:#F3E8FF; color:#6B21A8;'>{totalAppointments} Appointments</span>";
                }
                else
                {
                    Response.Redirect("Clients.aspx");
                }
            }
            catch
            {
                Response.Redirect("Clients.aspx");
            }
        }

        private string RenderValue(string val)
        {
            if (string.IsNullOrWhiteSpace(val))
            {
                return "<span class=\"details-value\" style=\"color:#888;\">Not specified</span>";
            }
            return $"<span class=\"details-value\">{Server.HtmlEncode(val)}</span>";
        }

        private string GetClientAvatarSvg(string businessType, string businessName)
        {
            string combined = (businessType + " " + businessName).ToUpperInvariant();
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

            return @"<svg viewBox='0 0 24 24' fill='none' stroke='currentColor' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                        <circle cx='12' cy='8' r='4'></circle>
                        <path d='M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1z'></path>
                    </svg>";
        }
    }
}
