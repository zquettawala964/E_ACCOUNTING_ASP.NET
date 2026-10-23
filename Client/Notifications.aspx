<%@ Page Title="" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="Notifications.aspx.cs" Inherits="E_Accounting.Client.Notifications" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">

    <style>

        /* NOTIFICATIONS PAGE */

        .notifications-layout {
            display: flex;
            width: 100%;
            min-height: 442px;
            background-color: #f1f2ff;
        }

        .notifications-content {
            flex: 1;
            min-width: 0;
            padding: 26px 25px 40px;
            background-color: #f1f2ff;
        }

        .notifications-content h1 {
            margin: 0;
            color: #1d3b67;
            font-size: 28px;
            line-height: 1.3;
            font-weight: 700;
        }

        .notifications-subtitle {
            margin: 5px 0 20px;
            color: #555555;
            font-size: 11px;
            line-height: 1.6;
        }

        /* NOTIFICATION LIST */

        .notification-list {
            width: 100%;
            background-color: #ffffff;
            border: 1px solid #d5d9e0;
            border-radius: 5px;
            overflow: hidden;
        }

        .notification-item {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            padding: 14px;
            border-bottom: 1px solid #d5d9e0;
        }

        .notification-item:last-child {
            border-bottom: none;
        }

        .notification-icon {
            width: 30px;
            height: 30px;
            min-width: 30px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 8px;
            background-color: #1d3b67;
            color: #ffffff;
            font-size: 15px;
        }

        .notification-icon.ticket {
            background-color: #c9dcff;
            color: #1d3b67;
        }

        .notification-icon.appointment {
            background-color: #dfe4ff;
            color: #1d3b67;
        }

        .notification-details {
            flex: 1;
            min-width: 0;
        }

        .notification-top {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 10px;
        }

        .notification-top strong {
            color: #202b3e;
            font-size: 11px;
            line-height: 1.5;
        }

        .notification-time {
            color: #65738a;
            font-size: 9px;
            white-space: nowrap;
        }

        .notification-details p {
            margin: 4px 0 5px;
            color: #555555;
            font-size: 10px;
            line-height: 1.6;
        }

        .notification-action {
            color: #1d3b67;
            text-decoration: none;
            font-size: 8px;
            font-weight: bold;
        }

        .notification-action:hover {
            text-decoration: underline;
        }

        /* LOAD MORE BUTTON */

        .notification-more {
            display: block;
            margin: 24px auto 0;
            min-height: 32px;
            padding: 0 16px;
            border: 1px solid #d5d9e0;
            border-radius: 3px;
            background-color: #ffffff;
            color: #1d3b67;
            font-family: Arial, Helvetica, sans-serif;
            font-size: 10px;
            font-weight: bold;
            cursor: pointer;
        }

        .notification-more:hover {
            background-color: #edf0f8;
        }

        /* MOBILE */

        @media (max-width: 700px) {

            .notifications-layout {
                min-height: 0;
            }

            .notifications-content {
                padding: 20px 14px 30px;
            }

            .notifications-content h1 {
                font-size: 23px;
            }

            .notification-item {
                padding: 12px 10px;
                gap: 9px;
            }

            .notification-top {
                flex-wrap: wrap;
            }

        }

    </style>

</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="notifications-layout">

        <section class="notifications-content">

            <!-- ACTIVE CLIENT ACCOUNT BANNER -->
       

            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:6px;">
                <h1 style="margin:0;">Notifications</h1>
                <asp:Label ID="lblNotifBadge" runat="server" CssClass="notification-time" style="background:#1d3b67; color:#fff; padding:3px 9px; border-radius:10px; font-size:10px; font-weight:700;" Text="0 Alerts" />
            </div>

            <div style="display:flex; justify-content:space-between; align-items:center; gap:12px; margin:8px 0 14px;">
                <div>
                    <asp:Literal ID="litActiveClientName" runat="server" Text="Client Account" />
                    <div style="color:#718096; font-size:11px; margin-top:2px;">
                        <asp:Literal ID="litActiveClientEmail" runat="server" Text="" />
                    </div>
                </div>

                <div style="display:flex; align-items:center; gap:8px;">
                    <label for="<%= ddlSwitchAccount.ClientID %>" style="font-size:12px; font-weight:700; color:#374151;">Switch Account:</label>
                    <asp:DropDownList ID="ddlSwitchAccount" runat="server" AutoPostBack="true"
                        OnSelectedIndexChanged="ddlSwitchAccount_SelectedIndexChanged"
                        style="padding:7px 12px; border:1px solid #CBD5E1; border-radius:6px; font-size:13px; font-weight:600; color:#1F2A44; background:#FAFAFF; cursor:pointer;">
                    </asp:DropDownList>
                </div>
            </div>

            <p class="notifications-subtitle">
                Stay updated with your latest account activity, tax filings, document alerts, and announcements from your CA.
            </p>

            <!-- NOTIFICATION LIST -->
            <div class="notification-list" id="notificationList">

                <asp:Repeater ID="rptClientNotifications" runat="server">
                    <ItemTemplate>
                        <div class="notification-item">
                            <div class='<%# "notification-icon " + GetIconClass(Eval("notification_type")) %>'>
                                <%# GetIconSvg(Eval("notification_type")) %>
                            </div>

                            <div class="notification-details">
                                <div class="notification-top">
                                    <strong><%# Eval("notification_title") %></strong>
                                    <span class="notification-time"><%# FormatTime(Eval("delivered_at") != DBNull.Value ? Eval("delivered_at") : Eval("created_at")) %></span>
                                </div>

                                <p><%# Eval("notification_message") %></p>

                                <a href='<%# GetActionUrl(Eval("notification_type")) %>' class="notification-action">
                                    <%# GetActionText(Eval("notification_type")) %> &rarr;
                                </a>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <asp:Panel ID="pnlNoNotifications" runat="server" Visible="false" Style="padding:36px 20px; text-align:center; color:#555;">
                    <svg width="42" height="42" viewBox="0 0 24 24" fill="none" stroke="#A0AEC0" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" style="margin-bottom:10px;">
                        <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/>
                        <path d="M13.73 21a2 2 0 0 1-3.46 0"/>
                    </svg>
                    <h4 style="margin:0 0 4px; color:#1F3B63; font-size:15px;">No Notifications Yet</h4>
                    <p style="margin:0; font-size:11px; color:#718096;">You're all caught up! New notifications and updates from your CA will appear here.</p>
                </asp:Panel>

            </div>

        </section>

    </div>

<script type="text/javascript">

function loadMoreActivity() {

    var notificationButton = document.querySelector(".notification-more");

    if (notificationButton !== null) {

        notificationButton.setAttribute("disabled", "disabled");
        notificationButton.setAttribute("style", "cursor: default;");
        notificationButton.innerHTML = "No More Activity";

    }

}

</script>


</asp:Content>

