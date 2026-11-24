<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="AppointmentProgress.aspx.cs" Inherits="E_Accounting.CA.AppointmentProgress" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .client-layout {
            display: flex;
            align-items: stretch;
            background: #F7F6FD;
            margin: -25px -20px -60px -20px;
            min-height: calc(100vh - 85px);
            font-family: Arial, sans-serif;
        }

        /* SIDEBAR */

        .client-sidebar {
            width: 260px;
            min-width: 260px;
            flex: 0 0 260px;
            background: #FFFFFF;
            border-right: 1px solid #DDE0E8;
        }

        .client-sidebar-inner {
            position: sticky;
            top: 0;
            padding: 24px 18px;
        }

        .sidebar-back {
            display: flex;
            align-items: center;
            gap: 10px;
            text-decoration: none;
            color: #111111;
            margin-bottom: 28px;
        }

        .sidebar-back svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }

        .sidebar-client {
            font-size: 18px;
            font-weight: 700;
            line-height: 1.25;
            text-transform: uppercase;
            color: #111111;
            overflow-wrap: anywhere;
        }

        .side-link {
            display: flex;
            align-items: center;
            gap: 10px;
            text-decoration: none;
            color: #1A1A1A;
            font-size: 14px;
            font-weight: 700;
            padding: 10px 6px;
            margin-bottom: 18px;
            border-radius: 6px;
        }

        .side-link svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }

        .side-link:hover,
        .side-link.active {
            background: #EEF1FA;
            color: #1F3B63;
        }

        /* MAIN CONTENT */

        .client-content {
            flex: 1;
            min-width: 0;
            padding: 24px 24px 30px;
        }

        .progress-content h2 {
            color: #1F3B63;
            font-size: 30px;
            font-weight: 700;
            margin: 0 0 6px;
        }

        .subtitle {
            font-size: 12px;
            color: #6B7280;
            margin-bottom: 16px;
            line-height: 1.5;
        }

        .search-box {
            position: relative;
            margin-bottom: 18px;
        }

        .search-box svg {
            position: absolute;
            left: 12px;
            top: 50%;
            transform: translateY(-50%);
            width: 16px;
            height: 16px;
        }

        .search {
            display: block;
            width: 100%;
            box-sizing: border-box;
            padding: 10px 12px 10px 36px;
            border: 1px solid #DDE0E8;
            background: #FFFFFF;
            border-radius: 6px;
            font-size: 12px;
            outline: none;
        }

        .search:focus {
            border-color: #1F3B63;
        }

        .section-title {
            display: flex;
            align-items: center;
            gap: 6px;
            font-size: 11px;
            font-weight: 700;
            letter-spacing: .4px;
            margin: 17px 0 9px;
        }

        .section-title svg {
            width: 13px;
            height: 13px;
            flex-shrink: 0;
        }

        .upcoming {
            color: #3977C5;
        }

        .requested {
            color: #D36B5D;
        }

        .completed {
            color: #33945A;
        }

        .past {
            color: #D4A017;
        }

        .info-card {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 11px 13px;
            margin-bottom: 10px;
            border-radius: 7px;
            border: 1px solid #E2E5EF;
            background: #FFFFFF;
        }

        .info-icon {
            width: 36px;
            height: 36px;
            flex-shrink: 0;
            border-radius: 6px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .info-icon svg {
            width: 19px;
            height: 19px;
        }

        .ic-blue {
            background: #CFE0F8;
        }

        .ic-red {
            background: #F8D0D8;
        }

        .ic-green {
            background: #C9E8C4;
        }

        .ic-yellow {
            background: #FFF4C6;
        }

        .info-text {
            flex: 1;
            min-width: 0;
        }

        .info-text strong {
            display: block;
            font-size: 14px;
            color: #1F2A44;
            margin-bottom: 3px;
            line-height: 1.4;
        }

        .info-text span {
            display: block;
            font-size: 10px;
            color: #4B5563;
            line-height: 1.4;
        }

        .info-date {
            align-self: flex-end;
            font-size: 10px;
            color: #6B7280;
            white-space: nowrap;
        }

        /* MOBILE - SIDEBAR UNCHANGED */

        @media (max-width: 600px) {
            .client-layout {
                margin: -15px -10px -40px -10px;
                min-height: calc(100vh - 70px);
            }

            .client-sidebar {
                width: 260px;
                min-width: 260px;
                flex: 0 0 260px;
            }

            .client-sidebar-inner {
                padding: 24px 18px;
            }

            .sidebar-client {
                font-size: 18px;
            }

            .side-link {
                font-size: 14px;
                padding: 10px 6px;
                margin-bottom: 18px;
            }

            .client-content {
                padding: 14px 12px;
            }

            .progress-content h2 {
                font-size: 25px;
                margin-bottom: 5px;
            }

            .subtitle {
                font-size: 11px;
                margin-bottom: 13px;
            }

            .search-box {
                margin-bottom: 14px;
            }

            .search {
                font-size: 11px;
                padding: 9px 10px 9px 32px;
            }

            .section-title {
                font-size: 10px;
                margin: 14px 0 8px;
            }

            .info-card {
                gap: 9px;
                padding: 10px;
                margin-bottom: 8px;
            }

            .info-icon {
                width: 32px;
                height: 32px;
            }

            .info-icon svg {
                width: 17px;
                height: 17px;
            }

            .info-text strong {
                font-size: 12px;
            }

            .info-text span {
                font-size: 10px;
            }

            .info-date {
                display: none;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="client-layout">

        <!-- SIDEBAR -->
        <aside class="client-sidebar">
            <div class="client-sidebar-inner">

                <a class="sidebar-back" href="ProgressReport.aspx">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>

                    <span class="sidebar-client">
                        <asp:Label ID="lblClientName" runat="server"
                            Text="ARAVIND ENTERPRISE" />
                    </span>
                </a>

                <asp:HyperLink ID="lnkDocuments" runat="server"
                    NavigateUrl="DocumentProgress.aspx" CssClass="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/>
                        <path d="M14 2v6h6M8 13h8M8 17h8"/>
                    </svg>
                    Documents
                </asp:HyperLink>

                <asp:HyperLink ID="lnkTickets" runat="server"
                    NavigateUrl="TicketProgress.aspx" CssClass="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M3 8a2 2 0 0 0 0 4v4a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-4a2 2 0 0 1 0-4V6a2 2 0 0 0-2-2H5a2 2 0 0 0-2 2z"/>
                        <path d="M13 4v2M13 9v2M13 15v2"/>
                    </svg>
                    Tickets
                </asp:HyperLink>

                <asp:HyperLink ID="lnkAppointments" runat="server"
                    NavigateUrl="AppointmentProgress.aspx" CssClass="side-link active">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="3" y="5" width="18" height="16" rx="1"/>
                        <path d="M7 2v4M17 2v4M3 10h18"/>
                    </svg>
                    Appointment
                </asp:HyperLink>

                <asp:HyperLink ID="lnkServices" runat="server"
                    NavigateUrl="ServicesProgress.aspx" CssClass="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="2" y="6" width="20" height="12" rx="2"/>
                        <circle cx="12" cy="12" r="2.5"/>
                        <path d="M6 12h.01M18 12h.01"/>
                    </svg>
                    Services
                </asp:HyperLink>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <main class="client-content">
            <div class="progress-content">

                <h2>Appointments Progress</h2>

                <div class="subtitle">
                    View and manage your scheduled consultations and financial reviews.
                </div>

                <div class="search-box">
                    <svg viewBox="0 0 24 24" fill="none" stroke="#6B7280"
                         stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="11" cy="11" r="7"/>
                        <path d="M21 21l-4.3-4.3"/>
                    </svg>

                    <asp:TextBox ID="txtSearch" runat="server" CssClass="search"
                        placeholder="Search appointments..." AutoPostBack="true" OnTextChanged="txtSearch_TextChanged" />
                </div>

                <div class="section-title upcoming">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="3" y="5" width="18" height="16" rx="1"/>
                        <path d="M7 2v4M17 2v4M3 10h18"/>
                    </svg>
                    UPCOMING APPOINTMENTS
                </div>

                <asp:Repeater ID="rptUpcoming" runat="server">
                    <ItemTemplate>
                        <div class="info-card appointment-card">
                            <div class="info-icon ic-blue">
                                <svg viewBox="0 0 24 24" fill="none" stroke="#1F3B63"
                                     stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <rect x="3" y="5" width="18" height="16" rx="1"/>
                                    <path d="M7 2v4M17 2v4M3 10h18"/>
                                </svg>
                            </div>
                            <div class="info-text">
                                <strong><%# Eval("appointment_type") %></strong>
                                <span><%# Eval("reason") != DBNull.Value && !string.IsNullOrEmpty(Eval("reason").ToString()) ? Eval("reason") : Eval("meeting_mode") %></span>
                            </div>
                            <span class="info-date"><%# FormatDate(Eval("appointment_date"), Eval("start_time")) %></span>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:Panel ID="pnlNoUpcoming" runat="server" Visible="false"
                    style="padding: 12px; background: #F8F9FC; border: 1px dashed #D0D5DD; border-radius: 6px; color: #475467; font-size: 12px; margin-bottom: 14px;">
                    No upcoming appointments.
                </asp:Panel>

                <div class="section-title requested">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="9"/>
                        <path d="M12 7v5l3 2"/>
                    </svg>
                    REQUESTED / PENDING APPOINTMENTS
                </div>

                <asp:Repeater ID="rptRequested" runat="server">
                    <ItemTemplate>
                        <div class="info-card appointment-card">
                            <div class="info-icon ic-red">
                                <svg viewBox="0 0 24 24" fill="none" stroke="#C62828"
                                     stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <circle cx="12" cy="12" r="9"/>
                                    <path d="M12 7v5l3 2"/>
                                </svg>
                            </div>
                            <div class="info-text">
                                <strong><%# Eval("appointment_type") %></strong>
                                <span><%# Eval("reason") %></span>
                            </div>
                            <span class="info-date"><%# FormatDate(Eval("appointment_date"), Eval("start_time")) %></span>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:Panel ID="pnlNoRequested" runat="server" Visible="false"
                    style="padding: 12px; background: #FFF8F8; border: 1px dashed #FDA29B; border-radius: 6px; color: #B42318; font-size: 12px; margin-bottom: 14px;">
                    No pending appointment requests.
                </asp:Panel>

                <div class="section-title completed">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="9"/>
                        <path d="M8 12l3 3 5-6"/>
                    </svg>
                    COMPLETED APPOINTMENTS
                </div>

                <asp:Repeater ID="rptCompleted" runat="server">
                    <ItemTemplate>
                        <div class="info-card appointment-card">
                            <div class="info-icon ic-green">
                                <svg viewBox="0 0 24 24" fill="none" stroke="#33945A"
                                     stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <circle cx="12" cy="12" r="9"/>
                                    <path d="M8 12l3 3 5-6"/>
                                </svg>
                            </div>
                            <div class="info-text">
                                <strong><%# Eval("appointment_type") %></strong>
                                <span><%# Eval("reason") %></span>
                            </div>
                            <span class="info-date"><%# FormatDate(Eval("appointment_date"), Eval("start_time")) %></span>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:Panel ID="pnlNoCompleted" runat="server" Visible="false"
                    style="padding: 12px; background: #F6FEF9; border: 1px dashed #A6F4C5; border-radius: 6px; color: #027A48; font-size: 12px; margin-bottom: 14px;">
                    No completed appointments.
                </asp:Panel>

            </div>
        </main>

    </div>

    <script type="text/javascript">
function filterAppointments() {
    var input = document.querySelector('.search');
    var filter = input.value.toLowerCase();
    var cards = document.querySelectorAll('.appointment-card');

    for (var i = 0; i < cards.length; i++) {
        var text = cards[i].innerText.toLowerCase();
        cards[i].style.display =
            text.indexOf(filter) > -1 ? 'flex' : 'none';
    }
}
</script>

</asp:Content>

