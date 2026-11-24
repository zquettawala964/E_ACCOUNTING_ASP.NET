using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class Verification : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["ResetEmail"] == null)
                {
                    Response.Redirect("ForgotPassword.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }
            }
        }

        protected void btnVerify_Click(object sender, EventArgs e)
        {
            string otp = (txtOtp1.Text + txtOtp2.Text + txtOtp3.Text + txtOtp4.Text + txtOtp5.Text + txtOtp6.Text).Trim();

            if (otp.Length != 6)
            {
                lblVerifyMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblVerifyMessage.Text = "Please enter all 6 digits of the verification code.";
                return;
            }

            if (Session["ResetEmail"] == null)
            {
                Response.Redirect("ForgotPassword.aspx");
                return;
            }

            int userId = Session["ResetUserId"] != null ? Convert.ToInt32(Session["ResetUserId"]) : 0;
            string sessionOtp = Session["ResetOtp"] != null ? Session["ResetOtp"].ToString() : null;
            DateTime? expiry = Session["ResetOtpExpiry"] as DateTime?;

            bool isValid = false;

            // 1. Session verification check
            if (sessionOtp != null && sessionOtp == otp && expiry.HasValue && expiry.Value > DateTime.Now)
            {
                isValid = true;
            }

            // 2. Database verification check
            if (userId > 0)
            {
                try
                {
                    string otpHash = DatabaseConnection.HashPassword(otp);
                    string checkSql = @"SELECT TOP 1 verification_id FROM dbo.verification_codes 
                                        WHERE user_id = @userId AND purpose = 'PASSWORD_RESET' 
                                        AND verified_at IS NULL AND expires_at > GETDATE() 
                                        AND code_hash = @codeHash
                                        ORDER BY verification_id DESC";
                    SqlParameter[] checkParams = {
                        new SqlParameter("@userId", SqlDbType.Int) { Value = userId },
                        new SqlParameter("@codeHash", SqlDbType.VarChar, 255) { Value = otpHash }
                    };

                    object result = DatabaseConnection.ExecuteScalar(checkSql, checkParams);
                    if (result != null && result != DBNull.Value)
                    {
                        isValid = true;
                        int verId = Convert.ToInt32(result);
                        string markSql = "UPDATE dbo.verification_codes SET verified_at = GETDATE() WHERE verification_id = @id";
                        DatabaseConnection.ExecuteNonQuery(markSql, new SqlParameter[] {
                            new SqlParameter("@id", SqlDbType.Int) { Value = verId }
                        });
                    }
                }
                catch
                {
                    // Fall back to session check
                }
            }

            if (isValid)
            {
                Session["OtpVerified"] = true;
                Response.Redirect("ResetPassword.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            else
            {
                lblVerifyMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblVerifyMessage.Text = "Invalid or expired verification code. Please try again.";
            }
        }

        protected void btnResend_Click(object sender, EventArgs e)
        {
            if (Session["ResetEmail"] == null)
            {
                Response.Redirect("ForgotPassword.aspx");
                return;
            }

            try
            {
                string email = Session["ResetEmail"].ToString();
                int userId = Session["ResetUserId"] != null ? Convert.ToInt32(Session["ResetUserId"]) : 0;

                Random rnd = new Random();
                string newOtp = rnd.Next(100000, 999999).ToString();
                string newOtpHash = DatabaseConnection.HashPassword(newOtp);

                if (userId > 0)
                {
                    string insertOtpSql = @"INSERT INTO dbo.verification_codes (user_id, code_hash, purpose, expires_at, attempts, created_at) 
                                            VALUES (@userId, @codeHash, 'PASSWORD_RESET', DATEADD(MINUTE, 15, GETDATE()), 0, GETDATE())";
                    SqlParameter[] otpParams = {
                        new SqlParameter("@userId", SqlDbType.Int) { Value = userId },
                        new SqlParameter("@codeHash", SqlDbType.VarChar, 255) { Value = newOtpHash }
                    };
                    DatabaseConnection.ExecuteNonQuery(insertOtpSql, otpParams);
                }

                Session["ResetOtp"] = newOtp;
                Session["ResetOtpExpiry"] = DateTime.Now.AddMinutes(15);
                Session["OtpVerified"] = false;

                bool emailSent = DatabaseConnection.SendOtpEmail(email, newOtp, "Client");
                lblVerifyMessage.ForeColor = ColorTranslator.FromHtml("#027A48");
                lblVerifyMessage.Text = "A verification code has been sent to your email.";

                txtOtp1.Text = "";
                txtOtp2.Text = "";
                txtOtp3.Text = "";
                txtOtp4.Text = "";
                txtOtp5.Text = "";
                txtOtp6.Text = "";
            }
            catch (Exception ex)
            {
                lblVerifyMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblVerifyMessage.Text = "Error resending code: " + ex.Message;
            }
        }
    }
}
