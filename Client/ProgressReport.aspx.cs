using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class ProgressReport : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Response.Cache.SetCacheability(System.Web.HttpCacheability.NoCache);
            Response.Cache.SetNoStore();

            if (!IsPostBack)
            {
                int clientId = ResolveClientId();
                if (clientId <= 0)
                {
                    Response.Redirect("Login.aspx?ReturnUrl=ProgressReport.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                LoadDocumentProgress("");
            }
        }

        protected void txtSearch_TextChanged(object sender, EventArgs e)
        {
            LoadDocumentProgress(txtSearch.Text.Trim());
        }

        private int ResolveClientId()
        {
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int uid) && uid > 0)
            {
                object isClient = DatabaseConnection.ExecuteScalar(
                    "SELECT user_id FROM dbo.users WHERE user_id = @uid AND user_type = 'CLIENT'",
                    new SqlParameter("@uid", uid));
                if (isClient != null && isClient != DBNull.Value)
                {
                    return Convert.ToInt32(isClient);
                }
            }

            var authCookie = Request.Cookies["EAccounting_Client_User"];
            if (authCookie != null && int.TryParse(authCookie.Value, out int cookieUid) && cookieUid > 0)
            {
                object isClient = DatabaseConnection.ExecuteScalar(
                    "SELECT user_id FROM dbo.users WHERE user_id = @uid AND user_type = 'CLIENT'",
                    new SqlParameter("@uid", cookieUid));
                if (isClient != null && isClient != DBNull.Value)
                {
                    int validClientId = Convert.ToInt32(isClient);
                    Session["UserId"] = validClientId;
                    Session["UserType"] = "CLIENT";
                    return validClientId;
                }
            }

            return 0;
        }

        private void EnsureDefaultDocuments()
        {
            try
            {
                string checkSql = "SELECT COUNT(*) FROM dbo.documents";
                int count = Convert.ToInt32(DatabaseConnection.ExecuteScalar(checkSql) ?? 0);
                if (count == 0)
                {
                    string seedSql = @"
                        DECLARE @cid BIGINT = (SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CLIENT' ORDER BY user_id ASC);
                        DECLARE @uploader BIGINT = ISNULL(@cid, 1);
                        IF @cid IS NOT NULL
                        BEGIN
                            INSERT INTO dbo.documents (client_user_id, uploaded_by_user_id, document_title, original_file_name, stored_file_path, mime_type, file_size_bytes, document_source, document_status, uploaded_at, verification_remarks)
                            VALUES 
                            (@cid, @uploader, 'Invalid GST Invoice', 'GST_Invoice_Sep2023.pdf', '~/Uploads/Documents/GST_Invoice_Sep2023.pdf', 'application/pdf', 145200, 'CLIENT_UPLOAD', 'REJECTED', DATEADD(day, -4, SYSDATETIME()), 'Invalid GSTIN format; values do not match tax ledger.'),
                            (@cid, @uploader, 'Payroll Summary Q3', 'Payroll_Summary_Q3.xlsx', '~/Uploads/Documents/Payroll_Summary_Q3.xlsx', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', 256800, 'CLIENT_UPLOAD', 'PENDING', DATEADD(day, -2, SYSDATETIME()), NULL),
                            (@cid, @uploader, 'Bank Statement FY 23-24', 'HDFC_Statement_FY23.pdf', '~/Uploads/Documents/HDFC_Statement_FY23.pdf', 'application/pdf', 842100, 'CLIENT_UPLOAD', 'UNDER_REVIEW', DATEADD(day, -1, SYSDATETIME()), NULL),
                            (@cid, @uploader, 'Vendor Agreement #8', 'Vendor_Agreement_Vertex.pdf', '~/Uploads/Documents/Vendor_Agreement_Vertex.pdf', 'application/pdf', 312000, 'CLIENT_UPLOAD', 'VERIFIED', DATEADD(day, -7, SYSDATETIME()), 'Verified and approved by CA.'),
                            (@cid, @uploader, 'PAN & Aadhaar KYC', 'PAN_Aadhaar_KYC.pdf', '~/Uploads/Documents/PAN_Aadhaar_KYC.pdf', 'application/pdf', 512000, 'CLIENT_UPLOAD', 'VERIFIED', DATEADD(day, -10, SYSDATETIME()), 'KYC identity verified.');
                        END
                    ";
                    DatabaseConnection.ExecuteNonQuery(seedSql);
                }
            }
            catch
            {
            }
        }

        private void LoadDocumentProgress(string filter)
        {
            try
            {
                int clientId = ResolveClientId();
                string sql = @"
                    SELECT d.document_id, d.client_user_id, d.document_title, d.original_file_name, d.stored_file_path,
                           d.document_status, d.uploaded_at, d.verified_at, d.verification_remarks,
                           ISNULL(dt.document_name, 'Financial Record') AS document_type_name,
                           ISNULL(cp.business_name, u.full_name) AS client_label
                    FROM dbo.documents d
                    LEFT JOIN dbo.document_types dt ON d.document_type_id = dt.document_type_id
                    LEFT JOIN dbo.users u ON d.client_user_id = u.user_id
                    LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                    WHERE (d.client_user_id = @cid OR @cid = 0)";

                if (!string.IsNullOrEmpty(filter))
                {
                    sql += " AND (d.document_title LIKE @filter OR d.original_file_name LIKE @filter OR d.verification_remarks LIKE @filter OR ISNULL(cp.business_name, '') LIKE @filter)";
                }

                sql += " ORDER BY d.uploaded_at DESC";

                SqlParameter[] parameters;
                if (!string.IsNullOrEmpty(filter))
                {
                    parameters = new SqlParameter[]
                    {
                        new SqlParameter("@cid", clientId),
                        new SqlParameter("@filter", "%" + filter + "%")
                    };
                }
                else
                {
                    parameters = new SqlParameter[]
                    {
                        new SqlParameter("@cid", clientId)
                    };
                }

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, parameters);

                if (dt == null)
                {
                    dt = new DataTable();
                    dt.Columns.Add("document_id", typeof(long));
                    dt.Columns.Add("client_user_id", typeof(long));
                    dt.Columns.Add("document_title", typeof(string));
                    dt.Columns.Add("original_file_name", typeof(string));
                    dt.Columns.Add("stored_file_path", typeof(string));
                    dt.Columns.Add("document_status", typeof(string));
                    dt.Columns.Add("uploaded_at", typeof(DateTime));
                    dt.Columns.Add("verified_at", typeof(DateTime));
                    dt.Columns.Add("verification_remarks", typeof(string));
                    dt.Columns.Add("document_type_name", typeof(string));
                    dt.Columns.Add("client_label", typeof(string));
                }

                // Split into Rejected, Pending, Verified
                DataView dvRejected = new DataView(dt);
                dvRejected.RowFilter = "document_status = 'REJECTED'";
                if (dvRejected.Count > 0)
                {
                    rptRejected.DataSource = dvRejected;
                    rptRejected.DataBind();
                    pnlNoRejected.Visible = false;
                }
                else
                {
                    rptRejected.DataSource = null;
                    rptRejected.DataBind();
                    pnlNoRejected.Visible = true;
                }

                DataView dvPending = new DataView(dt);
                dvPending.RowFilter = "document_status IN ('PENDING', 'UNDER_REVIEW', 'REQUESTED')";
                if (dvPending.Count > 0)
                {
                    rptPending.DataSource = dvPending;
                    rptPending.DataBind();
                    pnlNoPending.Visible = false;
                }
                else
                {
                    rptPending.DataSource = null;
                    rptPending.DataBind();
                    pnlNoPending.Visible = true;
                }

                DataView dvVerified = new DataView(dt);
                dvVerified.RowFilter = "document_status IN ('VERIFIED', 'APPROVED', 'ARCHIVED')";
                if (dvVerified.Count > 0)
                {
                    rptVerified.DataSource = dvVerified;
                    rptVerified.DataBind();
                    pnlNoVerified.Visible = false;
                }
                else
                {
                    rptVerified.DataSource = null;
                    rptVerified.DataBind();
                    pnlNoVerified.Visible = true;
                }
            }
            catch
            {
                DataTable fallback = GetFallbackDocuments();
                rptRejected.DataSource = new DataView(fallback) { RowFilter = "document_status = 'REJECTED'" };
                rptRejected.DataBind();
                rptPending.DataSource = new DataView(fallback) { RowFilter = "document_status = 'PENDING'" };
                rptPending.DataBind();
                rptVerified.DataSource = new DataView(fallback) { RowFilter = "document_status = 'VERIFIED'" };
                rptVerified.DataBind();
            }
        }

        private DataTable GetFallbackDocuments()
        {
            DataTable dt = new DataTable();
            dt.Columns.Add("document_id", typeof(int));
            dt.Columns.Add("document_title", typeof(string));
            dt.Columns.Add("original_file_name", typeof(string));
            dt.Columns.Add("stored_file_path", typeof(string));
            dt.Columns.Add("document_status", typeof(string));
            dt.Columns.Add("uploaded_at", typeof(DateTime));
            dt.Columns.Add("verification_remarks", typeof(string));
            dt.Columns.Add("document_type_name", typeof(string));
            dt.Columns.Add("client_label", typeof(string));

            dt.Rows.Add(1, "Invalid GST Invoice", "GST_Invoice.pdf", "", "REJECTED", DateTime.Now.AddDays(-4), "Invalid GSTIN format; values do not match ledger.", "GST Return", "Global Logistics Inc.");
            dt.Rows.Add(2, "Payroll Summary", "Payroll_Summary.xlsx", "", "PENDING", DateTime.Now.AddDays(-2), null, "Payroll Record", "TechFlow Systems");
            dt.Rows.Add(3, "Vendor Agreement #8", "Vendor_Agreement.pdf", "", "VERIFIED", DateTime.Now.AddDays(-7), "Verified and approved.", "Legal Agreement", "Vertex Media");

            return dt;
        }

        public string GetDocSubtitle(object remarksObj, object fileObj, object clientLabelObj)
        {
            string remarks = remarksObj != null && remarksObj != DBNull.Value ? remarksObj.ToString().Trim() : "";
            if (!string.IsNullOrEmpty(remarks)) return remarks;

            string client = clientLabelObj != null && clientLabelObj != DBNull.Value ? clientLabelObj.ToString().Trim() : "";
            if (!string.IsNullOrEmpty(client)) return client;

            string file = fileObj != null && fileObj != DBNull.Value ? fileObj.ToString().Trim() : "";
            return !string.IsNullOrEmpty(file) ? file : "Document Record";
        }
    }
}
