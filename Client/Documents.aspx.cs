using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class Documents : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Response.Cache.SetCacheability(System.Web.HttpCacheability.NoCache);
            Response.Cache.SetNoStore();

            int userId = ResolveClientId();
            if (userId <= 0)
            {
                Response.Redirect("Login.aspx?ReturnUrl=Documents.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!IsPostBack)
            {
                LoadDocuments(userId);
            }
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

        private void LoadDocuments(int userId)
        {
            try
            {
                // 1. Priority Attention: Pending requests or documents under review / rejected
                string queryAttention = @"
                    SELECT dr.document_request_id AS RequestId,
                           0 AS DocumentId,
                           dr.requested_document_name AS Title,
                           ISNULL(dr.purpose_description, '') AS Description,
                           dr.request_status AS Status,
                           '' AS StoredFilePath,
                           '' AS OriginalFileName,
                           dr.requested_at AS DateVal
                    FROM dbo.document_requests dr
                    WHERE dr.client_user_id = @uid AND dr.request_status IN ('REQUESTED', 'REJECTED')
                      AND NOT EXISTS (
                          SELECT 1 FROM dbo.documents d 
                          WHERE d.client_user_id = @uid 
                            AND d.document_source = 'CLIENT_UPLOAD' 
                            AND d.document_title = dr.requested_document_name
                            AND d.document_status IN ('UNDER_REVIEW', 'VERIFIED', 'REJECTED', 'PENDING')
                      )
                    UNION ALL
                    SELECT 0 AS RequestId,
                           latest.document_id AS DocumentId,
                           latest.document_title AS Title,
                           ISNULL(latest.verification_remarks, '') AS Description,
                           latest.document_status AS Status,
                           latest.stored_file_path AS StoredFilePath,
                           latest.original_file_name AS OriginalFileName,
                           latest.uploaded_at AS DateVal
                    FROM (
                        SELECT d.*,
                               ROW_NUMBER() OVER (PARTITION BY d.document_title ORDER BY ISNULL(d.verified_at, d.uploaded_at) DESC, d.document_id DESC) AS rn
                        FROM dbo.documents d
                        WHERE d.client_user_id = @uid
                          AND d.document_source = 'CLIENT_UPLOAD'
                          AND d.document_status IN ('UNDER_REVIEW', 'REJECTED', 'PENDING', 'VERIFIED')
                    ) latest
                    WHERE latest.rn = 1
                    ORDER BY DateVal DESC";

                DataTable dtAttention = DatabaseConnection.ExecuteDataTable(queryAttention, new SqlParameter("@uid", userId));
                if (dtAttention != null && dtAttention.Rows.Count > 0)
                {
                    rptPriorityAttention.DataSource = null;
                    rptPriorityAttention.DataBind();
                    rptPriorityAttention.DataSource = dtAttention;
                    rptPriorityAttention.DataBind();
                    rptPriorityAttention.Visible = true;
                    pnlNoPriority.Visible = false;
                }
                else
                {
                    rptPriorityAttention.Visible = false;
                    pnlNoPriority.Visible = true;
                }
            }
            catch (Exception ex)
            {
                ShowAlert("Failed to load documents: " + ex.Message, false);
            }
        }

        protected void btnUploadDoc_Click(object sender, EventArgs e)
        {
            int userId = ResolveClientId();
            if (userId <= 0)
            {
                Response.Redirect("Login.aspx", false);
                return;
            }

            if (!fileUpload.HasFile)
            {
                ShowAlert("Please select a file to upload.", false);
                return;
            }

            string docTitle = ddlDocType.SelectedValue;
            if (docTitle == "Other")
            {
                docTitle = txtCustomDocName.Text.Trim();
                if (string.IsNullOrEmpty(docTitle))
                {
                    ShowAlert("Please specify the document name.", false);
                    return;
                }
            }

            string extension = Path.GetExtension(fileUpload.FileName).ToLowerInvariant();
            string[] allowed = { ".pdf", ".jpg", ".jpeg", ".png", ".doc", ".docx" };
            if (!allowed.Contains(extension))
            {
                ShowAlert("Invalid file format. Allowed formats: PDF, JPG, PNG, DOC, DOCX.", false);
                return;
            }

            if (fileUpload.PostedFile.ContentLength > 10 * 1024 * 1024)
            {
                ShowAlert("File size must not exceed 10 MB.", false);
                return;
            }

            try
            {
                string uploadFolder = Server.MapPath("~/Uploads/Documents/");
                if (!Directory.Exists(uploadFolder))
                {
                    Directory.CreateDirectory(uploadFolder);
                }

                string safeFileName = Guid.NewGuid().ToString("N") + "_" + Path.GetFileName(fileUpload.FileName);
                string physicalPath = Path.Combine(uploadFolder, safeFileName);
                fileUpload.SaveAs(physicalPath);

                string relativePath = "~/Uploads/Documents/" + safeFileName;
                string mimeType = fileUpload.PostedFile.ContentType;
                long fileSize = fileUpload.PostedFile.ContentLength;

                string upsertSql = @"
                    IF EXISTS (
                        SELECT 1 FROM dbo.documents
                        WHERE client_user_id = @client_id
                          AND document_source = 'CLIENT_UPLOAD'
                          AND document_title = @title
                    )
                    BEGIN
                        UPDATE dbo.documents
                        SET uploaded_by_user_id = @uploader_id,
                            original_file_name = @orig_name,
                            stored_file_path = @path,
                            mime_type = @mime,
                            file_size_bytes = @size,
                            document_status = 'UNDER_REVIEW',
                            version_number = version_number + 1,
                            uploaded_at = SYSDATETIME(),
                            verified_by_user_id = NULL,
                            verified_at = NULL,
                            verification_remarks = NULL
                        WHERE document_id = (
                            SELECT TOP 1 document_id
                            FROM dbo.documents
                            WHERE client_user_id = @client_id
                              AND document_source = 'CLIENT_UPLOAD'
                              AND document_title = @title
                            ORDER BY document_id DESC
                        );

                        SELECT TOP 1 document_id
                        FROM dbo.documents
                        WHERE client_user_id = @client_id
                          AND document_source = 'CLIENT_UPLOAD'
                          AND document_title = @title
                        ORDER BY document_id DESC;
                    END
                    ELSE
                    BEGIN
                        INSERT INTO dbo.documents (
                            client_user_id,
                            uploaded_by_user_id,
                            document_title,
                            original_file_name,
                            stored_file_path,
                            mime_type,
                            file_size_bytes,
                            document_source,
                            document_status,
                            version_number,
                            uploaded_at
                        )
                        VALUES (
                            @client_id,
                            @uploader_id,
                            @title,
                            @orig_name,
                            @path,
                            @mime,
                            @size,
                            'CLIENT_UPLOAD',
                            'UNDER_REVIEW',
                            1,
                            SYSDATETIME()
                        );
                        SELECT SCOPE_IDENTITY();
                    END";

                object newDocIdObj = DatabaseConnection.ExecuteScalar(upsertSql,
                    new SqlParameter("@client_id", userId),
                    new SqlParameter("@uploader_id", userId),
                    new SqlParameter("@title", docTitle),
                    new SqlParameter("@orig_name", fileUpload.FileName),
                    new SqlParameter("@path", relativePath),
                    new SqlParameter("@mime", (object)mimeType ?? DBNull.Value),
                    new SqlParameter("@size", fileSize)
                );

                long newDocId = 0;
                if (newDocIdObj != null && newDocIdObj != DBNull.Value)
                {
                    newDocId = Convert.ToInt64(newDocIdObj);
                }

                // If fulfilling a pending request, mark it as submitted
                string updateReqSql = @"
                    UPDATE dbo.document_requests
                    SET request_status = 'SUBMITTED',
                        fulfilled_document_id = @doc_id
                    WHERE client_user_id = @uid
                      AND requested_document_name = @title
                      AND request_status IN ('REQUESTED', 'REJECTED')";

                DatabaseConnection.ExecuteNonQuery(updateReqSql,
                    new SqlParameter("@doc_id", newDocId > 0 ? (object)newDocId : DBNull.Value),
                    new SqlParameter("@uid", userId),
                    new SqlParameter("@title", docTitle)
                );

                ShowAlert("Document '" + docTitle + "' uploaded successfully and submitted for CA verification.", true);
                txtCustomDocName.Text = string.Empty;
                LoadDocuments(userId);
            }
            catch (Exception ex)
            {
                ShowAlert("Error uploading document: " + ex.Message, false);
            }
        }

        private void ShowAlert(string message, bool isSuccess)
        {
            lblAlert.Text = message;
            lblAlert.Visible = true;
            if (isSuccess)
            {
                lblAlert.Style["background"] = "#D1FAE5";
                lblAlert.Style["color"] = "#065F46";
                lblAlert.Style["border"] = "1px solid #A7F3D0";
            }
            else
            {
                lblAlert.Style["background"] = "#FEE2E2";
                lblAlert.Style["color"] = "#991B1B";
                lblAlert.Style["border"] = "1px solid #FECACA";
            }
        }

        public string GetStatusBadgeClass(string status)
        {
            switch (status?.ToUpperInvariant())
            {
                case "VERIFIED":
                    return "badge-verified";
                case "UNDER_REVIEW":
                case "SUBMITTED":
                    return "badge-under_review";
                case "REJECTED":
                    return "badge-rejected";
                case "REQUESTED":
                    return "badge-requested";
                default:
                    return "badge-pending";
            }
        }

        public string FormatStatusText(string status)
        {
            switch (status?.ToUpperInvariant())
            {
                case "UNDER_REVIEW":
                    return "Under Review";
                case "VERIFIED":
                    return "Verified";
                case "REJECTED":
                    return "Rejected";
                case "REQUESTED":
                    return "Requested";
                case "SUBMITTED":
                    return "Submitted";
                default:
                    return status ?? "Pending";
            }
        }
    }
}
