<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="Appointment.aspx.cs" Inherits="E_Accounting.CA.Appointment" %>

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

        /* SIDEBAR - KEEP EXACT SIZE */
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
            font-size: 18px;
            font-weight: 700;
            text-transform: uppercase;
            line-height: 1.3;
        }

        .sidebar-back svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }

        /* MAIN CONTENT - SMALLER */
        .client-content {
            flex: 1;
            min-width: 0;
            padding: 22px 24px 28px;
        }

        .appointment-content {
            width: 100%;
            max-width: none;
            box-sizing: border-box;
            align-self: stretch;
        }

        .appointment-content h2 {
            color: #1F3B63;
            font-size: 28px;
            font-weight: 700;
            margin: 0 0 6px;
        }

        .subtitle {
            font-size: 12px;
            line-height: 1.5;
            color: #6B7280;
            margin-bottom: 16px;
            max-width: 750px;
        }

        /* SMALLER CLIENT CARDS */
        .client-card {
            display: flex;
            align-items: center;
            gap: 12px;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 7px;
            padding: 13px 15px;
            margin-bottom: 11px;
            color: #1F2A44;
            text-decoration: none;
            /* expand cards to fill available horizontal space */
            width: 100%;
            box-sizing: border-box;
        }

        .client-card:hover {
            background: #F7F9FF;
        }

        .client-icon {
            width: 42px;
            height: 42px;
            flex-shrink: 0;
            border-radius: 6px;
            background-color: #EEF1FA;
            background-repeat: no-repeat;
            background-position: center;
            background-size: 21px 21px;
        }

        .client-icon.icon-building {
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%231F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3E%3Crect x='4' y='2' width='16' height='20' rx='1'/%3E%3Cpath d='M9 22v-4h6v4M8 6h.01M12 6h.01M16 6h.01M8 10h.01M12 10h.01M16 10h.01M8 14h.01M12 14h.01M16 14h.01'/%3E%3C/svg%3E");
        }

        .client-icon.icon-shop {
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%231F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3E%3Cpath d='M3 9l1-5h16l1 5M3 9v11h18V9M3 9h18M9 20v-6h6v6'/%3E%3C/svg%3E");
        }

        .client-icon.icon-person {
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%231F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3E%3Ccircle cx='12' cy='8' r='4'/%3E%3Cpath d='M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1z'/%3E%3C/svg%3E");
        }

        .client-info {
            flex: 1;
            min-width: 0;
            font-size: 15px;
            font-weight: 700;
            color: #1F2A44;
        }

        .client-info small {
            display: block;
            color: #6B7280;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: .5px;
            margin-top: 4px;
        }

        .arrow {
            width: 21px;
            height: 21px;
            flex-shrink: 0;
            background: #1F3B63;
            color: #FFFFFF;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .arrow svg {
            width: 12px;
            height: 12px;
            display: block;
        }

        /* MOBILE - SIDEBAR SIZE UNCHANGED */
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

            .sidebar-back {
                font-size: 18px;
            }

            .client-content {
                padding: 14px 12px 22px;
            }

            .appointment-content h2 {
                font-size: 23px;
            }

            .subtitle {
                font-size: 11px;
                margin-bottom: 13px;
            }

            .client-card {
                padding: 10px;
                gap: 8px;
            }

            .client-icon {
                width: 34px;
                height: 34px;
                background-size: 18px 18px;
            }

            .client-info {
                font-size: 13px;
            }

            .client-info small {
                font-size: 9px;
            }

            .arrow {
                width: 19px;
                height: 19px;
                line-height: 17px;
                font-size: 15px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="client-layout">

        <!-- SIDEBAR -->
        <aside class="client-sidebar">
            <div class="client-sidebar-inner">

                <a href="Dashboard.aspx" class="sidebar-back">
                    <svg viewBox="0 0 24 24" fill="none"
                        stroke="currentColor" stroke-width="2.5"
                        stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7" />
                    </svg>
                    <span>Appointment</span>
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="client-content">
            <div class="appointment-content">

                <h2>Clients Appointment</h2>

                <div class="subtitle">
                    Schedule, track, and manage your upcoming client meetings and professional consultations with ease.
                </div>

                <asp:Repeater ID="rptClients" runat="server">
                    <ItemTemplate>
                        <a class="client-card" href='<%# "AppointmentClient.aspx?client=" + Eval("user_id") %>'>
                            <div class='<%# "client-icon " + GetIconClass(Eval("business_type"), Eval("business_name")) %>'></div>
                            <div class="client-info">
                                <%# Eval("full_name") %>
                                <small><%# GetClientSubtitle(Eval("business_name"), Eval("business_type")) %></small>
                            </div>
                            <%# GetPendingBadge(Eval("pending_requests")) %>
                            <span class="arrow">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                                    <polyline points="9 18 15 12 9 6"></polyline>
                                </svg>
                            </span>
                        </a>
                    </ItemTemplate>
                </asp:Repeater>

                <asp:Panel ID="pnlNoClients" runat="server" Visible="false"
                    style="padding:20px; text-align:center; color:#6B7280; font-size:13px;">
                    No clients found.
                </asp:Panel>

            </div>
        </div>

    </div>
</asp:Content>

