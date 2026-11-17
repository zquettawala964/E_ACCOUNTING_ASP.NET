using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace E_Accounting.CA
{
    public partial class PaymentPending : System.Web.UI.Page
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
                LoadInvoiceClientDropdown();
                LoadPaymentData();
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
            catch (Exception ex)
            {
                ShowAlert("Failed to load clients: " + ex.Message, false);
            }
        }

        private void LoadInvoiceClientDropdown()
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

                ddlInvoiceClient.Items.Clear();
                ddlInvoiceClient.Items.Add(new ListItem("-- Select Client --", ""));

                foreach (DataRow row in dt.Rows)
                {
                    ddlInvoiceClient.Items.Add(new ListItem(row["display_name"].ToString(), row["user_id"].ToString()));
                }
            }
            catch (Exception ex)
            {
                ShowAlert("Failed to load invoice clients: " + ex.Message, false);
            }
        }

        private void LoadPaymentData()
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

                    // Display client header banner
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

                // Query Stats: Total Due, Total Completed, Pending Count
                string statsQuery = $@"SELECT 
                                        ISNULL(SUM(CASE WHEN p.payment_status = 'PENDING' THEN p.total_amount ELSE 0 END), 0) AS total_due,
                                        ISNULL(SUM(CASE WHEN p.payment_status = 'COMPLETED' THEN p.total_amount ELSE 0 END), 0) AS total_completed,
                                        ISNULL(COUNT(CASE WHEN p.payment_status = 'PENDING' THEN 1 END), 0) AS pending_count
                                       FROM dbo.payments p
                                       WHERE 1=1 {clientFilterClause}";

                DataTable dtStats = DatabaseConnection.ExecuteDataTable(statsQuery, statParams);
                if (dtStats.Rows.Count > 0)
                {
                    decimal totalDue = Convert.ToDecimal(dtStats.Rows[0]["total_due"]);
                    decimal totalCompleted = Convert.ToDecimal(dtStats.Rows[0]["total_completed"]);
                    int pendingCount = Convert.ToInt32(dtStats.Rows[0]["pending_count"]);

                    litTotalDue.Text = "₹" + totalDue.ToString("N2");
                    litTotalCompleted.Text = "₹" + totalCompleted.ToString("N2");
                    litPendingCount.Text = pendingCount.ToString();
                }

                // Query Pending Invoices
                string pendingQuery = $@"SELECT 
                                            p.payment_id AS PaymentId,
                                            p.payment_number AS PaymentNumber,
                                            p.total_amount AS TotalAmount,
                                            p.subtotal AS Subtotal,
                                            p.tax_amount AS TaxAmount,
                                            p.created_at AS CreatedAt,
                                            ISNULL(p.remarks, 'Accounting Service') AS Remarks,
                                            ISNULL(NULLIF(cp.business_name, ''), u.full_name) AS ClientName,
                                            ISNULL(cp.business_type, 'CLIENT') AS BusinessType
                                         FROM dbo.payments p
                                         INNER JOIN dbo.users u ON p.client_user_id = u.user_id
                                         LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                                         WHERE p.payment_status = 'PENDING' {clientFilterClause}
                                         ORDER BY p.payment_id DESC";

                DataTable dtPending = DatabaseConnection.ExecuteDataTable(pendingQuery, listParams);

                if (dtPending.Rows.Count > 0)
                {
                    rptPendingPayments.DataSource = dtPending;
                    rptPendingPayments.DataBind();
                    rptPendingPayments.Visible = true;
                    pnlNoPending.Visible = false;
                }
                else
                {
                    rptPendingPayments.Visible = false;
                    pnlNoPending.Visible = true;
                }
            }
            catch (Exception ex)
            {
                ShowAlert("Failed to load pending payments: " + ex.Message, false);
            }
        }

        protected void ddlClientFilter_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadPaymentData();
        }

        protected void btnToggleInvoice_Click(object sender, EventArgs e)
        {
            pnlCreateInvoice.Visible = !pnlCreateInvoice.Visible;
            if (pnlCreateInvoice.Visible && ddlClientFilter.SelectedValue != "0")
            {
                ddlInvoiceClient.SelectedValue = ddlClientFilter.SelectedValue;
            }
        }

        protected void btnCancelInvoice_Click(object sender, EventArgs e)
        {
            pnlCreateInvoice.Visible = false;
            txtServiceDescription.Text = string.Empty;
            txtSubtotal.Text = string.Empty;
        }

        protected void btnGenerateInvoice_Click(object sender, EventArgs e)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(ddlInvoiceClient.SelectedValue))
                {
                    ShowAlert("Please select a client for this invoice.", false);
                    return;
                }

                if (string.IsNullOrWhiteSpace(txtServiceDescription.Text))
                {
                    ShowAlert("Please enter a service description.", false);
                    return;
                }

                if (!decimal.TryParse(txtSubtotal.Text.Trim(), out decimal subtotal) || subtotal <= 0)
                {
                    ShowAlert("Please enter a valid positive subtotal amount.", false);
                    return;
                }

                decimal taxRate = decimal.Parse(ddlTaxRate.SelectedValue);
                decimal taxAmount = Math.Round(subtotal * (taxRate / 100m), 2);
                decimal totalAmount = subtotal + taxAmount;

                long clientUserId = long.Parse(ddlInvoiceClient.SelectedValue);
                long? caUserId = null;
                if (Session["UserId"] != null && long.TryParse(Session["UserId"].ToString(), out long cuid))
                {
                    caUserId = cuid;
                }

                // Generate clean unique invoice number
                string invNumber = "INV-" + DateTime.Now.ToString("yyyyMMdd") + "-" + (new Random().Next(1000, 9999));

                string insertQuery = @"INSERT INTO dbo.payments 
                                        (client_user_id, ca_user_id, payment_number, payment_method, 
                                         subtotal, tax_amount, discount_amount, total_amount, currency, 
                                         payment_status, remarks, created_at)
                                       VALUES 
                                        (@client_user_id, @ca_user_id, @payment_number, 'OTHER', 
                                         @subtotal, @tax_amount, 0.00, @total_amount, 'INR', 
                                         'PENDING', @remarks, SYSDATETIME())";

                SqlParameter[] parameters = new SqlParameter[]
                {
                    new SqlParameter("@client_user_id", clientUserId),
                    new SqlParameter("@ca_user_id", (object)caUserId ?? DBNull.Value),
                    new SqlParameter("@payment_number", invNumber),
                    new SqlParameter("@subtotal", subtotal),
                    new SqlParameter("@tax_amount", taxAmount),
                    new SqlParameter("@total_amount", totalAmount),
                    new SqlParameter("@remarks", txtServiceDescription.Text.Trim())
                };

                int rows = DatabaseConnection.ExecuteNonQuery(insertQuery, parameters);
                if (rows > 0)
                {
                    ShowAlert($"Invoice {invNumber} for ₹{totalAmount:N2} created successfully! It now reflects in the client's New Payment section.", true);
                    pnlCreateInvoice.Visible = false;
                    txtServiceDescription.Text = string.Empty;
                    txtSubtotal.Text = string.Empty;

                    LoadPaymentData();
                }
                else
                {
                    ShowAlert("Could not create invoice. Please try again.", false);
                }
            }
            catch (Exception ex)
            {
                ShowAlert("Error creating invoice: " + ex.Message, false);
            }
        }

        private void ShowAlert(string message, bool isSuccess)
        {
            phAlert.Visible = true;
            divAlert.Attributes["class"] = isSuccess ? "alert-box alert-success" : "alert-box alert-danger";
            litAlertMsg.Text = message;
        }
    }
}
