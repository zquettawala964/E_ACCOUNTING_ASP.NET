<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="NotificationSetting.aspx.cs" Inherits="E_Accounting.CA.NotificationSetting" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .settings-layout {
            display: flex;
            align-items: stretch;
            background: #F7F6FD;
            margin: -25px -20px -60px -20px;
            min-height: calc(100vh - 85px);
            font-family: Arial, sans-serif;
        }

        /* SIDEBAR */
        .settings-sidebar {
            width: 260px;
            min-width: 260px;
            flex: 0 0 260px;
            background: #FFFFFF;
            border-right: 1px solid #DDE0E8;
        }

        .settings-sidebar-inner {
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
            line-height: 1.3;
            margin-bottom: 28px;
        }

        .sidebar-back svg,
        .side-link svg {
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
            padding: 10px 6px;
            margin-bottom: 18px;
            border-radius: 6px;
        }

        .side-link:hover,
        .side-link.active {
            background: #EEF1FA;
            color: #1F3B63;
        }

        /* MAIN CONTENT */
        .settings-content {
            flex: 1;
            min-width: 0;
            padding: 22px 24px 28px;
            box-sizing: border-box;
        }

        .settings-inner {
            width: 100%;
            box-sizing: border-box;
        }

        .settings-content h2 {
            color: #1F3B63;
            font-size: 28px;
            font-weight: 700;
            margin: 0 0 6px;
        }

        .subtitle {
            font-size: 12px;
            color: #6B7280;
            line-height: 1.5;
            margin-bottom: 20px;
        }

        .section-title {
            color: #1F3B63;
            font-size: 16px;
            font-weight: 700;
            margin: 0 0 12px;
        }

        /* NOTIFICATION CARDS */
        .notification-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 7px;
            padding: 13px 15px;
            margin-bottom: 10px;
            color: #1F2A44;
            width: 100%;
            box-sizing: border-box;
        }

        .notification-text {
            flex: 1;
            min-width: 0;
        }

        .notification-row strong {
            display: block;
            font-size: 13px;
            font-weight: 700;
            color: #1F2A44;
            margin-bottom: 3px;
        }

        .notification-row p {
            margin: 0;
            font-size: 11px;
            color: #6B7280;
            line-height: 1.45;
        }

        /* ON/OFF SWITCH */
        .toggle {
            position: relative;
            display: inline-block;
            width: 40px;
            height: 22px;
            flex: 0 0 40px;
        }

        .toggle input[type="checkbox"] {
            appearance: none;
            -webkit-appearance: none;
            position: relative;
            display: block;
            width: 40px;
            height: 22px;
            margin: 0;
            padding: 0;
            border: none;
            border-radius: 22px;
            background: #D1D5DB;
            cursor: pointer;
            transition: background-color 0.2s ease;
        }

        .toggle input[type="checkbox"]::before {
            content: "";
            position: absolute;
            width: 16px;
            height: 16px;
            left: 3px;
            top: 3px;
            border-radius: 50%;
            background: #FFFFFF;
            transition: transform 0.2s ease;
        }

        .toggle input[type="checkbox"]:checked {
            background: #0F2A4A;
        }

        .toggle input[type="checkbox"]:checked::before {
            transform: translateX(18px);
        }

        .toggle input[type="checkbox"]:focus-visible {
            outline: 2px solid #1F3B63;
            outline-offset: 2px;
        }

        /* SAVE BUTTON */
        .save-btn {
            display: block;
            margin: 16px 0 0 auto;
            background: #0F2A4A;
            color: #FFFFFF;
            border: none;
            border-radius: 5px;
            padding: 10px 20px;
            font-size: 12px;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
        }

        .save-btn:hover {
            background: #1F3B63;
        }

        .message {
            display: block;
            margin-top: 10px;
            color: #187044;
            font-size: 12px;
            text-align: right;
        }

        /* MOBILE */
        @media (max-width: 600px) {
            .settings-layout {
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

            .side-link {
                font-size: 14px;
                padding: 10px 6px;
                margin-bottom: 18px;
            }

            .settings-content {
                padding: 14px 12px 22px;
            }

            .settings-content h2 {
                font-size: 23px;
            }

            .subtitle {
                font-size: 11px;
                margin-bottom: 16px;
            }

            .section-title {
                font-size: 14px;
                margin-bottom: 10px;
            }

            .notification-row {
                padding: 10px;
                gap: 8px;
                margin-bottom: 9px;
            }

            .notification-row strong {
                font-size: 12px;
            }

            .notification-row p {
                font-size: 10px;
            }

            .toggle {
                width: 36px;
                height: 20px;
                flex-basis: 36px;
            }

            .toggle input[type="checkbox"] {
                width: 36px;
                height: 20px;
            }

            .toggle input[type="checkbox"]::before {
                width: 14px;
                height: 14px;
            }

            .toggle input[type="checkbox"]:checked::before {
                transform: translateX(16px);
            }

            .save-btn {
                padding: 9px 14px;
                font-size: 11px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="settings-layout">

        <!-- SIDEBAR -->
        <aside class="settings-sidebar">
            <div class="settings-sidebar-inner">

                <a href="Dashboard.aspx" class="sidebar-back">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    <span>SETTING</span>
                </a>

                <a href="EditProfile.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="8" r="4"/>
                        <path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1z"/>
                    </svg>
                    Edit Profile
                </a>

                <a href="ChangePassword.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="3" y="11" width="18" height="11" rx="2"/>
                        <path d="M7 11V7a5 5 0 0 1 10 0v4"/>
                    </svg>
                    Change Password
                </a>

                <a href="NotificationSetting.aspx" class="side-link active">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M18 8a6 6 0 0 0-12 0c0 7-3 9-3 9h18s-3-2-3-9M13.73 21a2 2 0 0 1-3.46 0"/>
                    </svg>
                    Notification
                </a>

                <a href="FAQ.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="10"/>
                        <path d="M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3M12 17h.01"/>
                    </svg>
                    Help &amp; Support
                </a>

                <a href="Splash.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9"/>
                    </svg>
                    Sign Out
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <main class="settings-content">
            <div class="settings-inner">

                <h2>Notifications</h2>

                <div class="subtitle">
                    Stay updated with your latest accounting activities and alerts.
                </div>

                <h3 class="section-title">Push Notifications</h3>

                <div class="notification-row">
                    <div class="notification-text">
                        <strong>Document Alerts</strong>
                        <p>Get notified when new documents are uploaded or require your review.</p>
                    </div>

                    <span class="toggle">
                        <asp:CheckBox ID="DocumentAlerts" runat="server"
                            Checked="true" Text="" />
                    </span>
                </div>

                <div class="notification-row">
                    <div class="notification-text">
                        <strong>Ticket Updates</strong>
                        <p>Stay informed about status changes and comments on your support tickets.</p>
                    </div>

                    <span class="toggle">
                        <asp:CheckBox ID="TicketUpdates" runat="server"
                            Checked="true" Text="" />
                    </span>
                </div>

                <div class="notification-row">
                    <div class="notification-text">
                        <strong>Appointment Reminders</strong>
                        <p>Receive timely alerts for upcoming consultations and financial reviews.</p>
                    </div>

                    <span class="toggle">
                        <asp:CheckBox ID="AppointmentReminders" runat="server"
                            Checked="false" Text="" />
                    </span>
                </div>

                <asp:Button ID="SaveNotificationsButton" runat="server"
                    Text="Save Preferences"
                    CssClass="save-btn"
                    OnClick="SaveNotificationsButton_Click" />

                <asp:Label ID="NotificationMessage" runat="server"
                    CssClass="message" />

            </div>
        </main>

    </div>

</asp:Content>

