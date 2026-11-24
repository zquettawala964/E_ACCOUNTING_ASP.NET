<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="NotificationClient.aspx.cs" Inherits="E_Accounting.CA.NotificationClient" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        /* ===== PAGE LAYOUT (SAME AS CONTACT US / CLIENT PROFILE) ===== */
        .client-page {
            display: flex;
            align-items: stretch;
            background: #F7F6FD;
            margin: -25px -20px -60px -20px;
            min-height: calc(100vh - 85px);
            font-family: Arial, sans-serif;
            box-sizing: border-box;
        }

        /* ===== SIDEBAR - SAME SIZE AS CONTACT US ===== */
        .settings-sidebar {
            width: 260px;
            min-width: 260px;
            flex: 0 0 260px;
            background: #FFFFFF;
            border-right: 1px solid #DDE0E8;
        }

        .settings-sidebar-inner {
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
            margin-bottom: 28px;
            overflow-wrap: anywhere;
        }

        .sidebar-back svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }

        /* ===== MAIN CONTENT ===== */
        .client-main {
            flex: 1;
            min-width: 0;
            padding: 22px 24px 28px;
            box-sizing: border-box;
        }

        /* ===== HEADING ===== */
        .client-main h2 {
            font-size: 27px;
            font-weight: 700;
            color: #1F3B63;
            margin: 0 0 5px;
        }

        .client-subtitle {
            font-size: 11px;
            color: #6B7280;
            margin-bottom: 14px;
        }

        /* ===== CLIENT LIST ===== */
        .client-check {
            list-style: none;
            margin: 0;
            padding: 0;
            display: flex;
            flex-direction: column;
            gap: 9px;
        }

        .client-check li {
            display: flex;
            align-items: center;
            gap: 11px;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 7px;
            padding: 10px 12px;
        }

        .client-check li:hover {
            background: #F7F9FF;
        }

        /* ===== CLIENT ICONS ===== */
        .client-check li::before {
            content: "";
            order: 1;
            width: 34px;
            height: 34px;
            flex-shrink: 0;
            border-radius: 5px;
            background-color: #EEF1FA;
            background-repeat: no-repeat;
            background-position: center;
            background-size: 18px 18px;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%231F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3E%3Ccircle cx='12' cy='8' r='4'/%3E%3Cpath d='M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1z'/%3E%3C/svg%3E");
        }

        .client-check li:nth-child(1)::before {
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%231F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3E%3Crect x='4' y='2' width='16' height='20' rx='1'/%3E%3Cpath d='M9 22v-4h6v4M8 6h.01M12 6h.01M16 6h.01M8 10h.01M12 10h.01M16 10h.01M8 14h.01M12 14h.01M16 14h.01'/%3E%3C/svg%3E");
        }

        .client-check li:nth-child(2)::before {
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%231F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3E%3Cpath d='M3 9l1-5h16l1 5M3 9v11h18V9M3 9h18M9 20v-6h6v6'/%3E%3C/svg%3E");
        }

        /* ===== CLIENT NAME ===== */
        .client-check label {
            order: 2;
            flex: 1;
            cursor: pointer;
            font-size: 14px;
            font-weight: 700;
            color: #1F2A44;
        }

        .client-check label span {
            display: block;
            margin-top: 3px;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: 0.3px;
            text-transform: uppercase;
            color: #6B7280;
        }

        /* ===== CHECKBOX ===== */
        .client-check input[type="checkbox"] {
            order: 3;
            width: 16px;
            height: 16px;
            margin: 0;
            cursor: pointer;
            accent-color: #1F3B63;
        }

        /* ===== SEND BUTTON ===== */
        .send-button {
            display: block;
            margin: 15px 0 0 auto;
            padding: 9px 20px;
            background: #0F2A4A;
            color: #FFFFFF;
            border: none;
            border-radius: 5px;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
        }

        .send-button:hover {
            background: #1F3B63;
        }

        .status-message {
            display: block;
            margin-top: 9px;
            font-size: 12px;
            color: #1F3B63;
        }

        /* ===== MOBILE - SIDEBAR SIZE REMAINS UNCHANGED ===== */
        @media (max-width: 600px) {
            .client-page {
                margin: -15px -10px -40px -10px;
                min-height: calc(100vh - 70px);
            }

            .settings-sidebar {
                width: 260px;
                min-width: 260px;
                flex: 0 0 260px;
            }

            .settings-sidebar-inner {
                padding: 24px 18px;
            }

            .sidebar-back {
                font-size: 18px;
                margin-bottom: 28px;
            }

            .client-main {
                padding: 12px 10px;
            }

            .client-main h2 {
                font-size: 22px;
            }

            .client-subtitle {
                font-size: 10px;
                margin-bottom: 12px;
            }

            .client-check {
                gap: 7px;
            }

            .client-check li {
                padding: 9px;
                gap: 8px;
            }

            .client-check li::before {
                width: 29px;
                height: 29px;
                background-size: 16px 16px;
            }

            .client-check label {
                font-size: 12px;
            }

            .client-check label span {
                font-size: 9px;
            }

            .client-check input[type="checkbox"] {
                width: 15px;
                height: 15px;
            }

            .send-button {
                padding: 8px 16px;
                font-size: 12px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="client-page">

        <!-- SIDEBAR -->
        <aside class="settings-sidebar">
            <div class="settings-sidebar-inner">

                <a href="NotificationPush.aspx" class="sidebar-back" title="Back to Notification Push">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    <span id="sideTitle"><asp:Label ID="lblSideTitle" runat="server" Text="Notification Push" /></span>
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <main class="client-main">

            <h2>
                <asp:Label ID="lblNotificationTitle"
                    runat="server"
                    Text="Notification Broadcast">
                </asp:Label>
            </h2>

            <div class="client-subtitle">
                Select clients to send this notification.
            </div>

            <asp:Label ID="lblMessage"
                runat="server"
                CssClass="status-message"
                Visible="false"
                style="display:block; padding:12px 16px; border-radius:6px; margin-bottom:14px; font-size:13px; font-weight:600;">
            </asp:Label>

            <asp:CheckBoxList ID="chkClients"
                runat="server"
                RepeatLayout="UnorderedList"
                CssClass="client-check">
            </asp:CheckBoxList>

            <asp:Button ID="btnSend"
                runat="server"
                Text="Send ▷"
                CssClass="send-button"
                OnClick="btnSend_Click" />

        </main>

    </div>

    <script>
(function () {
    var title = document.getElementById("<%= lblNotificationTitle.ClientID %>");
            var side = document.getElementById("sideTitle");
            if (title && side && title.textContent.trim() !== "") {
                side.textContent = title.textContent.trim();
            }
        })();
    </script>

</asp:Content>
