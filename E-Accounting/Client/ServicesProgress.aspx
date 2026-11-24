<%@ Page Title="Services Progress" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="ServicesProgress.aspx.cs" Inherits="E_Accounting.Client.ServicesProgress" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .progress-card-icon svg {
            width: 22px;
            height: 22px;
            stroke: #123354;
        }
    </style>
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

            <a href="ServicesProgress.aspx" class="progress-sidebar-link active">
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
            <h1 class="progress-title">Services Progress</h1>

            <p class="progress-description">
                Tracking ongoing audits and compliance renewals.
            </p>

            <asp:TextBox ID="txtSearch" runat="server" CssClass="progress-search" placeholder="Search services or clients..." AutoPostBack="true" OnTextChanged="txtSearch_TextChanged" />

            <section class="progress-section">
                <h2 class="progress-section-title">&#9673; ACTIVE SERVICES</h2>

                <asp:Repeater ID="rptActiveServices" runat="server">
                    <ItemTemplate>
                        <div class="progress-card">
                            <div class="progress-card-icon">
                                <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#123354" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path>
                                    <polyline points="14 2 14 8 20 8"></polyline>
                                    <line x1="16" y1="13" x2="8" y2="13"></line>
                                    <line x1="16" y1="17" x2="8" y2="17"></line>
                                </svg>
                            </div>
                            <div class="progress-card-content">
                                <h3 class="progress-card-title"><%# Eval("service_title") %></h3>
                                <p class="progress-card-subtitle"><%# Eval("client_label") %></p>
                                <p class="progress-card-date">
                                    Submission Readiness
                                    <span class="progress-card-status"><%# Eval("progress_percent") %>%</span>
                                </p>
                                <div class="progress-bar">
                                    <span style='width: <%# Eval("progress_percent") %>%;'></span>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <asp:Panel ID="pnlNoActive" runat="server" Visible="false">
                    <div style="background:#fff;border:1px solid #d7dbe2;border-radius:6px;padding:24px;text-align:center;color:#6B7280;">
                        No active service requests currently in progress.
                    </div>
                </asp:Panel>
            </section>

            <section class="progress-section">
                <h2 class="progress-section-title">&#9673; COMPLETED SERVICES</h2>

                <asp:Repeater ID="rptCompletedServices" runat="server">
                    <ItemTemplate>
                        <div class="progress-card">
                            <div class="progress-card-icon" style="color:#027A48;">
                                <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#027A48" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                                    <polyline points="20 6 9 17 4 12"></polyline>
                                </svg>
                            </div>
                            <div class="progress-card-content">
                                <h3 class="progress-card-title"><%# Eval("service_title") %></h3>
                                <p class="progress-card-subtitle"><%# Eval("client_label") %></p>
                                <p class="progress-card-date" style="color:#027A48;">
                                    &#10003; Completed on <%# Eval("completion_date", "{0:MMM dd, yyyy}") %>
                                </p>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <asp:Panel ID="pnlNoCompleted" runat="server" Visible="false">
                    <div style="background:#fff;border:1px solid #d7dbe2;border-radius:6px;padding:24px;text-align:center;color:#6B7280;">
                        No completed services found.
                    </div>
                </asp:Panel>
            </section>
        </main>
    </div>
</asp:Content>
