using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class AddClient : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void btnAddClient_Click(object sender, EventArgs e)
        {
            Page.Validate("AddClientGroup");
            if (!Page.IsValid)
            {
                ShowErrorMessage("Please correct the highlighted form errors.");
                return;
            }

            string contactPerson = txtContactPerson.Text.Trim();
            string businessName = txtBusinessName.Text.Trim();
            string businessType = ddlBusinessType.SelectedValue;
            string email = txtEmail.Text.Trim();
            string phone = txtPhone.Text.Trim();
            string gstin = txtGST.Text.Trim();
            string pan = txtPAN.Text.Trim().ToUpperInvariant();
            string city = txtCity.Text.Trim();
            string address = txtAddress.Text.Trim();

            if (string.IsNullOrWhiteSpace(contactPerson) || string.IsNullOrWhiteSpace(email))
            {
                ShowErrorMessage("Contact person name and email address are required.");
                return;
            }

            if (string.IsNullOrWhiteSpace(businessName))
            {
                businessName = contactPerson;
            }

            try
            {
                long caUserId = 0;
                if (Session["UserId"] != null)
                {
                    object isCa = DatabaseConnection.ExecuteScalar("SELECT user_id FROM dbo.users WHERE user_id = @uid AND user_type = 'CA'", new SqlParameter("@uid", Session["UserId"]));
                    if (isCa != null && isCa != DBNull.Value)
                    {
                        caUserId = Convert.ToInt64(isCa);
                    }
                }
                if (caUserId == 0)
                {
                    object firstCa = DatabaseConnection.ExecuteScalar(
                        "SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id"
                    );
                    if (firstCa != null && firstCa != DBNull.Value) caUserId = Convert.ToInt64(firstCa);
                }

                using (SqlConnection con = DatabaseConnection.GetConnection())
                {
                    using (SqlTransaction tran = con.BeginTransaction())
                    {
                        try
                        {
                            long clientUserId = 0;

                            string checkSql = "SELECT user_id FROM dbo.users WHERE email = @Email";
                            SqlCommand cmdCheck = new SqlCommand(checkSql, con, tran);
                            cmdCheck.Parameters.AddWithValue("@Email", email);
                            object existingId = cmdCheck.ExecuteScalar();

                            if (existingId != null && existingId != DBNull.Value)
                            {
                                clientUserId = Convert.ToInt64(existingId);
                                string updateProfile = @"IF EXISTS (SELECT 1 FROM dbo.client_profiles WHERE user_id = @UserId)
                                                         BEGIN
                                                             UPDATE dbo.client_profiles 
                                                             SET business_name = @BusinessName,
                                                                 business_type = @BusinessType,
                                                                 contact_person = @ContactPerson,
                                                                 business_email = @BusinessEmail,
                                                                 business_phone = @BusinessPhone,
                                                                 gstin = @GSTIN,
                                                                 pan_number = @PAN,
                                                                 city = @City,
                                                                 business_address = @BusinessAddress,
                                                                 updated_at = SYSDATETIME()
                                                             WHERE user_id = @UserId;
                                                         END
                                                         ELSE
                                                         BEGIN
                                                             INSERT INTO dbo.client_profiles 
                                                             (user_id, business_name, business_type, contact_person, business_email, business_phone, gstin, pan_number, city, country, business_address, created_at, updated_at)
                                                             VALUES (@UserId, @BusinessName, @BusinessType, @ContactPerson, @BusinessEmail, @BusinessPhone, @GSTIN, @PAN, @City, 'India', @BusinessAddress, SYSDATETIME(), SYSDATETIME());
                                                         END";
                                SqlCommand cmdUpd = new SqlCommand(updateProfile, con, tran);
                                cmdUpd.Parameters.AddWithValue("@BusinessName", businessName);
                                cmdUpd.Parameters.AddWithValue("@BusinessType", businessType);
                                cmdUpd.Parameters.AddWithValue("@ContactPerson", contactPerson);
                                cmdUpd.Parameters.AddWithValue("@BusinessEmail", email);
                                cmdUpd.Parameters.AddWithValue("@BusinessPhone", phone);
                                cmdUpd.Parameters.AddWithValue("@GSTIN", gstin);
                                cmdUpd.Parameters.AddWithValue("@PAN", pan);
                                cmdUpd.Parameters.AddWithValue("@City", city);
                                cmdUpd.Parameters.AddWithValue("@BusinessAddress", address);
                                cmdUpd.Parameters.AddWithValue("@UserId", clientUserId);
                                cmdUpd.ExecuteNonQuery();
                            }
                            else
                            {
                                string defaultPassHash = DatabaseConnection.HashPassword("Client@123");
                                string insertUser = @"INSERT INTO dbo.users (full_name, email, phone, password_hash, user_type, account_status, is_email_verified, created_at, updated_at)
                                                      VALUES (@FullName, @Email, @Phone, @PasswordHash, 'CLIENT', 'ACTIVE', 1, SYSDATETIME(), SYSDATETIME());
                                                      SELECT SCOPE_IDENTITY();";
                                SqlCommand cmdUser = new SqlCommand(insertUser, con, tran);
                                cmdUser.Parameters.AddWithValue("@FullName", contactPerson);
                                cmdUser.Parameters.AddWithValue("@Email", email);
                                cmdUser.Parameters.AddWithValue("@Phone", phone);
                                cmdUser.Parameters.AddWithValue("@PasswordHash", defaultPassHash);
                                clientUserId = Convert.ToInt64(cmdUser.ExecuteScalar());

                                string insertProfile = @"INSERT INTO dbo.client_profiles 
                                                         (user_id, business_name, business_type, contact_person, business_email, business_phone, gstin, pan_number, city, country, business_address, created_at, updated_at)
                                                         VALUES (@UserId, @BusinessName, @BusinessType, @ContactPerson, @BusinessEmail, @BusinessPhone, @GSTIN, @PAN, @City, 'India', @BusinessAddress, SYSDATETIME(), SYSDATETIME());";
                                SqlCommand cmdProf = new SqlCommand(insertProfile, con, tran);
                                cmdProf.Parameters.AddWithValue("@UserId", clientUserId);
                                cmdProf.Parameters.AddWithValue("@BusinessName", businessName);
                                cmdProf.Parameters.AddWithValue("@BusinessType", businessType);
                                cmdProf.Parameters.AddWithValue("@ContactPerson", contactPerson);
                                cmdProf.Parameters.AddWithValue("@BusinessEmail", email);
                                cmdProf.Parameters.AddWithValue("@BusinessPhone", phone);
                                cmdProf.Parameters.AddWithValue("@GSTIN", gstin);
                                cmdProf.Parameters.AddWithValue("@PAN", pan);
                                cmdProf.Parameters.AddWithValue("@City", city);
                                cmdProf.Parameters.AddWithValue("@BusinessAddress", address);
                                cmdProf.ExecuteNonQuery();

                                string insertNotif = @"IF NOT EXISTS (SELECT 1 FROM dbo.notification_settings WHERE user_id = @UserId)
                                                       BEGIN
                                                           INSERT INTO dbo.notification_settings (user_id) VALUES (@UserId);
                                                       END";
                                SqlCommand cmdNotif = new SqlCommand(insertNotif, con, tran);
                                cmdNotif.Parameters.AddWithValue("@UserId", clientUserId);
                                cmdNotif.ExecuteNonQuery();
                            }

                            if (caUserId > 0)
                            {
                                string linkSql = @"IF NOT EXISTS (SELECT 1 FROM dbo.ca_clients WHERE ca_user_id = @CaId AND client_user_id = @ClientId)
                                                   BEGIN
                                                       INSERT INTO dbo.ca_clients (ca_user_id, client_user_id, assignment_status, assigned_at)
                                                       VALUES (@CaId, @ClientId, 'ACTIVE', SYSDATETIME());
                                                   END";
                                SqlCommand cmdLink = new SqlCommand(linkSql, con, tran);
                                cmdLink.Parameters.AddWithValue("@CaId", caUserId);
                                cmdLink.Parameters.AddWithValue("@ClientId", clientUserId);
                                cmdLink.ExecuteNonQuery();
                            }

                            tran.Commit();

                            ShowSuccessMessage(businessName, contactPerson, clientUserId);

                            txtBusinessName.Text = string.Empty;
                            txtContactPerson.Text = string.Empty;
                            txtEmail.Text = string.Empty;
                            txtPhone.Text = string.Empty;
                            txtGST.Text = string.Empty;
                            txtPAN.Text = string.Empty;
                            txtCity.Text = string.Empty;
                            txtAddress.Text = string.Empty;
                        }
                        catch (Exception ex)
                        {
                            tran.Rollback();
                            ShowErrorMessage("Database transaction error: " + ex.Message);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowErrorMessage("Connection error: " + ex.Message);
            }
        }

        private void ShowSuccessMessage(string businessName, string contactPerson, long clientUserId)
        {
            lblMessage.Visible = true;
            lblMessage.ForeColor = ColorTranslator.FromHtml("#027A48");
            lblMessage.Style["background"] = "#ECFDF3";
            lblMessage.Style["border"] = "1px solid #A6F4C5";
            lblMessage.Style["padding"] = "14px 18px";
            lblMessage.Style["border-radius"] = "8px";
            lblMessage.Style["display"] = "block";
            lblMessage.Text = $"<div style='font-size:15px; font-weight:700; margin-bottom:6px;'>Client '{Server.HtmlEncode(businessName)}' ({Server.HtmlEncode(contactPerson)}) created successfully!</div>" +
                              $"<div style='font-size:13px; color:#166534; margin-bottom:8px;'>Default Login Credentials for Client: <strong>Email:</strong> {Server.HtmlEncode(txtEmail.Text.Trim())} &bull; <strong>Password:</strong> <code>Client@123</code></div>" +
                              $"<div><a href='ClientProfile.aspx?id={clientUserId}' style='color:#1F3B63; font-weight:700; text-decoration:underline;'>View Client Profile &rarr;</a> " +
                              $"<a href='Clients.aspx' style='color:#1F3B63; font-weight:700; text-decoration:underline; margin-left:14px;'>View All Clients &rarr;</a></div>";
        }

        private void ShowErrorMessage(string message)
        {
            lblMessage.Visible = true;
            lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
            lblMessage.Style["background"] = "#FEF3F2";
            lblMessage.Style["border"] = "1px solid #FECDCA";
            lblMessage.Style["padding"] = "10px 14px";
            lblMessage.Style["border-radius"] = "6px";
            lblMessage.Style["display"] = "block";
            lblMessage.Text = message;
        }
    }
}
