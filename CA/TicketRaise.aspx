<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="TicketRaise.aspx.cs" Inherits="E_Accounting.CA.TicketRaise" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        /* ===== LAYOUT ===== */
        .client-layout {
            display: flex;
            align-items: stretch;
            background: #F7F6FD;
            margin: -25px -20px -60px -20px;
            min-height: calc(100vh - 85px);
        }

        /* ===== SIDEBAR - KEEP SAME SIZE ===== */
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

        /* ===== MAIN CONTENT - SMALLER ===== */
        .client-content {
            flex: 1;
            min-width: 0;
            padding: 24px 24px 30px;
        }

        .ticket-content h2 {
            color: #1F3B63;
            font-size: 30px;
            font-weight: 700;
            margin: 0 0 7px;
        }

        .ticket-subtitle {
            font-size: 12px;
            line-height: 1.5;
            color: #6B7280;
            margin-bottom: 18px;
        }

        /* ===== CLIENT CARDS - SMALLER ===== */
        .client-card {
            display: flex;
            align-items: center;
            gap: 13px;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 13px 15px;
            margin-bottom: 12px;
            color: #1F2A44;
            text-decoration: none;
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
            font-size: 16px;
            font-weight: 700;
            color: #1F2A44;
        }

        .client-info span {
            display: block;
            color: #6B7280;
            font-size: 10px;
            margin-top: 4px;
            font-weight: 700;
            letter-spacing: 0.4px;
        }

        .client-arrow {
            width: 22px;
            height: 22px;
            flex-shrink: 0;
            background: #1F3B63;
            color: #FFFFFF;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .client-arrow svg {
            width: 12px;
            height: 12px;
            display: block;
        }

        /* ===== MOBILE - SIDEBAR STILL 260PX ===== */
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
                gap: 10px;
            }

            .sidebar-back svg {
                width: 20px;
                height: 20px;
            }

            .client-content {
                padding: 14px 12px;
            }

            .ticket-content h2 {
                font-size: 25px;
                margin-bottom: 7px;
            }

            .ticket-subtitle {
                font-size: 11px;
                margin-bottom: 14px;
            }

            .client-card {
                padding: 10px;
                gap: 9px;
                margin-bottom: 10px;
            }

            .client-icon {
                width: 34px;
                height: 34px;
                background-size: 18px 18px;
            }

            .client-info {
                font-size: 13px;
            }

            .client-info span {
                font-size: 9px;
            }

            .client-arrow {
                width: 20px;
                height: 20px;
            }

            .client-arrow svg {
                width: 10px;
                height: 10px;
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
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    Ticket Raise
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="client-content">

            <div class="ticket-content">

                <h2>Ticket Raise</h2>

                <div class="ticket-subtitle">
                    Raise, track, and manage support tickets for your business accounting needs and technical queries.
                </div>

                <asp:Repeater ID="rptClientCards" runat="server">
                    <ItemTemplate>
                        <a href='<%# "TicketClient.aspx?client=" + Eval("user_id") %>' class="client-card">
                            <div class='<%# "client-icon " + GetIconClass(Eval("business_type"), Eval("business_name")) %>'></div>
                            <div class="client-info">
                                <%# Eval("full_name") %>
                                <span><%# GetClientSubtitle(Eval("business_name"), Eval("business_type")) %></span>
                            </div>
                            <div class="client-arrow">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                                    <polyline points="9 18 15 12 9 6"></polyline>
                                </svg>
                            </div>
                        </a>
                    </ItemTemplate>
                </asp:Repeater>

                <asp:Panel ID="pnlNoClients" runat="server" Visible="false" style="padding: 24px; text-align: center; color: #6B7280; font-size: 13px;">
                    No clients found. <a href="AddClient.aspx" style="color: #1F3B63; font-weight: bold;">Add a client</a> to view and manage tickets.
                </asp:Panel>

            </div>

        </div>

    </div>

</asp:Content>

