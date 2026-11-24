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
            try
            {
                long clientUserId = 0;
                if (Session["UserId"] != null && long.TryParse(Session["UserId"].ToString(), out long sId))
                {
                    string uType = Session["UserType"]?.ToString() ?? "";
                    if (uType.Equals("CLIENT", StringComparison.OrdinalIgnoreCase))
                    {
                        clientUserId = sId;
                    }
                }

                if (clientUserId <= 0 && Request.Cookies["EAccounting_Client_User"] != null && long.TryParse(Request.Cookies["EAccounting_Client_User"].Value, out long cId))
                {
                    clientUserId = cId;
                }

                if (clientUserId <= 0)
                {
                    object firstC = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CLIENT' ORDER BY user_id ASC");
                    if (firstC != null && firstC != DBNull.Value) clientUserId = Convert.ToInt64(firstC);
                }

                if (clientUserId > 0)
                {
                    string unreadSql = @"
                        SELECT COUNT(*) 
                        FROM dbo.notification_recipients nr
                        JOIN dbo.notifications n ON nr.notification_id = n.notification_id
                        WHERE nr.user_id = @uid AND nr.read_at IS NULL AND n.notification_status = 'SENT'";

                    object countObj = DatabaseConnection.ExecuteScalar(unreadSql, new SqlParameter("@uid", clientUserId));
                    int unread = (countObj != null && countObj != DBNull.Value) ? Convert.ToInt32(countObj) : 0;

                    if (unread > 0)
                    {
                        litNotifBadge.Text = $"<span style='position:absolute; top:-4px; right:-6px; background:#EF4444; color:#FFFFFF; font-size:10px; font-weight:700; border-radius:10px; min-width:16px; height:16px; display:inline-flex; align-items:center; justify-content:center; padding:0 3px; line-height:1; border:1.5px solid #FFFFFF;'>{(unread > 9 ? "9+" : unread.ToString())}</span>";
                    }
                    else
                    {
                        litNotifBadge.Text = "";
                    }
                }
                else
                {
                    litNotifBadge.Text = "";
                }
            }
            catch
            {
                litNotifBadge.Text = "";
            }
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
