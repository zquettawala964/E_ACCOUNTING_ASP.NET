<%@ Page Title="" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="ChangePassword.aspx.cs" Inherits="E_Accounting.Client.ChangePassword" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<div class="settings-workspace">
<aside class="settings-sidebar">

    <a class="settings-back" href="Home.aspx">
        <svg viewBox="0 0 24 24" aria-hidden="true">
            <path d="M19 12H5 M12 19l-7-7 7-7"
                  fill="none" stroke="currentColor"
                  stroke-width="2" stroke-linecap="round"
                  stroke-linejoin="round"/>
        </svg>
        SETTING
    </a>

    <a class="settings-link" href="EditProfile.aspx">
        <svg viewBox="0 0 24 24" aria-hidden="true">
            <circle cx="12" cy="8" r="3.5"
                    fill="none" stroke="currentColor" stroke-width="1.8"/>
            <path d="M5 20v-2a7 7 0 0 1 14 0v2z"
                  fill="none" stroke="currentColor" stroke-width="1.8"
                  stroke-linejoin="round"/>
        </svg>
        Edit Profile
    </a>

    <a class="settings-link active" href="ChangePassword.aspx">
        <svg viewBox="0 0 24 24" aria-hidden="true">
            <rect x="5" y="10" width="14" height="11" rx="1.5"
                  fill="none" stroke="currentColor" stroke-width="1.8"/>
            <path d="M8 10V7a4 4 0 0 1 8 0v3 M12 14v3"
                  fill="none" stroke="currentColor" stroke-width="1.8"
                  stroke-linecap="round"/>
        </svg>
        Change Password
    </a>

    <a class="settings-link" href="NotificationSetting.aspx">
        <svg viewBox="0 0 24 24" aria-hidden="true">
            <path d="M18 9a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9 M10 21h4"
                  fill="none" stroke="currentColor" stroke-width="1.8"
                  stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
        Notification
    </a>

    <a class="settings-link" href="FAQ.aspx">
        <svg viewBox="0 0 24 24" aria-hidden="true">
            <circle cx="12" cy="12" r="9"
                    fill="none" stroke="currentColor" stroke-width="1.8"/>
            <path d="M9 9a3 3 0 1 1 4.8 2.4c-1.2.8-1.8 1.3-1.8 2.6 M12 17h.01"
                  fill="none" stroke="currentColor" stroke-width="1.8"
                  stroke-linecap="round"/>
        </svg>
        Help &amp; Support
    </a>

    <a class="settings-link" href="Login.aspx">
        <svg viewBox="0 0 24 24" aria-hidden="true">
            <path d="M10 4H5v16h5 M14 8l5 4-5 4 M8 12h11"
                  fill="none" stroke="currentColor" stroke-width="1.8"
                  stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
        Sign Out
    </a>

</aside>

<main class="settings-main">
    <h1 class="settings-title">Change Password</h1>
    <p class="settings-description">Update your security credentials to keep your account safe.</p>

    <asp:Label ID="lblPasswordMessage" runat="server" Visible="false"
        style="display:block; padding:10px 14px; border-radius:4px; font-size:12px; margin-bottom:14px; line-height:1.4;" />

    <section class="settings-card" style="max-width: 520px;">
        <div style="margin-bottom:14px;">
            <label class="settings-form-label" for="<%= txtCurrentPassword.ClientID %>">Current Password</label>
            <asp:TextBox ID="txtCurrentPassword" runat="server" TextMode="Password"
                CssClass="settings-input" placeholder="Enter current password" />
            <asp:RequiredFieldValidator ID="rfvCurrent" runat="server" ControlToValidate="txtCurrentPassword"
                ErrorMessage="Current password is required." Display="Dynamic" ForeColor="#B42318" Font-Size="11px" ValidationGroup="ChangePwdGroup" />
        </div>

        <div style="margin-bottom:14px;">
            <label class="settings-form-label" for="<%= txtNewPassword.ClientID %>">New Password</label>
            <asp:TextBox ID="txtNewPassword" runat="server" TextMode="Password"
                CssClass="settings-input" placeholder="Enter new password (min. 8 characters)" />
            <asp:RequiredFieldValidator ID="rfvNew" runat="server" ControlToValidate="txtNewPassword"
                ErrorMessage="New password is required." Display="Dynamic" ForeColor="#B42318" Font-Size="11px" ValidationGroup="ChangePwdGroup" />
            <p class="settings-small" style="font-size:11px; color:#6B7280; margin-top:4px;">Password must be at least 8 characters long.</p>
        </div>

        <div style="margin-bottom:14px;">
            <label class="settings-form-label" for="<%= txtConfirmPassword.ClientID %>">Confirm New Password</label>
            <asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password"
                CssClass="settings-input" placeholder="Confirm new password" />
            <asp:RequiredFieldValidator ID="rfvConfirm" runat="server" ControlToValidate="txtConfirmPassword"
                ErrorMessage="Please confirm your new password." Display="Dynamic" ForeColor="#B42318" Font-Size="11px" ValidationGroup="ChangePwdGroup" />
            <asp:CompareValidator ID="cvPasswords" runat="server" ControlToValidate="txtConfirmPassword"
                ControlToCompare="txtNewPassword" ErrorMessage="The new password and confirmation do not match."
                Display="Dynamic" ForeColor="#B42318" Font-Size="11px" ValidationGroup="ChangePwdGroup" />
        </div>

        <asp:Button ID="btnUpdatePassword" runat="server" Text="Update Password"
            CssClass="settings-button primary" style="width:100%;margin-top:14px;padding:10px 14px;font-size:12px;"
            ValidationGroup="ChangePwdGroup" OnClick="btnUpdatePassword_Click" />
    </section>
</main>
</div>
</asp:Content>

