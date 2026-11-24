using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class AppointmentsProgress : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["UserId"] == null)
                {
                    Response.Redirect("Login.aspx?ReturnUrl=AppointmentsProgress.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                int clientId = GetCurrentClientId();
                LoadAppointments(clientId);
            }
        }

        private int GetCurrentClientId()
        {
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int uid) && uid > 0)
                return uid;

            return 0;
        }

        private void LoadAppointments(int clientId)
        {
            try
            {
                string sql = @"SELECT appointment_id, appointment_type, appointment_date, start_time, meeting_mode, appointment_status, reason
                               FROM dbo.appointments
                               WHERE client_user_id = @cid
                               ORDER BY appointment_date DESC, start_time DESC";
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@cid", clientId));

                // Split into Upcoming, Rejected, Completed
                DataView dvUpcoming = new DataView(dt);
                dvUpcoming.RowFilter = "appointment_status IN ('UPCOMING', 'CONFIRMED', 'REQUESTED')";
                if (dvUpcoming.Count > 0)
                {
                    rptUpcoming.DataSource = dvUpcoming;
                    rptUpcoming.DataBind();
                    pnlNoUpcoming.Visible = false;
                }
                else
                {
                    rptUpcoming.DataSource = null;
                    rptUpcoming.DataBind();
                    pnlNoUpcoming.Visible = true;
                }

                DataView dvRejected = new DataView(dt);
                dvRejected.RowFilter = "appointment_status = 'REJECTED'";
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

                DataView dvCompleted = new DataView(dt);
                dvCompleted.RowFilter = "appointment_status = 'COMPLETED'";
                if (dvCompleted.Count > 0)
                {
                    rptCompleted.DataSource = dvCompleted;
                    rptCompleted.DataBind();
                    pnlNoCompleted.Visible = false;
                }
                else
                {
                    rptCompleted.DataSource = null;
                    rptCompleted.DataBind();
                    pnlNoCompleted.Visible = true;
                }
            }
            catch
            {
                pnlNoUpcoming.Visible = true;
                pnlNoRejected.Visible = true;
                pnlNoCompleted.Visible = true;
            }
        }

        public string FormatDate(object dateObj, object timeObj)
        {
            if (dateObj == null || dateObj == DBNull.Value) return "—";

            DateTime d = Convert.ToDateTime(dateObj);
            string formatted = d.ToString("MMM dd, yyyy");

            if (timeObj != null && timeObj != DBNull.Value)
            {
                if (TimeSpan.TryParse(timeObj.ToString(), out TimeSpan ts))
                {
                    DateTime dummy = DateTime.Today.Add(ts);
                    formatted += " - " + dummy.ToString("hh:mm tt");
                }
            }
            return formatted;
        }
    }
}
