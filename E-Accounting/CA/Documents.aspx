<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="Documents.aspx.cs" Inherits="E_Accounting.CA.Documents" %>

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

        /* ===== SIDEBAR - UNCHANGED ===== */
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
            line-height: 1.3;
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

        /* ===== MAIN CONTENT ===== */
        .client-content {
            flex: 1;
            min-width: 0;
            padding: 24px 28px 30px;
        }

        .doc-page {
            width: 100%;
            max-width: 100%;
            padding: 0;
            background: transparent;
            min-height: 0;
            font-family: Arial, sans-serif;
        }

        .doc-page h2 {
            color: #19385e;
            font-size: 34px;
            font-weight: 700;
            margin: 0 0 8px;
        }

        .subtitle {
            font-size: 13px;
            line-height: 1.5;
            color: #666666;
            margin-bottom: 18px;
        }

        /* ===== CLIENT CARDS ===== */
        .client-link {
            display: flex;
            align-items: center;
            gap: 16px;
            background: #FFFFFF;
            border: 1px solid #DCE1ED;
            border-radius: 8px;
            padding: 16px;
            margin-bottom: 12px;
            color: #19385e;
            text-decoration: none;
            min-width: 0;
            transition: all 0.2s ease;
        }

        .client-link:hover {
            background: #E8EDFF;
            border-color: #BAC8EE;
        }

        .client-icon {
            background: #E8EDF7;
            padding: 12px;
            border-radius: 6px;
            font-size: 18px;
            width: 48px;
            height: 48px;
            flex: 0 0 48px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .client-icon svg {
            width: 24px;
            height: 24px;
            display: block;
            fill: none;
            stroke: currentColor;
            stroke-width: 1.8;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        .client-info {
            flex: 1;
            min-width: 0;
            font-size: 16px;
            font-weight: 700;
        }

        .client-info span {
            display: block;
            font-size: 12px;
            color: #777777;
            margin-top: 6px;
            font-weight: 600;
        }

        .pending-badge {
            background: #EF4444;
            color: #ffffff;
            font-size: 11px;
            font-weight: bold;
            padding: 4px 10px;
            border-radius: 12px;
            margin-right: 8px;
            flex-shrink: 0;
        }

        .arrow {
            background: #19385e;
            color: #FFFFFF;
            border-radius: 50%;
            width: 28px;
            height: 28px;
            flex: 0 0 28px;
            text-align: center;
            line-height: 28px;
            font-size: 18px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .arrow svg {
            width: 16px;
            height: 16px;
            display: block;
            fill: none;
            stroke: currentColor;
            stroke-width: 2.5;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        .empty-state {
            background: #ffffff;
            border: 1px dashed #DCE1ED;
            border-radius: 8px;
            padding: 24px;
            text-align: center;
            color: #666666;
            font-size: 13px;
        }

        /* ===== SHORT SCREENS ===== */
        @media (max-height: 700px) {
            .client-content {
                padding-top: 16px;
                padding-bottom: 18px;
            }

            .doc-page h2 {
                font-size: 30px;
            }

            .subtitle {
                margin-bottom: 12px;
            }

            .client-link {
                padding: 12px 16px;
                margin-bottom: 9px;
            }

            .client-icon {
                width: 42px;
                height: 42px;
                flex-basis: 42px;
            }
        }

        /* ===== NARROW SCREENS ===== */
        @media (max-width: 600px) {
            .client-content {
                padding: 14px;
            }

            .doc-page h2 {
                font-size: 27px;
            }

            .subtitle {
                font-size: 12px;
                margin-bottom: 14px;
            }

            .client-link {
                gap: 10px;
                padding: 12px;
            }

            .client-icon {
                width: 40px;
                height: 40px;
                flex-basis: 40px;
                font-size: 16px;
            }

            .client-icon svg {
                width: 22px;
                height: 22px;
            }

            .client-info {
                font-size: 14px;
                overflow-wrap: anywhere;
            }

            .client-info span {
                font-size: 11px;
                margin-top: 4px;
            }

            .arrow {
                width: 26px;
                height: 26px;
                flex-basis: 26px;
                line-height: 26px;
            }

            .arrow svg {
                width: 14px;
                height: 14px;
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
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"
                        stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    DOCUMENTS
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="client-content">

            <div class="doc-page">

                <h2>Clients Document</h2>

                <div class="subtitle">
                    Manage and view your list of business clients, their registration details, and professional profiles.
                </div>

                <asp:Panel ID="pnlNoClients" runat="server" Visible="false" CssClass="empty-state">
                    No registered clients found.
                </asp:Panel>

                <asp:Repeater ID="rptClients" runat="server">
                    <ItemTemplate>
                        <asp:HyperLink ID="lnkClient" runat="server"
                            NavigateUrl='<%# "DocumentsVerification.aspx?client=" + Eval("user_id") %>'
                            CssClass="client-link">

                            <div class="client-icon">
                                <svg viewBox="0 0 24 24">
                                    <rect x="4" y="2" width="16" height="20" rx="2"/>
                                    <path d="M9 22v-4h6v4"/>
                                    <path d="M8 6h.01"/>
                                    <path d="M12 6h.01"/>
                                    <path d="M16 6h.01"/>
                                    <path d="M8 10h.01"/>
                                    <path d="M12 10h.01"/>
                                    <path d="M16 10h.01"/>
                                    <path d="M8 14h.01"/>
                                    <path d="M12 14h.01"/>
                                    <path d="M16 14h.01"/>
                                </svg>
                            </div>

                            <div class="client-info">
                                <%# Eval("business_name") %>
                                <span><%# Eval("business_type") %> &bull; <%# Eval("email") %></span>
                            </div>

                            <%# Convert.ToInt32(Eval("pending_doc_count")) > 0 ? 
                                "<span class='pending-badge'>" + Eval("pending_doc_count") + " Pending</span>" : "" %>

                            <div class="arrow">
                                <svg viewBox="0 0 24 24">
                                    <path d="m9 18 6-6-6-6"/>
                                </svg>
                            </div>

                        </asp:HyperLink>
                    </ItemTemplate>
                </asp:Repeater>

            </div>

        </div>

    </div>

</asp:Content>
