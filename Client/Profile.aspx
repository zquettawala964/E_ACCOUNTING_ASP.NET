<%@ Page Title="Profile - Client" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="E_Accounting.Client.Profile" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">

    <style>
        .profile-layout {
            display: flex;
            width: 100%;
            min-height: 680px;
            background-color: #f8f7fd;
        }

        .profile-content {
            flex: 1;
            min-width: 0;
            padding: 26px 25px 24px;
        }

        .profile-content h1 {
            margin: 0 0 8px;
            color: #1d3b67;
            font-size: 28px;
            line-height: 1.3;
        }

        /* PROFILE BANNER */
        .profile-banner {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 18px;
            width: 100%;
            min-height: 100px;
            padding: 16px 20px;
            margin-bottom: 24px;
            background-color: #ffffff;
            border: 1px solid #d5d9e0;
            border-radius: 6px;
            box-shadow: 0 2px 5px rgba(0, 0, 0, 0.05);
        }

        .profile-banner-left {
            display: flex;
            align-items: center;
            gap: 18px;
        }

        .profile-photo {
            width: 72px;
            height: 72px;
            min-width: 72px;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            border: 2px solid #d5d9e0;
            border-radius: 8px;
            background-color: #e9edfa;
            color: #1d3b67;
            font-size: 24px;
            font-weight: bold;
            background-size: cover;
            background-position: center;
        }

        .profile-person h2 {
            margin: 0 0 4px;
            color: #1d3b67;
            font-size: 22px;
            line-height: 1.3;
            font-weight: 700;
        }

        .profile-person p {
            margin: 0;
            color: #555555;
            font-size: 13px;
            line-height: 1.5;
        }

        .btn-edit-profile-client {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            background: #1d3b67;
            color: #ffffff !important;
            padding: 9px 18px;
            border-radius: 6px;
            font-size: 13px;
            font-weight: 700;
            text-decoration: none;
            transition: background 0.2s;
        }

        .btn-edit-profile-client:hover {
            background: #0f2747;
        }

        /* PROFILE INFORMATION GRID */
        .profile-information-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 18px;
            align-items: stretch;
            max-width: 1250px;
            margin: 0 auto;
        }

        .profile-information-card {
            min-width: 0;
            overflow: hidden;
            background-color: #ffffff;
            border: 1px solid #d5d9e0;
            border-radius: 6px;
            box-shadow: 0 2px 5px rgba(0, 0, 0, 0.04);
        }

        .profile-card-heading {
            display: flex;
            align-items: center;
            gap: 8px;
            min-height: 44px;
            padding: 11px 18px;
            background-color: #e9edff;
            border-bottom: 1px solid #d5d9e0;
            color: #1d3b67;
            font-size: 16px;
            font-weight: bold;
        }

        .profile-card-body {
            padding: 16px 18px;
        }

        /* PROFILE FIELDS */
        .profile-field {
            margin-bottom: 12px;
        }

        .profile-field:last-child {
            margin-bottom: 0;
        }

        .profile-field label {
            display: block;
            margin-bottom: 5px;
            color: #6B7280;
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 0.3px;
            text-transform: uppercase;
        }

        .profile-field input {
            display: block;
            width: 100%;
            height: 38px;
            padding: 8px 12px;
            border: 1px solid #e0e2e9;
            border-radius: 4px;
            outline: none;
            background-color: #f8f7fd;
            color: #1F2A44;
            font-family: inherit;
            font-size: 13px;
            font-weight: 600;
            box-sizing: border-box;
        }

        @media (max-width: 768px) {
            .profile-information-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>

</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="profile-layout">

        <section class="profile-content">

            <h1>Profile</h1>

            <!-- PROFILE BANNER -->
            <div class="profile-banner">

                <div class="profile-banner-left">
                    <div class="profile-photo" id="clientProfilePhotoBox" runat="server">
                        <asp:Label ID="lblBannerInitials" runat="server" Text="CL" />
                    </div>

                    <div class="profile-person">
                        <h2>
                            <asp:Label ID="lblBannerFullName" runat="server" Text="Client User" />
                        </h2>
                        <p>
                            <asp:Label ID="lblBannerSubtitle" runat="server" Text="Valued Client Account" />
                        </p>
                    </div>
                </div>

                <div>
                    <a href="EditProfile.aspx" class="btn-edit-profile-client">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M12 20h9"></path>
                            <path d="M16.5 3.5a2.121 2.121 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z"></path>
                        </svg>
                        Edit Profile
                    </a>
                </div>

            </div>

            <!-- PROFILE INFORMATION GRID -->
            <div class="profile-information-grid">

                <!-- PERSONAL INFORMATION -->
                <div class="profile-information-card">

                    <div class="profile-card-heading">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1d3b67" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                            <circle cx="12" cy="7" r="4"></circle>
                        </svg>
                        <span>Personal Information</span>
                    </div>

                    <div class="profile-card-body">

                        <div class="profile-field">
                            <label>FULL NAME</label>
                            <asp:TextBox ID="txtPersonalName" runat="server" ReadOnly="true" />
                        </div>

                        <div class="profile-field">
                            <label>EMAIL ADDRESS</label>
                            <asp:TextBox ID="txtPersonalEmail" runat="server" ReadOnly="true" />
                        </div>

                        <div class="profile-field">
                            <label>PHONE</label>
                            <asp:TextBox ID="txtPersonalPhone" runat="server" ReadOnly="true" />
                        </div>

                        <div class="profile-field">
                            <label>ORGANIZATION / CONTACT</label>
                            <asp:TextBox ID="txtPersonalOrg" runat="server" ReadOnly="true" />
                        </div>

                    </div>

                </div>

                <!-- BUSINESS INFORMATION -->
                <div class="profile-information-card">

                    <div class="profile-card-heading">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1d3b67" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <rect x="2" y="7" width="20" height="14" rx="2"></rect>
                            <path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"></path>
                        </svg>
                        <span>Business Information</span>
                    </div>

                    <div class="profile-card-body">

                        <div class="profile-field">
                            <label>BUSINESS NAME</label>
                            <asp:TextBox ID="txtBusinessName" runat="server" ReadOnly="true" />
                        </div>

                        <div class="profile-field">
                            <label>REGISTRATION NUMBER / PAN</label>
                            <asp:TextBox ID="txtRegNumber" runat="server" ReadOnly="true" />
                        </div>

                        <div class="profile-field">
                            <label>INDUSTRY / TYPE</label>
                            <asp:TextBox ID="txtIndustry" runat="server" ReadOnly="true" />
                        </div>

                    </div>

                </div>

                <!-- TAX INFORMATION -->
                <div class="profile-information-card">

                    <div class="profile-card-heading">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1d3b67" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path>
                            <polyline points="14 2 14 8 20 8"></polyline>
                            <line x1="16" y1="13" x2="8" y2="13"></line>
                            <line x1="16" y1="17" x2="8" y2="17"></line>
                        </svg>
                        <span>Tax Information</span>
                    </div>

                    <div class="profile-card-body">

                        <div class="profile-field">
                            <label>TAX ID / GSTIN</label>
                            <asp:TextBox ID="txtGstin" runat="server" ReadOnly="true" />
                        </div>

                        <div class="profile-field">
                            <label>FILING STATUS</label>
                            <asp:TextBox ID="txtFilingStatus" runat="server" ReadOnly="true" />
                        </div>

                        <div class="profile-field">
                            <label>NEXT DEADLINE</label>
                            <asp:TextBox ID="txtNextDeadline" runat="server" ReadOnly="true" />
                        </div>

                    </div>

                </div>

                <!-- BANK DETAILS -->
                <div class="profile-information-card">

                    <div class="profile-card-heading">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1d3b67" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <rect x="2" y="5" width="20" height="14" rx="2"></rect>
                            <line x1="2" y1="10" x2="22" y2="10"></line>
                        </svg>
                        <span>Bank Details</span>
                    </div>

                    <div class="profile-card-body">

                        <div class="profile-field">
                            <label>ACCOUNT HOLDER NAME</label>
                            <asp:TextBox ID="txtAccountHolder" runat="server" ReadOnly="true" />
                        </div>

                        <div class="profile-field">
                            <label>BANK NAME</label>
                            <asp:TextBox ID="txtBankName" runat="server" ReadOnly="true" />
                        </div>

                        <div class="profile-field">
                            <label>ACCOUNT NUMBER</label>
                            <asp:TextBox ID="txtAccountNumber" runat="server" ReadOnly="true" />
                        </div>

                        <div class="profile-field">
                            <label>IFSC / SWIFT CODE</label>
                            <asp:TextBox ID="txtIfscCode" runat="server" ReadOnly="true" />
                        </div>

                    </div>

                </div>

            </div>

        </section>

    </div>

</asp:Content>
