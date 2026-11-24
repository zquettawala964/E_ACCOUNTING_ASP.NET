using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class EditProfile : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                int caId = GetCurrentCaId();
                LoadCaData(caId);
            }
        }

        private int GetCurrentCaId()
        {
            if (int.TryParse(Request.QueryString["ca"], out int qid) && qid > 0)
            {
                DataTable dtQ = DatabaseConnection.ExecuteDataTable("SELECT user_id FROM dbo.users WHERE user_id = @id AND user_type = 'CA'", new SqlParameter("@id", qid));
                if (dtQ.Rows.Count > 0) return qid;
            }

            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int uid) && uid > 0)
            {
                DataTable dtS = DatabaseConnection.ExecuteDataTable("SELECT user_id FROM dbo.users WHERE user_id = @id AND user_type = 'CA'", new SqlParameter("@id", uid));
                if (dtS.Rows.Count > 0) return uid;
            }

            object obj = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id ASC");
            return (obj != null && obj != DBNull.Value) ? Convert.ToInt32(obj) : 2;
        }

        private void LoadCaData(int caId)
        {
            try
            {
                string sql = @"SELECT u.full_name, u.email, ISNULL(u.phone, '') AS phone,
                                      ISNULL(u.profile_photo_path, '') AS profile_photo_path,
                                      ISNULL(cp.membership_number, '') AS membership_number,
                                      ISNULL(cp.firm_name, '') AS firm_name,
                                      ISNULL(cp.professional_experience, '') AS professional_experience,
                                      ISNULL(cp.specialization, '') AS specialization,
                                      ISNULL(cp.firm_address, '') AS firm_address
                               FROM dbo.users u
                               LEFT JOIN dbo.ca_profiles cp ON u.user_id = cp.user_id
                               WHERE u.user_id = @uid";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@uid", caId));
                if (dt.Rows.Count > 0)
                {
                    DataRow row = dt.Rows[0];
                    FullName.Text = row["full_name"].ToString().Trim();
                    EmailAddress.Text = row["email"].ToString().Trim();
                    ContactNumber.Text = row["phone"].ToString().Trim();
                    MembershipNumber.Text = row["membership_number"].ToString().Trim();
                    FirmName.Text = row["firm_name"].ToString().Trim();
                    Experience.Text = row["professional_experience"].ToString().Trim();
                    Specialization.Text = row["specialization"].ToString().Trim();
                    OfficeAddress.Text = row["firm_address"].ToString().Trim();

                    string photo = row["profile_photo_path"].ToString().Trim();
                    if (!string.IsNullOrEmpty(photo))
                    {
                        imgLivePreview.Src = ResolveUrl(photo);
                        imgLivePreview.Style["display"] = "block";
                        previewFallback.Style["display"] = "none";
                    }
                    else
                    {
                        imgLivePreview.Style["display"] = "none";
                        imgLivePreview.Src = "";
                        previewFallback.Style["display"] = "flex";
                    }
                }
            }
            catch (Exception ex)
            {
                ShowStatus("Error loading profile: " + ex.Message, false);
            }
        }

        protected void SaveButton_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                ShowStatus("Please correct the errors and try again.", false);
                return;
            }

            int caId = GetCurrentCaId();
            string name = FullName.Text.Trim();
            string email = EmailAddress.Text.Trim();
            string phone = ContactNumber.Text.Trim();
            string memNo = MembershipNumber.Text.Trim();
            string firm = FirmName.Text.Trim();
            string exp = Experience.Text.Trim();
            string spec = Specialization.Text.Trim();
            string addr = OfficeAddress.Text.Trim();

            try
            {
                // 1. Update dbo.users
                string updateUserSql = @"UPDATE dbo.users 
                                         SET full_name = @name, email = @email, phone = @phone, updated_at = SYSDATETIME() 
                                         WHERE user_id = @uid";
                SqlParameter[] userParams = {
                    new SqlParameter("@name", SqlDbType.NVarChar, 150) { Value = name },
                    new SqlParameter("@email", SqlDbType.NVarChar, 190) { Value = email },
                    new SqlParameter("@phone", SqlDbType.NVarChar, 20) { Value = string.IsNullOrEmpty(phone) ? (object)DBNull.Value : phone },
                    new SqlParameter("@uid", SqlDbType.BigInt) { Value = caId }
                };
                DatabaseConnection.ExecuteNonQuery(updateUserSql, userParams);

                // 2. Check and upsert dbo.ca_profiles
                object existsObj = DatabaseConnection.ExecuteScalar("SELECT COUNT(*) FROM dbo.ca_profiles WHERE user_id = @uid", new SqlParameter("@uid", caId));
                int exists = (existsObj != null && existsObj != DBNull.Value) ? Convert.ToInt32(existsObj) : 0;

                if (exists > 0)
                {
                    string updateProfileSql = @"UPDATE dbo.ca_profiles 
                                                SET membership_number = @mem, firm_name = @firm, 
                                                    professional_experience = @exp, specialization = @spec, 
                                                    firm_address = @addr, updated_at = SYSDATETIME() 
                                                WHERE user_id = @uid";
                    SqlParameter[] profParams = {
                        new SqlParameter("@mem", SqlDbType.NVarChar, 80) { Value = string.IsNullOrEmpty(memNo) ? (object)DBNull.Value : memNo },
                        new SqlParameter("@firm", SqlDbType.NVarChar, 180) { Value = string.IsNullOrEmpty(firm) ? (object)DBNull.Value : firm },
                        new SqlParameter("@exp", SqlDbType.NVarChar, -1) { Value = string.IsNullOrEmpty(exp) ? (object)DBNull.Value : exp },
                        new SqlParameter("@spec", SqlDbType.NVarChar, 255) { Value = string.IsNullOrEmpty(spec) ? (object)DBNull.Value : spec },
                        new SqlParameter("@addr", SqlDbType.NVarChar, -1) { Value = string.IsNullOrEmpty(addr) ? (object)DBNull.Value : addr },
                        new SqlParameter("@uid", SqlDbType.BigInt) { Value = caId }
                    };
                    DatabaseConnection.ExecuteNonQuery(updateProfileSql, profParams);
                }
                else
                {
                    string insertProfileSql = @"INSERT INTO dbo.ca_profiles 
                                                (user_id, membership_number, firm_name, professional_experience, specialization, firm_address, created_at, updated_at) 
                                                VALUES 
                                                (@uid, @mem, @firm, @exp, @spec, @addr, SYSDATETIME(), SYSDATETIME())";
                    SqlParameter[] profParams = {
                        new SqlParameter("@uid", SqlDbType.BigInt) { Value = caId },
                        new SqlParameter("@mem", SqlDbType.NVarChar, 80) { Value = string.IsNullOrEmpty(memNo) ? (object)DBNull.Value : memNo },
                        new SqlParameter("@firm", SqlDbType.NVarChar, 180) { Value = string.IsNullOrEmpty(firm) ? (object)DBNull.Value : firm },
                        new SqlParameter("@exp", SqlDbType.NVarChar, -1) { Value = string.IsNullOrEmpty(exp) ? (object)DBNull.Value : exp },
                        new SqlParameter("@spec", SqlDbType.NVarChar, 255) { Value = string.IsNullOrEmpty(spec) ? (object)DBNull.Value : spec },
                        new SqlParameter("@addr", SqlDbType.NVarChar, -1) { Value = string.IsNullOrEmpty(addr) ? (object)DBNull.Value : addr }
                    };
                    DatabaseConnection.ExecuteNonQuery(insertProfileSql, profParams);
                }

                // Handle profile photo upload if provided
                if (ProfilePhotoUpload.HasFile)
                {
                    string ext = System.IO.Path.GetExtension(ProfilePhotoUpload.FileName).ToLowerInvariant();
                    string[] allowed = { ".jpg", ".jpeg", ".png", ".gif", ".webp" };
                    if (Array.IndexOf(allowed, ext) >= 0 && ProfilePhotoUpload.PostedFile.ContentLength <= 5 * 1024 * 1024)
                    {
                        string dir = Server.MapPath("~/Uploads/Profiles/");
                        if (!System.IO.Directory.Exists(dir)) System.IO.Directory.CreateDirectory(dir);
                        string filename = $"ca_{caId}_{Guid.NewGuid():N}{ext}";
                        ProfilePhotoUpload.SaveAs(System.IO.Path.Combine(dir, filename));
                        string relPath = "~/Uploads/Profiles/" + filename;

                        DatabaseConnection.ExecuteNonQuery("UPDATE dbo.users SET profile_photo_path = @photo WHERE user_id = @uid",
                            new SqlParameter("@photo", relPath),
                            new SqlParameter("@uid", caId));

                        imgLivePreview.Src = ResolveUrl(relPath);
                        imgLivePreview.Style["display"] = "block";
                        previewFallback.Style["display"] = "none";
                    }
                }

                // Update session
                Session["UserName"] = name;
                Session["UserEmail"] = email;

                ShowStatus("Profile changes have been successfully saved to the database!", true);
            }
            catch (Exception ex)
            {
                ShowStatus("Error saving profile: " + ex.Message, false);
            }
        }

        protected void CancelButton_Click(object sender, EventArgs e)
        {
            Response.Redirect("Profile.aspx");
        }

        protected void RemovePhotoButton_Click(object sender, EventArgs e)
        {
            int caId = GetCurrentCaId();
            try
            {
                DatabaseConnection.ExecuteNonQuery("UPDATE dbo.users SET profile_photo_path = NULL WHERE user_id = @uid", new SqlParameter("@uid", caId));
                imgLivePreview.Style["display"] = "none";
                imgLivePreview.Src = "";
                previewFallback.Style["display"] = "flex";
                ShowStatus("Default profile photo restored successfully.", true);
            }
            catch (Exception ex)
            {
                ShowStatus("Error removing photo: " + ex.Message, false);
            }
        }

        private void ShowStatus(string message, bool isSuccess)
        {
            MessageLabel.Text = message;
            MessageLabel.Visible = true;
            if (isSuccess)
            {
                MessageLabel.ForeColor = ColorTranslator.FromHtml("#027A48");
                MessageLabel.Style["background"] = "#ECFDF3";
                MessageLabel.Style["border"] = "1px solid #A6F4C5";
                MessageLabel.Style["padding"] = "8px 14px";
                MessageLabel.Style["border-radius"] = "5px";
                MessageLabel.Style["font-weight"] = "bold";
            }
            else
            {
                MessageLabel.ForeColor = ColorTranslator.FromHtml("#B42318");
                MessageLabel.Style["background"] = "#FEF3F2";
                MessageLabel.Style["border"] = "1px solid #FECDCA";
                MessageLabel.Style["padding"] = "8px 14px";
                MessageLabel.Style["border-radius"] = "5px";
                MessageLabel.Style["font-weight"] = "bold";
            }
        }
    }
}
