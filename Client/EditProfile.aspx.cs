using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class EditProfile : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                int clientId = GetCurrentClientId();
                if (clientId <= 0)
                {
                    Response.Redirect("Login.aspx?ReturnUrl=EditProfile.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                LoadClientData(clientId);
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

        private void LoadClientData(int clientId)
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
                                      ISNULL(cp.city, '') AS city,
                                      ISNULL(cp.state, '') AS state,
                                      ISNULL(cp.bank_name, '') AS bank_name,
                                      ISNULL(cp.account_holder_name, '') AS account_holder_name,
                                      ISNULL(cp.account_number_encrypted, '') AS account_number,
                                      ISNULL(cp.ifsc_code, '') AS ifsc_code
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
                    string city = r["city"].ToString().Trim();
                    string state = r["state"].ToString().Trim();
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
                    lblAvatarInitials.Text = initials;
                    lblDisplayName.Text = name;
                    lblDisplaySub.Text = !string.IsNullOrEmpty(biz) ? $"{biz} • Valued Client" : "Valued Client Account";

                    string photo = r["profile_photo_path"].ToString().Trim();
                    if (!string.IsNullOrEmpty(photo))
                    {
                        imgClientLivePreview.Src = ResolveUrl(photo);
                        imgClientLivePreview.Style["display"] = "block";
                        clientPreviewFallback.Style["display"] = "none";
                    }
                    else
                    {
                        imgClientLivePreview.Style["display"] = "none";
                        imgClientLivePreview.Src = "";
                        clientPreviewFallback.Style["display"] = "flex";
                    }

                    txtFullName.Text = name;
                    txtEmailAddress.Text = email;
                    txtPhoneNumber.Text = phone;
                    txtOrganization.Text = !string.IsNullOrEmpty(org) ? org : biz;

                    txtBusinessName.Text = biz;
                    txtPanNumber.Text = pan;
                    txtIndustry.Text = btype;
                    txtCityState.Text = !string.IsNullOrEmpty(city) ? (string.IsNullOrEmpty(state) ? city : $"{city}, {state}") : state;

                    txtGstin.Text = gstin;
                    txtNextDeadline.Text = DateTime.Today.AddDays(20).ToString("yyyy-MM-dd");

                    txtAccountHolder.Text = !string.IsNullOrEmpty(holder) ? holder : name;
                    txtBankName.Text = bank;
                    txtAccountNumber.Text = accNo;
                    txtIfscCode.Text = ifsc;
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading profile: " + ex.Message, false);
            }
        }

        protected void btnSaveChanges_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                ShowMessage("Please correct the errors before saving.", false);
                return;
            }

            int clientId = GetCurrentClientId();
            string name = txtFullName.Text.Trim();
            string email = txtEmailAddress.Text.Trim();
            string phone = txtPhoneNumber.Text.Trim();
            string org = txtOrganization.Text.Trim();
            string biz = txtBusinessName.Text.Trim();
            string pan = txtPanNumber.Text.Trim();
            string industry = txtIndustry.Text.Trim();
            string cityState = txtCityState.Text.Trim();
            string gstin = txtGstin.Text.Trim();
            string holder = txtAccountHolder.Text.Trim();
            string bank = txtBankName.Text.Trim();
            string accNo = txtAccountNumber.Text.Trim();
            string ifsc = txtIfscCode.Text.Trim();

            string city = "";
            string state = "";
            if (!string.IsNullOrEmpty(cityState))
            {
                string[] parts = cityState.Split(new char[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
                city = parts[0].Trim();
                if (parts.Length > 1) state = parts[1].Trim();
            }

            try
            {
                // 1. Update dbo.users
                string updateUserSql = @"UPDATE dbo.users 
                                         SET full_name = @name, email = @email, phone = @phone, updated_at = SYSDATETIME() 
                                         WHERE user_id = @uid";
                SqlParameter[] uParams = {
                    new SqlParameter("@name", SqlDbType.NVarChar, 150) { Value = name },
                    new SqlParameter("@email", SqlDbType.NVarChar, 190) { Value = email },
                    new SqlParameter("@phone", SqlDbType.NVarChar, 20) { Value = string.IsNullOrEmpty(phone) ? (object)DBNull.Value : phone },
                    new SqlParameter("@uid", SqlDbType.BigInt) { Value = clientId }
                };
                DatabaseConnection.ExecuteNonQuery(updateUserSql, uParams);

                // 2. Check and upsert dbo.client_profiles
                object existsObj = DatabaseConnection.ExecuteScalar("SELECT COUNT(*) FROM dbo.client_profiles WHERE user_id = @uid", new SqlParameter("@uid", clientId));
                int exists = (existsObj != null && existsObj != DBNull.Value) ? Convert.ToInt32(existsObj) : 0;

                if (exists > 0)
                {
                    string updateProfileSql = @"UPDATE dbo.client_profiles 
                                                SET business_name = @biz, contact_person = @org, 
                                                    business_type = @industry, pan_number = @pan, 
                                                    gstin = @gstin, city = @city, state = @state, 
                                                    bank_name = @bank, account_holder_name = @holder, 
                                                    account_number_encrypted = @accNo, ifsc_code = @ifsc, 
                                                    updated_at = SYSDATETIME() 
                                                WHERE user_id = @uid";
                    SqlParameter[] pParams = {
                        new SqlParameter("@biz", SqlDbType.NVarChar, 180) { Value = string.IsNullOrEmpty(biz) ? (object)DBNull.Value : biz },
                        new SqlParameter("@org", SqlDbType.NVarChar, 150) { Value = string.IsNullOrEmpty(org) ? (object)DBNull.Value : org },
                        new SqlParameter("@industry", SqlDbType.NVarChar, 100) { Value = string.IsNullOrEmpty(industry) ? (object)DBNull.Value : industry },
                        new SqlParameter("@pan", SqlDbType.NVarChar, 20) { Value = string.IsNullOrEmpty(pan) ? (object)DBNull.Value : pan },
                        new SqlParameter("@gstin", SqlDbType.NVarChar, 20) { Value = string.IsNullOrEmpty(gstin) ? (object)DBNull.Value : gstin },
                        new SqlParameter("@city", SqlDbType.NVarChar, 100) { Value = string.IsNullOrEmpty(city) ? (object)DBNull.Value : city },
                        new SqlParameter("@state", SqlDbType.NVarChar, 100) { Value = string.IsNullOrEmpty(state) ? (object)DBNull.Value : state },
                        new SqlParameter("@bank", SqlDbType.NVarChar, 150) { Value = string.IsNullOrEmpty(bank) ? (object)DBNull.Value : bank },
                        new SqlParameter("@holder", SqlDbType.NVarChar, 150) { Value = string.IsNullOrEmpty(holder) ? (object)DBNull.Value : holder },
                        new SqlParameter("@accNo", SqlDbType.NVarChar, 500) { Value = string.IsNullOrEmpty(accNo) ? (object)DBNull.Value : accNo },
                        new SqlParameter("@ifsc", SqlDbType.NVarChar, 20) { Value = string.IsNullOrEmpty(ifsc) ? (object)DBNull.Value : ifsc },
                        new SqlParameter("@uid", SqlDbType.BigInt) { Value = clientId }
                    };
                    DatabaseConnection.ExecuteNonQuery(updateProfileSql, pParams);
                }
                else
                {
                    string insertProfileSql = @"INSERT INTO dbo.client_profiles 
                                                (user_id, business_name, contact_person, business_type, pan_number, gstin, city, state, bank_name, account_holder_name, account_number_encrypted, ifsc_code, country, created_at, updated_at) 
                                                VALUES 
                                                (@uid, @biz, @org, @industry, @pan, @gstin, @city, @state, @bank, @holder, @accNo, @ifsc, 'India', SYSDATETIME(), SYSDATETIME())";
                    SqlParameter[] pParams = {
                        new SqlParameter("@uid", SqlDbType.BigInt) { Value = clientId },
                        new SqlParameter("@biz", SqlDbType.NVarChar, 180) { Value = string.IsNullOrEmpty(biz) ? (object)DBNull.Value : biz },
                        new SqlParameter("@org", SqlDbType.NVarChar, 150) { Value = string.IsNullOrEmpty(org) ? (object)DBNull.Value : org },
                        new SqlParameter("@industry", SqlDbType.NVarChar, 100) { Value = string.IsNullOrEmpty(industry) ? (object)DBNull.Value : industry },
                        new SqlParameter("@pan", SqlDbType.NVarChar, 20) { Value = string.IsNullOrEmpty(pan) ? (object)DBNull.Value : pan },
                        new SqlParameter("@gstin", SqlDbType.NVarChar, 20) { Value = string.IsNullOrEmpty(gstin) ? (object)DBNull.Value : gstin },
                        new SqlParameter("@city", SqlDbType.NVarChar, 100) { Value = string.IsNullOrEmpty(city) ? (object)DBNull.Value : city },
                        new SqlParameter("@state", SqlDbType.NVarChar, 100) { Value = string.IsNullOrEmpty(state) ? (object)DBNull.Value : state },
                        new SqlParameter("@bank", SqlDbType.NVarChar, 150) { Value = string.IsNullOrEmpty(bank) ? (object)DBNull.Value : bank },
                        new SqlParameter("@holder", SqlDbType.NVarChar, 150) { Value = string.IsNullOrEmpty(holder) ? (object)DBNull.Value : holder },
                        new SqlParameter("@accNo", SqlDbType.NVarChar, 500) { Value = string.IsNullOrEmpty(accNo) ? (object)DBNull.Value : accNo },
                        new SqlParameter("@ifsc", SqlDbType.NVarChar, 20) { Value = string.IsNullOrEmpty(ifsc) ? (object)DBNull.Value : ifsc }
                    };
                    DatabaseConnection.ExecuteNonQuery(insertProfileSql, pParams);
                }

                // Handle profile photo upload if provided
                if (ClientPhotoUpload.HasFile)
                {
                    string ext = System.IO.Path.GetExtension(ClientPhotoUpload.FileName).ToLowerInvariant();
                    string[] allowed = { ".jpg", ".jpeg", ".png", ".gif", ".webp" };
                    if (Array.IndexOf(allowed, ext) >= 0 && ClientPhotoUpload.PostedFile.ContentLength <= 5 * 1024 * 1024)
                    {
                        string dir = Server.MapPath("~/Uploads/Profiles/");
                        if (!System.IO.Directory.Exists(dir)) System.IO.Directory.CreateDirectory(dir);
                        string filename = $"client_{clientId}_{Guid.NewGuid():N}{ext}";
                        ClientPhotoUpload.SaveAs(System.IO.Path.Combine(dir, filename));
                        string relPath = "~/Uploads/Profiles/" + filename;

                        DatabaseConnection.ExecuteNonQuery("UPDATE dbo.users SET profile_photo_path = @photo WHERE user_id = @uid",
                            new SqlParameter("@photo", relPath),
                            new SqlParameter("@uid", clientId));

                        imgClientLivePreview.Src = ResolveUrl(relPath);
                        imgClientLivePreview.Style["display"] = "block";
                        clientPreviewFallback.Style["display"] = "none";
                    }
                }

                Session["UserName"] = name;
                Session["UserEmail"] = email;

                lblDisplayName.Text = name;
                lblDisplaySub.Text = !string.IsNullOrEmpty(biz) ? $"{biz} • Valued Client" : "Valued Client Account";

                ShowMessage("Your profile information has been successfully updated in the database!", true);
            }
            catch (Exception ex)
            {
                ShowMessage("Error saving profile changes: " + ex.Message, false);
            }
        }

        protected void btnRemovePhoto_Click(object sender, EventArgs e)
        {
            int clientId = GetCurrentClientId();
            try
            {
                DatabaseConnection.ExecuteNonQuery("UPDATE dbo.users SET profile_photo_path = NULL WHERE user_id = @uid", new SqlParameter("@uid", clientId));
                imgClientLivePreview.Style["display"] = "none";
                imgClientLivePreview.Src = "";
                clientPreviewFallback.Style["display"] = "flex";
                ShowMessage("Profile photo removed successfully.", true);
            }
            catch (Exception ex)
            {
                ShowMessage("Error removing photo: " + ex.Message, false);
            }
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            Response.Redirect("Profile.aspx");
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            lblProfileMessage.Text = message;
            lblProfileMessage.Visible = true;
            if (isSuccess)
            {
                lblProfileMessage.ForeColor = ColorTranslator.FromHtml("#027A48");
                lblProfileMessage.Style["background"] = "#ECFDF3";
                lblProfileMessage.Style["border"] = "1px solid #A6F4C5";
            }
            else
            {
                lblProfileMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblProfileMessage.Style["background"] = "#FEF3F2";
                lblProfileMessage.Style["border"] = "1px solid #FECDCA";
            }
        }
    }
}
