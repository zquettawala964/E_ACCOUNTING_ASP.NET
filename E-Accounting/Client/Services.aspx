<%@ Page Title="Services - Client" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="Services.aspx.cs" Inherits="E_Accounting.Client.Services" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .services-layout {
            display: flex;
            align-items: stretch;
            background: #F7F6FD;
            min-height: calc(100vh - 85px);
            font-family: Arial, sans-serif;
        }

        .services-sidebar {
            width: 260px;
            min-width: 260px;
            flex: 0 0 260px;
            background: #FFFFFF;
            border-right: 1px solid #DDE0E8;
            padding: 24px 18px;
            box-sizing: border-box;
        }

        .services-back {
            display: flex;
            align-items: center;
            gap: 10px;
            text-decoration: none;
            color: #111111;
            font-size: 18px;
            font-weight: 700;
            text-transform: uppercase;
            line-height: 1.3;
            margin-bottom: 24px;
        }

        .services-back svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }

        .services-menu-item {
            display: flex;
            align-items: center;
            gap: 10px;
            text-decoration: none;
            color: #1A1A1A;
            font-size: 14px;
            font-weight: 700;
            padding: 10px 12px;
            margin-bottom: 12px;
            border-radius: 6px;
            transition: all 0.2s;
        }

        .services-menu-item svg {
            width: 18px;
            height: 18px;
            flex-shrink: 0;
        }

        .services-menu-item:hover, .services-menu-item.active {
            background: #EEF1FA;
            color: #1F3B63;
        }

        .services-content {
            flex: 1;
            min-width: 0;
            padding: 24px 28px;
            box-sizing: border-box;
        }

        .services-title {
            color: #1F3B63;
            font-size: 28px;
            font-weight: 700;
            margin: 0 0 4px;
        }

        .services-description {
            font-size: 13px;
            color: #6B7280;
            margin: 0 0 20px;
        }

        /* ACCOUNT SWITCHER BANNER */
        .account-switcher-bar {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 12px 18px;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 12px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.04);
        }

        .account-badge-info {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .account-badge-icon {
            width: 42px;
            height: 42px;
            border-radius: 8px;
            background: #EEF2F8;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #1F3B63;
            flex-shrink: 0;
        }

        /* ACTIVE SERVICES CARDS */
        .section-header-title {
            color: #1F3B63;
            font-size: 19px;
            font-weight: 700;
            margin: 24px 0 12px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .active-service-card {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 16px 20px;
            margin-bottom: 12px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
            transition: all 0.2s;
        }

        .active-service-card:hover {
            border-color: #CBD5E1;
            box-shadow: 0 3px 10px rgba(0,0,0,0.06);
        }

        .active-card-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 8px;
        }

        .active-card-title {
            color: #1F3B63;
            font-size: 16px;
            font-weight: 700;
        }

        .status-badge {
            display: inline-block;
            padding: 3px 10px;
            border-radius: 12px;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }

        .status-in_progress {
            background: #EFF8FF;
            color: #175CD3;
            border: 1px solid #B2DDFF;
        }

        .status-under_review {
            background: #FFFAEB;
            color: #B54708;
            border: 1px solid #FEDF89;
        }

        .status-completed {
            background: #ECFDF3;
            color: #027A48;
            border: 1px solid #A6F4C5;
        }

        .status-documents_pending {
            background: #FEF3F2;
            color: #B42318;
            border: 1px solid #FECDCA;
        }

        .active-card-meta {
            display: flex;
            flex-wrap: wrap;
            gap: 16px;
            color: #6B7280;
            font-size: 12px;
            margin-bottom: 8px;
        }

        .active-card-meta span {
            display: inline-flex;
            align-items: center;
            gap: 5px;
        }

        .active-card-desc {
            font-size: 12px;
            color: #4B5563;
            line-height: 1.5;
            background: #F8FAFC;
            padding: 8px 12px;
            border-radius: 6px;
            border-left: 3px solid #1F3B63;
        }

        /* CATALOG SERVICE CARDS */
        .service-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 16px;
            align-items: stretch;
            margin-top: 10px;
        }

        .service-card {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 16px;
            color: #1F3B63;
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
            display: flex;
            flex-direction: column;
        }

        .service-icon {
            width: 38px;
            height: 38px;
            border-radius: 6px;
            background: #EEF1FA;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #1F3B63;
            margin-bottom: 10px;
        }

        .service-card h3 {
            font-size: 15px;
            font-weight: 700;
            color: #1F2A44;
            margin: 0 0 6px;
        }

        .service-card p {
            font-size: 12px;
            color: #6B7280;
            line-height: 1.4;
            margin: 0 0 12px;
            flex-grow: 1;
        }

        .service-card .price {
            font-size: 12px;
            font-weight: 700;
            color: #027A48;
            background: #ECFDF3;
            border: 1px solid #A6F4C5;
            padding: 3px 8px;
            border-radius: 12px;
            display: inline-flex;
            align-items: center;
            gap: 2px;
            align-self: flex-start;
        }

        .service-card .price svg.rupee-icon {
            width: 11px;
            height: 11px;
            stroke: #027A48;
            flex-shrink: 0;
        }

        @media (max-width: 900px) {
            .service-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 768px) {
            .services-layout {
                flex-direction: column;
            }
            .services-sidebar {
                width: 100%;
                border-right: none;
                border-bottom: 1px solid #DDE0E8;
            }
            .service-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="services-layout">

        <!-- LEFT SIDEBAR -->
        <div class="services-sidebar">

            <a href="Home.aspx" class="services-back">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <path d="M19 12H5M12 19l-7-7 7-7"/>
                </svg>
                <span>SERVICES</span>
            </a>

            <a href="AccountingServices.aspx" class="services-menu-item">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M3 9h18L12 4 3 9Z"/>
                    <path d="M5 10v8M9 10v8M15 10v8M19 10v8M3 19h18"/>
                </svg>
                <span>Accounting Services</span>
            </a>

            <a href="IncomeTaxReturn.aspx" class="services-menu-item">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M4 3h12l4 4v14H4z"/>
                    <path d="M16 3v5h4"/>
                    <path d="M8 12h8M8 16h8"/>
                </svg>
                <span>Income Tax Return</span>
            </a>

            <a href="GSTReturn.aspx" class="services-menu-item">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M6 3h9l5 5v13H6z"/>
                    <path d="M15 3v5h5"/>
                    <path d="M9 12h8M9 16h8"/>
                </svg>
                <span>GST Return</span>
            </a>

            <a href="TDSReturn.aspx" class="services-menu-item">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M6 3h9l5 5v13H6z"/>
                    <path d="M15 3v5h5"/>
                    <path d="M9 12h6M9 16h6"/>
                    <path d="M12 10v8"/>
                </svg>
                <span>TDS Return</span>
            </a>

            <a href="TCSReturns.aspx" class="services-menu-item">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <rect x="3" y="7" width="18" height="13" rx="1"/>
                    <path d="M7 7V4h14v13"/>
                    <circle cx="12" cy="13.5" r="3.5"/>
                </svg>
                <span>TCS Return</span>
            </a>

        </div>

        <!-- MAIN CONTENT -->
        <div class="services-content">

            <h1 class="services-title">Client Services</h1>
            <p class="services-description">
                View your active accounting services assigned by your Chartered Accountant and explore new professional compliance services.
            </p>

            <!-- ACTIVE CLIENT ACCOUNT SELECTOR / SWITCHER -->
            <div class="account-switcher-bar">
                <div class="account-badge-info">
                    <div class="account-badge-icon">
                        <asp:Literal ID="litClientIcon" runat="server">
                            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#1F3B63" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <circle cx="12" cy="8" r="4"></circle>
                                <path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1z"></path>
                            </svg>
                        </asp:Literal>
                    </div>
                    <div>
                        <div style="font-size:11px; font-weight:700; color:#6B7280; text-transform:uppercase; letter-spacing:0.5px;">Active Client Account</div>
                        <div style="font-size:16px; font-weight:700; color:#1F3B63;">
                            <asp:Label ID="lblCurrentClientName" runat="server" Text="Client Account" />
                        </div>
                        <div style="font-size:12px; color:#4B5563; margin-top:2px;">
                            <asp:Label ID="lblCurrentClientSubtitle" runat="server" Text="Valued Client" />
                        </div>
                    </div>
                </div>

                <div style="display:flex; align-items:center; gap:8px;">
                    <label for="<%= ddlSwitchAccount.ClientID %>" style="font-size:12px; font-weight:700; color:#374151;">Switch Client:</label>
                    <asp:DropDownList ID="ddlSwitchAccount" runat="server" AutoPostBack="true"
                        OnSelectedIndexChanged="ddlSwitchAccount_SelectedIndexChanged"
                        style="padding:6px 12px; border:1px solid #CBD5E1; border-radius:6px; font-size:13px; font-weight:600; color:#1F2A44; background:#FAFAFF; cursor:pointer;">
                    </asp:DropDownList>
                </div>
            </div>

            <!-- SECTION 1: MY ACTIVE & ASSIGNED SERVICES (FROM CA) -->
            <div class="section-header-title">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1F3B63" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
                    <polyline points="22 4 12 14.01 9 11.01"></polyline>
                </svg>
                My Subscribed &amp; Active Services (Assigned by CA)
            </div>

            <asp:Repeater ID="rptActiveServices" runat="server">
                <ItemTemplate>
                    <div class="active-service-card">
                        <div class="active-card-top">
                            <div class="active-card-title">
                                <%# Eval("request_title") %>
                                <small style="font-size:11px; color:#6B7280; margin-left:6px; font-weight:600;">(<%# Eval("category_name") %>)</small>
                            </div>
                            <span class='<%# "status-badge status-" + Eval("request_status").ToString().ToLower() %>'>
                                <%# FormatStatus(Eval("request_status")) %>
                            </span>
                        </div>

                        <div class="active-card-meta">
                            <span>
                                <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="4" width="18" height="18" rx="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg>
                                <strong>Period:</strong> FY <%# Eval("financial_year") %>
                            </span>
                            <span>
                                <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path><circle cx="12" cy="7" r="4"></circle></svg>
                                <strong>Assigned CA:</strong> <%# Eval("ca_name") %>
                            </span>
                            <span>
                                <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"></circle><polyline points="12 6 12 12 16 14"></polyline></svg>
                                <strong>Assigned Date:</strong> <%# string.Format("{0:dd MMM yyyy}", Eval("requested_at")) %>
                            </span>
                        </div>

                        <div class="active-card-desc">
                            <%# Eval("request_description") %>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <asp:Panel ID="pnlNoActiveServices" runat="server" Visible="false"
                style="background:#FFFFFF; border:1px dashed #CBD5E1; border-radius:8px; padding:24px; text-align:center; color:#6B7280; font-size:13px; margin-bottom:20px;">
                No active services currently assigned to this account. Your Chartered Accountant will assign services here, or you can request an appointment from the Appointments page.
            </asp:Panel>

            <!-- SECTION 2: EXPLORE PROFESSIONAL SERVICES CATALOG -->
            <div class="section-header-title" style="margin-top:30px;">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1F3B63" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <rect x="2" y="7" width="20" height="14" rx="2"></rect>
                    <path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"></path>
                </svg>
                Available Professional Services Catalog
            </div>

            <div class="service-grid">
                <asp:Repeater ID="rptCatalogServices" runat="server">
                    <ItemTemplate>
                        <div class="service-card">
                            <div class="service-icon">
                                <%# GetCatalogIcon(Eval("category_id")) %>
                            </div>
                            <h3><%# Eval("service_name") %></h3>
                            <p><%# Eval("description") %></p>
                            <span class="price">
                                <%# FormatPrice(Eval("base_fee")) %>
                            </span>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

        </div>

    </div>

</asp:Content>
