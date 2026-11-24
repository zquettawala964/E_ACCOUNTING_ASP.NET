<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="EditProfile.aspx.cs" Inherits="E_Accounting.CA.EditProfile" %>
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

        /* MAIN CONTENT - COMPACT LIKE CLIENT PAGE */
        .settings-content {
            flex: 1;
            min-width: 0;
            padding: 22px 24px 28px;
        }

        .settings-inner {
            max-width: 900px;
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

        /* PROFILE CARD */
        .profile-card,
        .info-card {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 14px 16px;
            color: #1F2A44;
        }

        .profile-card {
            display: flex;
            align-items: center;
            gap: 14px;
            margin-bottom: 14px;
        }

        .profile-photo {
            width: 64px;
            height: 64px;
            flex-shrink: 0;
            border-radius: 8px;
            background: #E3E9FA center / cover no-repeat;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .profile-photo svg {
            width: 30px;
            height: 30px;
        }

        .profile-title {
            font-size: 16px;
            font-weight: 700;
            color: #1F3B63;
        }

        .profile-hint {
            font-size: 10px;
            color: #6B7280;
            margin: 4px 0 0;
        }

        .profile-actions {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-top: 8px;
            align-items: center;
        }

        .profile-actions input[type="file"] {
            display: none;
        }

        /* INFORMATION CARDS */
        .info-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 14px;
            align-items: start;
        }

        .info-card h3 {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 16px;
            font-weight: 700;
            color: #1F3B63;
            margin: 0 0 12px;
            padding-bottom: 10px;
            border-bottom: 1px solid #EEF0F6;
        }

        .info-card h3 svg {
            width: 19px;
            height: 19px;
            flex-shrink: 0;
        }

        .field {
            display: grid;
            grid-template-columns: 105px minmax(0, 1fr);
            align-items: center;
            gap: 8px;
            margin-bottom: 11px;
        }

        .field label {
            font-size: 10px;
            font-weight: 700;
            letter-spacing: .3px;
            text-transform: uppercase;
            color: #6B7280;
        }

        .field input,
        .field textarea {
            width: 100%;
            min-width: 0;
            box-sizing: border-box;
            padding: 8px 10px;
            border: 1px solid #DDE0E8;
            border-radius: 6px;
            background: #EEF1FA;
            color: #1F2A44;
            font-size: 12px;
            font-family: inherit;
        }

        .field input:focus,
        .field textarea:focus {
            outline: none;
            border-color: #1F3B63;
            background: #FFFFFF;
        }

        .field textarea {
            resize: vertical;
        }

        /* BUTTONS */
        .page-actions {
            display: flex;
            justify-content: flex-end;
            gap: 8px;
            margin-top: 16px;
        }

        .btn {
            display: inline-block;
            border: 1px solid transparent;
            border-radius: 6px;
            padding: 9px 17px;
            cursor: pointer;
            font-size: 12px;
            font-weight: 700;
            font-family: inherit;
        }

        .btn-primary {
            background: #0F2A4A;
            color: #FFFFFF;
        }

        .btn-primary:hover {
            background: #1F3B63;
        }

        .btn-secondary {
            background: #E3E9FA;
            color: #1F3B63;
        }

        .btn-secondary:hover {
            background: #D5DDF5;
        }

        .btn-outline {
            background: #FFFFFF;
            color: #1F3B63;
            border-color: #DDE0E8;
        }

        .btn-outline:hover {
            background: #F7F9FF;
        }

        .btn-sm {
            padding: 7px 13px;
            font-size: 11px;
        }

        .status-message {
            display: block;
            margin-top: 10px;
            color: #187044;
            font-size: 12px;
        }

        .error {
            color: #C0172B;
            font-size: 11px;
        }

        @media (max-width: 900px) {
            .info-grid {
                grid-template-columns: 1fr;
            }
        }

        /* MOBILE - SIDEBAR REMAINS UNCHANGED */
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
            }

            .profile-card {
                gap: 10px;
                padding: 12px;
            }

            .profile-photo {
                width: 48px;
                height: 48px;
            }

            .profile-photo svg {
                width: 24px;
                height: 24px;
            }

            .profile-title {
                font-size: 14px;
            }

            .profile-hint {
                font-size: 9px;
            }

            .info-card {
                padding: 12px;
            }

            .info-card h3 {
                font-size: 14px;
            }

            .field {
                grid-template-columns: 1fr;
                gap: 4px;
                margin-bottom: 10px;
            }

            .field label {
                font-size: 10px;
            }

            .field input,
            .field textarea {
                font-size: 12px;
                padding: 8px;
            }

            .page-actions {
                flex-wrap: wrap;
            }
        }
    </style>

    <script>
function previewPhoto(input) {
    if (input && input.files && input.files[0]) {
        var reader = new FileReader();

        reader.onload = function (e) {
            var img = document.getElementById('imgLivePreview');
            var fallback = document.getElementById('previewFallback');
            if (img) {
                img.src = e.target.result;
                img.style.display = 'block';
            }
            if (fallback) {
                fallback.style.display = 'none';
            }
        };

        reader.readAsDataURL(input.files[0]);
    }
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

                <a href="EditProfile.aspx" class="side-link active">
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

                <h2>Edit Profile</h2>
                <div class="subtitle">Update your personal and account information below.</div>

                <asp:Label ID="MessageLabel" runat="server" CssClass="status-message" Visible="false"
                    style="display:block; padding:12px 16px; border-radius:6px; margin-bottom:14px; font-size:13px; font-weight:600;" />

                <div class="profile-card">
                    <div id="photoPreview" class="profile-photo" clientidmode="Static" runat="server" style="position:relative; overflow:hidden; border-radius:50%; width:64px; height:64px; display:flex; align-items:center; justify-content:center; background:#E5EEF6;">
                        <img id="imgLivePreview" clientidmode="Static" runat="server" src="" alt="Profile Photo" style="display:none; width:100%; height:100%; object-fit:cover; border-radius:50%; position:absolute; top:0; left:0;" />
                        <span id="previewFallback" clientidmode="Static" runat="server" style="display:flex; align-items:center; justify-content:center; width:100%; height:100%;">
                            <svg viewBox="0 0 24 24" fill="none" stroke="#1F3B63" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="width:30px; height:30px;">
                                <circle cx="12" cy="8" r="4"/>
                                <path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1z"/>
                            </svg>
                        </span>
                    </div>

                    <div>
                        <div class="profile-title">Profile Photo</div>
                        <p class="profile-hint">Recommended size: 400&times;400px. JPG or PNG.</p>

                        <div class="profile-actions">
                            <asp:FileUpload ID="ProfilePhotoUpload" runat="server" clientidmode="Static" onchange="previewPhoto(this)" />

                            <label for="ProfilePhotoUpload" class="btn btn-primary btn-sm" style="cursor:pointer;">
                                Upload New
                            </label>

                            <asp:Button ID="RemovePhotoButton" runat="server"
                                Text="Remove" CssClass="btn btn-outline btn-sm"
                                CausesValidation="false" OnClick="RemovePhotoButton_Click" />
                        </div>
                    </div>
                </div>

                <div class="info-grid">

                    <section class="info-card">
                        <h3>
                            <svg viewBox="0 0 24 24" fill="none" stroke="#1F3B63" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <circle cx="12" cy="8" r="4"/>
                                <path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1z"/>
                            </svg>
                            Personal Information
                        </h3>

                        <asp:ValidationSummary ID="ValidationSummary1" runat="server"
                            CssClass="error" HeaderText="Please fix the following:"
                            DisplayMode="BulletList" EnableClientScript="true" />

                        <div class="field">
                            <label>Full Name</label>
                            <asp:TextBox ID="FullName" runat="server" Text="CA Rajesh Kumar" />
                            <asp:RequiredFieldValidator ID="ReqFullName" runat="server"
                                ControlToValidate="FullName" ErrorMessage="Full name is required."
                                CssClass="error" Display="Dynamic" />
                        </div>

                        <div class="field">
                            <label>Email Address</label>
                            <asp:TextBox ID="EmailAddress" runat="server"
                                Text="rajesh.kumar@eaccounting.com" TextMode="Email" />
                            <asp:RequiredFieldValidator ID="ReqEmail" runat="server"
                                ControlToValidate="EmailAddress" ErrorMessage="Email is required."
                                CssClass="error" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="EmailRegex" runat="server"
                                ControlToValidate="EmailAddress"
                                ErrorMessage="Enter a valid email address."
                                CssClass="error" Display="Dynamic"
                                ValidationExpression="^\s*[^@\s]+@[^@\s]+\.[^@\s]+\s*$" />
                        </div>

                        <div class="field">
                            <label>Contact Number</label>
                            <asp:TextBox ID="ContactNumber" runat="server" Text="+91 98765 43210" />
                            <asp:RequiredFieldValidator ID="ReqContact" runat="server"
                                ControlToValidate="ContactNumber"
                                ErrorMessage="Contact number is required."
                                CssClass="error" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="PhoneRegex" runat="server"
                                ControlToValidate="ContactNumber"
                                ErrorMessage="Enter a valid phone number."
                                CssClass="error" Display="Dynamic"
                                ValidationExpression="^[0-9+()\-\\s]{7,20}$" />
                        </div>
                    </section>

                    <section class="info-card">
                        <h3>
                            <svg viewBox="0 0 24 24" fill="none" stroke="#1F3B63" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <rect x="2" y="7" width="20" height="14" rx="2"/>
                                <path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"/>
                            </svg>
                            Professional Details
                        </h3>

                        <div class="field">
                            <label>Membership No.</label>
                            <asp:TextBox ID="MembershipNumber" runat="server" Text="ICAI-123456" />
                        </div>

                        <div class="field">
                            <label>Firm Name</label>
                            <asp:TextBox ID="FirmName" runat="server" Text="Kumar &amp; Associates" />
                        </div>

                        <div class="field">
                            <label>Experience</label>
                            <asp:TextBox ID="Experience" runat="server" Text="12 Years" />
                        </div>

                        <div class="field">
                            <label>Specialization</label>
                            <asp:TextBox ID="Specialization" runat="server"
                                TextMode="MultiLine" Rows="2"
                                Text="Corporate Audit &amp; Taxation, GST Advisory" />
                        </div>

                        <div class="field">
                            <label>Office Address</label>
                            <asp:TextBox ID="OfficeAddress" runat="server"
                                TextMode="MultiLine" Rows="3"
                                Text="402, Business Square, MG Road, Mumbai - 400001" />
                        </div>
                    </section>

                </div>

                <div class="page-actions">
                    <asp:Button ID="CancelButton" runat="server" Text="Cancel"
                        CssClass="btn btn-secondary" CausesValidation="false"
                        OnClick="CancelButton_Click" />

                    <asp:Button ID="SaveButton" runat="server" Text="Save Changes"
                        CssClass="btn btn-primary" OnClick="SaveButton_Click" />
                </div>

            </div>
        </div>

    </div>
</asp:Content>

