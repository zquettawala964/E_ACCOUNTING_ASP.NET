<%@ Page Title="Accounting Services" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="AccountingServices.aspx.cs" Inherits="E_Accounting.Client.AccountingServices" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .services-sidebar a.services-menu-item.active {
            background-color: #E5EEF6 !important;
            color: #123354 !important;
        }
        .service-icon {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 42px;
            height: 42px;
            background-color: #e9edfa;
            border-radius: 6px;
            margin-bottom: 16px;
        }
        .service-icon svg {
            width: 22px;
            height: 22px;
        }
        .price {
            display: inline-flex;
            align-items: center;
            gap: 2px;
            padding: 7px 12px;
            border-radius: 5px;
            background-color: #1d3b67;
            color: #ffffff;
            font-size: 13px;
            font-weight: bold;
            line-height: 1;
        }
        .price svg.rupee-icon {
            width: 12px;
            height: 12px;
            stroke: #ffffff;
            flex-shrink: 0;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="services-layout">

        <!-- LEFT SIDEBAR -->
        <div class="services-sidebar">

            <!-- BACK TO HOME -->
            <a href="Home.aspx" class="services-back">
                <span class="services-back-icon">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                </span>
                <span>SERVICES</span>
            </a>

            <!-- ACCOUNTING SERVICES (ACTIVE) -->
            <a href="AccountingServices.aspx" class="services-menu-item active">
                <svg class="services-menu-icon" viewBox="0 0 24 24"
                     fill="none" stroke="currentColor" stroke-width="2"
                     stroke-linecap="round" stroke-linejoin="round">
                    <path d="M3 9h18L12 4 3 9Z"/>
                    <path d="M5 10v8M9 10v8M15 10v8M19 10v8M3 19h18"/>
                </svg>
                <span>Accounting Services</span>
            </a>

            <!-- INCOME TAX RETURN -->
            <a href="IncomeTaxReturn.aspx" class="services-menu-item">
                <svg class="services-menu-icon" viewBox="0 0 24 24"
                     fill="none" stroke="currentColor" stroke-width="2"
                     stroke-linecap="round" stroke-linejoin="round">
                    <path d="M4 3h12l4 4v14H4z"/>
                    <path d="M16 3v5h4"/>
                    <path d="M8 12h8M8 16h8"/>
                </svg>
                <span>Income Tax Return</span>
            </a>

            <!-- GST RETURN -->
            <a href="GSTReturn.aspx" class="services-menu-item">
                <svg class="services-menu-icon" viewBox="0 0 24 24"
                     fill="none" stroke="currentColor" stroke-width="2"
                     stroke-linecap="round" stroke-linejoin="round">
                    <path d="M6 3h9l5 5v13H6z"/>
                    <path d="M15 3v5h5"/>
                    <path d="M9 12h8M9 16h8"/>
                </svg>
                <span>GST Return</span>
            </a>

            <!-- TDS RETURN -->
            <a href="TDSReturn.aspx" class="services-menu-item">
                <svg class="services-menu-icon" viewBox="0 0 24 24"
                     fill="none" stroke="currentColor" stroke-width="2"
                     stroke-linecap="round" stroke-linejoin="round">
                    <path d="M6 3h9l5 5v13H6z"/>
                    <path d="M15 3v5h5"/>
                    <path d="M9 12h6M9 16h6"/>
                    <path d="M12 10v8"/>
                </svg>
                <span>TDS Return</span>
            </a>

            <!-- TCS RETURN -->
            <a href="TCSReturns.aspx" class="services-menu-item">
                <svg class="services-menu-icon" viewBox="0 0 24 24"
                     fill="none" stroke="currentColor" stroke-width="2"
                     stroke-linecap="round" stroke-linejoin="round">
                    <rect x="3" y="7" width="18" height="13" rx="1"/>
                    <path d="M7 7V4h14v13"/>
                    <circle cx="12" cy="13.5" r="3.5"/>
                </svg>
                <span>TCS Return</span>
            </a>

        </div>

        <!-- MAIN CONTENT -->
        <div class="services-content">

            <h1>Accounting Services</h1>

            <p>
                Professional financial solutions tailored to your business needs.
            </p>

            <!-- ACTIVE REQUESTS ASSIGNED BY CA -->
            <asp:Panel ID="pnlAssignedAccounting" runat="server" Visible="false" style="margin-bottom:20px;">
                <div style="background:#FFFFFF;border:1px solid #C7D7FE;border-radius:8px;padding:16px 20px;box-shadow:0 1px 3px rgba(0,0,0,0.04);">
                    <div style="font-weight:700;color:#1d3b67;font-size:15px;margin-bottom:10px;display:flex;align-items:center;gap:8px;">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#027A48" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                        Your Active Accounting Services (Assigned by CA)
                    </div>
                    <asp:Repeater ID="rptAssignedAccounting" runat="server">
                        <ItemTemplate>
                            <div style="display:flex;align-items:center;justify-content:space-between;padding:8px 0;border-top:1px solid #F0F4F8;">
                                <div>
                                    <strong style="color:#1F2A44;font-size:14px;"><%# Eval("request_title") %></strong>
                                    <span style="color:#6B7280;font-size:12px;margin-left:8px;">FY: <%# Eval("financial_year") %> &bull; Assigned by: <%# Eval("ca_name") %></span>
                                </div>
                                <span style="background:#ECFDF3;color:#027A48;border:1px solid #A6F4C5;padding:3px 10px;border-radius:12px;font-size:11px;font-weight:bold;">
                                    <%# Eval("request_status") %>
                                </span>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </asp:Panel>

            <!-- DYNAMIC SERVICE CARDS -->
            <div class="service-grid">
                <asp:Repeater ID="rptServices" runat="server">
                    <ItemTemplate>
                        <div class="service-card">
                            <div class="service-icon">
                                <%# GetServiceIcon(Eval("service_code"), Eval("service_name"), Eval("category_id")) %>
                            </div>
                            <h3><%# Eval("service_name") %></h3>
                            <p><%# Eval("description") %></p>
                            <span class="price"><%# FormatPrice(Eval("base_fee")) %></span>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

        </div>

    </div>
</asp:Content>
