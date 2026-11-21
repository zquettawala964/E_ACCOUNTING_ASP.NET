using System;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class Settings : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null)
            {
                Response.Redirect("Login.aspx?ReturnUrl=Settings.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }
            Response.Redirect("EditProfile.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
