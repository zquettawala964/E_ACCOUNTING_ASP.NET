<%@ Page Title="Notifications" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="Notifications.aspx.cs" Inherits="E_Accounting.CA.Notifications" %>

<asp:Content ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server">

    <style>
        * {
            box-sizing: border-box;
        }

        /* NOTIFICATIONS PAGE */
        .notifications-page {
            width: 100%;
            max-width: 100%;
            min-width: 0;
            padding: 14px 16px 28px;
            min-height: calc(100vh - 185px);
            font-family: Arial, Helvetica, sans-serif;
            overflow-x: hidden;
        }

        /* PAGE HEADER */
        .notifications-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 12px;
            flex-wrap: wrap;
            margin-bottom: 16px;
        }

        .notifications-header-left {
            min-width: 0;
        }

        .notifications-title-row {
            display: flex;
            align-items: center;
            gap: 10px;
            margin-bottom: 6px;
        }

        .notifications-page .page-title {
            font-size: 27px;
            font-weight: 700;
            color: #123B65;
            margin: 0;
            text-align: left;
        }

        .notifications-count-badge {
            background: #123B65;
            color: #FFFFFF;
            padding: 3px 10px;
            border-radius: 12px;
            font-size: 11px;
            font-weight: 700;
            white-space: nowrap;
        }

        .notifications-page .page-description {
            font-size: 13px;
            color: #52647A;
            margin: 0;
            line-height: 1.5;
            text-align: left;
        }

        .notifications-controls {
            display: flex;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
        }

        .notifications-filter-select {
            padding: 7px 12px;
            border: 1px solid #CBD5E1;
            border-radius: 6px;
            font-size: 13px;
            font-weight: 600;
            color: #172B43;
            background: #FFFFFF;
            cursor: pointer;
        }

        /* NOTIFICATION LIST */
        .notification-list {
            width: 100%;
            max-width: 100%;
            min-width: 0;
            margin: 0;
            background: #FFFFFF;
            border: 1px solid #D8DCE3;
            border-radius: 6px;
            overflow: hidden;
        }

        /* NOTIFICATION ITEM */
        .notification-item {
            display: flex;
            align-items: center;
            gap: 12px;
            width: 100%;
            min-width: 0;
            padding: 13px 15px;
            min-height: 66px;
            border-bottom: 1px solid #E1E5EB;
            text-decoration: none;
            color: inherit;
        }

        .notification-item:hover {
            background-color: #F8FAFE;
        }

        .notification-item:last-child {
            border-bottom: none;
        }

        /* NOTIFICATION ICON */
        .notification-symbol {
            width: 34px;
            height: 34px;
            flex: 0 0 34px;
            display: flex;
            justify-content: center;
            align-items: center;
            background: #EEF3FC;
            color: #123B65;
            border-radius: 6px;
            font-size: 18px;
        }

        .notification-symbol svg {
            width: 18px;
            height: 18px;
            display: block;
            fill: none;
            stroke: currentColor;
            stroke-width: 2;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        /* NOTIFICATION TEXT */
        .notification-text {
            flex: 1 1 auto;
            min-width: 0;
            overflow-wrap: anywhere;
        }

        .notification-text-top {
            display: flex;
            justify-content: space-between;
            align-items: baseline;
            gap: 12px;
        }

        .notification-text strong {
            display: block;
            max-width: 100%;
            font-size: 14px;
            line-height: 1.5;
            color: #172B43;
            font-weight: 600;
            overflow-wrap: anywhere;
            word-break: normal;
        }

        .notification-detail {
            font-size: 12px;
            line-height: 1.45;
            color: #52647A;
            margin: 2px 0 0;
            overflow-wrap: anywhere;
        }

        .notification-meta {
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
            margin: 4px 0 0;
            font-size: 12px;
            line-height: 1.4;
            color: #68778A;
        }

        .notification-type-tag {
            display: inline-block;
            padding: 1px 7px;
            border-radius: 4px;
            background: #EEF3FC;
            color: #123B65;
            font-size: 10px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }

        .notification-action {
            font-size: 12px;
            font-weight: 600;
            color: #123B65;
            text-decoration: none;
            white-space: nowrap;
        }

        .notification-action:hover {
            text-decoration: underline;
        }

        .notifications-empty {
            padding: 36px 20px;
            text-align: center;
            color: #52647A;
        }

        .notifications-empty h4 {
            margin: 10px 0 4px;
            color: #123B65;
            font-size: 15px;
        }

        .notifications-empty p {
            margin: 0;
            font-size: 12px;
            color: #68778A;
        }

        /* TABLET */
        @media (max-width: 768px) {
            .notifications-page {
                padding: 12px;
            }

            .notifications-page .page-title {
                font-size: 24px;
            }

            .notifications-page .page-description {
                font-size: 12px;
            }

            .notification-item {
                gap: 10px;
                padding: 11px 12px;
                min-height: 60px;
            }

            .notification-symbol {
                width: 32px;
                height: 32px;
                flex-basis: 32px;
                font-size: 16px;
            }

            .notification-symbol svg {
                width: 17px;
                height: 17px;
            }

            .notification-text strong {
                font-size: 13px;
            }

            .notification-meta {
                font-size: 11px;
            }
        }

        /* MOBILE */
        @media (max-width: 480px) {
            .notifications-page {
                padding: 10px;
            }

            .notifications-page .page-title {
                font-size: 21px;
            }

            .notifications-page .page-description {
                font-size: 12px;
            }

            .notification-item {
                gap: 9px;
                padding: 10px;
                min-height: 56px;
                align-items: flex-start;
            }

            .notification-text-top {
                flex-direction: column;
                gap: 4px;
            }

            .notification-symbol {
                width: 30px;
                height: 30px;
                flex-basis: 30px;
                font-size: 15px;
            }

            .notification-symbol svg {
                width: 16px;
                height: 16px;
            }

            .notification-text strong {
                font-size: 12px;
            }

            .notification-meta {
                font-size: 11px;
            }
        }
    </style>

    <div class="notifications-page">

        <div class="notifications-header">
            <div class="notifications-header-left">
                <div class="notifications-title-row">
                    <h1 class="page-title">Notifications</h1>
                    <asp:Label ID="lblNotifCount" runat="server" CssClass="notifications-count-badge" Text="0 Updates" />
                </div>
                <p class="page-description">
                    Stay updated with the latest tasks completed by your clients and system alerts.
                </p>
            </div>

            <div class="notifications-controls">
                <label for="<%= ddlFilterType.ClientID %>" style="font-size:12px; font-weight:700; color:#52647A;">Filter:</label>
                <asp:DropDownList ID="ddlFilterType" runat="server" AutoPostBack="true"
                    CssClass="notifications-filter-select"
                    OnSelectedIndexChanged="ddlFilterType_SelectedIndexChanged">
                    <asp:ListItem Text="All Activity" Value="ALL" Selected="True" />
                    <asp:ListItem Text="Documents" Value="DOCUMENT" />
                    <asp:ListItem Text="Support Tickets" Value="TICKET" />
                    <asp:ListItem Text="Appointments" Value="APPOINTMENT" />
                    <asp:ListItem Text="Payments" Value="PAYMENT" />
                    <asp:ListItem Text="Services" Value="SERVICE" />
                    <asp:ListItem Text="Broadcasts &amp; System" Value="SYSTEM" />
                </asp:DropDownList>
            </div>
        </div>

        <asp:Label ID="lblError" runat="server" Visible="false"
            Style="display:block; margin-bottom:12px; padding:10px 14px; border-radius:6px; background:#FEF3F2; border:1px solid #FECDCA; color:#B42318; font-size:13px; font-weight:600;" />

        <div class="notification-list">

            <asp:Repeater ID="rptNotifications" runat="server">
                <ItemTemplate>
                    <div class="notification-item">
                        <div class="notification-symbol">
                            <%# GetIconSvg(Eval("notification_type")) %>
                        </div>
                        <div class="notification-text">
                            <div class="notification-text-top">
                                <strong><%# Server.HtmlEncode(Eval("title").ToString()) %></strong>
                                <a href='<%# ResolveUrl(Eval("action_url").ToString()) %>' class="notification-action">View &rarr;</a>
                            </div>
                            <asp:Literal ID="litDetail" runat="server"
                                Visible='<%# !string.IsNullOrWhiteSpace(Eval("detail").ToString()) %>'
                                Text='<%# "<p class=\"notification-detail\">" + Server.HtmlEncode(Eval("detail").ToString()) + "</p>" %>' />
                            <div class="notification-meta">
                                <span class="notification-type-tag"><%# Server.HtmlEncode(Eval("notification_type").ToString()) %></span>
                                <span><%# FormatTime(Eval("activity_date")) %></span>
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <asp:Panel ID="pnlNoNotifications" runat="server" Visible="false" CssClass="notifications-empty">
                <svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="#94A3B8" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/>
                    <path d="M13.73 21a2 2 0 0 1-3.46 0"/>
                </svg>
                <h4>No Notifications Found</h4>
                <p>You're all caught up! New client tasks, uploads, tickets, and alerts will appear here.</p>
            </asp:Panel>

        </div>

    </div>

</asp:Content>
