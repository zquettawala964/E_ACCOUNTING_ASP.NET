using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace E_Accounting.CA
{
    public partial class Feedback : Page
    {
        private static readonly string[] ValidCategories = { "SUGGESTION", "BUG_REPORT", "SERVICE", "SUPPORT", "GENERAL", "OTHER" };

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadFeedbackInbox();
            }
        }

        private long GetCurrentUserId()
        {
            if (Session["UserId"] != null && long.TryParse(Session["UserId"].ToString(), out long uid) && uid > 0)
            {
                return uid;
            }

            object obj = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id ASC");
            return (obj != null && obj != DBNull.Value) ? Convert.ToInt64(obj) : 2;
        }

        private void LoadFeedbackInbox()
        {
            string filter = ddlFilterStatus.SelectedValue;
            string query = @"SELECT f.feedback_id, f.user_id, f.feedback_category, f.subject, f.comments, f.feedback_status, f.submitted_at,
                                    ISNULL(u.full_name, 'Client #' + CAST(f.user_id AS VARCHAR)) AS user_name,
                                    ISNULL(u.email, '') AS user_email,
                                    ISNULL(u.user_type, 'CLIENT') AS user_type
                             FROM dbo.feedback f
                             LEFT JOIN dbo.users u ON f.user_id = u.user_id ";

            DataTable dt;
            if (filter != "ALL")
            {
                query += " WHERE f.feedback_status = @status ORDER BY f.submitted_at DESC";
                dt = DatabaseConnection.ExecuteDataTable(query, new SqlParameter("@status", filter));
            }
            else
            {
                query += " ORDER BY f.submitted_at DESC";
                dt = DatabaseConnection.ExecuteDataTable(query);
            }

            if (dt != null && dt.Rows.Count > 0)
            {
                rptFeedbackInbox.DataSource = dt;
                rptFeedbackInbox.DataBind();
                rptFeedbackInbox.Visible = true;
                pnlNoFeedbackData.Visible = false;
                lblInboxCount.Text = dt.Rows.Count + (dt.Rows.Count == 1 ? " record" : " records");
            }
            else
            {
                rptFeedbackInbox.Visible = false;
                pnlNoFeedbackData.Visible = true;
                lblInboxCount.Text = "0 records";
            }
        }

        protected void ddlFilterStatus_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadFeedbackInbox();
        }

        protected void btnSubmitCaFeedback_Click(object sender, EventArgs e)
        {
            long caUserId = GetCurrentUserId();

            string rawCategory = ddlCaCategory.SelectedValue?.Trim().ToUpperInvariant();
            string category = NormalizeCategory(rawCategory);
            string subject = txtCaSubject.Text?.Trim();
            string comments = txtCaComments.Text?.Trim();

            if (string.IsNullOrWhiteSpace(comments))
            {
                ShowMessage("Please enter your comments before submitting.", false);
                return;
            }

            if (string.IsNullOrEmpty(subject))
            {
                subject = FormatCategoryDisplay(category);
            }

            if (subject.Length > 200)
            {
                subject = subject.Substring(0, 200);
            }

            string insertSql = @"INSERT INTO dbo.feedback 
                                 (user_id, feedback_category, subject, comments, feedback_status, submitted_at)
                                 VALUES (@uid, @cat, @sub, @comm, 'SUBMITTED', SYSDATETIME())";

            try
            {
                int rows = DatabaseConnection.ExecuteNonQuery(insertSql,
                    new SqlParameter("@uid", caUserId),
                    new SqlParameter("@cat", category),
                    new SqlParameter("@sub", subject),
                    new SqlParameter("@comm", comments)
                );

                if (rows > 0)
                {
                    ShowMessage("Feedback submitted successfully to the database.", true);
                    txtCaSubject.Text = string.Empty;
                    txtCaComments.Text = string.Empty;
                    ddlCaCategory.SelectedIndex = 0;
                    LoadFeedbackInbox();
                }
                else
                {
                    ShowMessage("Unable to submit feedback at this moment.", false);
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Submission error: " + ex.Message, false);
            }
        }

        private string NormalizeCategory(string cat)
        {
            if (string.IsNullOrEmpty(cat)) return "SUGGESTION";
            foreach (string valid in ValidCategories)
            {
                if (string.Equals(valid, cat, StringComparison.OrdinalIgnoreCase))
                {
                    return valid;
                }
            }
            if (cat.Contains("BUG") || cat.Contains("ISSUE")) return "BUG_REPORT";
            if (cat.Contains("SERVICE")) return "SERVICE";
            if (cat.Contains("SUPPORT")) return "SUPPORT";
            if (cat.Contains("SUGGEST")) return "SUGGESTION";
            if (cat.Contains("GENERAL")) return "GENERAL";
            return "OTHER";
        }

        protected void rptFeedbackInbox_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (long.TryParse(e.CommandArgument?.ToString(), out long feedbackId))
            {
                string newStatus = null;
                if (e.CommandName == "SetUnderReview")
                {
                    newStatus = "UNDER_REVIEW";
                }
                else if (e.CommandName == "SetResponded")
                {
                    newStatus = "RESPONDED";
                }
                else if (e.CommandName == "SetClosed")
                {
                    newStatus = "CLOSED";
                }

                if (!string.IsNullOrEmpty(newStatus))
                {
                    DatabaseConnection.ExecuteNonQuery("UPDATE dbo.feedback SET feedback_status = @status WHERE feedback_id = @fid",
                        new SqlParameter("@status", newStatus),
                        new SqlParameter("@fid", feedbackId)
                    );
                    ShowMessage("Feedback #" + feedbackId + " marked as " + FormatStatusDisplay(newStatus) + ".", true);
                    LoadFeedbackInbox();
                }
            }
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            pnlFeedbackMsg.Visible = true;
            lblFeedbackMessage.Text = message;
            pnlFeedbackMsg.CssClass = isSuccess ? "alert-success" : "alert-danger";
        }

        public string GetStatusClass(string status)
        {
            if (string.IsNullOrEmpty(status)) return "status-pill status-submitted";
            switch (status.ToUpperInvariant())
            {
                case "UNDER_REVIEW":
                    return "status-pill status-under-review";
                case "RESPONDED":
                    return "status-pill status-responded";
                case "CLOSED":
                    return "status-pill status-closed";
                default:
                    return "status-pill status-submitted";
            }
        }

        public string FormatStatusDisplay(object statusObj)
        {
            if (statusObj == null || statusObj == DBNull.Value) return "SUBMITTED";
            string s = statusObj.ToString().Trim().ToUpperInvariant();
            switch (s)
            {
                case "UNDER_REVIEW":
                    return "Under Review";
                case "RESPONDED":
                    return "Responded";
                case "CLOSED":
                    return "Closed";
                default:
                    return "Submitted";
            }
        }

        public string FormatCategoryDisplay(object catObj)
        {
            if (catObj == null || catObj == DBNull.Value) return "General Suggestion";
            string c = catObj.ToString().Trim().ToUpperInvariant();
            switch (c)
            {
                case "SUGGESTION":
                    return "Suggestion";
                case "BUG_REPORT":
                    return "Bug Report";
                case "SERVICE":
                    return "Service";
                case "SUPPORT":
                    return "Support";
                case "GENERAL":
                    return "General";
                case "OTHER":
                    return "Other";
                default:
                    return c;
            }
        }

        public string FormatDate(object dateObj)
        {
            if (dateObj == null || dateObj == DBNull.Value) return string.Empty;
            if (DateTime.TryParse(dateObj.ToString(), out DateTime dt))
            {
                return dt.ToString("dd MMM yyyy, hh:mm tt");
            }
            return dateObj.ToString();
        }
    }
}
