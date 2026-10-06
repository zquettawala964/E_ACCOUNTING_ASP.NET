using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class SignUp : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void btnSignUp_Click(object sender, EventArgs e)
        {
            string name = txtName.Text.Trim();
            string email = txtEmail.Text.Trim();
            string password = txtPassword.Text;
            string confirmPassword = txtConfirmPassword.Text;

            if (string.IsNullOrWhiteSpace(name) ||
                string.IsNullOrWhiteSpace(email) ||
                string.IsNullOrWhiteSpace(password))
            {
                lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblMessage.Text = "Please fill in all required fields.";
                return;
            }

            if (password != confirmPassword)
            {
                lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblMessage.Text = "Passwords do not match.";
                return;
            }

            try
            {
                string checkQuery = "SELECT COUNT(*) FROM dbo.users WHERE email = @Email";
                SqlParameter pEmail = new SqlParameter("@Email", SqlDbType.NVarChar, 190) { Value = email };
                object existingCount = DatabaseConnection.ExecuteScalar(checkQuery, pEmail);

                if (existingCount != null && Convert.ToInt32(existingCount) > 0)
                {
                    lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                    lblMessage.Text = "This email is already registered. Please log in.";
                    return;
                }

                string passwordHash = DatabaseConnection.HashPassword(password);

                using (SqlConnection con = DatabaseConnection.GetConnection())
                {
                    using (SqlTransaction tran = con.BeginTransaction())
                    {
                        try
                        {
                            string insertUser = @"INSERT INTO dbo.users (full_name, email, password_hash, user_type, account_status, is_email_verified)
                                                  VALUES (@FullName, @Email, @PasswordHash, 'CA', 'ACTIVE', 1);
                                                  SELECT SCOPE_IDENTITY();";
                            SqlCommand cmd = new SqlCommand(insertUser, con, tran);
                            cmd.Parameters.AddWithValue("@FullName", name);
                            cmd.Parameters.AddWithValue("@Email", email);
                            cmd.Parameters.AddWithValue("@PasswordHash", passwordHash);
                            object newId = cmd.ExecuteScalar();
                            long userId = Convert.ToInt64(newId);

                            // Create CA profile
                            string insertProfile = "INSERT INTO dbo.ca_profiles (user_id) VALUES (@UserId);";
                            SqlCommand cmdProf = new SqlCommand(insertProfile, con, tran);
                            cmdProf.Parameters.AddWithValue("@UserId", userId);
                            cmdProf.ExecuteNonQuery();

                            // Create notification settings
                            string insertNotif = "INSERT INTO dbo.notification_settings (user_id) VALUES (@UserId);";
                            SqlCommand cmdNotif = new SqlCommand(insertNotif, con, tran);
                            cmdNotif.Parameters.AddWithValue("@UserId", userId);
                            cmdNotif.ExecuteNonQuery();

                            tran.Commit();

                            Session["UserEmail"] = email;
                            Session["UserName"] = name;

                            Response.Redirect("Login.aspx?registered=1", false);
                            Context.ApplicationInstance.CompleteRequest();
                        }
                        catch (Exception ex)
                        {
                            tran.Rollback();
                            lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                            lblMessage.Text = "Registration error: " + ex.Message;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblMessage.Text = "Database connection error: " + ex.Message;
            }
        }
    }
}
