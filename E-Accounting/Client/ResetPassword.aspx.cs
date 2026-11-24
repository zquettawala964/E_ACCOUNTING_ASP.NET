using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class ResetPassword : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["OtpVerified"] == null || !(bool)Session["OtpVerified"] || Session["ResetEmail"] == null)
                {
                    Response.Redirect("ForgotPassword.aspx");
                    return;
                }
            }
        }

        protected void btnResetPassword_Click(object sender, EventArgs e)
        {
            Page.Validate("ResetGroup");
            if (!Page.IsValid)
            {
                lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblMessage.Text = "Please correct the highlighted errors.";
                return;
            }

            string newPass = txtNewPassword.Text;
            string confirmPass = txtConfirmPassword.Text;

            if (string.IsNullOrWhiteSpace(newPass))
            {
                lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblMessage.Text = "Please enter a new password.";
                return;
            }

            if (newPass != confirmPass)
            {
                lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblMessage.Text = "Passwords do not match.";
                return;
            }

            if (Session["ResetEmail"] == null)
            {
                Response.Redirect("ForgotPassword.aspx");
                return;
            }

            string email = Session["ResetEmail"].ToString();

            try
            {
                string newHash = DatabaseConnection.HashPassword(newPass);
                string updateSql = "UPDATE dbo.users SET password_hash = @PasswordHash, updated_at = SYSDATETIME() WHERE email = @Email";
                SqlParameter[] parameters = {
                    new SqlParameter("@PasswordHash", newHash),
                    new SqlParameter("@Email", email)
                };

                int rows = DatabaseConnection.ExecuteNonQuery(updateSql, parameters);
                if (rows > 0)
                {
                    Session.Remove("ResetOtp");
                    Session.Remove("OtpVerified");
                    Session.Remove("ResetOtpExpiry");

                    Response.Redirect("Login.aspx?reset=1", false);
                    Context.ApplicationInstance.CompleteRequest();
                }
                else
                {
                    lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                    lblMessage.Text = "Account not found. Please try again.";
                }
            }
            catch (Exception ex)
            {
                lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblMessage.Text = "Error resetting password: " + ex.Message;
            }
        }
    }
}
