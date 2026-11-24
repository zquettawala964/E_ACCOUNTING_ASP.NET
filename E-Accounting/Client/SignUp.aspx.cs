using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class SignUp : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void btnSignUp_Click(object sender, EventArgs e)
        {
            string fullName = txtFullName.Text.Trim();
            string email = txtEmail.Text.Trim();
            string password = txtPassword.Text;
            string confirmPassword = txtConfirmPassword.Text;

            if (string.IsNullOrWhiteSpace(fullName) ||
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
                // Check if user already exists
                string checkQuery = "SELECT COUNT(*) FROM dbo.users WHERE email = @Email";
                SqlParameter pEmail = new SqlParameter("@Email", SqlDbType.NVarChar, 190) { Value = email };
                object existingCount = DatabaseConnection.ExecuteScalar(checkQuery, pEmail);

                if (existingCount != null && Convert.ToInt32(existingCount) > 0)
                {
                    lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                    lblMessage.Text = "This email is already registered. Please log in.";
                    return;
                }

                // Hash password using SHA-256
                string passwordHash = DatabaseConnection.HashPassword(password);

                // Insert into users table and initialize client profile using global DatabaseConnection
                using (SqlConnection con = DatabaseConnection.GetConnection())
                {
                    using (SqlTransaction tran = con.BeginTransaction())
                    {
                        try
                        {
                            string insertUser = @"INSERT INTO dbo.users (full_name, email, password_hash, user_type, account_status, is_email_verified)
                                                  VALUES (@FullName, @Email, @PasswordHash, 'CLIENT', 'ACTIVE', 1);
                                                  SELECT SCOPE_IDENTITY();";
                            SqlCommand cmd = new SqlCommand(insertUser, con, tran);
                            cmd.Parameters.AddWithValue("@FullName", fullName);
                            cmd.Parameters.AddWithValue("@Email", email);
                            cmd.Parameters.AddWithValue("@PasswordHash", passwordHash);
                            object newId = cmd.ExecuteScalar();
                            long userId = Convert.ToInt64(newId);

                            // Create client profile entry
                            string insertProfile = "INSERT INTO dbo.client_profiles (user_id, contact_person) VALUES (@UserId, @ContactPerson);";
                            SqlCommand cmdProf = new SqlCommand(insertProfile, con, tran);
                            cmdProf.Parameters.AddWithValue("@UserId", userId);
                            cmdProf.Parameters.AddWithValue("@ContactPerson", fullName);
                            cmdProf.ExecuteNonQuery();

                            // Create default notification settings
                            string insertNotif = "INSERT INTO dbo.notification_settings (user_id) VALUES (@UserId);";
                            SqlCommand cmdNotif = new SqlCommand(insertNotif, con, tran);
                            cmdNotif.Parameters.AddWithValue("@UserId", userId);
                            cmdNotif.ExecuteNonQuery();

                            tran.Commit();

                            // Store registered email in Session so Login page can pre-fill it
                            Session["UserEmail"] = email;
                            Session["UserName"] = fullName;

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
