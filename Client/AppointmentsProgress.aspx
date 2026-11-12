<%@ Page Title="" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="AppointmentsProgress.aspx.cs" Inherits="E_Accounting.Client.AppointmentsProgress" %>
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

        <a href="TicketProgress.aspx" class="progress-sidebar-link">
            <span class="progress-sidebar-icon">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M4 5h16v4a3 3 0 0 0 0 6v4H4v-4a3 3 0 0 0 0-6z" />
                    <path d="M9 8v1M9 12v1M9 16v1" />
                </svg>
            </span>
            <span>Tickets</span>
        </a>

        <a href="AppointmentsProgress.aspx" class="progress-sidebar-link active">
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

        <h1 class="progress-title">Appointments Progress</h1>

        <p class="progress-description">
            View and manage your scheduled consultations and financial reviews.
        </p>

        <input type="search" class="progress-search"
               placeholder="Search appointments..." />

        <section class="progress-section">
            <h2 class="progress-section-title">UPCOMING & REQUESTED APPOINTMENTS</h2>

            <asp:Repeater ID="rptUpcoming" runat="server">
                <ItemTemplate>
                    <div class="progress-card">
                        <div class="progress-card-icon">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg>
                        </div>
                        <div class="progress-card-content">
                            <h3 class="progress-card-title">
                                <%# Eval("appointment_type") %> &nbsp;-&nbsp; <span style="font-size:11px;color:#175CD3;"><%# Eval("appointment_status") %></span>
                            </h3>
                            <p class="progress-card-date">
                                <%# FormatDate(Eval("appointment_date"), Eval("start_time")) %> &nbsp;-&nbsp; <%# Eval("meeting_mode") %>
                            </p>
                            <%# Eval("reason") != DBNull.Value && !string.IsNullOrEmpty(Eval("reason").ToString()) ? "<p class='progress-card-date' style='color:#475467;'>Purpose: " + Eval("reason") + "</p>" : "" %>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <asp:Panel ID="pnlNoUpcoming" runat="server" Visible="false" style="padding:10px 14px;color:#6B7280;font-size:12px;">
                No upcoming appointments.
            </asp:Panel>
        </section>

        <section class="progress-section">
            <h2 class="progress-section-title red">REJECTED APPOINTMENTS</h2>

            <asp:Repeater ID="rptRejected" runat="server">
                <ItemTemplate>
                    <div class="progress-card rejected">
                        <div class="progress-card-icon">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"></circle><line x1="15" y1="9" x2="9" y2="15"></line><line x1="9" y1="9" x2="15" y2="15"></line></svg>
                        </div>
                        <div class="progress-card-content">
                            <h3 class="progress-card-title">
                                <%# Eval("appointment_type") %>
                            </h3>
                            <p class="progress-card-date"><%# FormatDate(Eval("appointment_date"), Eval("start_time")) %></p>
                            <p class="progress-card-date">Status: Rejected / Cancelled</p>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <asp:Panel ID="pnlNoRejected" runat="server" Visible="false" style="padding:10px 14px;color:#6B7280;font-size:12px;">
                No rejected appointments.
            </asp:Panel>
        </section>

        <section class="progress-section">
            <h2 class="progress-section-title">COMPLETED APPOINTMENTS</h2>

            <asp:Repeater ID="rptCompleted" runat="server">
                <ItemTemplate>
                    <div class="progress-card">
                        <div class="progress-card-icon">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="20 6 9 17 4 12"></polyline></svg>
                        </div>
                        <div class="progress-card-content">
                            <h3 class="progress-card-title">
                                <%# Eval("appointment_type") %>
                            </h3>
                            <p class="progress-card-date"><%# FormatDate(Eval("appointment_date"), Eval("start_time")) %></p>
                            <p class="progress-card-date">Status: Completed</p>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <asp:Panel ID="pnlNoCompleted" runat="server" Visible="false" style="padding:10px 14px;color:#6B7280;font-size:12px;">
                No completed appointments.
            </asp:Panel>
        </section>

    </main>

</div>
</asp:Content>

