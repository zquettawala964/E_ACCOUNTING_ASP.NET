<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="TicketClient.aspx.cs" Inherits="E_Accounting.CA.TicketClient" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">

    <style>
        /* ===== LAYOUT ===== */
        .ticket-layout {
            display: flex;
            align-items: stretch;
            background: #F7F6FD;
            margin: -25px -20px -60px -20px;
            min-height: calc(100vh - 85px);
            font-family: Arial, sans-serif;
            color: #1F3B63;
        }

        /* ===== SIDEBAR - KEEP EXACT SIZE ===== */
        .ticket-sidebar {
            width: 260px;
            min-width: 260px;
            flex: 0 0 260px;
            background: #FFFFFF;
            border-right: 1px solid #DDE0E8;
        }

        .ticket-sidebar-inner {
            position: sticky;
            top: 0;
            padding: 24px 18px;
        }

        .sidebar-back {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .back-link {
            display: flex;
            align-items: center;
            justify-content: center;
            color: #111111;
            text-decoration: none;
            flex-shrink: 0;
        }

        .back-link svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }

        .back-link:hover {
            color: #1F3B63;
        }

        .client-heading {
            color: #111111;
            font-size: 18px;
            font-weight: 700;
            line-height: 1.25;
            text-transform: uppercase;
            overflow-wrap: anywhere;
        }

        /* ===== MAIN CONTENT - MATCH DOCUMENT VERIFICATION ===== */
        .ticket-content {
            flex: 1;
            min-width: 0;
            padding: 24px 24px 30px;
        }

        .ticket-content h2 {
            color: #1F3B63;
            font-size: 30px;
            font-weight: 700;
            line-height: 1.25;
            margin: 0 0 18px;
        }

        /* ===== TICKET CARDS - SMALLER ===== */
        .ticket-card {
            display: flex;
            align-items: center;
            gap: 12px;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 13px 15px;
            margin-bottom: 12px;
            flex-wrap: wrap;
        }

        .ticket-info {
            flex: 1;
            min-width: 150px;
            color: #1F2A44;
            font-size: 16px;
            font-weight: 700;
        }

        .ticket-info span {
            display: block;
            color: #6B7280;
            font-size: 11px;
            line-height: 1.5;
            font-weight: 600;
            margin-top: 4px;
        }

        .ticket-info .current-status {
            display: block;
            width: 100%;
            color: #1F3B63;
            font-size: 10px;
            font-weight: 600;
            margin-top: 6px;
        }

        /* ===== BUTTONS ===== */
        .status-button {
            font-family: Arial, Helvetica, sans-serif;
            font-size: 12px;
            font-weight: 700;
            padding: 7px 16px;
            border-radius: 7px;
            cursor: pointer;
        }

        .pending-button {
            color: #1F3B63;
            border: 1px solid #1F3B63;
            background: #FFFFFF;
        }

        .pending-button:hover {
            background: #EEF1FA;
        }

        .solved-button {
            color: #FFFFFF;
            border: 1px solid #0F2A4A;
            background: #0F2A4A;
        }

        .solved-button:hover {
            background: #1F3B63;
        }

        .status-label {
            display: block;
            color: #1F3B63;
            font-size: 12px;
            margin-top: 10px;
        }

        /* ===== MOBILE - SIDEBAR STILL 260PX ===== */
        @media (max-width: 600px) {
            .ticket-layout {
                margin: -15px -10px -40px -10px;
                min-height: calc(100vh - 70px);
            }

            .ticket-sidebar {
                width: 260px;
                min-width: 260px;
                flex: 0 0 260px;
            }

            .ticket-sidebar-inner {
                padding: 24px 18px;
            }

            .sidebar-back {
                gap: 10px;
            }

            .back-link svg {
                width: 20px;
                height: 20px;
            }

            .client-heading {
                font-size: 18px;
            }

            .ticket-content {
                padding: 14px 12px;
            }

            .ticket-content h2 {
                font-size: 25px;
                margin-bottom: 14px;
            }

            .ticket-card {
                padding: 10px;
                gap: 8px;
                margin-bottom: 10px;
            }

            .ticket-info {
                min-width: 100%;
                font-size: 14px;
            }

            .ticket-info span {
                font-size: 10px;
            }

            .ticket-info .current-status {
                font-size: 10px;
            }

            .status-button {
                padding: 6px 12px;
                font-size: 11px;
            }
        }
    </style>

</asp:Content>


<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="ticket-layout">

        <!-- SIDEBAR -->
        <aside class="ticket-sidebar">
            <div class="ticket-sidebar-inner">

                <div class="sidebar-back">

                    <asp:HyperLink ID="lnkBack" runat="server"
                        NavigateUrl="TicketRaise.aspx"
                        CssClass="back-link"
                        ToolTip="Back to Ticket Raise">

                        <svg viewBox="0 0 24 24" fill="none"
                            stroke="currentColor" stroke-width="2.5"
                            stroke-linecap="round" stroke-linejoin="round">
                            <path d="M19 12H5M12 19l-7-7 7-7"/>
                        </svg>

                    </asp:HyperLink>

                    <div class="client-heading">
                        <asp:Label ID="lblClientName" runat="server"
                            Text="ARAVIND ENTERPRISES">
                        </asp:Label>
                    </div>

                </div>

            </div>
        </aside>


        <!-- MAIN CONTENT -->
        <main class="ticket-content">

            <h2>
                <asp:Label ID="lblTicketHeading" runat="server"
                    Text="Aravind Enterprise's Tickets">
                </asp:Label>
            </h2>

            <asp:Label ID="lblMessage" runat="server"
                CssClass="status-label" Visible="false"
                style="display:block; padding:12px 16px; border-radius:6px; margin-bottom:14px; font-size:13px; font-weight:600;">
            </asp:Label>

            <asp:Repeater ID="rptTickets" runat="server"
                OnItemCommand="rptTickets_ItemCommand">

                <ItemTemplate>

                    <div class="ticket-card">

                        <div class="ticket-info">

                            <%#: Eval("Title") %>

                            <span>
                                <%#: Eval("Description") %>
                            </span>

                            <asp:Label ID="lblCurrentStatus"
                                runat="server"
                                CssClass="current-status"
                                Text='<%# "Current Status: " + Eval("Status") %>'>
                            </asp:Label>

                        </div>

                        <asp:Button ID="btnPending" runat="server"
                            Text="Pending"
                            CssClass="status-button pending-button"
                            CommandName="SetStatus"
                            CommandArgument='<%# Eval("Id") + "|Pending" %>'
                            CausesValidation="false" />

                        <asp:Button ID="btnSolved" runat="server"
                            Text="Solved"
                            CssClass="status-button solved-button"
                            CommandName="SetStatus"
                            CommandArgument='<%# Eval("Id") + "|Solved" %>'
                            CausesValidation="false" />

                    </div>

                </ItemTemplate>

            </asp:Repeater>

        </main>

    </div>

</asp:Content>

