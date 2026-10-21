<%@ Page Title="Client Dashboard - E-Accounting" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="Home.aspx.cs" Inherits="E_Accounting.Client.Home" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .recent-section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin: 28px 0 14px;
        }
        .recent-section-header h2 {
            font-size: 18px;
            font-weight: 700;
            color: #1F3B63;
            margin: 0;
        }
        .recent-section-header a {
            font-size: 13px;
            color: #1F3B63;
            font-weight: 600;
            text-decoration: none;
        }
        .recent-section-header a:hover {
            text-decoration: underline;
        }
        .recent-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 16px;
            margin-bottom: 24px;
        }
        .recent-card {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 16px;
            box-sizing: border-box;
        }
        .recent-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 10px 0;
            border-bottom: 1px solid #F3F4F6;
        }
        .recent-item:last-child {
            border-bottom: none;
            padding-bottom: 0;
        }
        .recent-item-title {
            font-size: 13px;
            font-weight: 600;
            color: #1F2A44;
        }
        .recent-item-sub {
            font-size: 11px;
            color: #6B7280;
            margin-top: 2px;
        }
        .badge-status {
            font-size: 10px;
            font-weight: 700;
            padding: 2px 8px;
            border-radius: 9999px;
            text-transform: uppercase;
        }
        .badge-pending { background: #FEF3C7; color: #92400E; }
        .badge-open { background: #E0E7FF; color: #3730A3; }
        .badge-completed { background: #DCFCE7; color: #166534; }
        .empty-dash {
            font-size: 12px;
            color: #9CA3AF;
            padding: 12px 0;
            text-align: center;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <!-- =================================================
         DASHBOARD
         ================================================= -->
    <div class="dashboard-layout">

        <!-- =================================================
             DASHBOARD CONTENT
             ================================================= -->
        <section class="dashboard-area">

            <h1>
                Welcome, <asp:Literal ID="litClientName" runat="server">Client</asp:Literal>
            </h1>

            <p class="dashboard-subtitle">
                Here's what's happening with your accounting, filings, and CA consultations today.
            </p>

            <div class="dashboard-grid">

                <!-- DOCUMENTS -->
                <div class="dashboard-card">
                    <div class="card-top">
                        <span class="card-icon">
                            <svg viewBox="0 0 24 24">
                                <path d="M6 3h9l4 4v14H6z"></path>
                                <path d="M15 3v5h4"></path>
                                <line x1="9" y1="12" x2="16" y2="12"></line>
                                <line x1="9" y1="16" x2="16" y2="16"></line>
                            </svg>
                        </span>
                        <small>
                            <asp:Literal ID="litDocStatusLabel" runat="server">TOTAL</asp:Literal>
                        </small>
                    </div>

                    <p>DOCUMENTS</p>

                    <strong>
                        <asp:Literal ID="litDocumentCount" runat="server">0</asp:Literal>
                    </strong>

                    <a href="Documents.aspx">
                        Review Documents →
                    </a>
                </div>

                <!-- TICKETS -->
                <div class="dashboard-card">
                    <div class="card-top">
                        <span class="card-icon">
                            <svg viewBox="0 0 24 24">
                                <rect x="4" y="6" width="16" height="12"></rect>
                                <line x1="8" y1="6" x2="8" y2="18"></line>
                                <line x1="16" y1="6" x2="16" y2="18"></line>
                                <line x1="10" y1="9" x2="14" y2="9"></line>
                                <line x1="10" y1="15" x2="14" y2="15"></line>
                            </svg>
                        </span>
                        <small>
                            ACTIVE
                        </small>
                    </div>

                    <p>ACTIVE TICKETS</p>

                    <strong>
                        <asp:Literal ID="litActiveTicketsCount" runat="server">0</asp:Literal>
                    </strong>

                    <a href="TicketRaise.aspx">
                        View Tickets →
                    </a>
                </div>

                <!-- APPOINTMENT -->
                <div class="dashboard-card">
                    <div class="card-top">
                        <span class="card-icon">
                            <svg viewBox="0 0 24 24">
                                <rect x="4" y="5" width="16" height="15"></rect>
                                <line x1="8" y1="3" x2="8" y2="7"></line>
                                <line x1="16" y1="3" x2="16" y2="7"></line>
                                <line x1="4" y1="9" x2="20" y2="9"></line>
                            </svg>
                        </span>
                        <small>
                            <asp:Literal ID="litApptStatusLabel" runat="server">SCHEDULE</asp:Literal>
                        </small>
                    </div>

                    <p>NEXT APPOINTMENT</p>

                    <strong class="small-value">
                        <asp:Literal ID="litAppointmentDate" runat="server">None Scheduled</asp:Literal>
                    </strong>

                    <span class="card-info">
                        <asp:Literal ID="litAppointmentTime" runat="server">◷ Book anytime</asp:Literal>
                    </span>

                    <a href="Appointment.aspx">
                        Manage Schedule →
                    </a>
                </div>

                <!-- PAYMENT -->
                <div class="dashboard-card">
                    <div class="card-top">
                        <span class="card-icon">
                            <svg viewBox="0 0 24 24">
                                <rect x="3" y="6" width="18" height="12"></rect>
                                <line x1="3" y1="10" x2="21" y2="10"></line>
                                <rect x="14" y="13" width="4" height="2"></rect>
                            </svg>
                        </span>
                        <small>
                            <asp:Literal ID="litPayStatusLabel" runat="server">PENDING</asp:Literal>
                        </small>
                    </div>

                    <p>PENDING DUES</p>

                    <strong>
                        <asp:Literal ID="litPendingAmount" runat="server">₹0.00</asp:Literal>
                    </strong>

                    <a href="NewPayment.aspx">
                        Pay Invoices →
                    </a>
                </div>

            </div>

            <!-- RECENT ACTIVITY SUMMARY SECTION -->
            <div class="recent-grid">

                <!-- RECENT DOCUMENTS -->
                <div class="recent-card">
                    <div class="recent-section-header" style="margin-top:0;">
                        <h2>Recent Documents</h2>
                        <a href="Documents.aspx">View All →</a>
                    </div>

                    <asp:Repeater ID="rptRecentDocs" runat="server">
                        <ItemTemplate>
                            <div class="recent-item">
                                <div>
                                    <div class="recent-item-title"><%# Server.HtmlEncode(Eval("document_name").ToString()) %></div>
                                    <div class="recent-item-sub"><%# string.Format("{0:dd MMM yyyy}", Eval("created_at")) %> &bull; <%# Eval("file_size") %></div>
                                </div>
                                <span class='<%# "badge-status " + GetStatusBadgeClass(Eval("verification_status")) %>'><%# Server.HtmlEncode(Eval("verification_status").ToString()) %></span>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>

                    <asp:Panel ID="pnlNoDocs" runat="server" Visible="false" CssClass="empty-dash">
                        No documents uploaded yet.
                    </asp:Panel>
                </div>

                <!-- RECENT TICKETS -->
                <div class="recent-card">
                    <div class="recent-section-header" style="margin-top:0;">
                        <h2>Recent Support Tickets</h2>
                        <a href="TicketRaise.aspx">View All →</a>
                    </div>

                    <asp:Repeater ID="rptRecentTickets" runat="server">
                        <ItemTemplate>
                            <div class="recent-item">
                                <div>
                                    <div class="recent-item-title"><%# Server.HtmlEncode(Eval("subject").ToString()) %></div>
                                    <div class="recent-item-sub"><%# string.Format("{0:dd MMM yyyy}", Eval("created_at")) %> &bull; #<%# Server.HtmlEncode(Eval("ticket_number").ToString()) %></div>
                                </div>
                                <span class='<%# "badge-status " + GetStatusBadgeClass(Eval("ticket_status")) %>'><%# Server.HtmlEncode(Eval("ticket_status").ToString()) %></span>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>

                    <asp:Panel ID="pnlNoTickets" runat="server" Visible="false" CssClass="empty-dash">
                        No support tickets raised yet.
                    </asp:Panel>
                </div>

            </div>

        </section>

    </div>

</asp:Content>
