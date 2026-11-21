<%@ Page Title="" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="NotificationSetting.aspx.cs" Inherits="E_Accounting.Client.NotificationSetting" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

  <div class="settings-workspace">

        <!-- SETTINGS SIDEBAR -->
        <aside class="settings-sidebar">

            <a class="settings-back" href="Home.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M19 12H5 M12 19l-7-7 7-7"
                          fill="none"
                          stroke="currentColor"
                          stroke-width="2"
                          stroke-linecap="round"
                          stroke-linejoin="round" />
                </svg>
                SETTING
            </a>

            <a class="settings-link" href="EditProfile.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <circle cx="12" cy="8" r="3.5"
                            fill="none"
                            stroke="currentColor"
                            stroke-width="1.8" />
                    <path d="M5 20v-2a7 7 0 0 1 14 0v2z"
                          fill="none"
                          stroke="currentColor"
                          stroke-width="1.8"
                          stroke-linejoin="round" />
                </svg>
                Edit Profile
            </a>

            <a class="settings-link" href="ChangePassword.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <rect x="5" y="10" width="14" height="11" rx="1.5"
                          fill="none"
                          stroke="currentColor"
                          stroke-width="1.8" />
                    <path d="M8 10V7a4 4 0 0 1 8 0v3 M12 14v3"
                          fill="none"
                          stroke="currentColor"
                          stroke-width="1.8"
                          stroke-linecap="round" />
                </svg>
                Change Password
            </a>

            <a class="settings-link active" href="NotificationSetting.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M18 9a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9 M10 21h4"
                          fill="none"
                          stroke="currentColor"
                          stroke-width="1.8"
                          stroke-linecap="round"
                          stroke-linejoin="round" />
                </svg>
                Notification
            </a>

            <a class="settings-link" href="FAQ.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <circle cx="12" cy="12" r="9"
                            fill="none"
                            stroke="currentColor"
                            stroke-width="1.8" />
                    <path d="M9 9a3 3 0 1 1 4.8 2.4c-1.2.8-1.8 1.3-1.8 2.6 M12 17h.01"
                          fill="none"
                          stroke="currentColor"
                          stroke-width="1.8"
                          stroke-linecap="round" />
                </svg>
                Help &amp; Support
            </a>

            <a class="settings-link" href="Login.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M10 4H5v16h5 M14 8l5 4-5 4 M8 12h11"
                          fill="none"
                          stroke="currentColor"
                          stroke-width="1.8"
                          stroke-linecap="round"
                          stroke-linejoin="round" />
                </svg>
                Sign Out
            </a>

        </aside>

        <!-- MAIN NOTIFICATION CONTENT -->
        <main class="settings-main">

            <h1 class="settings-title">Notifications</h1>

            <p class="settings-description">
                Manage how you receive alerts about your accounting activities, statutory deadlines, and updates.
            </p>

            <asp:Label ID="lblNotificationMessage" runat="server" Visible="false"
                style="display:block; padding:10px 14px; border-radius:4px; font-size:12px; margin-bottom:14px; line-height:1.4;" />

            <section class="settings-card" style="max-width: 680px;">

                <!-- DOCUMENT ALERTS -->
                <div class="notification-row">
                    <div class="notification-info">
                        <div class="settings-card-title">
                            Document Alerts
                        </div>
                        <p>
                            Get notified when new documents are uploaded or require your review.
                        </p>
                    </div>
                    <label class="toggle-switch">
                        <asp:CheckBox ID="chkDocumentAlerts" runat="server" />
                        <span></span>
                    </label>
                </div>

                <!-- TICKET UPDATES -->
                <div class="notification-row">
                    <div class="notification-info">
                        <div class="settings-card-title">
                            Ticket Updates
                        </div>
                        <p>
                            Stay informed about status changes and comments on your support tickets.
                        </p>
                    </div>
                    <label class="toggle-switch">
                        <asp:CheckBox ID="chkTicketUpdates" runat="server" />
                        <span></span>
                    </label>
                </div>

                <!-- APPOINTMENT REMINDERS -->
                <div class="notification-row">
                    <div class="notification-info">
                        <div class="settings-card-title">
                            Appointment Reminders
                        </div>
                        <p>
                            Receive timely alerts for upcoming consultations and financial reviews.
                        </p>
                    </div>
                    <label class="toggle-switch">
                        <asp:CheckBox ID="chkAppointmentReminders" runat="server" />
                        <span></span>
                    </label>
                </div>

                <!-- PAYMENT ALERTS -->
                <div class="notification-row">
                    <div class="notification-info">
                        <div class="settings-card-title">
                            Payment &amp; Billing Alerts
                        </div>
                        <p>
                            Get notified about invoices, payment receipts, and settlement deadlines.
                        </p>
                    </div>
                    <label class="toggle-switch">
                        <asp:CheckBox ID="chkPaymentAlerts" runat="server" />
                        <span></span>
                    </label>
                </div>

                <!-- SERVICE UPDATES -->
                <div class="notification-row">
                    <div class="notification-info">
                        <div class="settings-card-title">
                            Service &amp; Compliance Updates
                        </div>
                        <p>
                            Receive alerts on statutory filings, GST/TDS progress, and tax milestones.
                        </p>
                    </div>
                    <label class="toggle-switch">
                        <asp:CheckBox ID="chkServiceUpdates" runat="server" />
                        <span></span>
                    </label>
                </div>

                <!-- EMAIL NOTIFICATIONS -->
                <div class="notification-row">
                    <div class="notification-info">
                        <div class="settings-card-title">
                            Email Notifications
                        </div>
                        <p>
                            Receive essential activity summaries and confirmation notices via email.
                        </p>
                    </div>
                    <label class="toggle-switch">
                        <asp:CheckBox ID="chkEmailNotifications" runat="server" />
                        <span></span>
                    </label>
                </div>

                <div style="margin-top:20px; display:flex; justify-content:flex-end;">
                    <asp:Button ID="btnSaveNotifications" runat="server" Text="Save Preferences"
                        CssClass="settings-button primary" style="padding:10px 18px; font-size:12px;"
                        OnClick="btnSaveNotifications_Click" />
                </div>

            </section>

        </main>

    </div>

</asp:Content>
