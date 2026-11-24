<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="ChangePassword.aspx.cs" Inherits="E_Accounting.CA.ChangePassword" %>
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

        /* SIDEBAR - ORIGINAL SIZE */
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
        }

        .sidebar-back svg {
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

        .side-link svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }

        .side-link:hover,
        .side-link.active {
            background: #EEF1FA;
            color: #1F3B63;
        }

        /* MAIN CONTENT - SMALLER LIKE CLIENT PAGE */
        .settings-content {
            flex: 1;
            min-width: 0;
            padding: 22px 24px 28px;
        }

        .settings-inner {
            max-width: none;
            width: 100%;
            box-sizing: border-box;
            align-self: stretch;
        }

        .settings-content h2 {
            color: #1F3B63;
            font-size: 28px;
            font-weight: 700;
            margin: 0 0 6px;
        }

        .subtitle {
            font-size: 12px;
            line-height: 1.5;
            color: #6B7280;
            margin-bottom: 16px;
        }

        /* PASSWORD CARD */
        .password-card {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 18px 20px;
            color: #1F2A44;
            /* stretch card to fill available horizontal space */
            width: 100%;
            max-width: none;
            box-sizing: border-box;
        }

        .field {
            margin-bottom: 14px;
        }

        .field label {
            display: block;
            margin-bottom: 6px;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: .4px;
            text-transform: uppercase;
            color: #1F2A44;
        }

        .input-wrap {
            position: relative;
        }

        .input-wrap input {
            width: 100%;
            box-sizing: border-box;
            padding: 9px 40px 9px 11px;
            border: 1px solid #DDE0E8;
            border-radius: 6px;
            background: #EEF1FA;
            color: #1F2A44;
            font-size: 12px;
            font-family: inherit;
        }

        .input-wrap input::placeholder {
            color: #8A90A2;
        }

        .input-wrap input:focus {
            outline: none;
            border-color: #1F3B63;
            background: #FFFFFF;
        }

        .eye-btn {
            position: absolute;
            top: 50%;
            right: 6px;
            transform: translateY(-50%);
            width: 30px;
            height: 30px;
            border: 0;
            background: transparent;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 0;
        }

        .eye-btn svg {
            width: 17px;
            height: 17px;
        }

        .hint {
            font-size: 10px;
            line-height: 1.5;
            color: #6B7280;
            margin: 6px 0 0;
        }

        .btn-primary {
            display: block;
            width: 100%;
            margin-top: 18px;
            background: #0F2A4A;
            color: #FFFFFF;
            border: none;
            border-radius: 6px;
            padding: 10px;
            font-size: 12px;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
        }

        .btn-primary:hover {
            background: #1F3B63;
        }

        .message {
            display: block;
            margin-top: 10px;
            color: #187044;
            font-size: 12px;
        }

        .error {
            display: block;
            color: #B42318;
            font-size: 11px;
            margin-top: 6px;
        }

        /* MOBILE - SIDEBAR UNCHANGED */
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
                gap: 10px;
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
                margin-bottom: 14px;
            }

            .password-card {
                padding: 12px;
            }

            .field {
                margin-bottom: 12px;
            }

            .field label {
                font-size: 9px;
            }

            .input-wrap input {
                padding: 9px 36px 9px 9px;
                font-size: 11px;
            }

            .hint {
                font-size: 9px;
            }

            .btn-primary {
                font-size: 11px;
                padding: 9px;
            }
        }
    </style>

    <script>
var EYE_OFF = '<path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19M14.12 14.12a3 3 0 1 1-4.24-4.24M1 1l22 22"/>';
var EYE_ON = '<path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/>';

function togglePwd(inputId, btn) {
    var input = document.getElementById(inputId);
    var show = input.type === 'password';

    input.type = show ? 'text' : 'password';
    btn.querySelector('svg').innerHTML = show ? EYE_ON : EYE_OFF;
}
</script>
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
                    <span>Setting</span>
                </a>

                <a href="EditProfile.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="8" r="4"/>
                        <path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1z"/>
                    </svg>
                    Edit Profile
                </a>

                <a href="ChangePassword.aspx" class="side-link active">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="3" y="11" width="18" height="11" rx="2"/>
                        <path d="M7 11V7a5 5 0 0 1 10 0v4"/>
                    </svg>
                    Change Password
                </a>

                <a href="NotificationSetting.aspx" class="side-link">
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
        <div class="settings-content">
            <div class="settings-inner">

                <h2>Change Password</h2>
                <div class="subtitle">Update your security credentials to keep your account safe.</div>

                <asp:Label ID="PasswordMessage" runat="server" CssClass="message" Visible="false"
                    style="display:block; padding:12px 16px; border-radius:6px; margin-bottom:14px; font-size:13px; font-weight:600;" />

                <section class="password-card">

                    <div class="field">
                        <label>Current Password</label>
                        <div class="input-wrap">
                            <asp:TextBox ID="CurrentPassword" runat="server"
                                TextMode="Password" placeholder="Enter current password" />
                            <button type="button" class="eye-btn"
                                onclick="togglePwd('<%= CurrentPassword.ClientID %>', this)"
                                aria-label="Show or hide password">
                                <svg viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19M14.12 14.12a3 3 0 1 1-4.24-4.24M1 1l22 22"/>
                                </svg>
                            </button>
                        </div>
                    </div>

                    <div class="field">
                        <label>New Password</label>
                        <div class="input-wrap">
                            <asp:TextBox ID="NewPassword" runat="server"
                                TextMode="Password" placeholder="Enter new password" />
                            <button type="button" class="eye-btn"
                                onclick="togglePwd('<%= NewPassword.ClientID %>', this)"
                                aria-label="Show or hide password">
                                <svg viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19M14.12 14.12a3 3 0 1 1-4.24-4.24M1 1l22 22"/>
                                </svg>
                            </button>
                        </div>
                        <p class="hint">Password must be at least 8 characters and include a number and symbol.</p>
                    </div>

                    <div class="field">
                        <label>Confirm New Password</label>
                        <div class="input-wrap">
                            <asp:TextBox ID="ConfirmPassword" runat="server"
                                TextMode="Password" placeholder="Confirm new password" />
                            <button type="button" class="eye-btn"
                                onclick="togglePwd('<%= ConfirmPassword.ClientID %>', this)"
                                aria-label="Show or hide password">
                                <svg viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19M14.12 14.12a3 3 0 1 1-4.24-4.24M1 1l22 22"/>
                                </svg>
                            </button>
                        </div>
                    </div>

                    <asp:CompareValidator ID="PasswordCompare" runat="server"
                        ControlToCompare="NewPassword"
                        ControlToValidate="ConfirmPassword"
                        ErrorMessage="New password and confirmation do not match."
                        CssClass="error" Display="Dynamic" />

                    <asp:ValidationSummary ID="ValidationSummaryPwd" runat="server"
                        CssClass="error" HeaderText="Please fix the following:"
                        DisplayMode="BulletList" />

                    <asp:Button ID="UpdatePasswordButton" runat="server"
                        Text="Update Password" CssClass="btn-primary"
                        OnClick="UpdatePasswordButton_Click" />

                </section>

            </div>
        </div>

    </div>

</asp:Content>

