using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class DocumentProgress : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Response.Cache.SetCacheability(System.Web.HttpCacheability.NoCache);
            Response.Cache.SetNoStore();

            int clientId = ResolveClientId();
            string q = "?client=" + clientId;

            lnkDocuments.NavigateUrl = "DocumentProgress.aspx" + q;
            lnkTickets.NavigateUrl = "TicketProgress.aspx" + q;
            lnkAppointments.NavigateUrl = "AppointmentProgress.aspx" + q;
            lnkServices.NavigateUrl = "ServicesProgress.aspx" + q;

            if (!IsPostBack)
            {
                LoadClientHeader(clientId);
                LoadDocuments(clientId, "");
            }
        }

        protected void txtSearch_TextChanged(object sender, EventArgs e)
        {
            int clientId = ResolveClientId();
            LoadDocuments(clientId, txtSearch.Text.Trim());
        }

        private int ResolveClientId()
        {
            if (int.TryParse(Request.QueryString["client"], out int cid) && cid > 0)
            {
                return cid;
            }

            try
            {
                object obj = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CLIENT' ORDER BY user_id ASC");
                if (obj != null && obj != DBNull.Value) return Convert.ToInt32(obj);
            }
            catch { }

            return 1;
        }

        private void LoadClientHeader(int clientId)
        {
            try
            {
                string sql = @"SELECT u.full_name, ISNULL(cp.business_name, '') AS business_name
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

        private void LoadDocuments(int clientId, string filter)
        {
            try
            {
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
                    sql += " AND (d.document_title LIKE @filter OR d.original_file_name LIKE @filter OR d.verification_remarks LIKE @filter)";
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
                }

                // Split into Rejected, Pending, Approved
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

                DataView dvApproved = new DataView(dt);
                dvApproved.RowFilter = "document_status IN ('VERIFIED', 'APPROVED', 'ARCHIVED')";
                if (dvApproved.Count > 0)
                {
                    rptApproved.DataSource = dvApproved;
                    rptApproved.DataBind();
                    pnlNoApproved.Visible = false;
                }
                else
                {
                    rptApproved.DataSource = null;
                    rptApproved.DataBind();
                    pnlNoApproved.Visible = true;
                }
            }
            catch
            {
                pnlNoRejected.Visible = true;
                pnlNoPending.Visible = true;
                pnlNoApproved.Visible = true;
            }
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
