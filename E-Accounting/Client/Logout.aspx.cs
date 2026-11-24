using System;
using System.Web;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class Logout : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            try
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

                if (Request.Cookies["EAccounting_Client_Session"] != null)
                {
                    HttpCookie c = new HttpCookie("EAccounting_Client_Session", string.Empty)
                    {
                        Expires = DateTime.Now.AddDays(-5),
                        Path = "/"
                    };
                    Response.Cookies.Set(c);
                }

                if (Request.Cookies["ASP.NET_SessionId"] != null)
                {
                    Response.Cookies["ASP.NET_SessionId"].Value = string.Empty;
                    Response.Cookies["ASP.NET_SessionId"].Expires = DateTime.Now.AddMonths(-20);
                }
            }
            catch
            {
                // Ignore any error during session cleanup
            }

            Response.Redirect("Login.aspx?action=logout", false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
