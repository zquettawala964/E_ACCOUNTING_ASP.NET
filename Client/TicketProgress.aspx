<%@ Page Title="" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="TicketProgress.aspx.cs" Inherits="E_Accounting.Client.TicketProgress" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<div class="progress-page">

    <aside class="progress-sidebar">

        <a href="Home.aspx" class="progress-back">
            <span class="progress-back-icon">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M19 12H5" />
                    <path d="M12 19l-7-7 7-7" />
                </svg>
            </span>
            <span>PROGRESS REPORT</span>
        </a>

        <a href="ProgressReport.aspx" class="progress-sidebar-link">
            <span class="progress-sidebar-icon">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M6 3h9l5 5v13H6z" />
                    <path d="M15 3v5h5" />
                    <path d="M9 13h7M9 17h7" />
                </svg>
            </span>
            <span>Documents</span>
        </a>

        <a href="TicketProgress.aspx" class="progress-sidebar-link active">
            <span class="progress-sidebar-icon">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M4 5h16v4a3 3 0 0 0 0 6v4H4v-4a3 3 0 0 0 0-6z" />
                    <path d="M9 8v1M9 12v1M9 16v1" />
                </svg>
            </span>
            <span>Tickets</span>
        </a>

        <a href="AppointmentsProgress.aspx" class="progress-sidebar-link">
            <span class="progress-sidebar-icon">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <rect x="3" y="5" width="18" height="16" rx="1" />
                    <path d="M7 3v4M17 3v4M3 10h18" />
                    <path d="M12 14v3" />
                </svg>
            </span>
            <span>Appointment</span>
        </a>

        <a href="ServicesProgress.aspx" class="progress-sidebar-link">
            <span class="progress-sidebar-icon">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <rect x="3" y="7" width="18" height="12" rx="2" />
                    <circle cx="12" cy="13" r="3" />
                    <path d="M7 7V5h10v2" />
                </svg>
            </span>
            <span>Services</span>
        </a>

    </aside>

    <main class="progress-main">

        <h1 class="progress-title">Ticket Progress</h1>

        <p class="progress-description">
            Track and manage your support requests and their current status.
        </p>

        <asp:TextBox ID="txtSearch" runat="server" CssClass="progress-search"
               placeholder="Search support tickets..." AutoPostBack="true" OnTextChanged="txtSearch_TextChanged" />

        <section class="progress-section">
            <h2 class="progress-section-title">◉ OPEN &amp; IN PROGRESS TICKETS</h2>

            <asp:Repeater ID="rptOpenTickets" runat="server">
                <ItemTemplate>
                    <div class="progress-card">
                        <div class="progress-card-icon">▣</div>
                        <div class="progress-card-content">
                            <h3 class="progress-card-title"><%# Eval("ticket_number") + " &bull; " + Eval("subject") %></h3>
                            <p class="progress-card-subtitle">
                                <span style="font-weight:700; color:#1F3B63;"><%# Eval("category") %></span> &bull; 
                                Priority: <strong><%# Eval("priority") %></strong> &bull; 
                                Status: <span style="background:#EFF8FF; color:#175CD3; padding:2px 8px; border-radius:10px; font-size:11px; font-weight:700;"><%# Eval("ticket_status") %></span>
                            </p>
                            <p class="progress-card-subtitle" style="color:#4B5563; font-size:12px; margin-top:4px;">
                                <%# Eval("description") %>
                            </p>
                            <p class="progress-card-date">▢ <%# string.Format("{0:MMM dd, yyyy}", Eval("created_at")) %></p>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
            <asp:Panel ID="pnlNoOpen" runat="server" Visible="false"
                style="padding: 12px; background: #F8F9FC; border: 1px dashed #D0D5DD; border-radius: 6px; color: #475467; font-size: 12px;">
                No open tickets.
            </asp:Panel>
        </section>

        <section class="progress-section">
            <h2 class="progress-section-title green">◉ RESOLVED &amp; CLOSED TICKETS</h2>

            <asp:Repeater ID="rptResolvedTickets" runat="server">
                <ItemTemplate>
                    <div class="progress-card verified">
                        <div class="progress-card-icon">✓</div>
                        <div class="progress-card-content">
                            <h3 class="progress-card-title"><%# Eval("ticket_number") + " &bull; " + Eval("subject") %></h3>
                            <p class="progress-card-subtitle">
                                <span style="font-weight:700; color:#027A48;"><%# Eval("category") %></span> &bull; 
                                Resolved on: <strong><%# string.Format("{0:MMM dd, yyyy}", Eval("resolved_at") != DBNull.Value ? Eval("resolved_at") : Eval("updated_at")) %></strong>
                            </p>
                            <p class="progress-card-subtitle" style="color:#4B5563; font-size:12px; margin-top:4px;">
                                <%# Eval("description") %>
                            </p>
                            <p class="progress-card-date">▢ Created: <%# string.Format("{0:MMM dd, yyyy}", Eval("created_at")) %></p>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
            <asp:Panel ID="pnlNoResolved" runat="server" Visible="false"
                style="padding: 12px; background: #F6FEF9; border: 1px dashed #A6F4C5; border-radius: 6px; color: #027A48; font-size: 12px;">
                No resolved tickets yet.
            </asp:Panel>
        </section>

    </main>

</div>


</asp:Content>

