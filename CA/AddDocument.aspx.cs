using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class AddDocument : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            int clientId = ResolveClientId();

            LoadClientSidebar(clientId);

            lnkVerification.NavigateUrl = "DocumentsVerification.aspx?client=" + clientId;
            lnkShared.NavigateUrl = "SharedDocuments.aspx?client=" + clientId;
            lnkAddDocument.NavigateUrl = "AddDocument.aspx?client=" + clientId;
        }

        private int ResolveClientId()
        {
            if (int.TryParse(Request.QueryString["client"], out int cid) && cid > 0)
            {
                return cid;
            }

            try
            {
                object obj = DatabaseConnection.ExecuteScalar(
                    "SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CLIENT' ORDER BY user_id ASC");
                if (obj != null && obj != DBNull.Value) return Convert.ToInt32(obj);
            }
            catch { }

            return 1;
        }

        private int ResolveCaUserId()
        {
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int uid) && uid > 0)
            {
                object isCa = DatabaseConnection.ExecuteScalar(
                    "SELECT user_id FROM dbo.users WHERE user_id = @uid AND user_type = 'CA'",
                    new SqlParameter("@uid", uid));
                if (isCa != null && isCa != DBNull.Value)
                {
                    return Convert.ToInt32(isCa);
                }
            }

            try
            {
                object obj = DatabaseConnection.ExecuteScalar(
                    "SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id ASC");
                if (obj != null && obj != DBNull.Value) return Convert.ToInt32(obj);
            }
            catch { }

            return 1;
        }

        private void LoadClientSidebar(int clientId)
        {
            try
            {
                string sql = @"
                    SELECT u.full_name, ISNULL(cp.business_name, '') AS business_name
                    FROM dbo.users u
                    LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                    WHERE u.user_id = @id";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@id", clientId));
                if (dt != null && dt.Rows.Count > 0)
                {
                    string biz = dt.Rows[0]["business_name"].ToString().Trim();
                    string name = dt.Rows[0]["full_name"].ToString().Trim();
                    string display = !string.IsNullOrEmpty(biz) ? biz : name;
                    lblClientName.Text = Server.HtmlEncode(display.ToUpper());
                }
                else
                {
                    lblClientName.Text = "CLIENT #" + clientId;
                }
            }
            catch
            {
                lblClientName.Text = "CLIENT PROFILE";
            }
        }

        protected void btnRequest_Click(object sender, EventArgs e)
        {
            int clientId = ResolveClientId();
            int caUserId = ResolveCaUserId();

            var selectedDocs = new List<Tuple<string, string>>();

            if (chkPAN.Checked)
                selectedDocs.Add(Tuple.Create("PAN Card", "Permanent Account Number card for identity verification."));

            if (chkAadhaar.Checked)
                selectedDocs.Add(Tuple.Create("Aadhaar Card", "Unique identification document for address and identity proof."));

            if (chkBank.Checked)
                selectedDocs.Add(Tuple.Create("Bank Statement", "Last 6 months of bank transactions for financial assessment."));

            if (chkGST.Checked)
                selectedDocs.Add(Tuple.Create("GST Certificate", "Goods and Services Tax registration certificate."));

            if (selectedDocs.Count == 0)
            {
                ShowMessage("Please select at least one document to request.", false);
                return;
            }

            try
            {
                List<string> requestedNames = new List<string>();

                foreach (var doc in selectedDocs)
                {
                    string insertSql = @"
                        IF NOT EXISTS (
                            SELECT 1 FROM dbo.document_requests 
                            WHERE client_user_id = @client_id 
                              AND requested_document_name = @doc_name 
                              AND request_status = 'REQUESTED'
                        )
                        BEGIN
                            INSERT INTO dbo.document_requests (
                                client_user_id,
                                ca_user_id,
                                requested_document_name,
                                purpose_description,
                                request_status,
                                requested_at
                            )
                            VALUES (
                                @client_id,
                                @ca_id,
                                @doc_name,
                                @purpose,
                                'REQUESTED',
                                SYSDATETIME()
                            );

                            INSERT INTO dbo.notifications (
                                created_by_user_id,
                                notification_title,
                                notification_message,
                                notification_type,
                                target_audience,
                                notification_status,
                                created_at,
                                sent_at
                            )
                            VALUES (
                                @ca_id,
                                N'Document Requested: ' + @doc_name,
                                N'Your CA has requested you to upload ' + @doc_name + N'. ' + @purpose,
                                N'DOCUMENT',
                                N'INDIVIDUAL_USER',
                                N'SENT',
                                SYSDATETIME(),
                                SYSDATETIME()
                            );

                            DECLARE @newNotifId BIGINT = SCOPE_IDENTITY();

                            INSERT INTO dbo.notification_recipients (
                                notification_id,
                                user_id,
                                delivery_status,
                                delivered_at
                            )
                            VALUES (
                                @newNotifId,
                                @client_id,
                                N'DELIVERED',
                                SYSDATETIME()
                            );
                        END";

                    DatabaseConnection.ExecuteNonQuery(insertSql,
                        new SqlParameter("@client_id", clientId),
                        new SqlParameter("@ca_id", caUserId),
                        new SqlParameter("@doc_name", doc.Item1),
                        new SqlParameter("@purpose", doc.Item2)
                    );

                    requestedNames.Add(doc.Item1);
                }

                ShowMessage("Document request sent successfully to client for: " + string.Join(", ", requestedNames) + ".", true);

                chkPAN.Checked = false;
                chkAadhaar.Checked = false;
                chkBank.Checked = false;
                chkGST.Checked = false;
            }
            catch (Exception ex)
            {
                ShowMessage("Error requesting documents: " + ex.Message, false);
            }
        }

        private void ShowMessage(string msg, bool isSuccess)
        {
            lblMessage.Text = msg;
            lblMessage.Visible = true;
            if (isSuccess)
            {
                lblMessage.Style["background"] = "#D1FAE5";
                lblMessage.Style["color"] = "#065F46";
                lblMessage.Style["border"] = "1px solid #A7F3D0";
            }
            else
            {
                lblMessage.Style["background"] = "#FEE2E2";
                lblMessage.Style["color"] = "#991B1B";
                lblMessage.Style["border"] = "1px solid #FECACA";
            }
        }
    }
}
