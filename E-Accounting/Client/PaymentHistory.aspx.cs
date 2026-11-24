using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class PaymentHistory : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Request.QueryString["paid"] == "true")
            {
                phSuccessBanner.Visible = true;
                litTxnId.Text = Request.QueryString["txn"] ?? "";
            }

            if (!IsPostBack)
            {
                LoadPaymentHistory();
            }
        }

        private long ResolveUserId()
        {
            if (Session["UserId"] != null && long.TryParse(Session["UserId"].ToString(), out long uid))
            {
                return uid;
            }
            if (Session["user_id"] != null && long.TryParse(Session["user_id"].ToString(), out long uid2))
            {
                return uid2;
            }

            try
            {
                object obj = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CLIENT' ORDER BY user_id ASC");
                if (obj != null && long.TryParse(obj.ToString(), out long dbUid))
                {
                    Session["UserId"] = dbUid;
                    return dbUid;
                }
            }
            catch { }

            return 1;
        }

        private void LoadPaymentHistory()
        {
            try
            {
                long clientUserId = ResolveUserId();

                string query = @"SELECT 
                                    payment_id AS PaymentId,
                                    payment_number AS PaymentNumber,
                                    ISNULL(transaction_id, 'N/A') AS TransactionId,
                                    payment_method AS PaymentMethod,
                                    total_amount AS TotalAmount,
                                    payment_status AS PaymentStatus,
                                    ISNULL(payment_date, created_at) AS PaymentDate,
                                    ISNULL(remarks, 'Compliance Service') AS Remarks
                                 FROM dbo.payments
                                 WHERE client_user_id = @clientId AND payment_status = 'COMPLETED'
                                 ORDER BY ISNULL(payment_date, created_at) DESC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(query, new SqlParameter("@clientId", clientUserId));

                if (dt.Rows.Count > 0)
                {
                    rptPaymentHistory.DataSource = dt;
                    rptPaymentHistory.DataBind();
                    rptPaymentHistory.Visible = true;
                    pnlNoPaymentsInDb.Visible = false;
                }
                else
                {
                    rptPaymentHistory.Visible = false;
                    pnlNoPaymentsInDb.Visible = true;
                }
            }
            catch (Exception)
            {
                // Silently handle
            }
        }
    }
}
