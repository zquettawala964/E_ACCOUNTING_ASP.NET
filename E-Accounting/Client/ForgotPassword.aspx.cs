using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class ForgotPassword : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void btnSendLink_Click(object sender, EventArgs e)
        {
            string email = txtEmail.Text.Trim();

            if (string.IsNullOrEmpty(email))
            {
                lblForgotMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblForgotMessage.Text = "Please enter your email address.";
                return;
            }

            try
            {
                // Check if user exists in database
                string queryUser = "SELECT user_id, email, full_name FROM dbo.users WHERE email = @email AND user_type = 'CLIENT'";
                SqlParameter[] userParams = { new SqlParameter("@email", SqlDbType.VarChar, 100) { Value = email } };
                DataTable dt = DatabaseConnection.ExecuteDataTable(queryUser, userParams);

                if (dt.Rows.Count == 0)
                {
                    lblForgotMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                    lblForgotMessage.Text = "No client account found with this email address.";
                    return;
                }

                int userId = Convert.ToInt32(dt.Rows[0]["user_id"]);

                // Generate 6-digit OTP
                Random rnd = new Random();
                string otp = rnd.Next(100000, 999999).ToString();
                string otpHash = DatabaseConnection.HashPassword(otp);

                // Insert OTP into dbo.verification_codes table
                string insertOtpSql = @"INSERT INTO dbo.verification_codes (user_id, code_hash, purpose, expires_at, attempts, created_at) 
                                        VALUES (@userId, @codeHash, 'PASSWORD_RESET', DATEADD(MINUTE, 15, GETDATE()), 0, GETDATE())";
                SqlParameter[] otpParams = {
                    new SqlParameter("@userId", SqlDbType.Int) { Value = userId },
                    new SqlParameter("@codeHash", SqlDbType.VarChar, 255) { Value = otpHash }
                };
                DatabaseConnection.ExecuteNonQuery(insertOtpSql, otpParams);

                // Store in Session for verification flow
                Session["ResetEmail"] = email;
                Session["ResetUserId"] = userId;
                Session["ResetOtp"] = otp;
                Session["ResetOtpExpiry"] = DateTime.Now.AddMinutes(15);
                Session["OtpVerified"] = false;

                // Send email
                string userName = dt.Rows[0]["full_name"] != DBNull.Value ? dt.Rows[0]["full_name"].ToString() : "Client";
                bool emailSent = DatabaseConnection.SendOtpEmail(email, otp, userName);

                Response.Redirect("Verification.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception ex)
            {
                lblForgotMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblForgotMessage.Text = "An error occurred: " + ex.Message;
            }
        }
    }
}
