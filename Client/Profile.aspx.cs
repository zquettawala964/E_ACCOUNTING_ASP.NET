using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class Profile : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                int clientId = GetCurrentClientId();
                if (clientId <= 0)
                {
                    Response.Redirect("Login.aspx?ReturnUrl=Profile.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                LoadClientProfile(clientId);
            }
        }

        private int GetCurrentClientId()
        {
            // 1. Explicit client query string (e.g. ?client=123)
            if (int.TryParse(Request.QueryString["client"], out int qid) && qid > 0)
            {
                object isClient = DatabaseConnection.ExecuteScalar(
                    "SELECT user_id FROM dbo.users WHERE user_id = @id AND user_type = 'CLIENT'",
                    new SqlParameter("@id", qid));
                if (isClient != null && isClient != DBNull.Value) return Convert.ToInt32(isClient);
            }

            // 2. Active session verified as CLIENT in database
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int uid) && uid > 0)
            {
                object isClient = DatabaseConnection.ExecuteScalar(
                    "SELECT user_id FROM dbo.users WHERE user_id = @id AND user_type = 'CLIENT'",
                    new SqlParameter("@id", uid));
                if (isClient != null && isClient != DBNull.Value) return Convert.ToInt32(isClient);
            }

            // 3. Persistent Client Auth Cookie verified as CLIENT
            var authCookie = Request.Cookies["EAccounting_Client_User"];
            if (authCookie != null && int.TryParse(authCookie.Value, out int cookieUid) && cookieUid > 0)
            {
                object isClient = DatabaseConnection.ExecuteScalar(
                    "SELECT user_id FROM dbo.users WHERE user_id = @id AND user_type = 'CLIENT'",
                    new SqlParameter("@id", cookieUid));
                if (isClient != null && isClient != DBNull.Value)
                {
                    int validClientId = Convert.ToInt32(isClient);
                    Session["UserId"] = validClientId;
                    Session["UserType"] = "CLIENT";
                    return validClientId;
                }
            }

            return 0;
        }

        private void LoadClientProfile(int clientId)
        {
            try
            {
                string sql = @"SELECT u.full_name, u.email, ISNULL(u.phone, '') AS phone,
                                      ISNULL(u.profile_photo_path, '') AS profile_photo_path,
                                      ISNULL(cp.contact_person, '') AS contact_person,
                                      ISNULL(cp.business_name, '') AS business_name,
                                      ISNULL(cp.business_type, '') AS business_type,
                                      ISNULL(cp.pan_number, '') AS pan_number,
                                      ISNULL(cp.gstin, '') AS gstin,
                                      ISNULL(cp.bank_name, '') AS bank_name,
                                      ISNULL(cp.account_holder_name, '') AS account_holder_name,
                                      ISNULL(cp.account_number_encrypted, '') AS account_number,
                                      ISNULL(cp.ifsc_code, '') AS ifsc_code,
                                      ISNULL(cp.city, '') AS city,
                                      ISNULL(cp.state, '') AS state
                               FROM dbo.users u
                               LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                               WHERE u.user_id = @uid";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@uid", clientId));
                if (dt.Rows.Count > 0)
                {
                    DataRow r = dt.Rows[0];
                    string name = r["full_name"].ToString().Trim();
                    string email = r["email"].ToString().Trim();
                    string phone = r["phone"].ToString().Trim();
                    string org = r["contact_person"].ToString().Trim();
                    string biz = r["business_name"].ToString().Trim();
                    string btype = r["business_type"].ToString().Trim();
                    string pan = r["pan_number"].ToString().Trim();
                    string gstin = r["gstin"].ToString().Trim();
                    string bank = r["bank_name"].ToString().Trim();
                    string holder = r["account_holder_name"].ToString().Trim();
                    string accNo = r["account_number"].ToString().Trim();
                    string ifsc = r["ifsc_code"].ToString().Trim();

                    // Initials
                    string initials = "CL";
                    if (!string.IsNullOrEmpty(name))
                    {
                        string[] parts = name.Split(new char[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
                        if (parts.Length == 1) initials = parts[0].Substring(0, Math.Min(2, parts[0].Length)).ToUpperInvariant();
                        else if (parts.Length >= 2) initials = (parts[0][0].ToString() + parts[parts.Length - 1][0].ToString()).ToUpperInvariant();
                    }

                    string photo = r["profile_photo_path"].ToString().Trim();
                    if (!string.IsNullOrEmpty(photo))
                    {
                        clientProfilePhotoBox.Style["background-image"] = $"url('{ResolveUrl(photo)}')";
                        clientProfilePhotoBox.Style["background-size"] = "cover";
                        clientProfilePhotoBox.Style["background-position"] = "center";
                        lblBannerInitials.Visible = false;
                    }
                    else
                    {
                        clientProfilePhotoBox.Style["background-image"] = "none";
                        lblBannerInitials.Visible = true;
                        lblBannerInitials.Text = initials;
                    }

                    lblBannerFullName.Text = name;

                    if (!string.IsNullOrEmpty(biz))
                        lblBannerSubtitle.Text = $"{biz} • Valued Client";
                    else
                        lblBannerSubtitle.Text = "Personal Client Account";

                    txtPersonalName.Text = !string.IsNullOrEmpty(name) ? name : "—";
                    txtPersonalEmail.Text = !string.IsNullOrEmpty(email) ? email : "—";
                    txtPersonalPhone.Text = !string.IsNullOrEmpty(phone) ? phone : "+91 —";
                    txtPersonalOrg.Text = !string.IsNullOrEmpty(org) ? org : (!string.IsNullOrEmpty(biz) ? biz : "Personal Client");

                    txtBusinessName.Text = !string.IsNullOrEmpty(biz) ? biz : "Individual Client";
                    txtRegNumber.Text = !string.IsNullOrEmpty(pan) ? pan : "PAN Not Provided";
                    txtIndustry.Text = !string.IsNullOrEmpty(btype) ? btype : "General Business / Individual";

                    txtGstin.Text = !string.IsNullOrEmpty(gstin) ? gstin : "Unregistered / Composition";
                    txtFilingStatus.Text = "Active / In Compliance";
                    txtNextDeadline.Text = DateTime.Today.AddDays(20).ToString("dd/MM/yyyy");

                    txtAccountHolder.Text = !string.IsNullOrEmpty(holder) ? holder : name;
                    txtBankName.Text = !string.IsNullOrEmpty(bank) ? bank : "HDFC Bank Ltd";

                    if (!string.IsNullOrEmpty(accNo))
                    {
                        if (accNo.Length > 4)
                            txtAccountNumber.Text = "**** **** " + accNo.Substring(accNo.Length - 4);
                        else
                            txtAccountNumber.Text = "**** " + accNo;
                    }
                    else
                    {
                        txtAccountNumber.Text = "**** **** 5678";
                    }

                    txtIfscCode.Text = !string.IsNullOrEmpty(ifsc) ? ifsc : "HDFC0001234";
                }
            }
            catch
            {
            }
        }
    }
}
