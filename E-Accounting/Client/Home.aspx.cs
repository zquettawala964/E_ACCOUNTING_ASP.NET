using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class Home : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Verify user session
                if (Session["UserId"] == null)
                {
                    Response.Redirect("Login.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                long clientUserId = Convert.ToInt64(Session["UserId"]);
                LoadClientDashboard(clientUserId);
            }
        }

        private void LoadClientDashboard(long clientUserId)
        {
            try
            {
                // 1. Load Client Greeting Name & Profile
                string userQuery = @"SELECT u.full_name, cp.business_name 
                                    FROM dbo.users u 
                                    LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id 
                                    WHERE u.user_id = @UserId";

                DataTable dtUser = DatabaseConnection.ExecuteDataTable(userQuery, new SqlParameter("@UserId", clientUserId));
                if (dtUser.Rows.Count > 0)
                {
                    string businessName = dtUser.Rows[0]["business_name"]?.ToString();
                    string fullName = dtUser.Rows[0]["full_name"]?.ToString();
                    litClientName.Text = !string.IsNullOrWhiteSpace(businessName) ? businessName : (!string.IsNullOrWhiteSpace(fullName) ? fullName : "Client");
                }

                // 2. Load Documents Count
                string docQuery = @"SELECT COUNT(*) AS total_docs,
                                           ISNULL(SUM(CASE WHEN verification_status = 'PENDING' THEN 1 ELSE 0 END), 0) AS pending_docs
                                    FROM dbo.documents 
                                    WHERE client_user_id = @UserId";
                DataTable dtDocs = DatabaseConnection.ExecuteDataTable(docQuery, new SqlParameter("@UserId", clientUserId));
                if (dtDocs.Rows.Count > 0)
                {
                    int totalDocs = Convert.ToInt32(dtDocs.Rows[0]["total_docs"]);
                    int pendingDocs = Convert.ToInt32(dtDocs.Rows[0]["pending_docs"]);
                    litDocumentCount.Text = totalDocs.ToString();
                    litDocStatusLabel.Text = pendingDocs > 0 ? $"{pendingDocs} PENDING" : "TOTAL";
                }

                // 3. Load Active Support Tickets
                string ticketQuery = @"SELECT COUNT(*) AS active_tickets 
                                       FROM dbo.tickets 
                                       WHERE client_user_id = @UserId AND ticket_status IN ('OPEN', 'IN_PROGRESS')";
                object ticketObj = DatabaseConnection.ExecuteScalar(ticketQuery, new SqlParameter("@UserId", clientUserId));
                int activeTickets = ticketObj != null && ticketObj != DBNull.Value ? Convert.ToInt32(ticketObj) : 0;
                litActiveTicketsCount.Text = activeTickets.ToString();

                // 4. Load Next Upcoming Appointment
                string apptQuery = @"SELECT TOP 1 appointment_date, start_time, appointment_type, status 
                                     FROM dbo.appointments 
                                     WHERE client_user_id = @UserId 
                                       AND status IN ('CONFIRMED', 'PENDING', 'SCHEDULED')
                                       AND appointment_date >= CAST(GETDATE() AS DATE)
                                     ORDER BY appointment_date ASC, start_time ASC";
                DataTable dtAppt = DatabaseConnection.ExecuteDataTable(apptQuery, new SqlParameter("@UserId", clientUserId));
                if (dtAppt.Rows.Count > 0)
                {
                    DateTime apptDate = Convert.ToDateTime(dtAppt.Rows[0]["appointment_date"]);
                    TimeSpan apptTime = (TimeSpan)dtAppt.Rows[0]["start_time"];
                    string apptStatus = dtAppt.Rows[0]["status"]?.ToString() ?? "SCHEDULED";

                    litAppointmentDate.Text = apptDate.ToString("dd MMM yyyy");
                    DateTime dummyDateTime = DateTime.Today.Add(apptTime);
                    litAppointmentTime.Text = "◷ " + dummyDateTime.ToString("hh:mm tt");
                    litApptStatusLabel.Text = apptStatus.ToUpper();
                }
                else
                {
                    litAppointmentDate.Text = "None Scheduled";
                    litAppointmentTime.Text = "◷ Book anytime";
                    litApptStatusLabel.Text = "SCHEDULE";
                }

                // 5. Load Pending Payment Dues
                string payQuery = @"SELECT ISNULL(SUM(total_amount), 0) AS total_due,
                                           COUNT(*) AS due_count
                                    FROM dbo.payments 
                                    WHERE client_user_id = @UserId AND payment_status = 'PENDING'";
                DataTable dtPay = DatabaseConnection.ExecuteDataTable(payQuery, new SqlParameter("@UserId", clientUserId));
                if (dtPay.Rows.Count > 0)
                {
                    decimal totalDue = Convert.ToDecimal(dtPay.Rows[0]["total_due"]);
                    int dueCount = Convert.ToInt32(dtPay.Rows[0]["due_count"]);

                    litPendingAmount.Text = "₹" + totalDue.ToString("N2");
                    litPayStatusLabel.Text = dueCount > 0 ? "OVERDUE" : "CLEAR";
                }

                // 6. Recent Documents (Top 4)
                string recentDocsQuery = @"SELECT TOP 4 document_name, verification_status, created_at,
                                                  CASE 
                                                    WHEN file_size_kb >= 1024 THEN CAST(ROUND(file_size_kb / 1024.0, 1) AS VARCHAR(10)) + ' MB'
                                                    ELSE CAST(file_size_kb AS VARCHAR(10)) + ' KB'
                                                  END AS file_size
                                           FROM dbo.documents 
                                           WHERE client_user_id = @UserId 
                                           ORDER BY document_id DESC";
                DataTable dtRecentDocs = DatabaseConnection.ExecuteDataTable(recentDocsQuery, new SqlParameter("@UserId", clientUserId));
                if (dtRecentDocs.Rows.Count > 0)
                {
                    rptRecentDocs.DataSource = dtRecentDocs;
                    rptRecentDocs.DataBind();
                    rptRecentDocs.Visible = true;
                    pnlNoDocs.Visible = false;
                }
                else
                {
                    rptRecentDocs.Visible = false;
                    pnlNoDocs.Visible = true;
                }

                // 7. Recent Tickets (Top 4)
                string recentTicketsQuery = @"SELECT TOP 4 ticket_number, subject, ticket_status, created_at 
                                              FROM dbo.tickets 
                                              WHERE client_user_id = @UserId 
                                              ORDER BY ticket_id DESC";
                DataTable dtRecentTickets = DatabaseConnection.ExecuteDataTable(recentTicketsQuery, new SqlParameter("@UserId", clientUserId));
                if (dtRecentTickets.Rows.Count > 0)
                {
                    rptRecentTickets.DataSource = dtRecentTickets;
                    rptRecentTickets.DataBind();
                    rptRecentTickets.Visible = true;
                    pnlNoTickets.Visible = false;
                }
                else
                {
                    rptRecentTickets.Visible = false;
                    pnlNoTickets.Visible = true;
                }
            }
            catch (Exception)
            {
                // Fallback gracefully
            }
        }
    }
}
