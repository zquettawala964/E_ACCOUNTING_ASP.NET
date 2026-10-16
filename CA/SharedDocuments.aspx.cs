using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace E_Accounting.CA
{
    public partial class SharedDocuments : Page
    {
        public class SharedFileInfo
        {
            public long DocumentId { get; set; }
            public string Name { get; set; }
            public string ClientName { get; set; }
            public string FileName { get; set; }
            public string Url { get; set; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            int clientId = ResolveClientId();

            LoadClientSidebar(clientId);

            lnkVerification.NavigateUrl = "DocumentsVerification.aspx?client=" + clientId;
            lnkShared.NavigateUrl = "SharedDocuments.aspx?client=" + clientId;
            lnkAddDocument.NavigateUrl = "AddDocument.aspx?client=" + clientId;

            if (!IsPostBack)
            {
                PopulateClientFilter(clientId);
                PopulateTargetClients(clientId);
                BindFiles(clientId);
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

        private void PopulateClientFilter(int currentClientId)
        {
            try
            {
                string sql = @"
                    SELECT u.user_id, ISNULL(cp.business_name, u.full_name) AS client_name
                    FROM dbo.users u
                    LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                    WHERE u.user_type = 'CLIENT'
                    ORDER BY client_name ASC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);

                ddlFilterClient.Items.Clear();
                ddlFilterClient.Items.Add(new ListItem("All Clients", "0"));

                if (dt != null)
                {
                    foreach (DataRow row in dt.Rows)
                    {
                        string uid = row["user_id"].ToString();
                        string name = row["client_name"].ToString();
                        ddlFilterClient.Items.Add(new ListItem(name, uid));
                    }
                }

                if (ddlFilterClient.Items.FindByValue(currentClientId.ToString()) != null)
                {
                    ddlFilterClient.SelectedValue = currentClientId.ToString();
                }
            }
            catch { }
        }

        private void PopulateTargetClients(int currentClientId)
        {
            try
            {
                string sql = @"
                    SELECT u.user_id, ISNULL(cp.business_name, u.full_name) AS business_name, u.full_name, u.email
                    FROM dbo.users u
                    LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                    WHERE u.user_type = 'CLIENT'
                    ORDER BY business_name ASC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);

                cblTargetClients.Items.Clear();
                if (dt != null)
                {
                    foreach (DataRow row in dt.Rows)
                    {
                        string uid = row["user_id"].ToString();
                        string biz = row["business_name"].ToString();
                        string full = row["full_name"].ToString();
                        string display = !string.IsNullOrEmpty(biz) && biz != full
                            ? biz + " (" + full + ")"
                            : full;

                        var item = new ListItem(display, uid);
                        if (uid == currentClientId.ToString())
                        {
                            item.Selected = true;
                        }
                        cblTargetClients.Items.Add(item);
                    }
                }
            }
            catch { }
        }

        protected void ddlFilterClient_SelectedIndexChanged(object sender, EventArgs e)
        {
            int filterId = 0;
            int.TryParse(ddlFilterClient.SelectedValue, out filterId);
            BindFiles(filterId);
        }

        protected void rblShareTarget_SelectedIndexChanged(object sender, EventArgs e)
        {
            pnlClientSelection.Visible = (rblShareTarget.SelectedValue == "MULTIPLE");
        }

        protected void chkSelectAllClients_CheckedChanged(object sender, EventArgs e)
        {
            bool isChecked = chkSelectAllClients.Checked;
            foreach (ListItem item in cblTargetClients.Items)
            {
                item.Selected = isChecked;
            }
        }

        private void BindFiles(int filterClientId)
        {
            try
            {
                string sql = @"
                    SELECT d.document_id, d.document_title, d.original_file_name, d.stored_file_path, d.uploaded_at,
                           ISNULL(cp.business_name, u.full_name) AS client_name
                    FROM dbo.documents d
                    INNER JOIN dbo.users u ON d.client_user_id = u.user_id
                    LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                    WHERE d.document_source = 'CA_SHARED'";

                if (filterClientId > 0)
                {
                    sql += " AND d.client_user_id = @cid";
                }

                sql += " ORDER BY d.uploaded_at DESC";

                SqlParameter[] parameters = filterClientId > 0
                    ? new SqlParameter[] { new SqlParameter("@cid", filterClientId) }
                    : new SqlParameter[0];

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, parameters);

                if (dt != null && dt.Rows.Count > 0)
                {
                    var files = dt.AsEnumerable().Select(r => new SharedFileInfo
                    {
                        DocumentId = Convert.ToInt64(r["document_id"]),
                        Name = r.Field<string>("document_title"),
                        ClientName = r.Field<string>("client_name"),
                        FileName = r.Field<string>("original_file_name") + " (" + r.Field<DateTime>("uploaded_at").ToString("yyyy-MM-dd") + ")",
                        Url = ResolveUrl(r.Field<string>("stored_file_path"))
                    }).ToList();

                    rptShared.DataSource = files;
                    rptShared.DataBind();
                    rptShared.Visible = true;
                    pnlNoDocs.Visible = false;
                }
                else
                {
                    rptShared.Visible = false;
                    pnlNoDocs.Visible = true;
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Failed to load shared documents: " + ex.Message, false);
            }
        }

        protected void btnUpload_Click(object sender, EventArgs e)
        {
            int currentClientId = ResolveClientId();
            int caUserId = ResolveCaUserId();

            if (!fileShared.HasFile)
            {
                ShowMessage("Please select a document to upload.", false);
                return;
            }

            string extension = Path.GetExtension(fileShared.FileName).ToLowerInvariant();
            string[] allowedExtensions = { ".pdf", ".doc", ".docx", ".jpg", ".jpeg", ".png", ".xls", ".xlsx" };

            if (!allowedExtensions.Contains(extension))
            {
                ShowMessage("Only PDF, Word, Excel, JPG and PNG files are allowed.", false);
                return;
            }

            if (fileShared.PostedFile.ContentLength > 100 * 1024 * 1024)
            {
                ShowMessage("File size must be 100 MB or less.", false);
                return;
            }

            // Resolve list of recipient client user IDs
            List<int> targetClientIds = new List<int>();

            if (rblShareTarget.SelectedValue == "CURRENT")
            {
                targetClientIds.Add(currentClientId);
            }
            else if (rblShareTarget.SelectedValue == "ALL")
            {
                try
                {
                    DataTable dtAll = DatabaseConnection.ExecuteDataTable("SELECT user_id FROM dbo.users WHERE user_type = 'CLIENT'");
                    if (dtAll != null)
                    {
                        foreach (DataRow r in dtAll.Rows)
                        {
                            targetClientIds.Add(Convert.ToInt32(r["user_id"]));
                        }
                    }
                }
                catch { }
            }
            else if (rblShareTarget.SelectedValue == "MULTIPLE")
            {
                foreach (ListItem item in cblTargetClients.Items)
                {
                    if (item.Selected && int.TryParse(item.Value, out int uid))
                    {
                        targetClientIds.Add(uid);
                    }
                }
            }

            if (targetClientIds.Count == 0)
            {
                ShowMessage("Please select at least one client to share this document with.", false);
                return;
            }

            try
            {
                string uploadFolder = Server.MapPath("~/Uploads/Documents/");
                if (!Directory.Exists(uploadFolder))
                {
                    Directory.CreateDirectory(uploadFolder);
                }

                string safeName = Guid.NewGuid().ToString("N") + "_" + Path.GetFileName(fileShared.FileName);
                string physicalPath = Path.Combine(uploadFolder, safeName);
                fileShared.SaveAs(physicalPath);

                string relativePath = "~/Uploads/Documents/" + safeName;
                string mimeType = fileShared.PostedFile.ContentType;
                long fileSize = fileShared.PostedFile.ContentLength;

                string customTitle = txtDocTitle.Text.Trim();
                string docTitle = !string.IsNullOrEmpty(customTitle)
                    ? customTitle
                    : Path.GetFileNameWithoutExtension(fileShared.FileName);

                string insertSql = @"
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
                        'CA_SHARED',
                        'VERIFIED',
                        1,
                        SYSDATETIME()
                    )";

                foreach (int cid in targetClientIds)
                {
                    DatabaseConnection.ExecuteNonQuery(insertSql,
                        new SqlParameter("@client_id", cid),
                        new SqlParameter("@uploader_id", caUserId),
                        new SqlParameter("@title", docTitle),
                        new SqlParameter("@orig_name", fileShared.FileName),
                        new SqlParameter("@path", relativePath),
                        new SqlParameter("@mime", (object)mimeType ?? DBNull.Value),
                        new SqlParameter("@size", fileSize)
                    );
                }

                // Notify targeted clients about the shared document
                string targetAudience = rblShareTarget.SelectedValue == "ALL"
                    ? "ALL_CLIENTS"
                    : (targetClientIds.Count > 1 ? "SELECTED_CLIENTS" : "INDIVIDUAL_USER");

                string insNotifSql = @"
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
                    OUTPUT INSERTED.notification_id
                    VALUES (
                        @ca_id,
                        @ntitle,
                        @nmsg,
                        N'DOCUMENT',
                        @audience,
                        N'SENT',
                        SYSDATETIME(),
                        SYSDATETIME()
                    );";

                object newNotifObj = DatabaseConnection.ExecuteScalar(insNotifSql,
                    new SqlParameter("@ca_id", caUserId),
                    new SqlParameter("@ntitle", "Shared Document: " + docTitle),
                    new SqlParameter("@nmsg", "Your CA has shared '" + docTitle + "' (" + fileShared.FileName + ") with you. You can view and download it under Received Documents."),
                    new SqlParameter("@audience", targetAudience)
                );

                if (newNotifObj != null && newNotifObj != DBNull.Value)
                {
                    long notifId = Convert.ToInt64(newNotifObj);
                    foreach (int cid in targetClientIds)
                    {
                        DatabaseConnection.ExecuteNonQuery(
                            @"IF NOT EXISTS (SELECT 1 FROM dbo.notification_recipients WHERE notification_id = @nid AND user_id = @uid)
                              BEGIN
                                  INSERT INTO dbo.notification_recipients (notification_id, user_id, delivery_status, delivered_at)
                                  VALUES (@nid, @uid, N'DELIVERED', SYSDATETIME());
                              END",
                            new SqlParameter("@nid", notifId),
                            new SqlParameter("@uid", cid)
                        );
                    }
                }

                ShowMessage("Document '" + docTitle + "' shared successfully with " + targetClientIds.Count + " client(s).", true);
                txtDocTitle.Text = string.Empty;

                int filterId = 0;
                int.TryParse(ddlFilterClient.SelectedValue, out filterId);
                BindFiles(filterId);
            }
            catch (Exception ex)
            {
                ShowMessage("Error uploading file: " + ex.Message, false);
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
