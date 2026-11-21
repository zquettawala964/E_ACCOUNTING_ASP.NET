using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class ChangePassword : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["UserId"] == null)
                {
                    Response.Redirect("Login.aspx?ReturnUrl=ChangePassword.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                lblPasswordMessage.Visible = false;
            }
        }

        private int ResolveClientId()
        {
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int uid) && uid > 0)
            {
                return uid;
            }
            return 0;
        }

        protected void btnUpdatePassword_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            string current = txtCurrentPassword.Text.Trim();
            string newPwd = txtNewPassword.Text.Trim();
            string confirmPwd = txtConfirmPassword.Text.Trim();

            if (string.IsNullOrEmpty(current) || string.IsNullOrEmpty(newPwd))
            {
                ShowMessage("Please enter all required password fields.", false);
                return;
            }

            if (newPwd.Length < 8)
            {
                ShowMessage("New password must be at least 8 characters long.", false);
                return;
            }

            if (newPwd != confirmPwd)
            {
                ShowMessage("The new password and confirmation do not match.", false);
                return;
            }

            if (current == newPwd)
            {
                ShowMessage("Your new password cannot be the same as your current password.", false);
                return;
            }

            int clientId = ResolveClientId();

            try
            {
                // Fetch stored password hash
                string sqlFetch = "SELECT password_hash FROM dbo.users WHERE user_id = @uid";
                object hashObj = DatabaseConnection.ExecuteScalar(sqlFetch, new SqlParameter("@uid", clientId));

                if (hashObj == null || hashObj == DBNull.Value)
                {
                    ShowMessage("User account not found. Please log in again.", false);
                    return;
                }

                string storedHash = hashObj.ToString();

                // Verify current password
                bool isValid = DatabaseConnection.VerifyPassword(current, storedHash);
                if (!isValid)
                {
                    ShowMessage("The current password you entered is incorrect.", false);
                    return;
                }

                // Hash new password and update in database
                string newHash = DatabaseConnection.HashPassword(newPwd);
                string sqlUpdate = "UPDATE dbo.users SET password_hash = @hash, updated_at = SYSDATETIME() WHERE user_id = @uid";
                SqlParameter[] parameters = new SqlParameter[]
                {
                    new SqlParameter("@hash", SqlDbType.NVarChar, 255) { Value = newHash },
                    new SqlParameter("@uid", SqlDbType.BigInt) { Value = clientId }
                };

                int rows = DatabaseConnection.ExecuteNonQuery(sqlUpdate, parameters);
                if (rows > 0)
                {
                    txtCurrentPassword.Text = string.Empty;
                    txtNewPassword.Text = string.Empty;
                    txtConfirmPassword.Text = string.Empty;
                    ShowMessage("Your password has been changed successfully in the database!", true);
                }
                else
                {
                    ShowMessage("Could not update password. Please try again.", false);
                }
            }
            catch (Exception ex)
            {
                ShowMessage("An error occurred while updating password: " + ex.Message, false);
            }
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            lblPasswordMessage.Text = message;
            lblPasswordMessage.Visible = true;
            if (isSuccess)
            {
                lblPasswordMessage.ForeColor = ColorTranslator.FromHtml("#027A48");
                lblPasswordMessage.Style["background"] = "#ECFDF3";
                lblPasswordMessage.Style["border"] = "1px solid #A6F4C5";
            }
            else
            {
                lblPasswordMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblPasswordMessage.Style["background"] = "#FEF3F2";
                lblPasswordMessage.Style["border"] = "1px solid #FECDCA";
            }
        }
    }
}
