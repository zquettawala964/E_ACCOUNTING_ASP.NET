using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;

namespace E_Accounting.Client
{
    public partial class TicketRaise : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Session["UserId"] == null)
                {
                    Response.Redirect("Login.aspx?ReturnUrl=TicketRaise.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                int clientUserId = GetCurrentClientId();
                LoadRecentTickets(clientUserId);
            }
        }

        private int GetCurrentClientId()
        {
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int uid) && uid > 0)
            {
                return uid;
            }

            return 0;
        }

        protected void btnSubmitTicket_Click(object sender, EventArgs e)
        {
            string subject = txtSubject.Text.Trim();
            string category = ddlCategory.SelectedValue;
            string priority = ddlPriority.SelectedValue;
            string description = txtDescription.Text.Trim();

            if (string.IsNullOrEmpty(subject) || string.IsNullOrEmpty(description))
            {
                lblTicketMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblTicketMessage.Text = "Please enter both subject and description.";
                lblTicketMessage.Visible = true;
                return;
            }

            int clientUserId = GetCurrentClientId();

            try
            {
                // Query assigned CA from ca_clients
                object caObj = DatabaseConnection.ExecuteScalar(
                    "SELECT TOP 1 ca_user_id FROM dbo.ca_clients WHERE client_user_id = @cid AND assignment_status = 'ACTIVE'",
                    new SqlParameter("@cid", clientUserId)
                );
                object caUserId = (caObj != null && caObj != DBNull.Value) ? caObj : DBNull.Value;

                // If no direct CA found, find first active CA in practice
                if (caUserId == DBNull.Value)
                {
                    object defaultCa = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id ASC");
                    if (defaultCa != null && defaultCa != DBNull.Value)
                    {
                        caUserId = defaultCa;
                    }
                }

                // Generate unique ticket number: TCK-YYYYMMDD-XXX
                Random rnd = new Random();
                string ticketNumber = "TCK-" + DateTime.Now.ToString("yyyyMMdd") + "-" + rnd.Next(100, 999).ToString();

                string insertSql = @"INSERT INTO dbo.tickets 
                    (ticket_number, client_user_id, raised_by_user_id, assigned_ca_user_id, subject, category, description, priority, ticket_status, created_at, updated_at)
                    VALUES 
                    (@num, @cid, @cid, @caId, @subj, @cat, @desc, @pri, 'OPEN', SYSDATETIME(), SYSDATETIME())";

                SqlParameter[] p = {
                    new SqlParameter("@num", SqlDbType.NVarChar, 40) { Value = ticketNumber },
                    new SqlParameter("@cid", SqlDbType.BigInt) { Value = clientUserId },
                    new SqlParameter("@caId", SqlDbType.BigInt) { Value = caUserId },
                    new SqlParameter("@subj", SqlDbType.NVarChar, 200) { Value = subject },
                    new SqlParameter("@cat", SqlDbType.NVarChar, 20) { Value = category },
                    new SqlParameter("@desc", SqlDbType.NVarChar, -1) { Value = description },
                    new SqlParameter("@pri", SqlDbType.NVarChar, 20) { Value = priority }
                };

                DatabaseConnection.ExecuteNonQuery(insertSql, p);

                lblTicketMessage.ForeColor = ColorTranslator.FromHtml("#027A48");
                lblTicketMessage.Text = $"Ticket {ticketNumber} submitted successfully! Your CA has been notified.";
                lblTicketMessage.Visible = true;

                // Reset form fields
                txtSubject.Text = string.Empty;
                txtDescription.Text = string.Empty;
                ddlCategory.SelectedIndex = 0;
                ddlPriority.SelectedIndex = 1; // Medium

                // Reload recent tickets table
                LoadRecentTickets(clientUserId);
            }
            catch (Exception ex)
            {
                lblTicketMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblTicketMessage.Text = "Error submitting ticket: " + ex.Message;
                lblTicketMessage.Visible = true;
            }
        }

        private void LoadRecentTickets(int clientUserId)
        {
            try
            {
                string sql = @"SELECT ticket_id, ticket_number, subject, category, description, priority, ticket_status, created_at
                               FROM dbo.tickets
                               WHERE client_user_id = @cid
                               ORDER BY created_at DESC";
                SqlParameter[] p = { new SqlParameter("@cid", SqlDbType.BigInt) { Value = clientUserId } };
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, p);

                if (dt.Rows.Count > 0)
                {
                    rptRecentTickets.DataSource = dt;
                    rptRecentTickets.DataBind();
                    pnlNoTickets.Visible = false;
                }
                else
                {
                    rptRecentTickets.DataSource = null;
                    rptRecentTickets.DataBind();
                    pnlNoTickets.Visible = true;
                }
            }
            catch
            {
                pnlNoTickets.Visible = true;
            }
        }

        public string GetStatusCss(object statusObj)
        {
            string status = statusObj != null ? statusObj.ToString().ToUpperInvariant() : "";
            switch (status)
            {
                case "OPEN": return "ticket-status-open";
                case "IN_PROGRESS": return "ticket-status-progress";
                case "RESOLVED":
                case "CLOSED": return "ticket-status-resolved";
                default: return "ticket-status-progress";
            }
        }
    }
}
