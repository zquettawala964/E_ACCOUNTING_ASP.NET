<%@ Page Title="" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="Settings.aspx.cs" Inherits="E_Accounting.Client.Settings" %>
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

    <a class="settings-link" href="ChangePassword.aspx">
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

    <a class="settings-link" href="Logout.aspx">
        <svg viewBox="0 0 24 24" aria-hidden="true">
            <path d="M10 4H5v16h5 M14 8l5 4-5 4 M8 12h11"
                  fill="none" stroke="currentColor" stroke-width="1.8"
                  stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
        Sign Out
    </a>

</aside>

<main class="settings-main"><h1 class="settings-title">Edit Profile</h1><p class="settings-description">Update your personal and account information below.</p>
<section class="settings-card"><div style="display:flex;align-items:center;gap:10px"><div id="settingsAvatar" style="width:42px;height:42px;display:flex;align-items:center;justify-content:center;background:#e9edff;border:1px solid #d9dce5;border-radius:3px;font-weight:bold">AM</div><div><div class="settings-card-title">Profile Photo</div><p class="settings-small">Recommended: 400×400px, JPG or PNG.</p><input class="settings-input" type="file" accept="image/png,image/jpeg" /></div></div></section>
<form onsubmit="saveProfile(event)"><div class="settings-four-grid">
<section class="settings-card"><h3 class="settings-card-title">Personal Information</h3><label class="settings-form-label">Full Name</label><input class="settings-input" name="fullName" value="Arjun Mehta"/><label class="settings-form-label">Email Address</label><input class="settings-input" type="email" name="email" value="arjun.mehta@example.com"/><label class="settings-form-label">Phone</label><input class="settings-input" name="phone" value="+1 (555) 012-3456"/><label class="settings-form-label">Company</label><input class="settings-input" name="company" value="Nexa Corp"/></section>
<section class="settings-card"><h3 class="settings-card-title">Business Information</h3><label class="settings-form-label">Business Name</label><input class="settings-input" value="Global Corp Solutions Inc."/><label class="settings-form-label">GST Registration Number</label><input class="settings-input" value="9876543210XX-01"/><label class="settings-form-label">Industry</label><input class="settings-input" value="Management Consulting"/></section>
<section class="settings-card"><h3 class="settings-card-title">Tax Information</h3><label class="settings-form-label">Tax ID / GSTIN</label><input class="settings-input" value="GSTIN-992384-XX"/><label class="settings-form-label">Filing Status</label><input class="settings-input" value="Under Review / Pending"/><label class="settings-form-label">Next Deadline</label><input class="settings-input" type="date" value="2026-12-15"/></section>
<section class="settings-card"><h3 class="settings-card-title">Bank Details</h3><label class="settings-form-label">Account Holder Name</label><input class="settings-input" value="Jamerson Commercial Holdings Ltd"/><label class="settings-form-label">Bank Name</label><input class="settings-input" value="Federal Reserve Bank of Commerce"/><label class="settings-form-label">Account Number</label><input class="settings-input" type="password" value="1234567891"/><label class="settings-form-label">IFSC / SWIFT Code</label><input class="settings-input" value="FRBC0001024"/></section>
</div><div class="settings-button-row"><button class="settings-button secondary" type="reset">Cancel</button><button class="settings-button" type="submit">Save Changes</button></div><p id="profileMessage" class="settings-message" aria-live="polite"></p></form></main></div>
<script>
function saveProfile(event) { event.preventDefault(); document.getElementById("profileMessage").textContent = "Demo only: connect your profile update to the server to save changes."; }
</script>

</asp:Content>




