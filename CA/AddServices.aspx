<%@ Page Title="Send Service to Clients - CA" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="AddServices.aspx.cs" Inherits="E_Accounting.CA.AddServices" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .pan-layout {
            display: flex;
            align-items: stretch;
            background: #F7F6FD;
            margin: -25px -20px -60px -20px;
            min-height: calc(100vh - 85px);
            font-family: Arial, sans-serif;
        }

        .pan-sidebar {
            width: 260px;
            min-width: 260px;
            flex: 0 0 260px;
            background: #FFFFFF;
            border-right: 1px solid #DDE0E8;
        }

        .pan-sidebar-inner {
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

        .pan-content {
            flex: 1;
            min-width: 0;
            padding: 24px 28px 30px;
        }

        .service-header-banner {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 18px 22px;
            margin-bottom: 20px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.04);
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 14px;
        }

        .service-info-badge {
            display: flex;
            align-items: center;
            gap: 14px;
        }

        .service-icon-box {
            width: 48px;
            height: 48px;
            border-radius: 8px;
            background: #EEF2F8;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #1F3B63;
            flex-shrink: 0;
        }

        .options-panel {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 18px 20px;
            margin-bottom: 20px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
        }

        .options-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 16px;
            margin-bottom: 12px;
        }

        .field-label {
            display: block;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            color: #6B7280;
            margin-bottom: 6px;
        }

        .field-control {
            width: 100%;
            height: 38px;
            padding: 7px 11px;
            border: 1px solid #CBD5E1;
            border-radius: 5px;
            font-size: 13px;
            font-family: inherit;
            color: #1F2A44;
            background: #FAFAFF;
            box-sizing: border-box;
        }

        .field-control:focus {
            outline: none;
            border-color: #1F3B63;
            background: #FFFFFF;
        }

        .client-selection-title {
            color: #1F3B63;
            font-size: 18px;
            font-weight: 700;
            margin: 0 0 12px;
        }

        .client-card-item {
            display: flex;
            align-items: center;
            gap: 14px;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 14px 18px;
            margin-bottom: 10px;
            transition: all 0.2s;
        }

        .client-card-item:hover {
            background: #F7F9FF;
            border-color: #CBD5E1;
        }

        .client-card-item.selected {
            background: #F0F4FF;
            border-color: #1F3B63;
        }

        .client-avatar-box {
            width: 40px;
            height: 40px;
            border-radius: 6px;
            background: #EEF1FA;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
            color: #1F3B63;
        }

        .client-details {
            flex: 1;
            min-width: 0;
        }

        .client-name-title {
            font-size: 15px;
            font-weight: 700;
            color: #1F2A44;
        }

        .client-meta-sub {
            font-size: 12px;
            color: #6B7280;
            margin-top: 2px;
        }

        .client-chk-wrapper {
            margin-left: auto;
            flex-shrink: 0;
        }

        .client-chk-wrapper input[type="checkbox"] {
            width: 20px;
            height: 20px;
            cursor: pointer;
            accent-color: #1F3B63;
        }

        .send-button {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background: #027A48;
            color: #FFFFFF;
            border: none;
            border-radius: 6px;
            padding: 12px 26px;
            font-size: 14px;
            font-weight: 700;
            cursor: pointer;
            transition: background 0.2s;
            margin-top: 16px;
        }

        .send-button:hover {
            background: #05603A;
        }

        .status-message {
            display: block;
            margin-top: 14px;
            padding: 12px 16px;
            border-radius: 6px;
            font-size: 13px;
            font-weight: 700;
        }

        @media (max-width: 768px) {
            .options-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="pan-layout">

        <!-- SIDEBAR -->
        <aside class="pan-sidebar">
            <div class="pan-sidebar-inner">
                <a href="AccountingServices.aspx" class="sidebar-back">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    <asp:Label ID="lblSidebarTitle" runat="server" Text="SERVICES"></asp:Label>
                </a>
            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="pan-content">

            <asp:Label ID="lblMessage" runat="server" CssClass="status-message" Visible="false"
                style="display:block; padding:12px 16px; border-radius:6px; margin-bottom:14px; font-size:13px; font-weight:600;"></asp:Label>

            <!-- SERVICE HEADER BANNER -->
            <div class="service-header-banner">
                <div class="service-info-badge">
                    <div class="service-icon-box">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#1F3B63" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 11 12 14 22 4"></polyline>
                            <path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"></path>
                        </svg>
                    </div>
                    <div>
                        <div style="font-size:11px; font-weight:700; color:#6B7280; text-transform:uppercase; letter-spacing:0.5px;">
                            <asp:Label ID="lblCategoryName" runat="server" Text="Accounting & Compliance Service" />
                        </div>
                        <h2 style="margin:2px 0; color:#1F3B63; font-size:22px; font-weight:700;">
                            <asp:Label ID="lblServiceTitle" runat="server" Text="Service Name" />
                        </h2>
                        <div style="font-size:12px; color:#4B5563;">
                            <asp:Label ID="lblServiceDescription" runat="server" Text="Professional accounting service" />
                        </div>
                    </div>
                </div>

                <div>
                    <span style="display:inline-block; background:#ECFDF3; color:#027A48; border:1px solid #A6F4C5; padding:6px 14px; border-radius:16px; font-size:13px; font-weight:700;">
                        <asp:Label ID="lblServiceFee" runat="server" Text="Standard Fee" />
                    </span>
                </div>
            </div>

            <!-- SERVICE ASSIGNMENT OPTIONS -->
            <div class="options-panel">
                <div class="options-grid">
                    <div>
                        <label class="field-label" for="<%= ddlFinancialYear.ClientID %>">Financial Year (FY)</label>
                        <asp:DropDownList ID="ddlFinancialYear" runat="server" CssClass="field-control">
                            <asp:ListItem Value="2025-2026">FY 2025-2026</asp:ListItem>
                            <asp:ListItem Value="2024-2025">FY 2024-2025</asp:ListItem>
                            <asp:ListItem Value="2026-2027">FY 2026-2027</asp:ListItem>
                        </asp:DropDownList>
                    </div>

                    <div>
                        <label class="field-label" for="<%= ddlAssessmentYear.ClientID %>">Assessment Year (AY)</label>
                        <asp:DropDownList ID="ddlAssessmentYear" runat="server" CssClass="field-control">
                            <asp:ListItem Value="2026-2027">AY 2026-2027</asp:ListItem>
                            <asp:ListItem Value="2025-2026">AY 2025-2026</asp:ListItem>
                            <asp:ListItem Value="2027-2028">AY 2027-2028</asp:ListItem>
                        </asp:DropDownList>
                    </div>

                    <div>
                        <label class="field-label" for="<%= txtTargetDate.ClientID %>">Target Completion Date</label>
                        <asp:TextBox ID="txtTargetDate" runat="server" TextMode="Date" CssClass="field-control" />
                    </div>
                </div>

                <div>
                    <label class="field-label" for="<%= txtRemarks.ClientID %>">Instructions / Remarks for Selected Clients (Optional)</label>
                    <asp:TextBox ID="txtRemarks" runat="server" TextMode="MultiLine" Rows="2" CssClass="field-control"
                        style="height:auto; min-height:55px; resize:vertical;"
                        placeholder="e.g. Please upload bank statements, invoices, and vouchers for verification..." />
                </div>
            </div>

            <!-- CLIENTS LIST -->
            <div class="client-selection-title">
                Select Client(s) to Send This Service
            </div>

            <asp:Repeater ID="rptClientsList" runat="server">
                <ItemTemplate>
                    <div class="client-card-item">
                        <div class="client-avatar-box">
                            <%# GetClientIcon(Eval("business_type"), Eval("business_name")) %>
                        </div>
                        <div class="client-details">
                            <div class="client-name-title">
                                <%# Eval("full_name") %>
                            </div>
                            <div class="client-meta-sub">
                                <%# GetClientSubtitle(Eval("business_name"), Eval("business_type"), Eval("email")) %>
                            </div>
                        </div>
                        <div class="client-chk-wrapper">
                            <input type="checkbox" name="chkClient" value='<%# Eval("user_id") %>' id='<%# "chk_" + Eval("user_id") %>' />
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <!-- Hidden CheckBoxList for backwards compatibility or fallback -->
            <asp:CheckBoxList ID="chkClients" runat="server" Visible="false" />

            <div style="display:flex; justify-content:flex-end;">
                <asp:Button ID="btnSend" runat="server"
                    Text="Send Service to Selected Clients &rarr;"
                    CssClass="send-button"
                    OnClick="btnSend_Click" />
            </div>

        </div>

    </div>

</asp:Content>
