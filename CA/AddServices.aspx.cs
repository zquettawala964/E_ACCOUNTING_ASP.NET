using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;

namespace E_Accounting.CA
{
    public partial class AddServices : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                int serviceId = ResolveServiceId();
                ViewState["SelectedServiceId"] = serviceId;
                LoadServiceDetails(serviceId);
                LoadClientsList();
            }
        }

        private int GetCurrentCaId()
        {
            if (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out int uid) && uid > 0)
            {
                DataTable dt = DatabaseConnection.ExecuteDataTable("SELECT user_id FROM dbo.users WHERE user_id = @id AND user_type = 'CA'", new SqlParameter("@id", uid));
                if (dt.Rows.Count > 0) return uid;
            }

            object obj = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id ASC");
            return (obj != null && obj != DBNull.Value) ? Convert.ToInt32(obj) : 2;
        }

        private int ResolveServiceId()
        {
            // 1. Check service_id
            if (int.TryParse(Request.QueryString["service_id"], out int sid) && sid > 0)
            {
                return sid;
            }

            // 2. Check service name
            string svcName = Request.QueryString["service"];
            if (!string.IsNullOrWhiteSpace(svcName))
            {
                svcName = svcName.Trim();
                string sql = "SELECT TOP 1 service_id FROM dbo.services WHERE service_code = @q OR service_name LIKE @like OR service_code LIKE @like";
                SqlParameter[] p = {
                    new SqlParameter("@q", svcName),
                    new SqlParameter("@like", "%" + svcName + "%")
                };
                object obj = DatabaseConnection.ExecuteScalar(sql, p);
                if (obj != null && obj != DBNull.Value)
                {
                    return Convert.ToInt32(obj);
                }
            }

            // Fallback: first service
            object defObj = DatabaseConnection.ExecuteScalar("SELECT TOP 1 service_id FROM dbo.services ORDER BY service_id ASC");
            return (defObj != null && defObj != DBNull.Value) ? Convert.ToInt32(defObj) : 1;
        }

        private void LoadServiceDetails(int serviceId)
        {
            try
            {
                string sql = @"SELECT s.service_id, s.service_code, s.service_name, s.description, s.base_fee,
                                      c.category_name
                               FROM dbo.services s
                               JOIN dbo.service_categories c ON s.category_id = c.category_id
                               WHERE s.service_id = @sid";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql, new SqlParameter("@sid", serviceId));
                if (dt.Rows.Count > 0)
                {
                    DataRow r = dt.Rows[0];
                    string sname = r["service_name"].ToString();
                    string scode = r["service_code"].ToString();
                    string cname = r["category_name"].ToString();
                    string desc = r["description"].ToString();
                    decimal fee = Convert.ToDecimal(r["base_fee"]);

                    lblServiceTitle.Text = sname;
                    lblSidebarTitle.Text = scode.ToUpper();
                    lblCategoryName.Text = cname.ToUpper();
                    lblServiceDescription.Text = !string.IsNullOrEmpty(desc) ? desc : $"Professional {sname} service";

                    lblServiceFee.Text = fee > 0 ? "<svg class='rupee-icon' viewBox='0 0 24 24' width='12' height='12' fill='none' stroke='currentColor' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round' style='display:inline-block;vertical-align:-1px;margin-right:2px;' aria-hidden='true'><path d='M6 3h12M6 8h12M6 3v10h3a5 5 0 0 0 0-10M6 13l8 8'/></svg>" + string.Format("{0:N0}", fee) : "Standard Fee";
                }
                else
                {
                    lblServiceTitle.Text = "Professional Service";
                }
            }
            catch (Exception ex)
            {
                lblServiceTitle.Text = "Service #" + serviceId;
                lblServiceDescription.Text = ex.Message;
            }
        }

        private void LoadClientsList()
        {
            try
            {
                string sql = @"SELECT u.user_id, u.full_name, u.email, ISNULL(u.phone, '') AS phone,
                                      ISNULL(cp.business_name, '') AS business_name,
                                      ISNULL(cp.business_type, '') AS business_type
                               FROM dbo.users u
                               LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                               WHERE u.user_type = 'CLIENT'
                               ORDER BY u.full_name ASC";

                DataTable dt = DatabaseConnection.ExecuteDataTable(sql);
                rptClientsList.DataSource = dt;
                rptClientsList.DataBind();
            }
            catch
            {
            }
        }

        protected void btnSend_Click(object sender, EventArgs e)
        {
            string selectedRaw = Request.Form["chkClient"];
            if (string.IsNullOrEmpty(selectedRaw))
            {
                ShowMessage("Please select at least one client to send this service.", false);
                return;
            }

            int serviceId = ViewState["SelectedServiceId"] != null ? Convert.ToInt32(ViewState["SelectedServiceId"]) : ResolveServiceId();
            int caId = GetCurrentCaId();
            string fy = ddlFinancialYear.SelectedValue;
            string ay = ddlAssessmentYear.SelectedValue;
            string remarks = txtRemarks.Text.Trim();

            // Load service info
            string serviceTitle = lblServiceTitle.Text;
            string serviceDesc = lblServiceDescription.Text;

            string[] clientIds = selectedRaw.Split(new char[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
            List<string> assignedClientNames = new List<string>();

            int count = 0;
            foreach (string cidStr in clientIds)
            {
                if (int.TryParse(cidStr.Trim(), out int cid) && cid > 0)
                {
                    try
                    {
                        // 1. Get client name
                        object nameObj = DatabaseConnection.ExecuteScalar("SELECT full_name FROM dbo.users WHERE user_id = @uid", new SqlParameter("@uid", cid));
                        string cname = (nameObj != null && nameObj != DBNull.Value) ? nameObj.ToString() : "Client #" + cid;

                        // 2. Insert into dbo.service_requests
                        string insReq = @"INSERT INTO dbo.service_requests 
                            (client_user_id, ca_user_id, service_id, request_title, request_description, financial_year, assessment_year, request_status, requested_at)
                            OUTPUT INSERTED.service_request_id
                            VALUES 
                            (@cid, @caId, @sid, @title, @desc, @fy, @ay, 'IN_PROGRESS', SYSDATETIME())";

                        SqlParameter[] p = {
                            new SqlParameter("@cid", SqlDbType.BigInt) { Value = cid },
                            new SqlParameter("@caId", SqlDbType.BigInt) { Value = caId },
                            new SqlParameter("@sid", SqlDbType.BigInt) { Value = serviceId },
                            new SqlParameter("@title", SqlDbType.NVarChar, 200) { Value = serviceTitle },
                            new SqlParameter("@desc", SqlDbType.NVarChar, -1) { Value = string.IsNullOrEmpty(remarks) ? serviceDesc : serviceDesc + " | CA Note: " + remarks },
                            new SqlParameter("@fy", SqlDbType.NVarChar, 20) { Value = fy },
                            new SqlParameter("@ay", SqlDbType.NVarChar, 20) { Value = ay }
                        };

                        object newIdObj = DatabaseConnection.ExecuteScalar(insReq, p);
                        long newReqId = (newIdObj != null && newIdObj != DBNull.Value) ? Convert.ToInt64(newIdObj) : 0;

                        // 3. Insert history
                        if (newReqId > 0)
                        {
                            string insHist = @"INSERT INTO dbo.service_status_history 
                                (service_request_id, changed_by_user_id, old_status, new_status, remarks, changed_at)
                                VALUES 
                                (@reqId, @caId, 'NEW', 'IN_PROGRESS', @rem, SYSDATETIME())";
                            DatabaseConnection.ExecuteNonQuery(insHist,
                                new SqlParameter("@reqId", newReqId),
                                new SqlParameter("@caId", caId),
                                new SqlParameter("@rem", string.IsNullOrEmpty(remarks) ? "Service assigned by CA" : remarks)
                            );
                        }

                        // 4. Insert notification for client
                        try
                        {
                            string notifSql = @"INSERT INTO dbo.notifications 
                                (created_by_user_id, notification_title, notification_message, notification_type, target_audience, notification_status, created_at)
                                OUTPUT INSERTED.notification_id
                                VALUES 
                                (@caId, @ntitle, @nmsg, 'SYSTEM', 'CLIENT', 'SENT', SYSDATETIME())";
                            object nIdObj = DatabaseConnection.ExecuteScalar(notifSql,
                                new SqlParameter("@caId", caId),
                                new SqlParameter("@ntitle", $"New Service Assigned: {serviceTitle}"),
                                new SqlParameter("@nmsg", $"Your CA has assigned the service '{serviceTitle}' for {fy}. {remarks}")
                            );
                            if (nIdObj != null && nIdObj != DBNull.Value)
                            {
                                long notifId = Convert.ToInt64(nIdObj);
                                DatabaseConnection.ExecuteNonQuery(
                                    "INSERT INTO dbo.notification_recipients (notification_id, user_id, delivery_status) VALUES (@nid, @uid, 'DELIVERED')",
                                    new SqlParameter("@nid", notifId),
                                    new SqlParameter("@uid", cid)
                                );
                            }
                        }
                        catch
                        {
                        }

                        assignedClientNames.Add(cname);
                        count++;
                    }
                    catch (Exception ex)
                    {
                        ShowMessage("Error assigning to client " + cid + ": " + ex.Message, false);
                        return;
                    }
                }
            }

            if (count > 0)
            {
                string clientNamesStr = string.Join(", ", assignedClientNames);
                ShowMessage($"Service '{serviceTitle}' has been successfully sent to {count} client(s) ({clientNamesStr})! It is now active and immediately reflecting in their Client Services portal.", true);
                txtRemarks.Text = "";
            }
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            lblMessage.Text = message;
            lblMessage.Visible = true;
            if (isSuccess)
            {
                lblMessage.ForeColor = ColorTranslator.FromHtml("#027A48");
                lblMessage.Style["background"] = "#ECFDF3";
                lblMessage.Style["border"] = "1px solid #A6F4C5";
            }
            else
            {
                lblMessage.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblMessage.Style["background"] = "#FEF3F2";
                lblMessage.Style["border"] = "1px solid #FECDCA";
            }
        }

        public string GetClientSubtitle(object bNameObj, object bTypeObj, object emailObj)
        {
            string bName = (bNameObj != null && bNameObj != DBNull.Value) ? bNameObj.ToString().Trim() : "";
            string bType = (bTypeObj != null && bTypeObj != DBNull.Value) ? bTypeObj.ToString().Trim() : "";
            string email = (emailObj != null && emailObj != DBNull.Value) ? emailObj.ToString().Trim() : "";

            if (!string.IsNullOrEmpty(bName))
            {
                return !string.IsNullOrEmpty(bType) ? $"{bName} • {bType} ({email})" : $"{bName} ({email})";
            }
            return !string.IsNullOrEmpty(bType) ? $"{bType} • {email}" : $"Private Client • {email}";
        }

        public string GetClientIcon(object bTypeObj, object bNameObj)
        {
            string t = (bTypeObj != null && bTypeObj != DBNull.Value) ? bTypeObj.ToString().ToUpperInvariant() : "";
            string n = (bNameObj != null && bNameObj != DBNull.Value) ? bNameObj.ToString().ToUpperInvariant() : "";
            string combined = t + " " + n;

            if (combined.Contains("PRIVATE") || combined.Contains("CORP") || combined.Contains("LTD")
                || combined.Contains("PVT") || combined.Contains("LIMITED") || combined.Contains("ENTERPRISES")
                || combined.Contains("INFOTECH") || combined.Contains("INDUSTRIES") || combined.Contains("SOLUTIONS")
                || combined.Contains("PROPRIETORSHIP") || combined.Contains("COMPANY"))
            {
                return @"<svg width='20' height='20' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                            <rect x='4' y='2' width='16' height='20' rx='1'></rect>
                            <path d='M9 22v-4h6v4M8 6h.01M12 6h.01M16 6h.01M8 10h.01M12 10h.01M16 10h.01M8 14h.01M12 14h.01M16 14h.01'></path>
                        </svg>";
            }

            return @"<svg width='20' height='20' viewBox='0 0 24 24' fill='none' stroke='#1F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>
                        <circle cx='12' cy='8' r='4'></circle>
                        <path d='M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1z'></path>
                    </svg>";
        }
    }

    /// <summary>
    /// Shared helper for inline client selection and service assignment across all CA service pages.
    /// </summary>
    public static class ServiceSendHelper
    {
        public static DataTable GetClientsDataTable()
        {
            try
            {
                string sql = @"
                    SELECT u.user_id,
                           CASE
                               WHEN ISNULL(cp.business_name, '') <> '' THEN cp.business_name + ' (' + u.full_name + ')'
                               ELSE u.full_name
                           END AS display_name
                    FROM dbo.users u
                    LEFT JOIN dbo.client_profiles cp ON u.user_id = cp.user_id
                    WHERE u.user_type = 'CLIENT'
                    ORDER BY u.full_name ASC";
                return DatabaseConnection.ExecuteDataTable(sql);
            }
            catch
            {
                return new DataTable();
            }
        }

        public static void BindClientDropDown(System.Web.UI.WebControls.DropDownList ddl, DataTable dtClients)
        {
            if (ddl == null) return;
            ddl.Items.Clear();
            ddl.Items.Add(new System.Web.UI.WebControls.ListItem("-- Select Client --", ""));
            if (dtClients != null && dtClients.Rows.Count > 0)
            {
                ddl.Items.Add(new System.Web.UI.WebControls.ListItem("All Clients", "ALL"));
                foreach (DataRow r in dtClients.Rows)
                {
                    ddl.Items.Add(new System.Web.UI.WebControls.ListItem(r["display_name"].ToString(), r["user_id"].ToString()));
                }
            }
        }

        public static void HandleRepeaterItemDataBound(System.Web.UI.WebControls.RepeaterItemEventArgs e, DataTable dtClients)
        {
            if (e.Item.ItemType == System.Web.UI.WebControls.ListItemType.Item ||
                e.Item.ItemType == System.Web.UI.WebControls.ListItemType.AlternatingItem)
            {
                var ddl = e.Item.FindControl("ddlClient") as System.Web.UI.WebControls.DropDownList;
                BindClientDropDown(ddl, dtClients);
            }
        }

        public static void HandleRepeaterCommand(
            System.Web.UI.WebControls.RepeaterCommandEventArgs e,
            object sessionUserId,
            System.Web.UI.WebControls.Label lblAlert)
        {
            if (e.CommandName != "SendToClient") return;

            if (!int.TryParse(Convert.ToString(e.CommandArgument), out int serviceId) || serviceId <= 0)
            {
                ShowAlert(lblAlert, "Invalid service selected.", false);
                return;
            }

            var ddl = e.Item.FindControl("ddlClient") as System.Web.UI.WebControls.DropDownList;
            if (ddl == null || string.IsNullOrEmpty(ddl.SelectedValue))
            {
                ShowAlert(lblAlert, "Please select a client (or All Clients) before clicking Send.", false);
                return;
            }

            if (ddl.SelectedValue == "ALL")
            {
                DataTable dtClients = GetClientsDataTable();
                if (dtClients == null || dtClients.Rows.Count == 0)
                {
                    ShowAlert(lblAlert, "No registered clients found in the database.", false);
                    return;
                }

                int sentCount = 0;
                string lastError = "";
                foreach (DataRow row in dtClients.Rows)
                {
                    int cid = Convert.ToInt32(row["user_id"]);
                    if (AssignServiceToClient(serviceId, cid, sessionUserId, out string itemMsg))
                    {
                        sentCount++;
                    }
                    else
                    {
                        lastError = itemMsg;
                    }
                }

                if (sentCount > 0)
                {
                    ddl.SelectedIndex = 0;
                    ShowAlert(lblAlert, $"Service sent successfully to all {sentCount} client(s)!", true);
                }
                else
                {
                    ShowAlert(lblAlert, string.IsNullOrEmpty(lastError) ? "Failed to send service to clients." : lastError, false);
                }
                return;
            }

            if (!int.TryParse(ddl.SelectedValue, out int clientId) || clientId <= 0)
            {
                ShowAlert(lblAlert, "Please select a valid client before clicking Send.", false);
                return;
            }

            if (AssignServiceToClient(serviceId, clientId, sessionUserId, out string msg))
            {
                ddl.SelectedIndex = 0;
                ShowAlert(lblAlert, msg, true);
            }
            else
            {
                ShowAlert(lblAlert, msg, false);
            }
        }

        private static bool AssignServiceToClient(int serviceId, int clientId, object sessionUserId, out string message)
        {
            try
            {
                int caId = ResolveCaId(sessionUserId);

                DataTable dtSvc = DatabaseConnection.ExecuteDataTable(
                    "SELECT service_name, ISNULL(description, '') AS description FROM dbo.services WHERE service_id = @sid",
                    new SqlParameter("@sid", serviceId));

                if (dtSvc == null || dtSvc.Rows.Count == 0)
                {
                    message = "Selected service was not found in the database.";
                    return false;
                }

                string serviceTitle = dtSvc.Rows[0]["service_name"].ToString();
                string serviceDesc = dtSvc.Rows[0]["description"].ToString();
                if (string.IsNullOrWhiteSpace(serviceDesc))
                {
                    serviceDesc = $"Professional {serviceTitle} service";
                }

                object nameObj = DatabaseConnection.ExecuteScalar(
                    "SELECT full_name FROM dbo.users WHERE user_id = @uid",
                    new SqlParameter("@uid", clientId));
                string clientName = (nameObj != null && nameObj != DBNull.Value) ? nameObj.ToString() : "Client #" + clientId;

                int fyStart = DateTime.Now.Month >= 4 ? DateTime.Now.Year : DateTime.Now.Year - 1;
                string fy = $"FY {fyStart}-{(fyStart + 1) % 100:D2}";
                string ay = $"AY {fyStart + 1}-{(fyStart + 2) % 100:D2}";

                string insReq = @"
                    INSERT INTO dbo.service_requests
                        (client_user_id, ca_user_id, service_id, request_title, request_description, financial_year, assessment_year, request_status, requested_at)
                    OUTPUT INSERTED.service_request_id
                    VALUES
                        (@cid, @caId, @sid, @title, @desc, @fy, @ay, 'IN_PROGRESS', SYSDATETIME())";

                object newIdObj = DatabaseConnection.ExecuteScalar(insReq,
                    new SqlParameter("@cid", SqlDbType.BigInt) { Value = clientId },
                    new SqlParameter("@caId", SqlDbType.BigInt) { Value = caId },
                    new SqlParameter("@sid", SqlDbType.BigInt) { Value = serviceId },
                    new SqlParameter("@title", SqlDbType.NVarChar, 200) { Value = serviceTitle },
                    new SqlParameter("@desc", SqlDbType.NVarChar, -1) { Value = serviceDesc },
                    new SqlParameter("@fy", SqlDbType.NVarChar, 20) { Value = fy },
                    new SqlParameter("@ay", SqlDbType.NVarChar, 20) { Value = ay });

                long newReqId = (newIdObj != null && newIdObj != DBNull.Value) ? Convert.ToInt64(newIdObj) : 0;

                if (newReqId > 0)
                {
                    DatabaseConnection.ExecuteNonQuery(
                        @"INSERT INTO dbo.service_status_history
                            (service_request_id, changed_by_user_id, old_status, new_status, remarks, changed_at)
                          VALUES (@reqId, @caId, 'NEW', 'IN_PROGRESS', 'Service assigned by CA', SYSDATETIME())",
                        new SqlParameter("@reqId", newReqId),
                        new SqlParameter("@caId", caId));
                }

                string notifSql = @"
                    INSERT INTO dbo.notifications
                        (created_by_user_id, notification_title, notification_message, notification_type, target_audience, notification_status, created_at, sent_at)
                    OUTPUT INSERTED.notification_id
                    VALUES
                        (@caId, @ntitle, @nmsg, 'SERVICE', 'INDIVIDUAL_USER', 'SENT', SYSDATETIME(), SYSDATETIME())";

                object nIdObj = DatabaseConnection.ExecuteScalar(notifSql,
                    new SqlParameter("@caId", caId),
                    new SqlParameter("@ntitle", $"New Service Assigned: {serviceTitle}"),
                    new SqlParameter("@nmsg", $"Your CA has assigned the service '{serviceTitle}' for {fy}."));

                if (nIdObj != null && nIdObj != DBNull.Value)
                {
                    DatabaseConnection.ExecuteNonQuery(
                        "INSERT INTO dbo.notification_recipients (notification_id, user_id, delivery_status, delivered_at) VALUES (@nid, @uid, 'DELIVERED', SYSDATETIME())",
                        new SqlParameter("@nid", Convert.ToInt64(nIdObj)),
                        new SqlParameter("@uid", clientId));
                }

                message = $"Service '{serviceTitle}' sent successfully to {clientName}!";
                return true;
            }
            catch (Exception ex)
            {
                message = "Error sending service: " + ex.Message;
                return false;
            }
        }

        private static int ResolveCaId(object sessionUserId)
        {
            if (sessionUserId != null && int.TryParse(sessionUserId.ToString(), out int uid) && uid > 0)
            {
                object isCa = DatabaseConnection.ExecuteScalar(
                    "SELECT user_id FROM dbo.users WHERE user_id = @id AND user_type = 'CA'",
                    new SqlParameter("@id", uid));
                if (isCa != null && isCa != DBNull.Value) return Convert.ToInt32(isCa);
            }

            object firstCa = DatabaseConnection.ExecuteScalar("SELECT TOP 1 user_id FROM dbo.users WHERE user_type = 'CA' ORDER BY user_id ASC");
            return (firstCa != null && firstCa != DBNull.Value) ? Convert.ToInt32(firstCa) : 2;
        }

        private static void ShowAlert(System.Web.UI.WebControls.Label lblAlert, string message, bool isSuccess)
        {
            if (lblAlert == null) return;
            lblAlert.Text = System.Web.HttpUtility.HtmlEncode(message);
            lblAlert.Visible = true;
            lblAlert.Style["display"] = "block";
            lblAlert.Style["margin-bottom"] = "16px";
            lblAlert.Style["padding"] = "12px 16px";
            lblAlert.Style["border-radius"] = "6px";
            lblAlert.Style["font-size"] = "13px";
            lblAlert.Style["font-weight"] = "600";

            if (isSuccess)
            {
                lblAlert.ForeColor = ColorTranslator.FromHtml("#027A48");
                lblAlert.Style["background"] = "#ECFDF3";
                lblAlert.Style["border"] = "1px solid #A6F4C5";
            }
            else
            {
                lblAlert.ForeColor = ColorTranslator.FromHtml("#B42318");
                lblAlert.Style["background"] = "#FEF3F2";
                lblAlert.Style["border"] = "1px solid #FECDCA";
            }
        }
    }
}
