using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace E_Accounting.CA
{
    public partial class DocumentsVerification : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            int clientId = ResolveClientId();

            LoadClientSidebar(clientId);

            lnkVerification.NavigateUrl = "DocumentsVerification.aspx?client=" + clientId;
            lnkShared.NavigateUrl = "SharedDocuments.aspx?client=" + clientId;
            lnkAddDocument.NavigateUrl = "AddDocument.aspx?client=" + clientId;

            if (!IsPostBack)
            {
                BindDocuments(clientId);
            }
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

        private void BindDocuments(int clientId)
        {
            try
            {
                string sql = @"
                    SELECT d.document_id AS Id,
                           d.document_title AS Name,
                           ISNULL(d.original_file_name, '') + ' (' + CONVERT(VARCHAR(10), d.uploaded_at, 120) + ')' AS Description,
                           d.document_status AS Status,
                           d.stored_file_path AS FilePath,
                           d.uploaded_at AS SortDate
                    FROM dbo.documents d
                    WHERE d.client_user_id = @cid AND d.document_source = 'CLIENT_UPLOAD'
                    UNION ALL
                    SELECT 0 AS Id,
                           dr.requested_document_name AS Name,
                           'Requested on ' + CONVERT(VARCHAR(10), dr.requested_at, 120) + ' (Awaiting Upload)' AS Description,
                           'REQUESTED' AS Status,
                           '' AS FilePath,
                           dr.requested_at AS SortDate
                    FROM dbo.document_requests dr
                    WHERE dr.client_user_id = @cid AND dr.request_status = 'REQUESTED'
                      AND NOT EXISTS (
                          SELECT 1 FROM dbo.documents d 
                          WHERE d.client_user_id = @cid 
                            AND d.document_source = 'CLIENT_UPLOAD' 
                            AND d.document_title = dr.requested_document_name
                      )
                    ORDER BY SortDate DESC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@cid", clientId));

                if (dt != null && dt.Rows.Count > 0)
                {
                    rptDocuments.DataSource = dt;
                    rptDocuments.DataBind();
                    rptDocuments.Visible = true;
                    pnlNoDocs.Visible = false;
                }
                else
                {
                    rptDocuments.Visible = false;
                    pnlNoDocs.Visible = true;
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Failed to load documents: " + ex.Message, false);
            }
        }

        protected void rptDocuments_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int clientId = ResolveClientId();
            int caUserId = ResolveCaUserId();
            long docId = Convert.ToInt64(e.CommandArgument);

            if (docId <= 0)
            {
                ShowMessage("This document has not been uploaded by the client yet.", false);
                return;
            }

            try
            {
                if (e.CommandName == "VerifyDocument")
                {
                    string updateSql = @"
                        UPDATE dbo.documents
                        SET document_status = 'VERIFIED',
                            verified_by_user_id = @ca_id,
                            verified_at = SYSDATETIME()
                        WHERE document_id = @doc_id;

                        -- Also update matching request to ACCEPTED
                        UPDATE dbo.document_requests
                        SET request_status = 'ACCEPTED'
                        WHERE fulfilled_document_id = @doc_id
                           OR (client_user_id = @cid AND requested_document_name IN (
                               SELECT document_title FROM dbo.documents WHERE document_id = @doc_id
                           ) AND request_status IN ('REQUESTED', 'SUBMITTED'));";

                    DatabaseConnection.ExecuteNonQuery(updateSql,
                        new SqlParameter("@doc_id", docId),
                        new SqlParameter("@ca_id", caUserId),
                        new SqlParameter("@cid", clientId)
                    );

                    ShowMessage("Document verified successfully.", true);
                }
                else if (e.CommandName == "RejectDocument")
                {
                    string updateSql = @"
                        UPDATE dbo.documents
                        SET document_status = 'REJECTED',
                            verified_by_user_id = @ca_id,
                            verified_at = SYSDATETIME()
                        WHERE document_id = @doc_id;

                        UPDATE dbo.document_requests
                        SET request_status = 'REJECTED'
                        WHERE fulfilled_document_id = @doc_id
                           OR (client_user_id = @cid AND requested_document_name IN (
                               SELECT document_title FROM dbo.documents WHERE document_id = @doc_id
                           ) AND request_status IN ('REQUESTED', 'SUBMITTED'));";

                    DatabaseConnection.ExecuteNonQuery(updateSql,
                        new SqlParameter("@doc_id", docId),
                        new SqlParameter("@ca_id", caUserId),
                        new SqlParameter("@cid", clientId)
                    );

                    ShowMessage("Document marked as rejected.", false);
                }

                BindDocuments(clientId);
            }
            catch (Exception ex)
            {
                ShowMessage("Error updating document status: " + ex.Message, false);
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
