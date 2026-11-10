using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class NewPayment : System.Web.UI.Page
    {
        public string RazorpayKeyId { get; set; } = "rzp_test_SbRVDzshCTWw7X";
        public string UserFullName { get; set; } = "Client User";
        public string UserEmail { get; set; } = "client@example.com";
        public string UserPhone { get; set; } = "9999999999";

        protected void Page_Load(object sender, EventArgs e)
        {
            string cfgKey = ConfigurationManager.AppSettings["RazorpayKeyId"];
            if (!string.IsNullOrEmpty(cfgKey))
            {
                RazorpayKeyId = cfgKey;
            }

            long clientUserId = ResolveUserId();
            LoadUserInfo(clientUserId);

            if (!IsPostBack)
            {
                LoadPendingInvoices(clientUserId);
            }
        }

        private long ResolveUserId()
        {
            if (Session["UserId"] != null && long.TryParse(Session["UserId"].ToString(), out long uid) && uid > 0)
            {
                object isClient = DatabaseConnection.ExecuteScalar(
                    "SELECT user_id FROM dbo.users WHERE user_id = @uid AND user_type = 'CLIENT'",
                    new SqlParameter("@uid", uid));
                if (isClient != null && isClient != DBNull.Value)
                {
                    return Convert.ToInt64(isClient);
                }
            }

            var authCookie = Request.Cookies["EAccounting_Client_User"];
            if (authCookie != null && long.TryParse(authCookie.Value, out long cookieUid) && cookieUid > 0)
            {
                object isClient = DatabaseConnection.ExecuteScalar(
                    "SELECT user_id FROM dbo.users WHERE user_id = @uid AND user_type = 'CLIENT'",
                    new SqlParameter("@uid", cookieUid));
                if (isClient != null && isClient != DBNull.Value)
                {
                    long validClientId = Convert.ToInt64(isClient);
                    Session["UserId"] = validClientId;
                    Session["UserType"] = "CLIENT";
                    return validClientId;
                }
            }

            return 0;
        }

        private void LoadUserInfo(long userId)
        {
            try
            {
                string query = "SELECT full_name, email, phone FROM dbo.users WHERE user_id = @uid";
                DataTable dt = DatabaseConnection.ExecuteDataTable(query, new SqlParameter("@uid", userId));
                if (dt.Rows.Count > 0)
                {
                    UserFullName = dt.Rows[0]["full_name"]?.ToString() ?? "Client";
                    UserEmail = dt.Rows[0]["email"]?.ToString() ?? "client@example.com";
                    UserPhone = dt.Rows[0]["phone"]?.ToString() ?? "9999999999";
                }
            }
            catch { }
        }

        private void LoadPendingInvoices(long clientUserId)
        {
            try
            {
                string query = @"SELECT 
                                    payment_id AS PaymentId,
                                    payment_number AS PaymentNumber,
                                    subtotal AS Subtotal,
                                    tax_amount AS TaxAmount,
                                    total_amount AS TotalAmount,
                                    ISNULL(remarks, 'Accounting Service') AS Remarks,
                                    created_at AS CreatedAt
                                 FROM dbo.payments
                                 WHERE client_user_id = @clientId AND payment_status = 'PENDING'
                                 ORDER BY payment_id DESC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(query, new SqlParameter("@clientId", clientUserId));

                if (dt.Rows.Count > 0)
                {
                    rptPendingInvoices.DataSource = dt;
                    rptPendingInvoices.DataBind();
                    phPendingInvoices.Visible = true;
                    phNoPendingInvoices.Visible = false;
                }
                else
                {
                    phPendingInvoices.Visible = false;
                    phNoPendingInvoices.Visible = true;
                }
            }
            catch (Exception ex)
            {
                phPaymentAlert.Visible = true;
                litPaymentError.Text = "Could not load pending invoices: " + ex.Message;
            }
        }

        protected void btnServerPaymentComplete_Click(object sender, EventArgs e)
        {
            try
            {
                string razorpayPaymentId = hfRazorpayPaymentId.Value?.Trim();
                string selectedPaymentIdsStr = hfSelectedPaymentIds.Value?.Trim();
                string totalAmountStr = hfTotalAmount.Value?.Trim();
                string remarks = hfRemarks.Value?.Trim();

                if (string.IsNullOrEmpty(razorpayPaymentId))
                {
                    phPaymentAlert.Visible = true;
                    litPaymentError.Text = "Invalid Razorpay payment response.";
                    return;
                }

                long clientUserId = ResolveUserId();

                // Case 1: Client paid existing PENDING invoice(s) created by CA
                if (!string.IsNullOrEmpty(selectedPaymentIdsStr))
                {
                    string[] pids = selectedPaymentIdsStr.Split(new char[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
                    foreach (string pid in pids)
                    {
                        if (long.TryParse(pid.Trim(), out long paymentId))
                        {
                            string updateQuery = @"UPDATE dbo.payments 
                                                   SET payment_status = 'COMPLETED',
                                                       transaction_id = @txnId,
                                                       payment_method = 'UPI',
                                                       payment_date = SYSDATETIME()
                                                   WHERE payment_id = @pid AND client_user_id = @clientId";

                            DatabaseConnection.ExecuteNonQuery(updateQuery,
                                new SqlParameter("@txnId", razorpayPaymentId),
                                new SqlParameter("@pid", paymentId),
                                new SqlParameter("@clientId", clientUserId));
                        }
                    }
                }

                // Case 2: Client paid for general service(s) (GST / ITR / Consultation) not linked to an existing pending invoice
                if (string.IsNullOrEmpty(selectedPaymentIdsStr))
                {
                    decimal.TryParse(totalAmountStr, out decimal totalAmount);
                    if (totalAmount <= 0) totalAmount = 149m;

                    decimal subtotal = Math.Round(totalAmount / 1.18m, 2);
                    decimal tax = totalAmount - subtotal;
                    string paymentNumber = "PAY-" + DateTime.Now.ToString("yyyyMMdd") + "-" + (new Random().Next(1000, 9999));

                    string insertQuery = @"INSERT INTO dbo.payments
                                            (client_user_id, payment_number, transaction_id, payment_method, 
                                             subtotal, tax_amount, discount_amount, total_amount, currency, 
                                             payment_status, payment_date, remarks, created_at)
                                           VALUES
                                            (@clientId, @paymentNumber, @txnId, 'UPI', 
                                             @subtotal, @tax, 0.00, @total, 'INR', 
                                             'COMPLETED', SYSDATETIME(), @remarks, SYSDATETIME())";

                    DatabaseConnection.ExecuteNonQuery(insertQuery,
                        new SqlParameter("@clientId", clientUserId),
                        new SqlParameter("@paymentNumber", paymentNumber),
                        new SqlParameter("@txnId", razorpayPaymentId),
                        new SqlParameter("@subtotal", subtotal),
                        new SqlParameter("@tax", tax),
                        new SqlParameter("@total", totalAmount),
                        new SqlParameter("@remarks", string.IsNullOrEmpty(remarks) ? "Compliance Service Payment" : remarks));
                }

                // Redirect to Payment History page to view the confirmed completed receipt
                Response.Redirect("PaymentHistory.aspx?paid=true&txn=" + Server.UrlEncode(razorpayPaymentId), false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception ex)
            {
                phPaymentAlert.Visible = true;
                litPaymentError.Text = "Payment recorded, but error updating state: " + ex.Message;
            }
        }
    }
}
