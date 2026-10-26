<%@ Page Title="Services - CA" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="AccountingServices.aspx.cs" Inherits="E_Accounting.CA.AccountingServices" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        /* ===== LAYOUT ===== */
        .client-layout {
            display: flex;
            align-items: stretch;
            background: #F7F6FD;
            margin: -25px -20px -60px -20px;
            min-height: calc(100vh - 85px);
            font-family: Arial, sans-serif;
        }

        /* ===== SIDEBAR ===== */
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

        /* ===== MAIN CONTENT ===== */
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

        .btn-back-all {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            color: #1F3B63;
            font-size: 13px;
            font-weight: 700;
            text-decoration: none;
            margin-bottom: 16px;
            padding: 6px 12px;
            background: #FFFFFF;
            border: 1px solid #CBD5E1;
            border-radius: 6px;
        }
        .btn-back-all:hover {
            background: #EEF1FA;
        }

        /* ===== SERVICE CARDS ===== */
        .service-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 16px;
            align-items: stretch;
        }

        .service-card {
            display: flex;
            flex-direction: column;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 18px;
            color: #1F3B63;
            text-decoration: none;
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
            transition: all 0.2s;
        }

        .service-card:hover {
            border-color: #CBD5E1;
            box-shadow: 0 4px 12px rgba(31,59,99,0.08);
            transform: translateY(-2px);
        }

        .service-card-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 12px;
        }

        .service-icon {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 42px;
            height: 42px;
            background: #EEF1FA;
            border-radius: 8px;
            color: #1F3B63;
        }

        .subcount-badge {
            font-size: 11px;
            font-weight: 700;
            color: #175CD3;
            background: #EFF8FF;
            border: 1px solid #B2DDFF;
            padding: 3px 8px;
            border-radius: 12px;
        }

        .fee-badge {
            font-size: 11px;
            font-weight: 700;
            color: #027A48;
            background: #ECFDF3;
            border: 1px solid #A6F4C5;
            padding: 3px 8px;
            border-radius: 12px;
            display: inline-flex;
            align-items: center;
            gap: 2px;
        }

        .fee-badge svg.rupee-icon {
            width: 11px;
            height: 11px;
            stroke: #027A48;
            flex-shrink: 0;
        }

        .service-card strong {
            display: block;
            font-size: 16px;
            line-height: 1.35;
            font-weight: 700;
            color: #1F2A44;
            margin-bottom: 8px;
        }

        .service-card p {
            font-size: 12px;
            line-height: 1.5;
            color: #4B5563;
            margin: 0 0 16px;
            flex-grow: 1;
        }

        .btn-manage-service {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            background: #1F3B63;
            color: #FFFFFF !important;
            padding: 8px 14px;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 700;
            text-decoration: none;
            transition: background 0.2s;
            margin-top: auto;
        }

        .btn-manage-service:hover {
            background: #0B2545;
        }

        .btn-send-client {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            background: #027A48;
            color: #FFFFFF !important;
            padding: 8px 14px;
            border: none;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 700;
            text-decoration: none;
            cursor: pointer;
            transition: background 0.2s;
            white-space: nowrap;
        }

        .btn-send-client:hover {
            background: #05603A;
        }

        .card-send-row {
            display: flex;
            gap: 8px;
            align-items: center;
            margin-top: auto;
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

        <!-- SIDEBAR -->
        <aside class="client-sidebar">
            <div class="client-sidebar-inner">

                <a href="Dashboard.aspx" class="sidebar-back">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    Services
                </a>

                <a href="AccountingServices.aspx" class="side-link active">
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

                <a href="TDSReturns.aspx" class="side-link">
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

        <!-- MAIN CONTENT -->
        <div class="client-content">
            <div class="service-content">

                <!-- 1. MAIN SERVICES VIEW -->
                <asp:Panel ID="pnlMainServices" runat="server">
                    <h2>Professional Services</h2>
                    <div class="subtitle">
                        Select any main service category below and click <strong>Manage</strong> to explore all sub-services and send them to your clients.
                    </div>

                    <div class="service-grid">
                        <asp:Repeater ID="rptMainCategories" runat="server">
                            <ItemTemplate>
                                <div class="service-card">
                                    <div class="service-card-header">
                                        <div class="service-icon">
                                            <%# GetCategoryIcon(Eval("category_id")) %>
                                        </div>
                                        <span class="subcount-badge">
                                            <%# Eval("sub_service_count") %> Sub-Services
                                        </span>
                                    </div>
                                    <strong><%# Eval("category_name") %></strong>
                                    <p><%# Eval("description") %></p>
                                    <a href='<%# "AccountingServices.aspx?cat=" + Eval("category_id") %>' class="btn-manage-service">
                                        Manage &amp; View Sub-Services &rarr;
                                    </a>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                </asp:Panel>

                <!-- 2. SUB-SERVICES VIEW (UNDER MAIN SERVICE) -->
                <asp:Panel ID="pnlSubServices" runat="server" Visible="false">
                    <a href="AccountingServices.aspx" class="btn-back-all">
                        &larr; Back to All Main Services
                    </a>

                    <h2>
                        <asp:Label ID="lblCategoryHeading" runat="server" Text="Sub-Services" />
                    </h2>
                    <div class="subtitle">
                        <asp:Label ID="lblCategorySubtitle" runat="server" Text="Select a client on any sub-service card and click Send." />
                    </div>

                    <asp:Label ID="lblAlert" runat="server" Visible="false" />

                    <div class="service-grid">
                        <asp:Repeater ID="rptSubServices" runat="server"
                            OnItemDataBound="rptSubServices_ItemDataBound"
                            OnItemCommand="rptSubServices_ItemCommand">
                            <ItemTemplate>
                                <div class="service-card">
                                    <div class="service-card-header">
                                        <div class="service-icon">
                                            <%# GetServiceIcon(Eval("service_code")) %>
                                        </div>
                                        <span class="fee-badge">
                                            <%# FormatPrice(Eval("base_fee")) %>
                                        </span>
                                    </div>
                                    <strong><%# Eval("service_name") %></strong>
                                    <p><%# Eval("description") %></p>
                                    <div class="card-send-row">
                                        <asp:DropDownList ID="ddlClient" runat="server" CssClass="card-client-select" />
                                        <asp:Button ID="btnSend" runat="server" Text="Send" CssClass="btn-send-client"
                                            CommandName="SendToClient" CommandArgument='<%# Eval("service_id") %>' />
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                </asp:Panel>

            </div>
        </div>

    </div>

</asp:Content>
