<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="Clients.aspx.cs" Inherits="E_Accounting.CA.Clients" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <style>
        * {
            box-sizing: border-box;
        }

        html,
        body {
            margin: 0;
            min-height: 100%;
        }

        /* MAIN LAYOUT */
        .client-layout {
            display: flex;
            align-items: stretch;
            background: #F7F6FD;
            margin: -25px -20px -60px -20px;
            min-height: calc(100vh - 85px);
            width: auto;
            max-width: none;
        }

        /* SIDEBAR - SIZE AND DESIGN UNCHANGED */
        .client-sidebar {
            width: 260px;
            min-width: 260px;
            flex: 0 0 260px;
            align-self: stretch;
            background: #FFFFFF;
            border-right: 1px solid #DDE0E8;
            position: relative;
        }

        .client-sidebar-inner {
            position: relative;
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

        .side-link {
            display: flex;
            align-items: center;
            gap: 10px;
            text-decoration: none;
            color: #1A1A1A;
            font-size: 14px;
            font-weight: 700;
            padding: 10px 6px;
            margin-bottom: 14px;
            border-radius: 6px;
        }

        .side-link svg,
        .sidebar-back svg {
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
            flex: 1 1 auto;
            min-width: 0;
            padding: 20px 22px 26px;
            overflow-wrap: anywhere;
        }

        .clients-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            margin-bottom: 6px;
        }

        .clients-title {
            font-size: 27px;
            font-weight: 700;
            color: #1F3B63;
            margin: 0;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .client-count-badge {
            background: #EEF1FA;
            color: #1F3B63;
            font-size: 13px;
            font-weight: 600;
            padding: 3px 10px;
            border-radius: 12px;
            border: 1px solid #DDE0E8;
        }

        .btn-add-client {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            background: #1F3B63;
            color: #FFFFFF;
            text-decoration: none;
            font-size: 13px;
            font-weight: 700;
            padding: 9px 15px;
            border-radius: 6px;
            transition: background 0.2s;
        }

        .btn-add-client:hover {
            background: #294D7B;
            color: #FFFFFF;
        }

        .btn-add-client svg {
            width: 16px;
            height: 16px;
            stroke-width: 2.5;
        }

        .clients-subtitle {
            font-size: 12px;
            line-height: 1.5;
            color: #6B7280;
            margin: 0 0 16px;
        }

        /* SEARCH BAR */
        .client-search-wrapper {
            display: flex;
            gap: 8px;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 7px;
            padding: 6px 10px;
            margin-bottom: 16px;
            align-items: center;
        }

        .search-icon {
            width: 18px;
            height: 18px;
            color: #718096;
            flex-shrink: 0;
        }

        .search-input {
            flex: 1;
            border: none;
            outline: none;
            font-size: 13px;
            color: #1F3B63;
            background: transparent;
        }

        .search-btn {
            background: #1F3B63;
            color: #FFFFFF;
            border: none;
            border-radius: 5px;
            padding: 6px 14px;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
        }

        .search-btn:hover {
            background: #294D7B;
        }

        .reset-btn {
            background: #E9ECF5;
            color: #1F3B63;
            border: none;
            border-radius: 5px;
            padding: 6px 12px;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
        }

        .reset-btn:hover {
            background: #DDE2EE;
        }

        .client-list {
            display: flex;
            flex-direction: column;
            gap: 10px;
            width: 100%;
            min-width: 0;
        }

        .client-card {
            display: flex;
            align-items: center;
            gap: 12px;
            width: 100%;
            min-width: 0;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 7px;
            padding: 12px 14px;
            transition: box-shadow 0.2s, border-color 0.2s;
        }

        .client-card:hover {
            border-color: #B8C4DC;
            box-shadow: 0 2px 8px rgba(31, 59, 99, 0.08);
        }

        .client-avatar {
            display: flex;
            justify-content: center;
            align-items: center;
            width: 42px;
            height: 42px;
            flex: 0 0 42px;
            background: #EEF1FA;
            border-radius: 6px;
            color: #1F3B63;
        }

        .client-avatar svg {
            width: 22px;
            height: 22px;
        }

        .client-info {
            flex: 1 1 auto;
            min-width: 0;
        }

        .client-info h3 {
            font-size: 15px;
            line-height: 1.4;
            font-weight: 700;
            color: #1F2A44;
            margin: 0 0 3px;
            overflow-wrap: anywhere;
        }

        .client-type {
            font-size: 12px;
            color: #4B5563;
            margin: 0 0 3px;
        }

        .client-location {
            display: flex;
            align-items: center;
            gap: 5px;
            font-size: 11px;
            line-height: 1.4;
            color: #6B7280;
            margin: 0;
            overflow-wrap: anywhere;
        }

        .client-location svg {
            width: 13px;
            height: 13px;
            flex-shrink: 0;
        }

        .client-actions {
            display: flex;
            align-items: center;
            gap: 8px;
            flex-shrink: 0;
        }

        .view-profile-btn {
            display: inline-block;
            text-decoration: none;
            text-align: center;
            background: #1F3B63;
            color: #FFFFFF;
            border-radius: 6px;
            font-size: 11px;
            font-weight: 700;
            padding: 8px 12px;
            white-space: nowrap;
        }

        .view-profile-btn:hover {
            background: #294D7B;
            color: #FFFFFF;
        }

        .assign-service-btn {
            display: inline-block;
            text-decoration: none;
            text-align: center;
            background: #EEF1FA;
            color: #1F3B63;
            border: 1px solid #DDE0E8;
            border-radius: 6px;
            font-size: 11px;
            font-weight: 700;
            padding: 7px 11px;
            white-space: nowrap;
        }

        .assign-service-btn:hover {
            background: #E2E7F5;
        }

        /* SMALL SCREENS - SIDEBAR SIZE UNCHANGED */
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
                margin-bottom: 24px;
            }

            .side-link {
                font-size: 14px;
                margin-bottom: 14px;
            }

            .client-content {
                padding: 14px 10px;
            }

            .clients-title {
                font-size: 22px;
            }

            .clients-subtitle {
                font-size: 11px;
                margin-bottom: 12px;
            }

            .client-card {
                flex-wrap: wrap;
                gap: 9px;
                padding: 10px;
            }

            .client-avatar {
                width: 36px;
                height: 36px;
                flex-basis: 36px;
            }

            .client-info h3 {
                font-size: 13px;
            }

            .client-type {
                font-size: 11px;
            }

            .client-location {
                font-size: 10px;
            }

            .client-actions {
                width: 100%;
                justify-content: flex-end;
                margin-top: 6px;
            }
        }
    </style>

    <div class="client-layout">

        <!-- SIDEBAR -->
        <aside class="client-sidebar">
            <div class="client-sidebar-inner">

                <a href="Dashboard.aspx" class="sidebar-back">
                    <svg viewBox="0 0 24 24" fill="none"
                         stroke="currentColor" stroke-width="2.5"
                         stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    Clients
                </a>

                <a href="Clients.aspx" class="side-link active">
                    <svg viewBox="0 0 24 24" fill="none"
                         stroke="currentColor" stroke-width="2"
                         stroke-linecap="round" stroke-linejoin="round">
                        <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/>
                        <circle cx="9" cy="7" r="4"/>
                        <path d="M22 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/>
                    </svg>
                    All Clients
                </a>

                <a href="AddClient.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none"
                         stroke="currentColor" stroke-width="2"
                         stroke-linecap="round" stroke-linejoin="round">
                        <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/>
                        <circle cx="9" cy="7" r="4"/>
                        <path d="M19 8v6M22 11h-6"/>
                    </svg>
                    Add Client
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="client-content">

            <div class="clients-header">
                <h1 class="clients-title">
                    Clients
                    <asp:Label ID="lblClientCount" runat="server" CssClass="client-count-badge" Text="0 Clients" />
                </h1>
                <a href="AddClient.aspx" class="btn-add-client">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <line x1="12" y1="5" x2="12" y2="19"></line>
                        <line x1="5" y1="12" x2="19" y2="12"></line>
                    </svg>
                    Add Client
                </a>
            </div>

            <p class="clients-subtitle">
                Manage and view your list of registered Indian clients and their business details.
            </p>

            <!-- DYNAMIC SEARCH BAR -->
            <div class="client-search-wrapper">
                <svg class="search-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <circle cx="11" cy="11" r="8"></circle>
                    <line x1="21" y1="21" x2="16.65" y2="16.65"></line>
                </svg>
                <asp:TextBox ID="txtSearch" runat="server" CssClass="search-input" placeholder="Search by client name, business name, email, phone or city..." />
                <asp:Button ID="btnSearch" runat="server" CssClass="search-btn" Text="Search" OnClick="btnSearch_Click" />
                <asp:Button ID="btnResetSearch" runat="server" CssClass="reset-btn" Text="Clear" OnClick="btnResetSearch_Click" />
            </div>

            <div class="client-list">

                <asp:Repeater ID="rptClients" runat="server">
                    <ItemTemplate>
                        <div class="client-card">
                            <div class="client-avatar">
                                <%# GetClientIcon(Eval("business_type"), Eval("business_name")) %>
                            </div>
                            <div class="client-info">
                                <h3><%# GetClientDisplayName(Eval("business_name"), Eval("full_name")) %></h3>
                                <p class="client-type"><%# GetClientSubtitle(Eval("business_name"), Eval("business_type"), Eval("full_name"), Eval("email"), Eval("phone")) %></p>
                                <p class="client-location">
                                    <svg viewBox="0 0 24 24" fill="none"
                                         stroke="currentColor" stroke-width="2.5"
                                         stroke-linecap="round" stroke-linejoin="round">
                                        <path d="M20 10c0 6-8 12-8 12S4 16 4 10a8 8 0 0 1 16 0z"/>
                                        <circle cx="12" cy="10" r="3"/>
                                    </svg>
                                    <%# GetClientLocation(Eval("city"), Eval("business_address")) %>
                                </p>
                            </div>
                            <div class="client-actions">
                                <a href='ClientProfile.aspx?id=<%# Eval("user_id") %>' class="view-profile-btn">View Profile</a>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <asp:Panel ID="pnlNoClients" runat="server" Visible="false" Style="padding:30px; text-align:center; background:#FFFFFF; border:1px solid #DDE0E8; border-radius:7px; color:#555; width:100%;">
                    <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="#A0AEC0" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" style="margin-bottom:12px;">
                        <circle cx="12" cy="8" r="4"/>
                        <path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1z"/>
                    </svg>
                    <h4 style="margin:0 0 6px; color:#1F3B63; font-size:16px;">No Clients Found</h4>
                    <p style="margin:0 0 14px; font-size:12px; color:#718096;">
                        <asp:Literal ID="litNoClientsMessage" runat="server" Text="No clients registered yet in the database." />
                    </p>
                    <a href="AddClient.aspx" class="btn-add-client" style="display:inline-flex;">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                            <line x1="12" y1="5" x2="12" y2="19"></line>
                            <line x1="5" y1="12" x2="19" y2="12"></line>
                        </svg>
                        Add Your First Client
                    </a>
                </asp:Panel>

            </div>
        </div>
    </div>

</asp:Content>

