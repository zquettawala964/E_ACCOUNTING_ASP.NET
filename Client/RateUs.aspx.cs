using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class RateUs : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null)
            {
                Response.Redirect("Login.aspx?ReturnUrl=RateUs.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!IsPostBack)
            {
                LoadRatingStatistics();
                LoadUserExistingRating();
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

        private void LoadRatingStatistics()
        {
            try
            {
                string query = "SELECT COUNT(*) AS total_count, ISNULL(AVG(CAST(rating AS FLOAT)), 5.0) AS avg_rating FROM dbo.ratings";
                DataTable dt = DatabaseConnection.ExecuteDataTable(query);
                if (dt != null && dt.Rows.Count > 0)
                {
                    int total = Convert.ToInt32(dt.Rows[0]["total_count"]);
                    double avg = Convert.ToDouble(dt.Rows[0]["avg_rating"]);
                    lblTotalRatings.Text = total.ToString();
                    lblAvgRating.Text = total > 0 ? avg.ToString("0.0") : "5.0";
                }
            }
            catch
            {
                lblTotalRatings.Text = "0";
                lblAvgRating.Text = "5.0";
            }
        }

        private void LoadUserExistingRating()
        {
            long userId = GetCurrentUserId();
            if (userId <= 0) return;

            string query = "SELECT TOP 1 rating_id, rating, comments, rated_at FROM dbo.ratings WHERE user_id = @uid ORDER BY rated_at DESC";
            DataTable dt = DatabaseConnection.ExecuteDataTable(query, new SqlParameter("@uid", userId));

            if (dt != null && dt.Rows.Count > 0)
            {
                int score = Convert.ToInt32(dt.Rows[0]["rating"]);
                string comments = dt.Rows[0]["comments"] != DBNull.Value ? dt.Rows[0]["comments"].ToString() : string.Empty;
                DateTime ratedAt = Convert.ToDateTime(dt.Rows[0]["rated_at"]);

                hfRating.Value = score.ToString();
                txtRatingComments.Text = comments;

                pnlExistingRatingNotice.Visible = true;
                litPrevStars.Text = new string('★', score) + new string('☆', 5 - score);
                litPrevScore.Text = " (" + score + "/5)";
                litPrevDate.Text = "Submitted on " + ratedAt.ToString("dd MMM yyyy, hh:mm tt") + ". You can update your rating at any time.";
                btnSubmitRating.Text = "Update Review";
            }
            else
            {
                pnlExistingRatingNotice.Visible = false;
                hfRating.Value = "5";
                btnSubmitRating.Text = "Submit Review";
            }
        }

        protected void btnSubmitRating_Click(object sender, EventArgs e)
        {
            long userId = GetCurrentUserId();
            if (userId <= 0)
            {
                Response.Redirect("Login.aspx?ReturnUrl=RateUs.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!byte.TryParse(hfRating.Value, out byte ratingVal) || ratingVal < 1 || ratingVal > 5)
            {
                ratingVal = 5;
            }

            string comments = txtRatingComments.Text?.Trim();

            // Check if user already submitted a rating
            string checkSql = "SELECT TOP 1 rating_id FROM dbo.ratings WHERE user_id = @uid ORDER BY rated_at DESC";
            object existingIdObj = DatabaseConnection.ExecuteScalar(checkSql, new SqlParameter("@uid", userId));

            int rows;
            if (existingIdObj != null && existingIdObj != DBNull.Value)
            {
                long existingRatingId = Convert.ToInt64(existingIdObj);
                string updateSql = @"UPDATE dbo.ratings 
                                     SET rating = @rating, comments = @comments, rated_at = SYSDATETIME() 
                                     WHERE rating_id = @rid";

                rows = DatabaseConnection.ExecuteNonQuery(updateSql,
                    new SqlParameter("@rating", ratingVal),
                    new SqlParameter("@comments", string.IsNullOrEmpty(comments) ? (object)DBNull.Value : comments),
                    new SqlParameter("@rid", existingRatingId)
                );
            }
            else
            {
                string insertSql = @"INSERT INTO dbo.ratings (user_id, rating, comments, rated_at) 
                                     VALUES (@uid, @rating, @comments, SYSDATETIME())";

                rows = DatabaseConnection.ExecuteNonQuery(insertSql,
                    new SqlParameter("@uid", userId),
                    new SqlParameter("@rating", ratingVal),
                    new SqlParameter("@comments", string.IsNullOrEmpty(comments) ? (object)DBNull.Value : comments)
                );
            }

            if (rows > 0)
            {
                ShowMessage("Thank you for your rating! Your review has been saved successfully.", true);
                LoadRatingStatistics();
                LoadUserExistingRating();
            }
            else
            {
                ShowMessage("Unable to save your rating at this time. Please try again.", false);
            }
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            pnlRatingMsg.Visible = true;
            lblRatingMessage.Text = message;
            pnlRatingMsg.CssClass = isSuccess ? "alert-success" : "alert-danger";
        }
    }
}
