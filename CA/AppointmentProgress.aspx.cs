using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class AppointmentProgress : Page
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
                LoadAppointments(clientId, "");
            }
        }

        protected void txtSearch_TextChanged(object sender, EventArgs e)
        {
            int clientId = ResolveClientId();
            LoadAppointments(clientId, txtSearch.Text.Trim());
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

        private void LoadAppointments(int clientId, string filter)
        {
            try
            {
                string sql = @"
                    SELECT a.appointment_id, a.client_user_id, a.appointment_type, a.appointment_date,
                           a.start_time, a.meeting_mode, a.appointment_status, a.reason
                    FROM dbo.appointments a
                    WHERE (a.client_user_id = @cid OR @cid = 0)";

                if (!string.IsNullOrEmpty(filter))
                {
                    sql += " AND (a.appointment_type LIKE @filter OR a.reason LIKE @filter OR a.meeting_mode LIKE @filter)";
                }

                sql += " ORDER BY a.appointment_date DESC, a.start_time DESC";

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

                DataView dvUpcoming = new DataView(dt);
                dvUpcoming.RowFilter = "appointment_status IN ('UPCOMING', 'CONFIRMED')";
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

                DataView dvRequested = new DataView(dt);
                dvRequested.RowFilter = "appointment_status IN ('REQUESTED', 'PENDING')";
                if (dvRequested.Count > 0)
                {
                    rptRequested.DataSource = dvRequested;
                    rptRequested.DataBind();
                    pnlNoRequested.Visible = false;
                }
                else
                {
                    rptRequested.DataSource = null;
                    rptRequested.DataBind();
                    pnlNoRequested.Visible = true;
                }

                DataView dvCompleted = new DataView(dt);
                dvCompleted.RowFilter = "appointment_status IN ('COMPLETED', 'PAST')";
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
                pnlNoRequested.Visible = true;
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
                string timeStr = timeObj.ToString();
                if (TimeSpan.TryParse(timeStr, out TimeSpan ts))
                {
                    DateTime dummy = DateTime.Today.Add(ts);
                    formatted += " " + dummy.ToString("hh:mm tt");
                }
            }
            return formatted;
        }
    }
}
