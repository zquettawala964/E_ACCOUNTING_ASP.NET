<%@ Page Title="Edit Profile - Client" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="EditProfile.aspx.cs" Inherits="E_Accounting.Client.EditProfile" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .settings-workspace {
            display: flex;
            align-items: stretch;
            min-height: calc(100vh - 85px);
            background: #F7F6FD;
        }
        .settings-sidebar {
            width: 260px;
            min-width: 260px;
            flex: 0 0 260px;
            background: #FFFFFF;
            border-right: 1px solid #DDE0E8;
            padding: 24px 18px;
            box-sizing: border-box;
        }
        .settings-back {
            display: flex;
            align-items: center;
            gap: 10px;
            text-decoration: none;
            color: #111111;
            font-size: 18px;
            font-weight: 700;
            text-transform: uppercase;
            line-height: 1.3;
            margin-bottom: 24px;
        }
        .settings-back svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }
        .settings-link {
            display: flex;
            align-items: center;
            gap: 10px;
            text-decoration: none;
            color: #1A1A1A;
            font-size: 14px;
            font-weight: 700;
            padding: 10px 12px;
            margin-bottom: 12px;
            border-radius: 6px;
            transition: all 0.2s;
        }
        .settings-link svg {
            width: 18px;
            height: 18px;
            flex-shrink: 0;
        }
        .settings-link:hover, .settings-link.active {
            background: #EEF1FA;
            color: #1F3B63;
        }
        .settings-main {
            flex: 1;
            min-width: 0;
            padding: 24px 28px;
            box-sizing: border-box;
        }
        .settings-title {
            color: #1F3B63;
            font-size: 26px;
            font-weight: 700;
            margin: 0 0 4px;
        }
        .settings-description {
            font-size: 13px;
            color: #6B7280;
            margin: 0 0 18px;
        }
        .settings-card {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 6px;
            padding: 16px 18px;
            margin-bottom: 16px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
        }
        .settings-card-title {
            font-size: 15px;
            font-weight: 700;
            color: #1F3B63;
            margin: 0 0 12px;
            padding-bottom: 8px;
            border-bottom: 1px solid #EEF0F6;
        }
        .settings-small {
            font-size: 11px;
            color: #6B7280;
            margin: 2px 0 8px;
        }
        .settings-form-label {
            display: block;
            font-size: 11px;
            font-weight: 700;
            color: #4B5563;
            text-transform: uppercase;
            letter-spacing: 0.3px;
            margin-top: 10px;
            margin-bottom: 4px;
        }
        .settings-input, .settings-select {
            display: block;
            width: 100%;
            height: 38px;
            padding: 7px 11px;
            border: 1px solid #CBD5E1;
            border-radius: 4px;
            font-size: 13px;
            font-family: inherit;
            color: #1F2A44;
            background: #FAFAFF;
            box-sizing: border-box;
        }
        .settings-input:focus, .settings-select:focus {
            outline: none;
            border-color: #1F3B63;
            background: #FFFFFF;
            box-shadow: 0 0 0 2px #EEF2F8;
        }
        .settings-four-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 16px;
        }
        .settings-button-row {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
            margin-top: 20px;
        }
        .settings-button {
            padding: 9px 20px;
            border-radius: 5px;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            border: 1px solid transparent;
            font-family: inherit;
        }
        .settings-button.primary {
            background: #1F3B63;
            color: #FFFFFF;
        }
        .settings-button.primary:hover {
            background: #0B2545;
        }
        .settings-button.secondary {
            background: #E5E7EB;
            color: #374151;
            border-color: #D1D5DB;
        }
        .settings-button.secondary:hover {
            background: #D1D5DB;
        }
        .status-msg {
            display: block;
            margin-bottom: 14px;
            padding: 10px 14px;
            border-radius: 5px;
            font-size: 12px;
            font-weight: 700;
        }
        @media (max-width: 768px) {
            .settings-workspace {
                flex-direction: column;
            }
            .settings-sidebar {
                width: 100%;
                border-right: none;
                border-bottom: 1px solid #DDE0E8;
            }
            .settings-four-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="settings-workspace">

        <!-- SIDEBAR -->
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

            <a class="settings-link active" href="EditProfile.aspx">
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

        <!-- MAIN CONTENT -->
        <main class="settings-main">

            <h1 class="settings-title">Edit Profile</h1>
            <p class="settings-description">Update your personal, business, and financial account information below.</p>

            <asp:Label ID="lblProfileMessage" runat="server" Visible="false" CssClass="status-msg" />

            <!-- PROFILE PHOTO BANNER -->
            <section class="settings-card">
                <div style="display:flex;align-items:center;gap:18px;flex-wrap:wrap;">
                    <div id="profilePhotoPreview" clientidmode="Static" runat="server" style="position:relative; width:64px; height:64px; display:flex; align-items:center; justify-content:center; background:#e9edff; border:1px solid #d9dce5; border-radius:50%; font-weight:bold; color:#1F3B63; font-size:22px; overflow:hidden; flex-shrink:0;">
                        <img id="imgClientLivePreview" clientidmode="Static" runat="server" src="" alt="Profile Photo" style="display:none; width:100%; height:100%; object-fit:cover; border-radius:50%; position:absolute; top:0; left:0;" />
                        <span id="clientPreviewFallback" clientidmode="Static" runat="server" style="display:flex; align-items:center; justify-content:center; width:100%; height:100%;">
                            <asp:Label ID="lblAvatarInitials" runat="server" Text="CL" />
                        </span>
                    </div>
                    <div style="flex:1;min-width:220px;">
                        <div class="settings-card-title" style="margin-bottom:2px;border:none;padding:0;font-size:16px;">
                            <asp:Label ID="lblDisplayName" runat="server" Text="Client Account" />
                        </div>
                        <p class="settings-small" style="margin-bottom:8px;">
                            <asp:Label ID="lblDisplaySub" runat="server" Text="Valued Client Profile" />
                        </p>
                        <div style="display:flex;align-items:center;gap:8px;">
                            <asp:FileUpload ID="ClientPhotoUpload" runat="server" clientidmode="Static" style="display:none;" onchange="previewClientPhoto(this)" />
                            <label for="ClientPhotoUpload" class="settings-button secondary" style="cursor:pointer;margin:0;padding:6px 12px;font-size:11px;">
                                Upload New Photo
                            </label>
                            <asp:Button ID="btnRemovePhoto" runat="server" Text="Remove" CssClass="settings-button secondary"
                                style="margin:0;padding:6px 12px;font-size:11px;background:#FFF0F0;color:#B42318;border-color:#FECDCA;"
                                CausesValidation="false" OnClick="btnRemovePhoto_Click" />
                        </div>
                    </div>
                </div>
            </section>

            <div class="settings-four-grid">

                <!-- PERSONAL INFORMATION -->
                <section class="settings-card">
                    <h3 class="settings-card-title">Personal Information</h3>

                    <label class="settings-form-label">Full Name</label>
                    <asp:TextBox ID="txtFullName" runat="server" CssClass="settings-input" />
                    <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtFullName"
                        ErrorMessage="Full name is required." Display="Dynamic" ForeColor="#B42318" Font-Size="11px" ValidationGroup="EditProfileGroup" />

                    <label class="settings-form-label">Email Address</label>
                    <asp:TextBox ID="txtEmailAddress" runat="server" CssClass="settings-input" />
                    <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmailAddress"
                        ErrorMessage="Email is required." Display="Dynamic" ForeColor="#B42318" Font-Size="11px" ValidationGroup="EditProfileGroup" />
                    <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmailAddress"
                        ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" ErrorMessage="Enter a valid email address."
                        Display="Dynamic" ForeColor="#B42318" Font-Size="11px" ValidationGroup="EditProfileGroup" />

                    <label class="settings-form-label">Phone Number</label>
                    <asp:TextBox ID="txtPhoneNumber" runat="server" CssClass="settings-input" />

                    <label class="settings-form-label">Organization / Contact Person</label>
                    <asp:TextBox ID="txtOrganization" runat="server" CssClass="settings-input" />
                </section>

                <!-- BUSINESS INFORMATION -->
                <section class="settings-card">
                    <h3 class="settings-card-title">Business Information</h3>

                    <label class="settings-form-label">Business Name</label>
                    <asp:TextBox ID="txtBusinessName" runat="server" CssClass="settings-input" />

                    <label class="settings-form-label">PAN Number</label>
                    <asp:TextBox ID="txtPanNumber" runat="server" CssClass="settings-input" />

                    <label class="settings-form-label">Industry / Business Type</label>
                    <asp:TextBox ID="txtIndustry" runat="server" CssClass="settings-input" />

                    <label class="settings-form-label">Registered City &amp; State</label>
                    <asp:TextBox ID="txtCityState" runat="server" CssClass="settings-input" />
                </section>

                <!-- TAX INFORMATION -->
                <section class="settings-card">
                    <h3 class="settings-card-title">Tax Information</h3>

                    <label class="settings-form-label">Tax ID / GSTIN</label>
                    <asp:TextBox ID="txtGstin" runat="server" CssClass="settings-input" />

                    <label class="settings-form-label">Filing Status</label>
                    <asp:DropDownList ID="ddlFilingStatus" runat="server" CssClass="settings-select">
                        <asp:ListItem>Active / In Compliance</asp:ListItem>
                        <asp:ListItem>Under Review / Pending</asp:ListItem>
                        <asp:ListItem>Quarterly Advance Tax</asp:ListItem>
                        <asp:ListItem>Annual Return Filed</asp:ListItem>
                    </asp:DropDownList>

                    <label class="settings-form-label">Next Deadline</label>
                    <asp:TextBox ID="txtNextDeadline" runat="server" TextMode="Date" CssClass="settings-input" />
                </section>

                <!-- BANK DETAILS -->
                <section class="settings-card">
                    <h3 class="settings-card-title">Bank Details</h3>

                    <label class="settings-form-label">Account Holder Name</label>
                    <asp:TextBox ID="txtAccountHolder" runat="server" CssClass="settings-input" />

                    <label class="settings-form-label">Bank Name</label>
                    <asp:TextBox ID="txtBankName" runat="server" CssClass="settings-input" />

                    <label class="settings-form-label">Account Number</label>
                    <asp:TextBox ID="txtAccountNumber" runat="server" CssClass="settings-input" />

                    <label class="settings-form-label">IFSC / SWIFT Code</label>
                    <asp:TextBox ID="txtIfscCode" runat="server" CssClass="settings-input" />
                </section>

            </div>

            <div class="settings-button-row">
                <asp:Button ID="btnCancel" runat="server" Text="Cancel" CssClass="settings-button secondary"
                    CausesValidation="false" OnClick="btnCancel_Click" />

                <asp:Button ID="btnSaveChanges" runat="server" Text="Save Changes" CssClass="settings-button primary"
                    ValidationGroup="EditProfileGroup" OnClick="btnSaveChanges_Click" />
            </div>

        </main>

    </div>

    <script>
    function previewClientPhoto(input) {
        if (input && input.files && input.files[0]) {
            var reader = new FileReader();
            reader.onload = function (e) {
                var img = document.getElementById('imgClientLivePreview');
                var fallback = document.getElementById('clientPreviewFallback');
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
