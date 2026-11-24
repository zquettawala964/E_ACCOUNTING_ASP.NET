<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="NotificationPush.aspx.cs" Inherits="E_Accounting.CA.NotificationPush" %>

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

        /* ===== MAIN CONTENT - SMALLER ===== */
        .client-content {
            flex: 1;
            min-width: 0;
            padding: 18px 20px 24px 20px;
        }

        .notification-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            margin-bottom: 6px;
        }

        .notification-title {
            font-size: 28px;
            font-weight: 700;
            color: #1F3B63;
            margin: 0;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .notif-count-badge {
            background: #EEF1FA;
            color: #1F3B63;
            font-size: 13px;
            font-weight: 600;
            padding: 3px 10px;
            border-radius: 12px;
            border: 1px solid #DDE0E8;
        }

        .push-action-btn {
            background: #1F3B63;
            color: #FFFFFF;
            border: none;
            border-radius: 6px;
            font-size: 11px;
            font-weight: 700;
            padding: 6px 12px;
            cursor: pointer;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }
        .push-action-btn:hover {
            background: #152843;
            color: #FFFFFF;
        }

        .btn-add-notif {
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

        .btn-add-notif:hover {
            background: #294D7B;
            color: #FFFFFF;
        }

        .btn-add-notif svg {
            width: 16px;
            height: 16px;
            stroke-width: 2.5;
        }

        .notification-subtitle {
            font-size: 12px;
            color: #6B7280;
            margin: 0 0 16px 0;
        }

        .audience-badge {
            display: inline-block;
            font-size: 10px;
            font-weight: 700;
            padding: 2px 8px;
            border-radius: 10px;
            background: #EEF1FA;
            color: #1F3B63;
            border: 1px solid #D5DCED;
        }

        .date-text {
            font-size: 11px;
            color: #8A92A6;
            margin-top: 2px;
            display: block;
        }

        .notification-list {
            display: flex;
            flex-direction: column;
            gap: 10px;
        }

        .notification-card {
            display: flex;
            align-items: center;
            gap: 12px;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 12px 14px;
            text-decoration: none;
            color: #1F3B63;
        }

        .notification-card:hover {
            background: #F0F3FF;
        }

        .notification-icon {
            display: flex;
            justify-content: center;
            align-items: center;
            width: 36px;
            height: 36px;
            flex-shrink: 0;
            background: #EEF1FA;
            border-radius: 6px;
            font-size: 16px;
        }

        .notification-icon svg {
            width: 18px;
            height: 18px;
            display: block;
            fill: none;
            stroke: currentColor;
            stroke-width: 2;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        .notification-info {
            flex: 1;
            min-width: 0;
        }

        .notification-info strong {
            display: block;
            font-size: 14px;
            font-weight: 700;
            color: #1F2A44;
            margin-bottom: 3px;
        }

        .notification-info span {
            display: block;
            font-size: 11px;
            color: #6B7280;
        }

        .notification-arrow {
            display: flex;
            align-items: center;
            font-size: 20px;
            color: #68768B;
        }

        .notification-info + .notification-arrow svg,
        .notification-arrow svg {
            width: 18px;
            height: 18px;
            display: block;
            fill: none;
            stroke: currentColor;
            stroke-width: 2;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        /* ===== MOBILE ===== */
        @media (max-width: 600px) {
            .client-layout {
                margin: -15px -10px -40px -10px;
                min-height: calc(100vh - 70px);
            }

            /* Keep the sidebar dimensions unchanged */
            .client-sidebar {
                width: 260px;
                min-width: 260px;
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
                padding: 10px 6px;
                margin-bottom: 14px;
            }

            /* Make only the main content smaller */
            .client-content {
                padding: 12px 10px;
            }

            .notification-title {
                font-size: 22px;
            }

            .notification-subtitle {
                font-size: 11px;
                margin-bottom: 12px;
            }

            .notification-list {
                gap: 8px;
            }

            .notification-card {
                padding: 10px;
                gap: 8px;
            }

            .notification-icon {
                width: 30px;
                height: 30px;
                font-size: 14px;
            }

            .notification-icon svg {
                width: 16px;
                height: 16px;
            }

            .notification-info strong {
                font-size: 12px;
            }

            .notification-info span {
                font-size: 10px;
            }

            .notification-arrow {
                font-size: 18px;
            }

            .notification-arrow svg {
                width: 16px;
                height: 16px;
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
                    <span>Notification Push</span>
                </a>

                <a href="NotificationPush.aspx" class="side-link active">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/>
                        <path d="M13.73 21a2 2 0 0 1-3.46 0"/>
                    </svg>
                    All Notifications
                </a>

                <a href="AddNotification.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M12 5v14M5 12h14"/>
                    </svg>
                    Add Notification
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="client-content">

            <div class="notification-header">
                <h1 class="notification-title">
                    Notification Push
                    <asp:Label ID="lblNotificationCount" runat="server" CssClass="notif-count-badge" Text="0 Notifications" />
                </h1>
                <a href="AddNotification.aspx" class="btn-add-notif">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round">
                        <line x1="12" y1="5" x2="12" y2="19"></line>
                        <line x1="5" y1="12" x2="19" y2="12"></line>
                    </svg>
                    Add Notification
                </a>
            </div>

            <p class="notification-subtitle">
                Manage and broadcast notifications to your clients.
            </p>

            <asp:Label ID="lblAlertMessage" runat="server" Visible="false"
                style="display:block; padding:12px 16px; border-radius:6px; margin-bottom:14px; font-size:13px; font-weight:600;">
            </asp:Label>

            <div class="notification-list">

                <asp:Repeater ID="rptNotifications" runat="server" OnItemCommand="rptNotifications_ItemCommand">
                    <ItemTemplate>
                        <div class="notification-card" style="display:flex; justify-content:space-between; align-items:center;">
                            <a href='NotificationClient.aspx?id=<%# Eval("notification_id") %>' style="display:flex; align-items:center; gap:12px; flex:1; text-decoration:none; color:inherit; min-width:0;">
                                <div class="notification-icon">
                                    <%# GetNotificationIcon(Eval("notification_type")) %>
                                </div>
                                <div class="notification-info" style="min-width:0;">
                                    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:4px; gap:8px;">
                                        <strong style="margin:0;"><%# Eval("notification_title") %></strong>
                                        <span class="audience-badge"><%# FormatAudience(Eval("target_audience"), Eval("recipient_count")) %></span>
                                    </div>
                                    <span style="display:block; font-size:12px; color:#4B5563; margin-bottom:4px;"><%# Eval("notification_message") %></span>
                                    <span class="date-text"><%# FormatDate(Eval("created_at")) %></span>
                                </div>
                            </a>

                            <div style="display:flex; align-items:center; gap:8px; margin-left:14px; flex-shrink:0;">
                                <asp:Button ID="btnPushNow" runat="server" Text="Push to All Clients ▷" CssClass="push-action-btn"
                                    CommandName="PushToAll" CommandArgument='<%# Eval("notification_id") %>' />
                                <a href='NotificationClient.aspx?id=<%# Eval("notification_id") %>' class="notification-arrow" title="Select Specific Clients">
                                    <svg viewBox="0 0 24 24">
                                        <path d="m9 18 6-6-6-6"/>
                                    </svg>
                                </a>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <asp:Panel ID="pnlNoNotifications" runat="server" Visible="false" Style="padding:30px; text-align:center; background:#FFFFFF; border:1px solid #DDE0E8; border-radius:7px; color:#555; width:100%;">
                    <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="#A0AEC0" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" style="margin-bottom:12px;">
                        <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/>
                        <path d="M13.73 21a2 2 0 0 1-3.46 0"/>
                    </svg>
                    <h4 style="margin:0 0 6px; color:#1F3B63; font-size:16px;">No Notifications Yet</h4>
                    <p style="margin:0 0 14px; font-size:12px; color:#718096;">Create your first notification to broadcast to your clients.</p>
                    <a href="AddNotification.aspx" class="btn-add-notif" style="display:inline-flex;">Add Notification</a>
                </asp:Panel>

            </div>
        </div>

    </div>

</asp:Content>
