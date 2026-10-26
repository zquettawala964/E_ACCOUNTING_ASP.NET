<%@ Page Title="TDS Returns - CA" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="TDSReturns.aspx.cs" Inherits="E_Accounting.CA.TDSReturns" %>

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

        /* SIDEBAR - ORIGINAL SIZE AND STYLE */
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
            gap: 8px;
            text-decoration: none;
            color: #111111;
            font-size: 18px;
            font-weight: 700;
            text-transform: uppercase;
            margin-bottom: 24px;
        }

        .sidebar-back svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }

        .side-link {
            display: flex;
            align-items: center;
            gap: 10px;
            text-decoration: none;
            color: #1A1A1A;
            font-size: 14px;
            font-weight: 700;
            padding: 10px 10px;
            margin-bottom: 12px;
            border-radius: 6px;
            transition: all 0.2s;
        }

        .side-link svg {
            width: 18px;
            height: 18px;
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
            padding: 24px 28px 30px;
        }

        .service-content h2 {
            color: #1F3B63;
            font-size: 28px;
            line-height: 1.25;
            font-weight: 700;
            margin: 0 0 7px;
        }

        .subtitle {
            font-size: 13px;
            line-height: 1.5;
            color: #6B7280;
            margin-bottom: 20px;
        }

        .service-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 18px;
        }

        .service-card {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 18px 16px;
            text-decoration: none;
            color: inherit;
            display: flex;
            flex-direction: column;
            align-items: flex-start;
            transition: all 0.2s;
        }

        .service-card:hover {
            border-color: #CBD5E1;
            box-shadow: 0 4px 12px rgba(0,0,0,0.06);
            transform: translateY(-1px);
        }

        .service-icon {
            width: 44px;
            height: 44px;
            border-radius: 6px;
            background: #EEF2F8;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 14px;
        }

        .service-icon svg {
            width: 22px;
            height: 22px;
        }

        .service-card strong {
            display: block;
            color: #1F2A44;
            font-size: 15px;
            font-weight: 700;
            margin-bottom: 6px;
            line-height: 1.35;
        }

        .service-card p {
            color: #6B7280;
            font-size: 12px;
            line-height: 1.45;
            margin: 0 0 16px;
            flex-grow: 1;
        }

        .more-badge {
            display: inline-flex;
            align-items: center;
            gap: 2px;
            background: #1F3B63;
            color: #FFFFFF;
            font-size: 12px;
            font-weight: 700;
            padding: 6px 12px;
            border-radius: 4px;
            margin-top: auto;
            line-height: 1;
        }

        .more-badge svg.rupee-icon {
            width: 12px;
            height: 12px;
            stroke: #FFFFFF;
            flex-shrink: 0;
        }

        .card-send-row {
            display: flex;
            gap: 8px;
            align-items: center;
            margin-top: 12px;
            width: 100%;
        }

        .card-client-select {
            flex: 1 1 auto;
            min-width: 0;
            padding: 7px 10px;
            border: 1px solid #CBD5E1;
            border-radius: 6px;
            font-size: 12px;
            color: #1F2A44;
            background: #FFFFFF;
        }

        .btn-send-client {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            background: #027A48;
            color: #FFFFFF;
            padding: 8px 14px;
            border: none;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            white-space: nowrap;
        }

        .btn-send-client:hover {
            background: #05603A;
        }

        @media (max-width: 900px) {
            .service-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 600px) {
            .client-layout {
                margin: -15px -10px -40px -10px;
            }
            .service-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="client-layout">

        <aside class="client-sidebar">
            <div class="client-sidebar-inner">

                <a href="Dashboard.aspx" class="sidebar-back">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    Services
                </a>

                <a href="AccountingServices.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M3 21h18M5 21V10M10 21V10M14 21V10M19 21V10M3 10l9-6 9 6"/>
                    </svg>
                    Accounting Services
                </a>

                <a href="IncomeTaxReturn.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M5 3h14v18H5z"/>
                        <path d="M9 8h6M9 12h6M9 16h3"/>
                    </svg>
                    Income Tax Return
                </a>

                <a href="GSTReturns.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/>
                        <path d="M14 2v6h6M8 13h8M8 17h8"/>
                    </svg>
                    GST Return
                </a>

                <a href="TDSReturns.aspx" class="side-link active">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/>
                        <path d="M14 2v6h6M12 11v7M10 13h3a1.5 1.5 0 0 1 0 3h-3"/>
                    </svg>
                    TDS Return
                </a>

                <a href="TCSReturns.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="2" y="6" width="20" height="12" rx="2"/>
                        <circle cx="12" cy="12" r="2.5"/>
                        <path d="M6 12h.01M18 12h.01"/>
                    </svg>
                    TCS Return
                </a>

            </div>
        </aside>

        <div class="client-content">
            <div class="service-content">

                <h2>TDS Returns</h2>
                <div class="subtitle">
                    Professional TDS return filing services for your business. Select a client on any service card and click Send.
                </div>

                <asp:Label ID="lblAlert" runat="server" Visible="false" />

                <div class="service-grid">
                    <asp:Repeater ID="rptTDSServices" runat="server"
                        OnItemDataBound="rptTDSServices_ItemDataBound"
                        OnItemCommand="rptTDSServices_ItemCommand">
                        <ItemTemplate>
                            <div class="service-card">
                                <div class="service-icon">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="#1F3B63" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                        <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/>
                                        <path d="M14 2v6h6M12 11v7M10 13h3a1.5 1.5 0 0 1 0 3h-3"/>
                                    </svg>
                                </div>
                                <strong><%# Eval("service_name") %></strong>
                                <p><%# Eval("description") %></p>
                                <span class="more-badge"><%# FormatPrice(Eval("base_fee")) %></span>
                                <div class="card-send-row">
                                    <asp:DropDownList ID="ddlClient" runat="server" CssClass="card-client-select" />
                                    <asp:Button ID="btnSend" runat="server" Text="Send" CssClass="btn-send-client"
                                        CommandName="SendToClient" CommandArgument='<%# Eval("service_id") %>' />
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>
        </div>

    </div>

</asp:Content>
