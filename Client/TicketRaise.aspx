<%@ Page Title="Raise a Ticket - E-Accounting" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="TicketRaise.aspx.cs" Inherits="E_Accounting.Client.TicketRaise" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">

    <style>
        /* TICKET RAISE PAGE */
        .ticket-page {
            display: flex;
            width: 100%;
            min-height: 400px;
            background: #f7f9fc;
            color: #1d3b67;
            font-family: Arial, Helvetica, sans-serif;
        }

        /* MAIN CONTENT */
        .ticket-main {
            flex: 1;
            min-width: 0;
            padding: 20px;
        }

        .ticket-page-title {
            margin: 0;
            color: #1d3b67;
            font-size: 24px;
            font-weight: bold;
            line-height: 1.3;
        }

        .ticket-page-description {
            margin: 4px 0 16px;
            color: #606775;
            font-size: 13px;
            line-height: 1.5;
        }

        /* TWO SIDE-BY-SIDE PANELS */
        .ticket-panels-container {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 16px;
            align-items: start;
        }

        /* WHITE PANEL */
        .ticket-panel {
            width: 100%;
            min-width: 0;
            margin-bottom: 14px;
            background: #ffffff;
            border: 1px solid #d9dce6;
            border-radius: 6px;
            box-shadow: 0 2px 6px rgba(0, 0, 0, 0.05);
            overflow: hidden;
            box-sizing: border-box;
        }

        .ticket-panel-heading {
            display: flex;
            align-items: center;
            justify-content: space-between;
            min-height: 42px;
            padding: 10px 14px;
            background: #f0f2ff;
            border-bottom: 1px solid #d9dce6;
            color: #1d3b67;
            font-size: 15px;
            font-weight: bold;
        }

        .ticket-panel-body {
            padding: 16px;
        }

        /* FORM GRID */
        .ticket-form-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 14px;
        }

        .ticket-field {
            min-width: 0;
        }

        .ticket-field-full {
            grid-column: 1 / -1;
        }

        .ticket-field label {
            display: block;
            margin-bottom: 6px;
            color: #333b4c;
            font-size: 11px;
            font-weight: bold;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }

        .ticket-field input,
        .ticket-field select,
        .ticket-field textarea {
            display: block;
            width: 100%;
            box-sizing: border-box;
            border: 1px solid #dfe2e9;
            border-radius: 4px;
            outline: none;
            background: #ffffff;
            color: #30384a;
            font-family: Arial, Helvetica, sans-serif;
            font-size: 13px;
        }

        .ticket-field input,
        .ticket-field select {
            height: 38px;
            padding: 7px 10px;
        }

        .ticket-field textarea {
            min-height: 95px;
            padding: 10px;
            resize: vertical;
        }

        .ticket-field input:focus,
        .ticket-field select:focus,
        .ticket-field textarea:focus {
            border-color: #1d3b67;
        }

        /* SUBMIT BUTTON */
        .ticket-submit-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 14px;
        }

        .ticket-submit-button {
            min-height: 38px;
            padding: 9px 18px;
            border: 0;
            border-radius: 4px;
            background: #1d3b67;
            color: #ffffff;
            font-family: Arial, Helvetica, sans-serif;
            font-size: 13px;
            font-weight: bold;
            cursor: pointer;
            transition: background 0.2s ease;
        }

        .ticket-submit-button:hover {
            background: #173052;
        }

        /* RECENT TICKETS HEADER */
        .ticket-recent-heading {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            flex-wrap: wrap;
        }

        .ticket-search {
            width: 160px;
            max-width: 100%;
            height: 30px;
            box-sizing: border-box;
            padding: 4px 8px;
            border: 1px solid #d9dce6;
            border-radius: 4px;
            outline: none;
            background: #ffffff;
            color: #30384a;
            font-size: 11px;
        }

        /* TABLE */
        .ticket-table-wrapper {
            width: 100%;
            overflow-x: auto;
        }

        .ticket-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 12px;
        }

        .ticket-table th {
            padding: 10px 8px;
            background: #e9edff;
            border-bottom: 1px solid #d9dce6;
            color: #263a59;
            font-size: 11px;
            font-weight: bold;
            text-align: left;
            text-transform: uppercase;
        }

        .ticket-table td {
            padding: 10px 8px;
            border-bottom: 1px solid #e5e7ed;
            color: #343b4a;
            font-size: 12px;
            line-height: 1.4;
            vertical-align: middle;
        }

        .ticket-table tbody tr:hover {
            background: #f8faff;
        }

        .ticket-table tbody tr:last-child td {
            border-bottom: none;
        }

        .ticket-status {
            font-size: 11px;
            font-weight: bold;
            padding: 2px 6px;
            border-radius: 4px;
        }

        .ticket-status-open {
            color: #c62828;
            background: #fde8e8;
        }

        .ticket-status-progress {
            color: #b54708;
            background: #fef6ee;
        }

        .ticket-status-resolved {
            color: #027a48;
            background: #ecfdf3;
        }

        .ticket-no-results {
            padding: 30px 15px;
            color: #666666;
            font-size: 13px;
            text-align: center;
        }

        @media (max-width: 900px) {
            .ticket-panels-container {
                grid-template-columns: 1fr;
            }
        }
    </style>

</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="ticket-page">

        <main class="ticket-main">

            <h1 class="ticket-page-title">
                Raise a Ticket
            </h1>

            <p class="ticket-page-description">
                Need help with your taxes, accounts, or filings? Submit a request to your assigned Chartered Accountant and track resolution.
            </p>

            <asp:Label ID="lblTicketMessage" runat="server" Visible="false"
                style="display:block; padding:12px 16px; border-radius:6px; margin-bottom:14px; font-size:13px; font-weight:600;" />

            <div class="ticket-panels-container">

                <!-- 1. SUBMIT A NEW REQUEST -->
                <section class="ticket-panel">

                    <div class="ticket-panel-heading">
                        <span>Submit a New Request</span>
                    </div>

                    <div class="ticket-panel-body">

                        <div class="ticket-form-grid">

                            <!-- SUBJECT -->
                            <div class="ticket-field">
                                <label for="<%= txtSubject.ClientID %>">Subject</label>
                                <asp:TextBox ID="txtSubject" runat="server" MaxLength="200" placeholder="Brief summary of your issue"></asp:TextBox>
                                <asp:RequiredFieldValidator ID="rfvSubject" runat="server" ControlToValidate="txtSubject"
                                    ErrorMessage="Subject is required." Display="Dynamic" ForeColor="#B42318" Font-Size="11px"
                                    ValidationGroup="TicketGroup" />
                            </div>

                            <!-- CATEGORY -->
                            <div class="ticket-field">
                                <label for="<%= ddlCategory.ClientID %>">Category</label>
                                <asp:DropDownList ID="ddlCategory" runat="server">
                                    <asp:ListItem Text="Tax" Value="TAX" Selected="True"></asp:ListItem>
                                    <asp:ListItem Text="Payroll" Value="PAYROLL"></asp:ListItem>
                                    <asp:ListItem Text="Billing" Value="BILLING"></asp:ListItem>
                                    <asp:ListItem Text="Account" Value="ACCOUNT"></asp:ListItem>
                                    <asp:ListItem Text="Technical" Value="TECHNICAL"></asp:ListItem>
                                    <asp:ListItem Text="Other" Value="OTHER"></asp:ListItem>
                                </asp:DropDownList>
                            </div>

                            <!-- PRIORITY -->
                            <div class="ticket-field ticket-field-full">
                                <label for="<%= ddlPriority.ClientID %>">Priority Level</label>
                                <asp:DropDownList ID="ddlPriority" runat="server">
                                    <asp:ListItem Text="Low" Value="LOW"></asp:ListItem>
                                    <asp:ListItem Text="Medium" Value="MEDIUM" Selected="True"></asp:ListItem>
                                    <asp:ListItem Text="High" Value="HIGH"></asp:ListItem>
                                    <asp:ListItem Text="Urgent" Value="URGENT"></asp:ListItem>
                                </asp:DropDownList>
                            </div>

                            <!-- DESCRIPTION -->
                            <div class="ticket-field ticket-field-full">
                                <label for="<%= txtDescription.ClientID %>">Description</label>
                                <asp:TextBox ID="txtDescription" runat="server" TextMode="MultiLine" Rows="4" placeholder="Provide detailed information about your inquiry or discrepancy..."></asp:TextBox>
                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="txtDescription"
                                    ErrorMessage="Description is required." Display="Dynamic" ForeColor="#B42318" Font-Size="11px"
                                    ValidationGroup="TicketGroup" />
                            </div>

                        </div>

                        <!-- SUBMIT ROW -->
                        <div class="ticket-submit-row">
                            <asp:Button ID="btnSubmitTicket" runat="server" CssClass="ticket-submit-button" Text="&#10148; Submit Ticket"
                                OnClick="btnSubmitTicket_Click" ValidationGroup="TicketGroup" />
                        </div>

                    </div>

                </section>

                <!-- 2. RECENT TICKETS -->
                <section class="ticket-panel">

                    <div class="ticket-panel-heading ticket-recent-heading">
                        <span>Your Recent Tickets</span>
                        <input type="search" id="ticketSearch" class="ticket-search" placeholder=" Search tickets..." oninput="filterTickets()" />
                    </div>

                    <div class="ticket-table-wrapper">

                        <asp:Repeater ID="rptRecentTickets" runat="server">
                            <HeaderTemplate>
                                <table class="ticket-table">
                                    <thead>
                                        <tr>
                                            <th>Ticket # &amp; Subject</th>
                                            <th>Category</th>
                                            <th>Description</th>
                                            <th>Status</th>
                                        </tr>
                                    </thead>
                                    <tbody id="ticketTableBody">
                            </HeaderTemplate>
                            <ItemTemplate>
                                <tr data-ticket-id='<%# Eval("ticket_id") %>'>
                                    <td>
                                        <strong style="color:#1d3b67;"><%# Eval("ticket_number") %></strong><br />
                                        <span style="font-weight:600;"><%# Eval("subject") %></span>
                                    </td>
                                    <td>
                                        <span style="font-size:11px; font-weight:600; color:#555;"><%# Eval("category") %></span>
                                    </td>
                                    <td><%# Eval("description") %></td>
                                    <td>
                                        <span class='ticket-status <%# GetStatusCss(Eval("ticket_status")) %>'>
                                            <%# FormatTicketStatus(Eval("ticket_status")) %>
                                        </span>
                                    </td>
                                </tr>
                            </ItemTemplate>
                            <FooterTemplate>
                                    </tbody>
                                </table>
                            </FooterTemplate>
                        </asp:Repeater>

                        <asp:Panel ID="pnlNoTickets" runat="server" Visible="false" CssClass="ticket-no-results">
                            No tickets raised yet. Fill in the form on the left to submit your first ticket.
                        </asp:Panel>

                    </div>

                </section>

            </div>

        </main>

    </div>

    <script type="text/javascript">
        /* SEARCH RECENT TICKETS */
        function filterTickets() {
            var searchInput = document.getElementById("ticketSearch");
            if (!searchInput) return;
            var filter = searchInput.value.toLowerCase();
            var tableBody = document.getElementById("ticketTableBody");
            if (!tableBody) return;
            var rows = tableBody.getElementsByTagName("tr");
            for (var i = 0; i < rows.length; i++) {
                var rowText = rows[i].innerText.toLowerCase();
                rows[i].style.display = rowText.indexOf(filter) > -1 ? "" : "none";
            }
        }
    </script>

</asp:Content>
