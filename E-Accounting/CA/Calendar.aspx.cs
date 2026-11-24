using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Text;
using System.Web;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class Calendar : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            EnsureDefaultCalendarEvents();

            int year = DateTime.Today.Year;
            int month = DateTime.Today.Month;

            if (int.TryParse(Request.QueryString["year"], out int y) &&
                int.TryParse(Request.QueryString["month"], out int m) &&
                m >= 1 && m <= 12 && y >= 1900 && y <= 9999)
            {
                year = y;
                month = m;
            }

            DateTime firstDay = new DateTime(year, month, 1);
            lblMonth.Text = firstDay.ToString("MMMM yyyy", CultureInfo.InvariantCulture);

            DateTime previous = firstDay.AddMonths(-1);
            DateTime next = firstDay.AddMonths(1);

            lnkPrevious.NavigateUrl = $"Calendar.aspx?year={previous.Year}&month={previous.Month}";
            lnkNext.NavigateUrl = $"Calendar.aspx?year={next.Year}&month={next.Month}";

            DataTable dtEvents = LoadCalendarEvents(year, month);

            litCalendar.Text = BuildCalendar(year, month, dtEvents);
            BindDueDates(dtEvents);
        }

        private void EnsureDefaultCalendarEvents()
        {
            try
            {
                string checkSql = "SELECT COUNT(*) FROM dbo.calendar_events";
                int count = Convert.ToInt32(DatabaseConnection.ExecuteScalar(checkSql) ?? 0);
                if (count == 0)
                {
                    string seedSql = @"
                        DECLARE @ca_uid BIGINT = (SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id ASC);
                        DECLARE @client_uid BIGINT = (SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CLIENT' ORDER BY user_id ASC);
                        IF @ca_uid IS NULL SET @ca_uid = 1;

                        DECLARE @now DATETIME2(0) = SYSDATETIME();
                        DECLARE @y INT = YEAR(@now);
                        DECLARE @m INT = MONTH(@now);

                        INSERT INTO dbo.calendar_events (owner_user_id, client_user_id, event_title, event_type, event_description, start_datetime, end_datetime, event_status)
                        VALUES
                        (@ca_uid, @client_uid, 'TDS Return Filing (24Q/26Q)', 'TAX_DUE_DATE', 'Quarterly statement of deduction of tax at source.', DATETIMEFROMPARTS(@y, @m, 7, 10, 0, 0, 0), DATETIMEFROMPARTS(@y, @m, 7, 18, 0, 0, 0), 'COMPLETED'),
                        (@ca_uid, @client_uid, 'Client Strategy Consultation', 'APPOINTMENT', 'Annual tax planning and advisory session with CA.', DATETIMEFROMPARTS(@y, @m, 12, 11, 0, 0, 0), DATETIMEFROMPARTS(@y, @m, 12, 12, 0, 0, 0), 'SCHEDULED'),
                        (@ca_uid, @client_uid, 'GST Filing (GSTR-3B)', 'GST_DUE_DATE', 'Monthly summary return filing deadline for regular taxpayers.', DATETIMEFROMPARTS(@y, @m, 15, 18, 0, 0, 0), DATETIMEFROMPARTS(@y, @m, 15, 23, 59, 0, 0), 'SCHEDULED'),
                        (@ca_uid, @client_uid, 'Income Tax Advance Payment', 'TAX_DUE_DATE', 'Quarterly advance tax instalment submission.', DATETIMEFROMPARTS(@y, @m, 20, 17, 0, 0, 0), DATETIMEFROMPARTS(@y, @m, 20, 23, 59, 0, 0), 'SCHEDULED'),
                        (@ca_uid, @client_uid, 'Payroll Processing & EPF', 'PAYROLL', 'Monthly payroll reconciliation, salary disbursement and PF deposit.', DATETIMEFROMPARTS(@y, @m, 25, 12, 0, 0, 0), DATETIMEFROMPARTS(@y, @m, 25, 18, 0, 0, 0), 'SCHEDULED'),
                        (@ca_uid, @client_uid, 'Quarterly Audit Review', 'AUDIT_REVIEW', 'Comprehensive audit documentation and balance sheet verification.', DATETIMEFROMPARTS(@y, @m, 28, 14, 0, 0, 0), DATETIMEFROMPARTS(@y, @m, 28, 16, 30, 0, 0), 'SCHEDULED');
                    ";
                    DatabaseConnection.ExecuteNonQuery(seedSql);
                }
            }
            catch
            {
            }
        }

        private DataTable LoadCalendarEvents(int year, int month)
        {
            try
            {
                string sql = @"
                    SELECT e.event_id, e.event_title, e.event_type, e.event_description, e.start_datetime, e.end_datetime, e.event_status,
                           ISNULL(cp.business_name, u.full_name) AS client_name
                    FROM dbo.calendar_events e
                    LEFT JOIN dbo.users u ON e.client_user_id = u.user_id
                    LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                    WHERE YEAR(e.start_datetime) = @year AND MONTH(e.start_datetime) = @month
                    ORDER BY e.start_datetime ASC";

                SqlParameter[] parameters = new SqlParameter[]
                {
                    new SqlParameter("@year", year),
                    new SqlParameter("@month", month)
                };

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, parameters);
                if (dt != null && dt.Rows.Count > 0) return dt;

                // Fallback to any recent events
                string sqlFallback = @"
                    SELECT TOP 8 e.event_id, e.event_title, e.event_type, e.event_description, e.start_datetime, e.end_datetime, e.event_status,
                           ISNULL(cp.business_name, u.full_name) AS client_name
                    FROM dbo.calendar_events e
                    LEFT JOIN dbo.users u ON e.client_user_id = u.user_id
                    LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                    ORDER BY e.start_datetime ASC";

                DataTable dtRecent = DatabaseConnection.ExecuteDataTable(sqlFallback);
                return dtRecent ?? new DataTable();
            }
            catch
            {
                return new DataTable();
            }
        }

        private string BuildCalendar(int year, int month, DataTable dtEvents)
        {
            StringBuilder html = new StringBuilder();

            html.Append("<table class='calendar-table'><thead><tr>");
            string[] days = { "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT" };
            foreach (string day in days)
                html.Append("<th>" + day + "</th>");
            html.Append("</tr></thead><tbody>");

            // Build day to event map
            Dictionary<int, DataRow> dayEventMap = new Dictionary<int, DataRow>();
            if (dtEvents != null)
            {
                foreach (DataRow row in dtEvents.Rows)
                {
                    if (row["start_datetime"] != DBNull.Value)
                    {
                        DateTime d = Convert.ToDateTime(row["start_datetime"]);
                        if (d.Year == year && d.Month == month)
                        {
                            if (!dayEventMap.ContainsKey(d.Day))
                                dayEventMap[d.Day] = row;
                        }
                    }
                }
            }

            DateTime first = new DateTime(year, month, 1);
            int offset = (int)first.DayOfWeek;
            int totalDays = DateTime.DaysInMonth(year, month);
            int dayNumber = 1;

            for (int row = 0; row < 6; row++)
            {
                html.Append("<tr>");

                for (int col = 0; col < 7; col++)
                {
                    html.Append("<td>");

                    if ((row > 0 || col >= offset) && dayNumber <= totalDays)
                    {
                        if (dayEventMap.ContainsKey(dayNumber))
                        {
                            DataRow erow = dayEventMap[dayNumber];
                            string eventTitle = erow["event_title"].ToString();
                            string eventId = erow["event_id"].ToString();
                            string url = $"CalendarClient.aspx?event_id={eventId}&event={HttpUtility.UrlEncode(eventTitle)}";

                            html.Append($"<a href='{url}' title='{HttpUtility.HtmlEncode(eventTitle)}' style='color:#175CD3; font-weight:700;'>");
                            html.Append(dayNumber + " <span style='display:inline-block; width:5px; height:5px; background:#175CD3; border-radius:50%; vertical-align:middle;'></span>");
                            html.Append("</a>");
                        }
                        else
                        {
                            html.Append(dayNumber);
                        }

                        dayNumber++;
                    }

                    html.Append("</td>");
                }

                html.Append("</tr>");
                if (dayNumber > totalDays) break;
            }

            html.Append("</tbody></table>");
            return html.ToString();
        }

        private void BindDueDates(DataTable dtEvents)
        {
            if (dtEvents != null && dtEvents.Rows.Count > 0)
            {
                rptDueDates.DataSource = dtEvents;
                rptDueDates.DataBind();
                pnlNoDueDates.Visible = false;
            }
            else
            {
                rptDueDates.DataSource = null;
                rptDueDates.DataBind();
                pnlNoDueDates.Visible = true;
            }
        }
    }
}
