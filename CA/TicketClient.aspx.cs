using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace E_Accounting.CA
{
    public partial class TicketClient : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                int clientId = GetClientId();
                LoadClientInfo(clientId);
                LoadTickets(clientId);
            }
        }

        private int GetClientId()
        {
            int cid = 1;
            if (int.TryParse(Request.QueryString["client"], out int qCid) && qCid > 0)
            {
                return qCid;
            }

            // Fallback to first client if not specified
            object obj = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CLIENT' ORDER BY user_id ASC");
            if (obj != null && obj != DBNull.Value)
            {
                cid = Convert.ToInt32(obj);
            }
            return cid;
        }

        private void LoadClientInfo(int clientId)
        {
            try
            {
                string sql = @"SELECT u.full_name, cp.business_name 
                               FROM dbo.users u
                               LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                               WHERE u.user_id = @cid";
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@cid", clientId));

                if (dt.Rows.Count > 0)
                {
                    string name = dt.Rows[0]["full_name"].ToString().ToUpperInvariant();
                    string biz = dt.Rows[0]["business_name"] != DBNull.Value ? dt.Rows[0]["business_name"].ToString() : "";
                    
                    lblClientName.Text = !string.IsNullOrEmpty(biz) ? biz.ToUpperInvariant() : name;
                    lblTicketHeading.Text = dt.Rows[0]["full_name"] + "'s Support Tickets";
                }
                else
                {
                    lblClientName.Text = "CLIENT #" + clientId;
                    lblTicketHeading.Text = "Client Tickets";
                }
            }
            catch
            {
                lblClientName.Text = "CLIENT #" + clientId;
                lblTicketHeading.Text = "Client Tickets";
            }
        }

        private void LoadTickets(int clientId)
        {
            try
            {
                string sql = @"SELECT ticket_id AS Id, 
                                      ticket_number + ' - ' + subject AS Title, 
                                      description AS Description, 
                                      ticket_status AS Status,
                                      priority,
                                      created_at
                               FROM dbo.tickets
                               WHERE client_user_id = @cid
                               ORDER BY created_at DESC";
                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@cid", clientId));

                if (dt.Rows.Count > 0)
                {
                    rptTickets.DataSource = dt;
                    rptTickets.DataBind();
                    lblMessage.Text = "";
                }
                else
                {
                    rptTickets.DataSource = null;
                    rptTickets.DataBind();
                    lblMessage.ForeColor = ColorTranslator.FromHtml("#6B7280");
                    lblMessage.Text = "No tickets found for this client. Tickets raised by the client will appear here.";
                }
            }
            catch (Exception ex)
            {
                lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblMessage.Text = "Error loading tickets: " + ex.Message;
            }
        }

        protected void rptTickets_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "SetStatus")
            {
                string[] parts = e.CommandArgument.ToString().Split('|');
                if (parts.Length == 2)
                {
                    int ticketId = Convert.ToInt32(parts[0]);
                    string action = parts[1]; // "Pending" or "Solved"
                    string dbStatus = action.Equals("Solved", StringComparison.OrdinalIgnoreCase) ? "RESOLVED" : "IN_PROGRESS";

                    try
                    {
                        string updateSql = @"UPDATE dbo.tickets 
                                             SET ticket_status = @status, 
                                                 updated_at = SYSDATETIME(),
                                                 resolved_at = CASE WHEN @status = 'RESOLVED' THEN SYSDATETIME() ELSE NULL END
                                             WHERE ticket_id = @tid";
                        SqlParameter[] p = {
                            new SqlParameter("@status", SqlDbType.NVarChar, 30) { Value = dbStatus },
                            new SqlParameter("@tid", SqlDbType.BigInt) { Value = ticketId }
                        };
                        DatabaseConnection.ExecuteNonQuery(updateSql, p);

                        lblMessage.ForeColor = ColorTranslator.FromHtml("#027A48");
                        lblMessage.Text = $"Ticket status updated to '{dbStatus}' successfully!";
                        lblMessage.Visible = true;

                        int clientId = GetClientId();
                        LoadTickets(clientId);
                    }
                    catch (Exception ex)
                    {
                        lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                        lblMessage.Text = "Error updating ticket: " + ex.Message;
                        lblMessage.Visible = true;
                    }
                }
            }
        }

        public bool IsTicketSolved(object statusObj)
        {
            string status = (statusObj != null && statusObj != DBNull.Value) ? statusObj.ToString().ToUpperInvariant() : "";
            return status == "RESOLVED" || status == "CLOSED";
        }
    }
}
