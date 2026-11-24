using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class ChangePassword : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                PasswordMessage.Visible = false;
            }
        }

        private int ResolveCaId()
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

        protected void UpdatePasswordButton_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
                return;

            string current = CurrentPassword.Text.Trim();
            string newPwd = NewPassword.Text.Trim();
            string confirm = ConfirmPassword.Text.Trim();

            if (string.IsNullOrWhiteSpace(current) || string.IsNullOrWhiteSpace(newPwd))
            {
                ShowMessage("Please fill in all password fields.", false);
                return;
            }

            if (newPwd.Length < 8)
            {
                ShowMessage("Use at least 8 characters for the new password.", false);
                return;
            }

            if (newPwd != confirm)
            {
                ShowMessage("The new password and confirmation do not match.", false);
                return;
            }

            if (current == newPwd)
            {
                ShowMessage("New password cannot be the same as your current password.", false);
                return;
            }

            int caId = ResolveCaId();

            try
            {
                string sqlFetch = "SELECT password_hash FROM dbo.users WHERE user_id = @uid";
                object hashObj = DatabaseConnection.ExecuteScalar(sqlFetch, new SqlParameter("@uid", caId));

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
                    new SqlParameter("@uid", SqlDbType.BigInt) { Value = caId }
                };

                int rows = DatabaseConnection.ExecuteNonQuery(sqlUpdate, parameters);
                if (rows > 0)
                {
                    CurrentPassword.Text = string.Empty;
                    NewPassword.Text = string.Empty;
                    ConfirmPassword.Text = string.Empty;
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
            PasswordMessage.Text = message;
            PasswordMessage.Visible = true;
            if (isSuccess)
            {
                PasswordMessage.ForeColor = ColorTranslator.FromHtml("#027A48");
                PasswordMessage.Style["background"] = "#ECFDF3";
                PasswordMessage.Style["border"] = "1px solid #A6F4C5";
                PasswordMessage.Style["padding"] = "8px 12px";
                PasswordMessage.Style["border-radius"] = "4px";
                PasswordMessage.Style["display"] = "block";
                PasswordMessage.Style["margin-bottom"] = "12px";
            }
            else
            {
                PasswordMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                PasswordMessage.Style["background"] = "#FEF3F2";
                PasswordMessage.Style["border"] = "1px solid #FECDCA";
                PasswordMessage.Style["padding"] = "8px 12px";
                PasswordMessage.Style["border-radius"] = "4px";
                PasswordMessage.Style["display"] = "block";
                PasswordMessage.Style["margin-bottom"] = "12px";
            }
        }
    }
}
