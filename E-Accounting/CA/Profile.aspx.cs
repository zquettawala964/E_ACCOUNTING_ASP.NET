using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class Profile : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                int caId = GetCurrentCaId();
                LoadProfileData(caId);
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

        private void LoadProfileData(int caId)
        {
            try
            {
                string sql = @"SELECT u.full_name, u.email, ISNULL(u.phone, '') AS phone,
                                      ISNULL(u.profile_photo_path, '') AS profile_photo_path,
                                      ISNULL(cp.membership_number, '') AS membership_number,
                                      ISNULL(cp.firm_name, '') AS firm_name,
                                      ISNULL(cp.professional_experience, '') AS professional_experience,
                                      ISNULL(cp.specialization, '') AS specialization,
                                      ISNULL(cp.firm_address, '') AS firm_address,
                                      ISNULL(cp.qualification, '') AS qualification
                               FROM dbo.users u
                               LEFT JOIN dbo.ca_profiles cp ON u.user_id = cp.user_id
                               WHERE u.user_id = @uid";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@uid", caId));
                if (dt.Rows.Count > 0)
                {
                    DataRow row = dt.Rows[0];
                    string name = row["full_name"].ToString().Trim();
                    string email = row["email"].ToString().Trim();
                    string phone = row["phone"].ToString().Trim();
                    string memNo = row["membership_number"].ToString().Trim();
                    string firm = row["firm_name"].ToString().Trim();
                    string exp = row["professional_experience"].ToString().Trim();
                    string spec = row["specialization"].ToString().Trim();
                    string addr = row["firm_address"].ToString().Trim();
                    string qual = row["qualification"].ToString().Trim();

                    // Initials
                    string initials = "CA";
                    if (!string.IsNullOrEmpty(name))
                    {
                        string[] parts = name.Split(new char[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
                        if (parts.Length == 1) initials = parts[0].Substring(0, Math.Min(2, parts[0].Length)).ToUpperInvariant();
                        else if (parts.Length >= 2) initials = (parts[0][0].ToString() + parts[parts.Length - 1][0].ToString()).ToUpperInvariant();
                    }

                    string photo = row["profile_photo_path"].ToString().Trim();
                    if (!string.IsNullOrEmpty(photo))
                    {
                        caProfilePhotoBox.Style["background-image"] = $"url('{ResolveUrl(photo)}')";
                        caProfilePhotoBox.Style["background-size"] = "cover";
                        caProfilePhotoBox.Style["background-position"] = "center";
                        litPhotoInitials.Text = "";
                    }
                    else
                    {
                        caProfilePhotoBox.Style["background-image"] = "none";
                        litPhotoInitials.Text = initials;
                    }

                    lblProfileName.Text = name;
                    lblProfileRole.Text = !string.IsNullOrEmpty(firm) ? firm : "Chartered Accountant";

                    // Tags
                    string tagsHtml = "<span class='profile-tag'>CA</span>";
                    if (!string.IsNullOrEmpty(qual))
                    {
                        tagsHtml += $"<span class='profile-tag'>{Server.HtmlEncode(qual)}</span>";
                    }
                    if (!string.IsNullOrEmpty(memNo))
                    {
                        tagsHtml += $"<span class='profile-tag'>ICAI #{Server.HtmlEncode(memNo)}</span>";
                    }
                    litProfileTags.Text = tagsHtml;

                    lblFullName.Text = !string.IsNullOrEmpty(name) ? name : "—";
                    lblEmail.Text = !string.IsNullOrEmpty(email) ? email : "—";
                    lblPhone.Text = !string.IsNullOrEmpty(phone) ? phone : "Not Provided";

                    lblMembershipNo.Text = !string.IsNullOrEmpty(memNo) ? memNo : "Pending Verification";
                    lblFirmName.Text = !string.IsNullOrEmpty(firm) ? firm : "Independent Practice";
                    lblExperience.Text = !string.IsNullOrEmpty(exp) ? exp : "Certified Practicing CA";
                    lblSpecialization.Text = !string.IsNullOrEmpty(spec) ? spec : "Taxation, Audit & Advisory";
                    lblOfficeAddress.Text = !string.IsNullOrEmpty(addr) ? addr : "Corporate Office";
                }
            }
            catch (Exception ex)
            {
                lblProfileName.Text = "Profile Load Error: " + ex.Message;
            }
        }
    }
}
