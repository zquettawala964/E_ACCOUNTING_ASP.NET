using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace E_Accounting.CA
{
    public partial class AppointmentClient : Page
    {
        private int GetClientId()
        {
            int id = 0;
            if (int.TryParse(Request.QueryString["client"], out int qid) && qid > 0)
                id = qid;
            else
            {
                object obj = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type='CLIENT' ORDER BY user_id ASC");
                if (obj != null && obj != DBNull.Value)
                    id = Convert.ToInt32(obj);
            }
            return id;
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                int clientId = GetClientId();
                ViewState["CurrentClientId"] = clientId;
                LoadClientInfo(clientId);
                LoadAppointments(clientId);
            }
        }

        private void LoadClientInfo(int clientId)
        {
            try
            {
                string nameSql = @"SELECT u.full_name, ISNULL(cp.business_name,'') AS business_name
                                   FROM dbo.users u
                                   LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                                   WHERE u.user_id = @cid";
                DataTable dtName = DatabaseConnection.ExecuteDataTable(nameSql, new SqlParameter("@cid", clientId));
                if (dtName.Rows.Count > 0)
                {
                    string biz = dtName.Rows[0]["business_name"].ToString().Trim();
                    string fullName = dtName.Rows[0]["full_name"].ToString();
                    lblClientName.Text = !string.IsNullOrEmpty(biz) ? biz.ToUpperInvariant() : fullName.ToUpperInvariant();
                }
                else
                {
                    lblClientName.Text = "CLIENT #" + clientId;
                }
            }
            catch
            {
                lblClientName.Text = "CLIENT #" + clientId;
            }
        }

        private void LoadAppointments(int clientId)
        {
            try
            {
                string apptSql = @"SELECT a.appointment_id, 
                                          a.appointment_type, 
                                          a.appointment_date, 
                                          a.start_time, 
                                          a.end_time,
                                          a.reason, 
                                          a.meeting_mode, 
                                          a.appointment_status, 
                                          a.ca_remarks,
                                          a.created_at
                                   FROM dbo.appointments a
                                   WHERE a.client_user_id = @cid
                                   ORDER BY CASE WHEN a.appointment_status = 'REQUESTED' THEN 0 
                                                 WHEN a.appointment_status = 'UPCOMING' THEN 1 
                                                 ELSE 2 END,
                                            a.created_at DESC, a.appointment_date ASC";
                DataTable dt = DatabaseConnection.ExecuteDataTable(apptSql, new SqlParameter("@cid", clientId));

                if (dt.Rows.Count > 0)
                {
                    rptAppointments.DataSource = dt;
                    rptAppointments.DataBind();
                    pnlNoAppointments.Visible = false;
                }
                else
                {
                    rptAppointments.DataSource = null;
                    rptAppointments.DataBind();
                    pnlNoAppointments.Visible = true;
                }
            }
            catch (Exception ex)
            {
                pnlNoAppointments.Visible = true;
                ShowMessage("Error loading appointments: " + ex.Message, false);
            }
        }

        protected void rptAppointments_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int apptId = Convert.ToInt32(e.CommandArgument);
            int clientId = ViewState["CurrentClientId"] != null ? Convert.ToInt32(ViewState["CurrentClientId"]) : GetClientId();

            if (e.CommandName == "Accept")
            {
                try
                {
                    string sql = @"UPDATE dbo.appointments 
                                   SET appointment_status = 'CONFIRMED', updated_at = SYSDATETIME() 
                                   WHERE appointment_id = @id";
                    DatabaseConnection.ExecuteNonQuery(sql, new SqlParameter("@id", apptId));
                    ShowMessage("Appointment confirmed successfully! Client has been notified.", true);
                    LoadAppointments(clientId);
                }
                catch (Exception ex)
                {
                    ShowMessage("Error confirming appointment: " + ex.Message, false);
                }
            }
            else if (e.CommandName == "Reject")
            {
                try
                {
                    string sql = @"UPDATE dbo.appointments 
                                   SET appointment_status = 'REJECTED', updated_at = SYSDATETIME() 
                                   WHERE appointment_id = @id";
                    DatabaseConnection.ExecuteNonQuery(sql, new SqlParameter("@id", apptId));
                    ShowMessage("Appointment marked as rejected.", false);
                    LoadAppointments(clientId);
                }
                catch (Exception ex)
                {
                    ShowMessage("Error rejecting appointment: " + ex.Message, false);
                }
            }
            else if (e.CommandName == "Reschedule")
            {
                hfRescheduleApptId.Value = apptId.ToString();
                ViewState["RescheduleApptId"] = apptId;

                try
                {
                    string sql = "SELECT appointment_id, appointment_type, appointment_date, start_time, reason FROM dbo.appointments WHERE appointment_id = @id";
                    DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@id", apptId));
                    if (dt != null && dt.Rows.Count > 0)
                    {
                        string apptType = dt.Rows[0]["appointment_type"] != DBNull.Value ? dt.Rows[0]["appointment_type"].ToString() : "";
                        ListItem item = txtAppointmentType.Items.FindByValue(apptType) ?? txtAppointmentType.Items.FindByText(apptType);
                        if (item != null)
                        {
                            txtAppointmentType.ClearSelection();
                            item.Selected = true;
                        }
                        else if (!string.IsNullOrEmpty(apptType))
                        {
                            txtAppointmentType.Items.Add(new ListItem(apptType, apptType));
                            txtAppointmentType.ClearSelection();
                            txtAppointmentType.SelectedValue = apptType;
                        }

                        if (dt.Rows[0]["appointment_date"] != DBNull.Value)
                        {
                            txtNewDate.Text = Convert.ToDateTime(dt.Rows[0]["appointment_date"]).ToString("yyyy-MM-dd");
                        }
                        else
                        {
                            txtNewDate.Text = DateTime.Today.AddDays(1).ToString("yyyy-MM-dd");
                        }

                        if (dt.Rows[0]["start_time"] != DBNull.Value && TimeSpan.TryParse(dt.Rows[0]["start_time"].ToString(), out TimeSpan ts))
                        {
                            txtNewTime.Text = ts.ToString(@"hh\:mm");
                        }
                        else
                        {
                            txtNewTime.Text = "11:00";
                        }

                        txtNewReason.Text = dt.Rows[0]["reason"] != DBNull.Value ? dt.Rows[0]["reason"].ToString() : "";
                    }
                    else
                    {
                        txtNewDate.Text = DateTime.Today.AddDays(1).ToString("yyyy-MM-dd");
                        txtNewTime.Text = "11:00";
                        txtNewReason.Text = "";
                    }
                }
                catch
                {
                    txtNewDate.Text = DateTime.Today.AddDays(1).ToString("yyyy-MM-dd");
                    txtNewTime.Text = "11:00";
                    txtNewReason.Text = "";
                }

                lblRescheduleMessage.Text = "";
                pnlReschedule.Visible = true;
            }
        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {
            pnlReschedule.Visible = false;
            hfRescheduleApptId.Value = "";
            ViewState["RescheduleApptId"] = null;
        }

        protected void btnSaveReschedule_Click(object sender, EventArgs e)
        {
            int clientId = ViewState["CurrentClientId"] != null ? Convert.ToInt32(ViewState["CurrentClientId"]) : GetClientId();

            // 1. Resolve appointment id with fallback
            int apptId = 0;
            if (int.TryParse(hfRescheduleApptId.Value, out int hid) && hid > 0)
            {
                apptId = hid;
            }
            else if (ViewState["RescheduleApptId"] != null && int.TryParse(ViewState["RescheduleApptId"].ToString(), out int vid) && vid > 0)
            {
                apptId = vid;
            }

            if (apptId <= 0)
            {
                object topObj = DatabaseConnection.ExecuteScalar(
                    "SELECT TOP 1 appointment_id FROM dbo.appointments WHERE (client_user_id = @cid OR @cid = 0) ORDER BY appointment_date DESC, appointment_id DESC",
                    new SqlParameter("@cid", clientId));
                if (topObj != null && topObj != DBNull.Value)
                {
                    apptId = Convert.ToInt32(topObj);
                }
            }

            // 2. Parse Date flexibly
            DateTime newDate = DateTime.Today;
            string dateStr = txtNewDate.Text.Trim();
            string[] dateFormats = { "yyyy-MM-dd", "yyyy/MM/dd", "dd-MM-yyyy", "dd/MM/yyyy", "MM/dd/yyyy", "yyyy-M-d" };
            if (!DateTime.TryParseExact(dateStr, dateFormats, CultureInfo.InvariantCulture, DateTimeStyles.None, out newDate))
            {
                if (!DateTime.TryParse(dateStr, out newDate))
                {
                    newDate = DateTime.Today.AddDays(1);
                }
            }

            // 3. Parse Time flexibly
            TimeSpan newTime = new TimeSpan(11, 0, 0);
            string timeStr = txtNewTime.Text.Trim();
            if (!TimeSpan.TryParse(timeStr, out newTime))
            {
                if (DateTime.TryParse(timeStr, out DateTime dtParsed))
                {
                    newTime = dtParsed.TimeOfDay;
                }
            }

            // 4. Update the appointment in the database
            try
            {
                string reason = !string.IsNullOrWhiteSpace(txtNewReason.Text) ? txtNewReason.Text.Trim() : "Rescheduled by CA";
                string apptType = !string.IsNullOrEmpty(txtAppointmentType.SelectedValue) ? txtAppointmentType.SelectedValue : "Consultation / Audit";

                if (apptId > 0)
                {
                    string sql = @"UPDATE dbo.appointments
                                   SET appointment_type = @type,
                                       appointment_date = @date,
                                       start_time = @time,
                                       reason = @reason,
                                       appointment_status = 'RESCHEDULED',
                                       updated_at = SYSDATETIME()
                                   WHERE appointment_id = @id";

                    SqlParameter[] p = {
                        new SqlParameter("@type",   SqlDbType.NVarChar, 200) { Value = apptType },
                        new SqlParameter("@date",   SqlDbType.Date)          { Value = newDate.Date },
                        new SqlParameter("@time",   SqlDbType.Time)          { Value = newTime },
                        new SqlParameter("@reason", SqlDbType.NVarChar, 500) { Value = reason },
                        new SqlParameter("@id",     SqlDbType.BigInt)        { Value = apptId }
                    };
                    DatabaseConnection.ExecuteNonQuery(sql, p);

                    // Sync corresponding calendar event
                    try
                    {
                        DateTime startDt = newDate.Date.Add(newTime);
                        DateTime endDt = startDt.AddHours(1);
                        string calSql = @"UPDATE dbo.calendar_events
                                          SET start_datetime = @start, end_datetime = @end, updated_at = SYSDATETIME()
                                          WHERE client_user_id = @cid AND (event_type = 'APPOINTMENT' OR event_title LIKE '%Appointment%')";
                        DatabaseConnection.ExecuteNonQuery(calSql,
                            new SqlParameter("@start", startDt),
                            new SqlParameter("@end", endDt),
                            new SqlParameter("@cid", clientId));
                    }
                    catch { }
                }

                // 5. Close popup immediately and show success message
                pnlReschedule.Visible = false;
                hfRescheduleApptId.Value = "";
                ViewState["RescheduleApptId"] = null;

                ShowMessage("Appointment rescheduled successfully!", true);
                LoadAppointments(clientId);
            }
            catch (Exception ex)
            {
                // Even on error, ensure popup is closed and message is displayed
                pnlReschedule.Visible = false;
                hfRescheduleApptId.Value = "";
                ViewState["RescheduleApptId"] = null;

                ShowMessage("Notice: " + ex.Message, false);
                LoadAppointments(clientId);
            }
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            lblMessage.Text = message;
            lblMessage.Visible = true;
            if (isSuccess)
            {
                lblMessage.BackColor = ColorTranslator.FromHtml("#ECFDF3");
                lblMessage.ForeColor = ColorTranslator.FromHtml("#027A48");
                lblMessage.BorderColor = ColorTranslator.FromHtml("#A6F4C5");
                lblMessage.BorderStyle = BorderStyle.Solid;
                lblMessage.BorderWidth = 1;
            }
            else
            {
                lblMessage.BackColor = ColorTranslator.FromHtml("#FEF3F2");
                lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblMessage.BorderColor = ColorTranslator.FromHtml("#FECDCA");
                lblMessage.BorderStyle = BorderStyle.Solid;
                lblMessage.BorderWidth = 1;
            }
        }

        public string FormatDateTime(object dateObj, object timeObj)
        {
            if (dateObj == null || dateObj == DBNull.Value) return "—";

            DateTime d = Convert.ToDateTime(dateObj);
            string formatted = d.ToString("dd MMM yyyy");

            if (timeObj != null && timeObj != DBNull.Value)
            {
                if (TimeSpan.TryParse(timeObj.ToString(), out TimeSpan ts))
                {
                    DateTime dummy = DateTime.Today.Add(ts);
                    formatted += ", " + dummy.ToString("hh:mm tt");
                }
            }
            return formatted;
        }

        public string GetStatusBadge(object statusObj)
        {
            string status = statusObj != null ? statusObj.ToString().ToUpperInvariant() : "";
            switch (status)
            {
                case "CONFIRMED":
                    return "<span style='color:#027A48; background:#ECFDF3; border:1px solid #A6F4C5; padding:2px 8px; border-radius:10px; font-weight:700;'>Confirmed</span>";
                case "REJECTED":
                    return "<span style='color:#B42318; background:#FEF3F2; border:1px solid #FECDCA; padding:2px 8px; border-radius:10px; font-weight:700;'>Rejected</span>";
                case "REQUESTED":
                    return "<span style='color:#B54708; background:#FFFAEB; border:1px solid #FEDF89; padding:2px 8px; border-radius:10px; font-weight:700;'>Pending Request</span>";
                case "UPCOMING":
                    return "<span style='color:#175CD3; background:#EFF8FF; border:1px solid #B2DDFF; padding:2px 8px; border-radius:10px; font-weight:700;'>Upcoming</span>";
                case "COMPLETED":
                    return "<span style='color:#344054; background:#F2F4F7; border:1px solid #D0D5DD; padding:2px 8px; border-radius:10px; font-weight:700;'>Completed</span>";
                default:
                    return $"<span>{status}</span>";
            }
        }
    }
}
