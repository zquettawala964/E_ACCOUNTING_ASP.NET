<%@ Page Title="CA Dashboard - E-Accounting" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="E_Accounting.CA.Dashboard" %>
<asp:Content ID="Content1"
    ContentPlaceHolderID="head"
    runat="server">

    <style>
        /* DASHBOARD PAGE */
        .dashboard-page {
            width: 100%;
            min-height: 100%;
            padding: 16px 20px 40px;
            background: #F7F9FC;
            font-family: Arial, Helvetica, sans-serif;
            color: #1F3B63;
            box-sizing: border-box;
        }

        /* WELCOME SECTION */
        .welcome-section {
            margin-bottom: 18px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
        }

        .welcome-section h1 {
            margin: 0 0 5px;
            font-size: 26px;
            line-height: 1.2;
            font-weight: 700;
            color: #1F3B63;
        }

        .welcome-section p {
            margin: 0;
            font-size: 13px;
            line-height: 1.5;
            color: #626B78;
        }

        /* DASHBOARD GRID */
        .dashboard-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 14px;
            width: 100%;
            margin-bottom: 22px;
        }

        /* DASHBOARD CARD */
        .dashboard-card {
            min-width: 0;
            min-height: 165px;
            padding: 16px;
            display: flex;
            flex-direction: column;
            background: #FFFFFF;
            border: 1px solid #D3D9E2;
            border-radius: 8px;
            box-shadow: 0 3px 8px rgba(31, 59, 99, 0.06);
            box-sizing: border-box;
            transition: transform 0.15s ease, box-shadow 0.15s ease;
        }

        .dashboard-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 14px rgba(31, 59, 99, 0.1);
        }

        /* CARD TOP ROW */
        .card-top {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 12px;
        }

        /* ICON */
        .card-icon {
            width: 36px;
            height: 36px;
            display: flex;
            justify-content: center;
            align-items: center;
            background: #F0F3F8;
            border-radius: 6px;
            color: #1F3B63;
            font-size: 18px;
            font-weight: 700;
        }

        .card-icon svg {
            width: 18px;
            height: 18px;
            display: block;
            fill: none;
            stroke: currentColor;
            stroke-width: 2;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        /* STATUS BADGE IN CARDS */
        .card-status {
            font-size: 10px;
            font-weight: 700;
            text-transform: uppercase;
            padding: 3px 8px;
            border-radius: 12px;
            letter-spacing: 0.4px;
        }

        .card-status.active {
            background: #ECFDF3;
            color: #027A48;
        }

        .card-status.pending {
            background: #FFFAEB;
            color: #B54708;
        }

        .card-status.upcoming {
            background: #EFF8FF;
            color: #175CD3;
        }

        /* CARD LABEL */
        .card-label {
            margin-bottom: 8px;
            color: #626B78;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        /* CARD NUMBER */
        .card-value {
            margin-bottom: 12px;
            color: #1F3B63;
            font-size: 34px;
            line-height: 1;
            font-weight: 800;
        }

        /* APPOINTMENT DATE */
        .card-date {
            margin: 4px 0 2px;
            color: #1F3B63;
            font-size: 15px;
            font-weight: 700;
        }

        .card-time {
            margin-bottom: 12px;
            color: #626B78;
            font-size: 12px;
            display: flex;
            align-items: center;
            gap: 4px;
        }

        .card-time svg {
            width: 12px;
            height: 12px;
            fill: none;
            stroke: currentColor;
            stroke-width: 2;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        /* CARD BUTTON */
        .card-button {
            width: 100%;
            min-height: 34px;
            margin-top: auto;
            padding: 7px 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 7px;
            background: #1F3B63;
            border: 1px solid #1F3B63;
            border-radius: 5px;
            color: #FFFFFF !important;
            font-size: 12px;
            font-weight: 700;
            text-decoration: none !important;
            text-align: center;
            box-sizing: border-box;
            transition: background 0.2s ease;
        }

        .card-button:hover {
            background: #2A4D7E;
            color: #FFFFFF !important;
        }

        .card-button svg {
            width: 14px;
            height: 14px;
            display: block;
            fill: none;
            stroke: currentColor;
            stroke-width: 2.2;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        /* 2-COLUMN SECTION ROW */
        .section-row-2 {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 16px;
            margin-bottom: 22px;
        }

        /* SECTION CARD CONTAINER */
        .dash-section-card {
            background: #FFFFFF;
            border: 1px solid #D3D9E2;
            border-radius: 8px;
            box-shadow: 0 3px 8px rgba(31, 59, 99, 0.06);
            overflow: hidden;
            display: flex;
            flex-direction: column;
        }

        .section-card-header {
            padding: 14px 18px;
            border-bottom: 1px solid #E6EAF0;
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: #FAFBFE;
        }

        .section-card-header h2 {
            margin: 0;
            font-size: 15px;
            font-weight: 700;
            color: #1F3B63;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .section-header-link {
            font-size: 12px;
            font-weight: 700;
            color: #1F3B63;
            text-decoration: none;
        }

        .section-header-link:hover {
            text-decoration: underline;
        }

        .section-card-body {
            padding: 0;
            overflow-x: auto;
        }

        /* DASH TABLE */
        .dash-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 12px;
            text-align: left;
        }

        .dash-table th {
            background: #F4F6FA;
            color: #4A5568;
            font-weight: 700;
            font-size: 11px;
            text-transform: uppercase;
            letter-spacing: 0.4px;
            padding: 10px 14px;
            border-bottom: 1px solid #E6EAF0;
            white-space: nowrap;
        }

        .dash-table td {
            padding: 12px 14px;
            border-bottom: 1px solid #EDF1F7;
            color: #2D3748;
            vertical-align: middle;
        }

        .dash-table tr:hover {
            background: #F8FAFD;
        }

        .dash-table tr:last-child td {
            border-bottom: none;
        }

        /* BADGES */
        .badge {
            display: inline-block;
            padding: 3px 8px;
            border-radius: 12px;
            font-size: 10px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.3px;
            white-space: nowrap;
        }

        .badge-success { background: #ECFDF3; color: #027A48; }
        .badge-warning { background: #FFFAEB; color: #B54708; }
        .badge-danger  { background: #FEF3F2; color: #B42318; }
        .badge-info    { background: #EFF8FF; color: #175CD3; }
        .badge-purple  { background: #F9F5FF; color: #6941C6; }
        .badge-gray    { background: #F2F4F7; color: #475467; }

        .client-avatar-mini {
            width: 28px;
            height: 28px;
            background: #EBF3FC;
            color: #1F3B63;
            font-weight: 700;
            font-size: 11px;
            border-radius: 50%;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-right: 8px;
            vertical-align: middle;
        }

        .empty-state {
            padding: 30px 20px;
            text-align: center;
            color: #718096;
            font-size: 13px;
        }

        /* RESPONSIVE */
        @media (max-width: 1024px) {
            .dashboard-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
            .section-row-2 {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 600px) {
            .dashboard-page {
                padding: 12px;
            }
            .dashboard-grid {
                grid-template-columns: 1fr;
            }
            .welcome-section {
                flex-direction: column;
                align-items: flex-start;
            }
        }
    </style>

</asp:Content>

<asp:Content ID="Content2"
    ContentPlaceHolderID="MainContent"
    runat="server">

    <div class="dashboard-page">

        <!-- WELCOME SECTION -->
        <div class="welcome-section">
            <div>
                <h1>Welcome, <asp:Literal ID="litCaName" runat="server">Chartered Accountant</asp:Literal>!</h1>
                <p>Here's what's happening across your clients, tickets, and scheduled appointments today.</p>
            </div>
        </div>

        <!-- 4 SUMMARY CARDS -->
        <div class="dashboard-grid">

            <!-- 1. TOTAL CLIENTS -->
            <div class="dashboard-card">
                <div class="card-top">
                    <div class="card-icon">
                        <svg viewBox="0 0 24 24">
                            <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/>
                            <circle cx="9" cy="7" r="4"/>
                            <path d="M22 21v-2a4 4 0 0 0-3-3.87"/>
                            <path d="M16 3.13a4 4 0 0 1 0 7.75"/>
                        </svg>
                    </div>
                    <div class="card-status active">Active</div>
                </div>

                <div class="card-label">Total Clients</div>
                <div class="card-value"><asp:Literal ID="litTotalClients" runat="server">0</asp:Literal></div>

                <a href="Clients.aspx" class="card-button">
                    View Clients
                    <svg viewBox="0 0 24 24">
                        <path d="M5 12h14"/>
                        <path d="m12 5 7 7-7 7"/>
                    </svg>
                </a>
            </div>

            <!-- 2. PENDING TICKETS -->
            <div class="dashboard-card">
                <div class="card-top">
                    <div class="card-icon">
                        <svg viewBox="0 0 24 24">
                            <path d="M2 9a3 3 0 0 1 0 6v2a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-2a3 3 0 0 1 0-6V7a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2z"/>
                            <path d="M13 5v2"/>
                            <path d="M13 11v2"/>
                            <path d="M13 17v2"/>
                        </svg>
                    </div>
                    <div class="card-status pending">Pending</div>
                </div>

                <div class="card-label">Pending Solve Tickets</div>
                <div class="card-value"><asp:Literal ID="litPendingTickets" runat="server">0</asp:Literal></div>

                <a href="TicketRaise.aspx" class="card-button">
                    View Tickets
                    <svg viewBox="0 0 24 24">
                        <path d="M5 12h14"/>
                        <path d="m12 5 7 7-7 7"/>
                    </svg>
                </a>
            </div>

            <!-- 3. NEXT APPOINTMENT -->
            <div class="dashboard-card">
                <div class="card-top">
                    <div class="card-icon">
                        <svg viewBox="0 0 24 24">
                            <path d="M8 2v4"/>
                            <path d="M16 2v4"/>
                            <rect x="3" y="4" width="18" height="18" rx="2"/>
                            <path d="M3 10h18"/>
                            <path d="M8 14h.01"/>
                            <path d="M12 14h.01"/>
                            <path d="M16 14h.01"/>
                        </svg>
                    </div>
                    <div class="card-status upcoming">Upcoming</div>
                </div>

                <div class="card-label">Next Appointment</div>
                <div class="card-date"><asp:Literal ID="litNextAppDate" runat="server">No Upcoming</asp:Literal></div>
                <div class="card-time">
                    <svg viewBox="0 0 24 24">
                        <circle cx="12" cy="12" r="10"/>
                        <path d="M12 6v6l4 2"/>
                    </svg>
                    <asp:Literal ID="litNextAppTime" runat="server">--:--</asp:Literal>
                </div>

                <a href="Appointment.aspx" class="card-button">
                    Manage Schedule
                    <svg viewBox="0 0 24 24">
                        <path d="M5 12h14"/>
                        <path d="m12 5 7 7-7 7"/>
                    </svg>
                </a>
            </div>

            <!-- 4. PENDING SERVICES -->
            <div class="dashboard-card">
                <div class="card-top">
                    <div class="card-icon">
                        <svg viewBox="0 0 24 24">
                            <path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z"/>
                        </svg>
                    </div>
                    <div class="card-status active">Active</div>
                </div>

                <div class="card-label">Pending Services</div>
                <div class="card-value"><asp:Literal ID="litPendingServices" runat="server">0</asp:Literal></div>

                <a href="GSTReturns.aspx" class="card-button">
                    View Services
                    <svg viewBox="0 0 24 24">
                        <path d="M5 12h14"/>
                        <path d="m12 5 7 7-7 7"/>
                    </svg>
                </a>
            </div>

        </div>

        <!-- 2-COLUMN SECTION: APPOINTMENTS & RECENT TICKETS -->
        <div class="section-row-2">

            <!-- UPCOMING APPOINTMENTS -->
            <div class="dash-section-card">
                <div class="section-card-header">
                    <h2>
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1F3B63" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg>
                        Upcoming Appointments
                    </h2>
                    <a href="Calendar.aspx" class="section-header-link">View Calendar &rarr;</a>
                </div>
                <div class="section-card-body">
                    <asp:Repeater ID="rptAppointments" runat="server">
                        <HeaderTemplate>
                            <table class="dash-table">
                                <thead>
                                    <tr>
                                        <th>Client</th>
                                        <th>Type &amp; Purpose</th>
                                        <th>Date &amp; Time</th>
                                        <th>Mode</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                        </HeaderTemplate>
                        <ItemTemplate>
                            <tr>
                                <td>
                                    <strong><%# Eval("client_name") %></strong>
                                </td>
                                <td><%# Eval("appointment_type") %></td>
                                <td>
                                    <strong><%# FormatDate(Eval("appointment_date")) %></strong><br />
                                    <span style="color:#626B78; font-size:11px;"><%# FormatTime(Eval("start_time")) %></span>
                                </td>
                                <td>
                                    <span class='badge <%# GetModeBadgeClass(Eval("meeting_mode")) %>'>
                                        <%# Eval("meeting_mode") %>
                                    </span>
                                </td>
                                <td>
                                    <span class='badge <%# GetStatusBadgeClass(Eval("appointment_status")) %>'>
                                        <%# Eval("appointment_status") %>
                                    </span>
                                </td>
                            </tr>
                        </ItemTemplate>
                        <FooterTemplate>
                                </tbody>
                            </table>
                        </FooterTemplate>
                    </asp:Repeater>

                    <asp:Panel ID="pnlNoAppointments" runat="server" Visible="false" CssClass="empty-state">
                        <p>No upcoming appointments found. <a href="Appointment.aspx">Schedule an appointment</a>.</p>
                    </asp:Panel>
                </div>
            </div>

            <!-- RECENT CLIENT TICKETS -->
            <div class="dash-section-card">
                <div class="section-card-header">
                    <h2>
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1F3B63" stroke-width="2"><path d="M2 9a3 3 0 0 1 0 6v2a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-2a3 3 0 0 1 0-6V7a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2z"></path><path d="M13 5v2"></path><path d="M13 11v2"></path><path d="M13 17v2"></path></svg>
                        Recent Client Tickets
                    </h2>
                    <a href="TicketRaise.aspx" class="section-header-link">Manage Tickets &rarr;</a>
                </div>
                <div class="section-card-body">
                    <asp:Repeater ID="rptTickets" runat="server">
                        <HeaderTemplate>
                            <table class="dash-table">
                                <thead>
                                    <tr>
                                        <th>Ticket #</th>
                                        <th>Client</th>
                                        <th>Subject</th>
                                        <th>Priority</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                        </HeaderTemplate>
                        <ItemTemplate>
                            <tr>
                                <td><strong><%# Eval("ticket_number") %></strong></td>
                                <td><%# Eval("client_name") %></td>
                                <td><%# Eval("subject") %></td>
                                <td>
                                    <span class='badge <%# GetPriorityBadgeClass(Eval("priority")) %>'>
                                        <%# Eval("priority") %>
                                    </span>
                                </td>
                                <td>
                                    <span class='badge <%# GetStatusBadgeClass(Eval("ticket_status")) %>'>
                                        <%# Eval("ticket_status") %>
                                    </span>
                                </td>
                            </tr>
                        </ItemTemplate>
                        <FooterTemplate>
                                </tbody>
                            </table>
                        </FooterTemplate>
                    </asp:Repeater>

                    <asp:Panel ID="pnlNoTickets" runat="server" Visible="false" CssClass="empty-state">
                        <p>No pending tickets at this time. All client issues are resolved!</p>
                    </asp:Panel>
                </div>
            </div>

        </div>

    </div>

</asp:Content>
