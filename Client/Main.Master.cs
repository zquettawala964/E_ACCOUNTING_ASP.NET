using System;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class Main : MasterPage
    {
        protected void Page_Init(object sender, EventArgs e)
        {
            EnsureAuthenticatedSession();
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            EnsureAuthenticatedSession();
            UpdateNotificationBadge();
        }

        protected void Page_PreRender(object sender, EventArgs e)
        {
            UpdateNotificationBadge();
        }

        private void UpdateNotificationBadge()
        {
            litNotifBadge.Text = "";
        }

        private void EnsureAuthenticatedSession()
        {
            // 1. If session is already active, user is authenticated
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int existingUid) && existingUid > 0)
            {
                return;
            }

            // 2. Try to restore session from persistent auth cookie on page refresh or AppPool recycle
            HttpCookie authCookie = Request.Cookies["EAccounting_Client_User"];
            if (authCookie != null && int.TryParse(authCookie.Value, out int savedUserId) && savedUserId > 0)
            {
                try
                {
                    string query = @"SELECT user_id, full_name, email, user_type, account_status 
                                     FROM dbo.users 
                                     WHERE user_id = @UserId";

                    DataTable dt = DatabaseConnection.ExecuteDataTable(query, new SqlParameter("@UserId", savedUserId));
                    if (dt != null && dt.Rows.Count > 0)
                    {
                        DataRow row = dt.Rows[0];
                        string status = row["account_status"]?.ToString() ?? "";
                        if (!status.Equals("SUSPENDED", StringComparison.OrdinalIgnoreCase) &&
                            !status.Equals("INACTIVE", StringComparison.OrdinalIgnoreCase))
                        {
                            // Seamlessly restore session state
                            Session["UserId"] = savedUserId;
                            Session["ClientId"] = savedUserId;
                            Session["UserEmail"] = row["email"].ToString();
                            Session["UserName"] = row["full_name"].ToString();
                            Session["UserFullName"] = row["full_name"].ToString();
                            Session["UserType"] = row["user_type"].ToString();
                            Session["UserRole"] = row["user_type"].ToString();

                            // Slide cookie expiration
                            authCookie.Expires = DateTime.Now.AddDays(30);
                            authCookie.Path = "/Client";
                            Response.Cookies.Set(authCookie);
                            return;
                        }
                    }
                }
                catch
                {
                    // Fail gracefully to login redirect below if database lookup encounters an error
                }
            }

            // 3. If session could not be established on an initial GET request, redirect to Login
            if (!IsPostBack)
            {
                string rawUrl = Request.RawUrl;
                string loginUrl = "~/Client/Login.aspx";
                if (!string.IsNullOrEmpty(rawUrl) && !rawUrl.Contains("Login.aspx") && !rawUrl.Contains("Logout.aspx"))
                {
                    loginUrl += "?ReturnUrl=" + HttpUtility.UrlEncode(rawUrl);
                }
                Response.Redirect(loginUrl, false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }
    }
}
