using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace E_Accounting.Client
{
    public partial class ReceivedDocuments : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            int userId = ResolveClientId();
            if (userId <= 0)
            {
                Response.Redirect("Login.aspx?ReturnUrl=ReceivedDocuments.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!IsPostBack)
            {
                LoadReceivedDocuments(userId);
            }
        }

        private int ResolveClientId()
        {
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int uid) && uid > 0)
            {
                return uid;
            }

            var authCookie = Request.Cookies["EAccounting_Client_User"];
            if (authCookie != null && int.TryParse(authCookie.Value, out int cookieUid) && cookieUid > 0)
            {
                Session["UserId"] = cookieUid;
                return cookieUid;
            }

            return 0;
        }

        private void LoadReceivedDocuments(int userId)
        {
            try
            {
                string query = @"
                    SELECT document_id, document_title, original_file_name, stored_file_path, 
                           mime_type, file_size_bytes, uploaded_at
                    FROM dbo.documents
                    WHERE client_user_id = @uid AND document_source = 'CA_SHARED'
                    ORDER BY uploaded_at DESC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(query, new SqlParameter("@uid", userId));

                if (dt != null && dt.Rows.Count > 0)
                {
                    DataTable dtAttention = dt.Clone();
                    DataTable dtArchives = dt.Clone();

                    int splitCount = Math.Max(1, (dt.Rows.Count + 1) / 2);
                    for (int i = 0; i < dt.Rows.Count; i++)
                    {
                        if (i < splitCount)
                        {
                            dtAttention.ImportRow(dt.Rows[i]);
                        }
                        else
                        {
                            dtArchives.ImportRow(dt.Rows[i]);
                        }
                    }

                    rptAttention.DataSource = dtAttention;
                    rptAttention.DataBind();
                    rptAttention.Visible = true;
                    pnlNoAttention.Visible = false;

                    if (dtArchives.Rows.Count > 0)
                    {
                        rptArchives.DataSource = dtArchives;
                        rptArchives.DataBind();
                        rptArchives.Visible = true;
                        pnlNoArchives.Visible = false;
                    }
                    else
                    {
                        rptArchives.Visible = false;
                        pnlNoArchives.Visible = true;
                    }
                }
                else
                {
                    rptAttention.Visible = false;
                    rptArchives.Visible = false;
                    pnlNoAttention.Visible = true;
                    pnlNoArchives.Visible = true;
                }
            }
            catch (Exception ex)
            {
                ShowAlert("Failed to load received documents: " + ex.Message, false);
            }
        }

        protected void rptDocuments_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "Download")
            {
                if (long.TryParse(e.CommandArgument.ToString(), out long docId))
                {
                    DownloadDocumentFile(docId);
                }
            }
        }

        private void DownloadDocumentFile(long docId)
        {
            int userId = ResolveClientId();
            try
            {
                string query = @"
                    SELECT original_file_name, stored_file_path, mime_type
                    FROM dbo.documents
                    WHERE document_id = @id AND client_user_id = @uid";

                DataTable dt = DatabaseConnection.ExecuteDataTable(query,
                    new SqlParameter("@id", docId),
                    new SqlParameter("@uid", userId)
                );

                if (dt != null && dt.Rows.Count > 0)
                {
                    string origName = dt.Rows[0]["original_file_name"].ToString();
                    string relPath = dt.Rows[0]["stored_file_path"].ToString();
                    string mime = dt.Rows[0]["mime_type"] != DBNull.Value ? dt.Rows[0]["mime_type"].ToString() : "application/octet-stream";

                    string physicalPath = Server.MapPath(relPath);
                    if (File.Exists(physicalPath))
                    {
                        Response.Clear();
                        Response.ContentType = mime;
                        Response.AddHeader("Content-Disposition", "attachment; filename=\"" + HttpUtility.UrlPathEncode(origName) + "\"");
                        Response.TransmitFile(physicalPath);
                        Response.Flush();
                        Response.End();
                    }
                    else
                    {
                        ShowAlert("Document file not found on server.", false);
                    }
                }
                else
                {
                    ShowAlert("Document record not found.", false);
                }
            }
            catch (System.Threading.ThreadAbortException)
            {
                // Normal response termination
            }
            catch (Exception ex)
            {
                ShowAlert("Download error: " + ex.Message, false);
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

        public string FormatFileSize(object bytesObj)
        {
            if (bytesObj == null || bytesObj == DBNull.Value) return "0 KB";
            long bytes = Convert.ToInt64(bytesObj);
            if (bytes >= 1024 * 1024)
            {
                return (bytes / (1024.0 * 1024.0)).ToString("0.1") + " MB";
            }
            if (bytes >= 1024)
            {
                return (bytes / 1024.0).ToString("0") + " KB";
            }
            return bytes + " B";
        }
    }
}
