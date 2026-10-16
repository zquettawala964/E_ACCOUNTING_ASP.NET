using System;
using System.Data;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class Documents : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadClients();
            }
        }

        private void LoadClients()
        {
            try
            {
                string sql = @"
                    SELECT u.user_id, u.full_name, u.email,
                           ISNULL(cp.business_name, u.full_name) AS business_name,
                           ISNULL(cp.business_type, 'CLIENT') AS business_type,
                           (SELECT COUNT(*) FROM dbo.documents d 
                            WHERE d.client_user_id = u.user_id 
                              AND d.document_source = 'CLIENT_UPLOAD' 
                              AND d.document_status = 'UNDER_REVIEW') AS pending_doc_count
                    FROM dbo.users u
                    LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                    WHERE u.user_type = 'CLIENT'
                    ORDER BY business_name ASC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);
                if (dt != null && dt.Rows.Count > 0)
                {
                    rptClients.DataSource = dt;
                    rptClients.DataBind();
                    rptClients.Visible = true;
                    pnlNoClients.Visible = false;
                }
                else
                {
                    rptClients.Visible = false;
                    pnlNoClients.Visible = true;
                }
            }
            catch (Exception)
            {
                rptClients.Visible = false;
                pnlNoClients.Visible = true;
            }
        }
    }
}
