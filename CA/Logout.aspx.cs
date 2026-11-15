using System;
using System.Web;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class Logout : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                Session.Clear();
                Session.Abandon();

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
