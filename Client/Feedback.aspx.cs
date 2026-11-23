using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class Feedback : Page
    {
        private static readonly string[] ValidCategories = { "SUGGESTION", "BUG_REPORT", "SERVICE", "SUPPORT", "GENERAL", "OTHER" };

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null)
            {
                Response.Redirect("Login.aspx?ReturnUrl=Feedback.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!IsPostBack)
            {
                LoadFeedbackHistory();
            }
        }

        private long GetCurrentUserId()
        {
            if (Session["UserId"] != null && long.TryParse(Session["UserId"].ToString(), out long uid))
            {
                return uid;
            }
            return 0;
        }

        private void LoadFeedbackHistory()
        {
            long userId = GetCurrentUserId();
            if (userId <= 0) return;

            string query = @"SELECT feedback_id, feedback_category, subject, comments, feedback_status, submitted_at 
                             FROM dbo.feedback 
                             WHERE user_id = @uid 
                             ORDER BY submitted_at DESC";

            DataTable dt = DatabaseConnection.ExecuteDataTable(query, new SqlParameter("@uid", userId));

            if (dt != null && dt.Rows.Count > 0)
            {
                rptFeedbackHistory.DataSource = dt;
                rptFeedbackHistory.DataBind();
                rptFeedbackHistory.Visible = true;
                pnlNoFeedback.Visible = false;
                lblHistoryCount.Text = dt.Rows.Count + (dt.Rows.Count == 1 ? " entry" : " entries");
            }
            else
            {
                rptFeedbackHistory.Visible = false;
                pnlNoFeedback.Visible = true;
                lblHistoryCount.Text = "0 entries";
            }
        }

        protected void btnSubmitFeedback_Click(object sender, EventArgs e)
        {
            long userId = GetCurrentUserId();
            if (userId <= 0)
            {
                Response.Redirect("Login.aspx?ReturnUrl=Feedback.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            string rawCategory = ddlCategory.SelectedValue?.Trim().ToUpperInvariant();
            string category = NormalizeCategory(rawCategory);
            string subject = txtSubject.Text?.Trim();
            string comments = txtComments.Text?.Trim();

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
                    new SqlParameter("@uid", userId),
                    new SqlParameter("@cat", category),
                    new SqlParameter("@sub", subject),
                    new SqlParameter("@comm", comments)
                );

                if (rows > 0)
                {
                    ShowMessage("Thank you! Your feedback has been submitted successfully.", true);
                    txtSubject.Text = string.Empty;
                    txtComments.Text = string.Empty;
                    ddlCategory.SelectedIndex = 0;
                    LoadFeedbackHistory();
                }
                else
                {
                    ShowMessage("An error occurred while submitting your feedback. Please try again.", false);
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

        private void ShowMessage(string message, bool isSuccess)
        {
            pnlFeedbackMsg.Visible = true;
            lblFeedbackMessage.Text = message;
            pnlFeedbackMsg.CssClass = isSuccess ? "alert-success" : "alert-danger";
        }

        public string GetStatusBadgeClass(string status)
        {
            if (string.IsNullOrEmpty(status)) return "feedback-status-badge status-submitted";
            switch (status.ToUpperInvariant())
            {
                case "UNDER_REVIEW":
                    return "feedback-status-badge status-under-review";
                case "RESPONDED":
                    return "feedback-status-badge status-responded";
                case "CLOSED":
                    return "feedback-status-badge status-closed";
                default:
                    return "feedback-status-badge status-submitted";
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
