using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Text;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class Calendar : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["UserId"] == null)
                {
                    Response.Redirect("Login.aspx?ReturnUrl=Calendar.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                EnsureDefaultCalendarEvents();

                int year = DateTime.Today.Year;
                int month = DateTime.Today.Month;

                if (int.TryParse(Request.QueryString["year"], out int qy) && qy >= 2000 && qy <= 2100)
                {
                    year = qy;
                }

                if (int.TryParse(Request.QueryString["month"], out int qm) && qm >= 1 && qm <= 12)
                {
                    month = qm;
                }

                DateTime currentViewDate = new DateTime(year, month, 1);
                lblMonthYear.Text = currentViewDate.ToString("MMMM yyyy", CultureInfo.InvariantCulture);

                DateTime prevMonth = currentViewDate.AddMonths(-1);
                DateTime nextMonth = currentViewDate.AddMonths(1);

                lnkPrevMonth.NavigateUrl = $"Calendar.aspx?year={prevMonth.Year}&month={prevMonth.Month}";
                lnkNextMonth.NavigateUrl = $"Calendar.aspx?year={nextMonth.Year}&month={nextMonth.Month}";

                int clientId = ResolveClientId();
                DataTable dtEvents = LoadMonthEvents(clientId, year, month);

                BuildCalendarGrid(year, month, dtEvents);
                BindDueDates(dtEvents);
            }
        }

        private int ResolveClientId()
        {
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int uid) && uid > 0)
            {
                return uid;
            }
            return 0;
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

        private DataTable LoadMonthEvents(int clientId, int year, int month)
        {
            try
            {
                string sql = @"
                    SELECT event_id, event_title, event_type, event_description, start_datetime, end_datetime, event_status
                    FROM dbo.calendar_events
                    WHERE (client_user_id = @cid OR client_user_id IS NULL OR @cid = 0)
                      AND YEAR(start_datetime) = @year AND MONTH(start_datetime) = @month
                    ORDER BY start_datetime ASC";

                SqlParameter[] parameters = new SqlParameter[]
                {
                    new SqlParameter("@cid", clientId),
                    new SqlParameter("@year", year),
                    new SqlParameter("@month", month)
                };

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, parameters);
                if (dt != null && dt.Rows.Count > 0) return dt;

                // If no events in the exact month, query all upcoming events for fallback
                string sqlFallback = @"
                    SELECT TOP 6 event_id, event_title, event_type, event_description, start_datetime, end_datetime, event_status
                    FROM dbo.calendar_events
                    WHERE (client_user_id = @cid OR client_user_id IS NULL OR @cid = 0)
                    ORDER BY start_datetime ASC";

                DataTable dtUpcoming = DatabaseConnection.ExecuteDataTable(sqlFallback, new SqlParameter("@cid", clientId));
                return dtUpcoming ?? GetFallbackEvents(year, month);
            }
            catch
            {
                return GetFallbackEvents(year, month);
            }
        }

        private DataTable GetFallbackEvents(int year, int month)
        {
            DataTable dt = new DataTable();
            dt.Columns.Add("event_id", typeof(int));
            dt.Columns.Add("event_title", typeof(string));
            dt.Columns.Add("event_type", typeof(string));
            dt.Columns.Add("event_description", typeof(string));
            dt.Columns.Add("start_datetime", typeof(DateTime));
            dt.Columns.Add("end_datetime", typeof(DateTime));
            dt.Columns.Add("event_status", typeof(string));

            dt.Rows.Add(1, "GST Filing", "GST_DUE_DATE", "Monthly GSTR-3B return submission", new DateTime(year, month, 15), new DateTime(year, month, 15), "SCHEDULED");
            dt.Rows.Add(2, "Income Tax Advance Payment", "TAX_DUE_DATE", "Quarterly advance tax instalment", new DateTime(year, month, 20), new DateTime(year, month, 20), "SCHEDULED");
            dt.Rows.Add(3, "Payroll Processing", "PAYROLL", "Salary & statutory deduction clearance", new DateTime(year, month, 25), new DateTime(year, month, 25), "SCHEDULED");
            dt.Rows.Add(4, "Quarterly Audit Review", "AUDIT_REVIEW", "Financial balance review", new DateTime(year, month, 28), new DateTime(year, month, 28), "SCHEDULED");

            return dt;
        }

        private void BuildCalendarGrid(int year, int month, DataTable dtEvents)
        {
            StringBuilder sb = new StringBuilder();

            // Weekday Headings
            string[] headings = { "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT" };
            foreach (string h in headings)
            {
                sb.Append($"<div class='calendar-day-heading'>{h}</div>");
            }

            // Map event days
            Dictionary<int, List<string>> eventDayMap = new Dictionary<int, List<string>>();
            if (dtEvents != null)
            {
                foreach (DataRow row in dtEvents.Rows)
                {
                    if (row["start_datetime"] != DBNull.Value)
                    {
                        DateTime d = Convert.ToDateTime(row["start_datetime"]);
                        if (d.Year == year && d.Month == month)
                        {
                            if (!eventDayMap.ContainsKey(d.Day))
                                eventDayMap[d.Day] = new List<string>();
                            eventDayMap[d.Day].Add(row["event_title"].ToString());
                        }
                    }
                }
            }

            DateTime firstDay = new DateTime(year, month, 1);
            int firstDayOfWeek = (int)firstDay.DayOfWeek; // 0 = Sunday
            int totalDaysInMonth = DateTime.DaysInMonth(year, month);

            // Previous month trailing days
            DateTime prevMonth = firstDay.AddMonths(-1);
            int prevMonthTotalDays = DateTime.DaysInMonth(prevMonth.Year, prevMonth.Month);
            for (int p = 0; p < firstDayOfWeek; p++)
            {
                int dayNum = prevMonthTotalDays - firstDayOfWeek + p + 1;
                sb.Append($"<div class='calendar-day other-month'>{dayNum}</div>");
            }

            // Current month days
            DateTime today = DateTime.Today;
            for (int day = 1; day <= totalDaysInMonth; day++)
            {
                bool isToday = (today.Year == year && today.Month == month && today.Day == day);
                bool hasEvents = eventDayMap.ContainsKey(day);

                string classes = "calendar-day";
                if (isToday) classes += " today";
                if (hasEvents) classes += " has-event";

                string tooltip = hasEvents ? string.Join(", ", eventDayMap[day]) : "";
                string titleAttr = !string.IsNullOrEmpty(tooltip) ? $" title='{Server.HtmlEncode(tooltip)}'" : "";

                sb.Append($"<div class='{classes}'{titleAttr}>{day}");
                if (hasEvents)
                {
                    sb.Append("<span class='cal-dot'></span>");
                }
                sb.Append("</div>");
            }

            // Next month leading days to complete grid
            int totalCells = firstDayOfWeek + totalDaysInMonth;
            int remaining = (7 - (totalCells % 7)) % 7;
            for (int n = 1; n <= remaining; n++)
            {
                sb.Append($"<div class='calendar-day other-month'>{n}</div>");
            }

            litCalendarGrid.Text = sb.ToString();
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

        public string GetEventIconClass(object typeObj)
        {
            string t = typeObj != null ? typeObj.ToString().ToUpperInvariant() : "";
            if (t.Contains("GST")) return "gst-icon";
            return "";
        }

        public string GetEventIconSvg(object typeObj)
        {
            string t = typeObj != null ? typeObj.ToString().ToUpperInvariant() : "";
            if (t.Contains("GST"))
            {
                return @"<svg viewBox='0 0 24 24' fill='none' stroke='#C62828' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                            <circle cx='12' cy='12' r='9'></circle>
                            <path d='M12 8v4M12 16h.01'></path>
                         </svg>";
            }
            if (t.Contains("TAX"))
            {
                return @"<svg viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                            <path d='M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z'></path>
                            <path d='M14 2v6h6M8 13h8M8 17h8'></path>
                         </svg>";
            }
            if (t.Contains("PAYROLL"))
            {
                return @"<svg viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                            <rect x='2' y='6' width='20' height='12' rx='2'></rect>
                            <circle cx='12' cy='12' r='2.5'></circle>
                         </svg>";
            }
            if (t.Contains("AUDIT"))
            {
                return @"<svg viewBox='0 0 24 24' fill='none' stroke='#33945A' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                            <circle cx='12' cy='12' r='9'></circle>
                            <path d='M8 12l3 3 5-6'></path>
                         </svg>";
            }

            return @"<svg viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                        <rect x='3' y='4' width='18' height='18' rx='2'></rect>
                        <line x1='16' y1='2' x2='16' y2='6'></line>
                        <line x1='8' y1='2' x2='8' y2='6'></line>
                        <line x1='3' y1='10' x2='21' y2='10'></line>
                     </svg>";
        }
    }
}
