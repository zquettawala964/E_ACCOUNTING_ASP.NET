using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class Login : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Handle logout query
                if (Request.QueryString["action"] == "logout")
                {
                    Session.Clear();
                    Session.Abandon();

                    if (Request.Cookies["EAccounting_Client_User"] != null)
                    {
                        HttpCookie c = new HttpCookie("EAccounting_Client_User", string.Empty)
                        {
                            Expires = DateTime.Now.AddDays(-5),
                            Path = "/Client"
                        };
                        Response.Cookies.Set(c);
                    }

                    lblMessage.ForeColor = ColorTranslator.FromHtml("#027A48");
                    lblMessage.Text = "You have been successfully logged out.";
                }
                else if (Request.QueryString["registered"] == "1")
                {
                    lblMessage.ForeColor = ColorTranslator.FromHtml("#027A48");
                    lblMessage.Text = "Registration successful! Please log in.";
                    if (Session["UserEmail"] != null)
                    {
                        txtEmail.Text = Session["UserEmail"].ToString();
                    }
                }
                else if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int existingUid) && existingUid > 0)
                {
                    string existingUserType = Session["UserType"]?.ToString() ?? Session["UserRole"]?.ToString() ?? "";
                    if (existingUserType.Equals("CLIENT", StringComparison.OrdinalIgnoreCase))
                    {
                        string returnUrl = Request.QueryString["ReturnUrl"];
                        if (!string.IsNullOrWhiteSpace(returnUrl) && !returnUrl.Contains("://") && !returnUrl.StartsWith("//") && returnUrl.IndexOf("/CA/", StringComparison.OrdinalIgnoreCase) < 0)
                        {
                            Response.Redirect(returnUrl, false);
                        }
                        else
                        {
                            Response.Redirect("~/Client/Home.aspx", false);
                        }
                        Context.ApplicationInstance.CompleteRequest();
                        return;
                    }
                }
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            string email = txtEmail.Text.Trim();
            string password = txtPassword.Text;

            if (string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(password))
            {
                lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblMessage.Text = "Please enter both email and password.";
                return;
            }

            try
            {
                string query = "SELECT user_id, full_name, email, password_hash, user_type, account_status FROM dbo.users WHERE email = @Email";
                SqlParameter[] parameters = {
                    new SqlParameter("@Email", SqlDbType.NVarChar, 190) { Value = email }
                };

                DataTable dt = DatabaseConnection.ExecuteDataTable(query, parameters);

                if (dt.Rows.Count > 0)
                {
                    DataRow row = dt.Rows[0];
                    string storedHash = row["password_hash"].ToString();
                    string userType = row["user_type"].ToString();
                    string accountStatus = row["account_status"].ToString();

                    if (DatabaseConnection.VerifyPassword(password, storedHash))
                    {
                        if (accountStatus.Equals("SUSPENDED", StringComparison.OrdinalIgnoreCase) ||
                            accountStatus.Equals("INACTIVE", StringComparison.OrdinalIgnoreCase))
                        {
                            lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                            lblMessage.Text = "Your account is " + accountStatus.ToLower() + ". Please contact support.";
                            return;
                        }

                        int userId = Convert.ToInt32(row["user_id"]);
                        string updateLogin = "UPDATE dbo.users SET last_login_at = SYSDATETIME() WHERE user_id = @UserId";
                        DatabaseConnection.ExecuteNonQuery(updateLogin, new SqlParameter("@UserId", userId));

                        Session.Clear();
                        Session["UserId"] = userId;
                        Session["ClientId"] = userId;
                        Session["UserEmail"] = email;
                        Session["UserName"] = row["full_name"].ToString();
                        Session["UserFullName"] = row["full_name"].ToString();
                        Session["UserType"] = userType;
                        Session["UserRole"] = userType;

                        // Persist login cookie so page refreshes and browser restarts maintain authentication
                        HttpCookie authCookie = new HttpCookie("EAccounting_Client_User", userId.ToString())
                        {
                            Expires = DateTime.Now.AddDays(30),
                            HttpOnly = true,
                            Path = "/Client"
                        };
                        Response.Cookies.Set(authCookie);

                        string returnUrl = Request.QueryString["ReturnUrl"];
                        if (!string.IsNullOrWhiteSpace(returnUrl) && !returnUrl.Contains("://") && !returnUrl.StartsWith("//") && returnUrl.IndexOf("/CA/", StringComparison.OrdinalIgnoreCase) < 0)
                        {
                            Response.Redirect(returnUrl, false);
                        }
                        else if (userType == "CA")
                        {
                            Response.Redirect("~/CA/Dashboard.aspx", false);
                        }
                        else
                        {
                            Response.Redirect("~/Client/Home.aspx", false);
                        }
                        Context.ApplicationInstance.CompleteRequest();
                    }
                    else
                    {
                        lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                        lblMessage.Text = "Invalid email or password.";
                    }
                }
                else
                {
                    lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                    lblMessage.Text = "Invalid email or password.";
                }
            }
            catch (Exception ex)
            {
                lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblMessage.Text = "Login error: " + ex.Message;
            }
        }
    }
}
