using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.HtmlControls;
using System.Web.UI.WebControls;

namespace E_Accounting.CA
{
    public partial class RateUs : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadRatingMetrics();
                LoadRecentReviews();
                LoadExistingCaRating();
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

        private void LoadRatingMetrics()
        {
            try
            {
                string countSql = "SELECT COUNT(*) AS total_count, ISNULL(AVG(CAST(rating AS FLOAT)), 5.0) AS avg_rating FROM dbo.ratings";
                DataTable dtTotal = DatabaseConnection.ExecuteDataTable(countSql);

                int totalCount = 0;
                double avgRating = 5.0;

                if (dtTotal != null && dtTotal.Rows.Count > 0)
                {
                    totalCount = Convert.ToInt32(dtTotal.Rows[0]["total_count"]);
                    avgRating = Convert.ToDouble(dtTotal.Rows[0]["avg_rating"]);
                }

                lblAvgRatingBig.Text = totalCount > 0 ? avgRating.ToString("0.0") : "5.0";
                lblTotalCountText.Text = totalCount + (totalCount == 1 ? " total review" : " total reviews");

                int roundStars = (int)Math.Round(avgRating);
                if (roundStars < 1) roundStars = 1;
                if (roundStars > 5) roundStars = 5;
                litStarsBig.Text = new string('★', roundStars) + new string('☆', 5 - roundStars);

                // Distribution
                string distSql = "SELECT rating, COUNT(*) AS cnt FROM dbo.ratings GROUP BY rating";
                DataTable dtDist = DatabaseConnection.ExecuteDataTable(distSql);

                int c1 = 0, c2 = 0, c3 = 0, c4 = 0, c5 = 0;
                if (dtDist != null)
                {
                    foreach (DataRow r in dtDist.Rows)
                    {
                        int score = Convert.ToInt32(r["rating"]);
                        int cnt = Convert.ToInt32(r["cnt"]);
                        if (score == 1) c1 = cnt;
                        else if (score == 2) c2 = cnt;
                        else if (score == 3) c3 = cnt;
                        else if (score == 4) c4 = cnt;
                        else if (score == 5) c5 = cnt;
                    }
                }

                lblCount1.Text = c1.ToString();
                lblCount2.Text = c2.ToString();
                lblCount3.Text = c3.ToString();
                lblCount4.Text = c4.ToString();
                lblCount5.Text = c5.ToString();

                int maxCount = totalCount > 0 ? totalCount : 1;
                bar1.Style["width"] = ((c1 * 100) / maxCount) + "%";
                bar2.Style["width"] = ((c2 * 100) / maxCount) + "%";
                bar3.Style["width"] = ((c3 * 100) / maxCount) + "%";
                bar4.Style["width"] = ((c4 * 100) / maxCount) + "%";
                bar5.Style["width"] = ((c5 * 100) / maxCount) + "%";
            }
            catch
            {
                lblAvgRatingBig.Text = "5.0";
                lblTotalCountText.Text = "0 total reviews";
            }
        }

        private void LoadRecentReviews()
        {
            string query = @"SELECT TOP 20 r.rating_id, r.user_id, r.rating, r.comments, r.rated_at,
                                    ISNULL(u.full_name, 'Client #' + CAST(r.user_id AS VARCHAR)) AS user_name,
                                    ISNULL(u.email, '') AS user_email
                             FROM dbo.ratings r
                             LEFT JOIN dbo.users u ON r.user_id = u.user_id
                             ORDER BY r.rated_at DESC";

            DataTable dt = DatabaseConnection.ExecuteDataTable(query);
            if (dt != null && dt.Rows.Count > 0)
            {
                rptRecentReviews.DataSource = dt;
                rptRecentReviews.DataBind();
                rptRecentReviews.Visible = true;
                pnlNoReviews.Visible = false;
                lblReviewsListCount.Text = dt.Rows.Count + (dt.Rows.Count == 1 ? " review" : " reviews");
            }
            else
            {
                rptRecentReviews.Visible = false;
                pnlNoReviews.Visible = true;
                lblReviewsListCount.Text = "0 reviews";
            }
        }

        private void LoadExistingCaRating()
        {
            long userId = GetCurrentUserId();
            string query = "SELECT TOP 1 rating_id, rating, comments FROM dbo.ratings WHERE user_id = @uid ORDER BY rated_at DESC";
            DataTable dt = DatabaseConnection.ExecuteDataTable(query, new SqlParameter("@uid", userId));

            if (dt != null && dt.Rows.Count > 0)
            {
                hfCaRating.Value = dt.Rows[0]["rating"].ToString();
                txtCaReviewComments.Text = dt.Rows[0]["comments"] != DBNull.Value ? dt.Rows[0]["comments"].ToString() : string.Empty;
                btnSubmitCaRating.Text = "Update Review";
            }
            else
            {
                hfCaRating.Value = "5";
                btnSubmitCaRating.Text = "Submit Review";
            }
        }

        protected void btnSubmitCaRating_Click(object sender, EventArgs e)
        {
            long userId = GetCurrentUserId();

            if (!byte.TryParse(hfCaRating.Value, out byte ratingVal) || ratingVal < 1 || ratingVal > 5)
            {
                ratingVal = 5;
            }

            string comments = txtCaReviewComments.Text?.Trim();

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
                ShowMessage("Your review has been successfully saved to the database.", true);
                LoadRatingMetrics();
                LoadRecentReviews();
                LoadExistingCaRating();
            }
            else
            {
                ShowMessage("Unable to save rating at this moment. Please try again.", false);
            }
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            pnlRatingMsg.Visible = true;
            lblRatingMessage.Text = message;
            pnlRatingMsg.CssClass = isSuccess ? "alert-success" : "alert-danger";
        }

        public string GetStarString(object ratingObj)
        {
            if (ratingObj == null || ratingObj == DBNull.Value) return "★★★★★";
            if (int.TryParse(ratingObj.ToString(), out int r))
            {
                if (r < 1) r = 1;
                if (r > 5) r = 5;
                return new string('★', r) + new string('☆', 5 - r);
            }
            return "★★★★★";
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
