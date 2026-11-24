using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace E_Accounting.CA
{
    public partial class PaymentCompleted : System.Web.UI.Page
    {
        public int SelectedClientId { get; set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Request.QueryString["client"] != null && int.TryParse(Request.QueryString["client"], out int cid))
            {
                SelectedClientId = cid;
            }

            if (!IsPostBack)
            {
                LoadClientFilter();
                if (SelectedClientId > 0)
                {
                    ddlClientFilter.SelectedValue = SelectedClientId.ToString();
                }
                LoadCompletedPayments();
            }
        }

        private void LoadClientFilter()
        {
            try
            {
                string query = @"SELECT u.user_id, 
                                        ISNULL(NULLIF(cp.business_name, ''), u.full_name) + ' (' + u.email + ')' AS display_name
                                 FROM dbo.users u
                                 LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                                 WHERE u.user_type = 'CLIENT'
                                 ORDER BY display_name ASC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(query);

                ddlClientFilter.Items.Clear();
                ddlClientFilter.Items.Add(new ListItem("All Clients", "0"));

                foreach (DataRow row in dt.Rows)
                {
                    ddlClientFilter.Items.Add(new ListItem(row["display_name"].ToString(), row["user_id"].ToString()));
                }
            }
            catch (Exception)
            {
                // Silently handle
            }
        }

        private void LoadCompletedPayments()
        {
            try
            {
                int filterClientId = 0;
                int.TryParse(ddlClientFilter.SelectedValue, out filterClientId);
                SelectedClientId = filterClientId;

                string clientFilterClause = "";
                SqlParameter[] statParams;
                SqlParameter[] listParams;

                if (filterClientId > 0)
                {
                    clientFilterClause = " AND p.client_user_id = @clientId";
                    statParams = new SqlParameter[] { new SqlParameter("@clientId", filterClientId) };
                    listParams = new SqlParameter[] { new SqlParameter("@clientId", filterClientId) };

                    DataTable dtClient = DatabaseConnection.ExecuteDataTable(
                        @"SELECT u.full_name, u.email, cp.business_name 
                          FROM dbo.users u 
                          LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id 
                          WHERE u.user_id = @clientId",
                        new SqlParameter("@clientId", filterClientId));

                    if (dtClient.Rows.Count > 0)
                    {
                        pnlClientDetails.Visible = true;
                        string bName = dtClient.Rows[0]["business_name"]?.ToString();
                        string fName = dtClient.Rows[0]["full_name"]?.ToString();
                        litSelectedClientName.Text = !string.IsNullOrWhiteSpace(bName) ? bName + " (" + fName + ")" : fName;
                        litSelectedClientEmail.Text = dtClient.Rows[0]["email"]?.ToString();
                    }
                }
                else
                {
                    statParams = new SqlParameter[0];
                    listParams = new SqlParameter[0];
                    pnlClientDetails.Visible = false;
                }

                // Query Stats
                string statsQuery = $@"SELECT 
                                        ISNULL(SUM(CASE WHEN p.payment_status = 'COMPLETED' THEN p.total_amount ELSE 0 END), 0) AS total_completed,
                                        ISNULL(SUM(CASE WHEN p.payment_status = 'PENDING' THEN p.total_amount ELSE 0 END), 0) AS total_due,
                                        ISNULL(COUNT(CASE WHEN p.payment_status = 'COMPLETED' THEN 1 END), 0) AS completed_count
                                       FROM dbo.payments p
                                       WHERE 1=1 {clientFilterClause}";

                DataTable dtStats = DatabaseConnection.ExecuteDataTable(statsQuery, statParams);
                if (dtStats.Rows.Count > 0)
                {
                    decimal totalCompleted = Convert.ToDecimal(dtStats.Rows[0]["total_completed"]);
                    decimal totalDue = Convert.ToDecimal(dtStats.Rows[0]["total_due"]);
                    int completedCount = Convert.ToInt32(dtStats.Rows[0]["completed_count"]);

                    litTotalCompleted.Text = "₹" + totalCompleted.ToString("N2");
                    litTotalDue.Text = "₹" + totalDue.ToString("N2");
                    litCompletedCount.Text = completedCount.ToString();
                }

                // Query Completed List
                string completedQuery = $@"SELECT 
                                            p.payment_id AS PaymentId,
                                            p.payment_number AS PaymentNumber,
                                            p.total_amount AS TotalAmount,
                                            p.payment_method AS PaymentMethod,
                                            ISNULL(p.transaction_id, 'N/A') AS TransactionId,
                                            ISNULL(p.payment_date, p.created_at) AS PaymentDate,
                                            ISNULL(p.remarks, 'Accounting Service') AS Remarks,
                                            ISNULL(NULLIF(cp.business_name, ''), u.full_name) AS ClientName,
                                            ISNULL(cp.business_type, 'CLIENT') AS BusinessType
                                          FROM dbo.payments p
                                          INNER JOIN dbo.users u ON p.client_user_id = u.user_id
                                          LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                                          WHERE p.payment_status = 'COMPLETED' {clientFilterClause}
                                          ORDER BY ISNULL(p.payment_date, p.created_at) DESC";

                DataTable dtCompleted = DatabaseConnection.ExecuteDataTable(completedQuery, listParams);

                if (dtCompleted.Rows.Count > 0)
                {
                    rptCompletedPayments.DataSource = dtCompleted;
                    rptCompletedPayments.DataBind();
                    rptCompletedPayments.Visible = true;
                    pnlNoCompleted.Visible = false;
                }
                else
                {
                    rptCompletedPayments.Visible = false;
                    pnlNoCompleted.Visible = true;
                }
            }
            catch (Exception)
            {
                // Silently handle
            }
        }

        protected void ddlClientFilter_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadCompletedPayments();
        }
    }
}
