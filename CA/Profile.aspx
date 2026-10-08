<%@ Page Title="Profile - CA" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="E_Accounting.CA.Profile" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <style>
        * {
            box-sizing: border-box;
        }

        .profile-page {
            width: 100%;
            max-width: 100%;
            min-height: calc(100vh - 185px);
            padding: 12px 14px 20px;
            font-family: Arial, Helvetica, sans-serif;
            color: #1F3B63;
            overflow-x: hidden;
        }

        .page-title {
            font-size: 25px;
            line-height: 1.2;
            font-weight: 700;
            color: #123B65;
            margin: 0 0 12px;
        }

        .profile-container {
            width: 100%;
            max-width: 100%;
            min-width: 0;
            margin: 0;
        }

        /* PROFILE HEADER */
        .profile-banner {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 14px;
            width: 100%;
            min-width: 0;
            background: #FFFFFF;
            border: 1px solid #D8DCE3;
            border-radius: 5px;
            padding: 14px 18px;
            margin-bottom: 14px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.04);
        }

        .profile-banner-left {
            display: flex;
            align-items: center;
            gap: 14px;
            min-width: 0;
        }

        .profile-photo {
            width: 58px;
            height: 58px;
            flex-shrink: 0;
            border-radius: 6px;
            background: #E8EDF5;
            color: #123B65;
            display: flex;
            justify-content: center;
            align-items: center;
            font-size: 20px;
            font-weight: 700;
            background-size: cover;
            background-position: center;
            overflow: hidden;
        }

        .profile-heading {
            min-width: 0;
        }

        .profile-name {
            font-size: 19px;
            font-weight: 700;
            color: #172B43;
            margin: 0 0 4px;
            overflow-wrap: anywhere;
        }

        .profile-role {
            font-size: 13px;
            color: #5F6672;
            margin: 0 0 6px;
        }

        .profile-tag {
            display: inline-block;
            font-size: 10px;
            font-weight: 700;
            padding: 4px 8px;
            margin: 0 4px 2px 0;
            background: #EEF3FC;
            color: #123B65;
            border-radius: 3px;
        }

        .btn-edit-profile {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            background: #1F3B63;
            color: #FFFFFF !important;
            padding: 8px 16px;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 700;
            text-decoration: none;
            transition: background 0.2s;
        }

        .btn-edit-profile:hover {
            background: #0B2545;
        }

        /* DETAILS GRID */
        .profile-details-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 14px;
            width: 100%;
            min-width: 0;
            align-items: start;
        }

        /* PANELS */
        .profile-panel {
            width: 100%;
            min-width: 0;
            background: #FFFFFF;
            border: 1px solid #D8DCE3;
            border-radius: 5px;
            overflow: hidden;
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
        }

        .profile-panel-title {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 11px 14px;
            margin: 0;
            background: #EEF2FC;
            border-bottom: 1px solid #D8DCE3;
            font-size: 15px;
            font-weight: 700;
            color: #123B65;
            overflow-wrap: anywhere;
        }

        .profile-panel-title svg {
            width: 18px;
            height: 18px;
            flex-shrink: 0;
            display: block;
            fill: none;
            stroke: currentColor;
            stroke-width: 2;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        /* INFORMATION FIELDS */
        .profile-field {
            display: grid;
            grid-template-columns: minmax(0, 32%) minmax(0, 1fr);
            gap: 10px;
            align-items: center;
            padding: 10px 14px;
            width: 100%;
            min-width: 0;
            border-bottom: 1px solid #F0F2F6;
        }

        .profile-field:last-child {
            border-bottom: none;
        }

        .profile-label {
            min-width: 0;
            font-size: 11px;
            line-height: 1.4;
            font-weight: 700;
            text-transform: uppercase;
            color: #555D68;
            letter-spacing: 0.3px;
            overflow-wrap: anywhere;
        }

        .profile-value {
            width: 100%;
            min-width: 0;
            padding: 8px 10px;
            background: #F4F5FC;
            border: 1px solid #E0E3EF;
            border-radius: 4px;
            font-size: 13px;
            line-height: 1.5;
            color: #30394A;
            overflow-wrap: anywhere;
        }

        @media (max-width: 768px) {
            .profile-details-grid {
                grid-template-columns: 1fr;
            }

            .profile-field {
                grid-template-columns: 1fr;
                gap: 4px;
            }
        }
    </style>

    <div class="profile-page">

        <h1 class="page-title">Profile</h1>

        <div class="profile-container">

            <!-- PROFILE HEADER -->
            <div class="profile-banner">

                <div class="profile-banner-left">
                    <div class="profile-photo" id="caProfilePhotoBox" runat="server">
                        <asp:Literal ID="litPhotoInitials" runat="server">CA</asp:Literal>
                    </div>

                    <div class="profile-heading">
                        <h2 class="profile-name">
                            <asp:Label ID="lblProfileName" runat="server" Text="Chartered Accountant" />
                        </h2>

                        <p class="profile-role">
                            <asp:Label ID="lblProfileRole" runat="server" Text="Senior Chartered Accountant" />
                        </p>

                        <asp:Literal ID="litProfileTags" runat="server">
                            <span class="profile-tag">CA</span>
                            <span class="profile-tag">ICAI</span>
                        </asp:Literal>
                    </div>
                </div>

                <div>
                    <a href="EditProfile.aspx" class="btn-edit-profile">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M12 20h9"></path>
                            <path d="M16.5 3.5a2.121 2.121 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z"></path>
                        </svg>
                        Edit Profile
                    </a>
                </div>

            </div>

            <!-- PROFILE DETAILS -->
            <div class="profile-details-grid">

                <!-- PERSONAL INFORMATION -->
                <section class="profile-panel">

                    <h3 class="profile-panel-title">
                        <svg viewBox="0 0 24 24">
                            <path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"/>
                            <circle cx="12" cy="7" r="4"/>
                        </svg>
                        Personal Information
                    </h3>

                    <div class="profile-field">
                        <span class="profile-label">Full Name</span>
                        <div class="profile-value">
                            <asp:Label ID="lblFullName" runat="server" />
                        </div>
                    </div>

                    <div class="profile-field">
                        <span class="profile-label">Email Address</span>
                        <div class="profile-value">
                            <asp:Label ID="lblEmail" runat="server" />
                        </div>
                    </div>

                    <div class="profile-field">
                        <span class="profile-label">Contact Number</span>
                        <div class="profile-value">
                            <asp:Label ID="lblPhone" runat="server" />
                        </div>
                    </div>

                </section>

                <!-- PROFESSIONAL DETAILS -->
                <section class="profile-panel">

                    <h3 class="profile-panel-title">
                        <svg viewBox="0 0 24 24">
                            <rect x="2" y="7" width="20" height="14" rx="2"/>
                            <path d="M16 7V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v2"/>
                            <path d="M2 13h20"/>
                            <path d="M12 12v2"/>
                        </svg>
                        Professional Details
                    </h3>

                    <div class="profile-field">
                        <span class="profile-label">Membership No.</span>
                        <div class="profile-value">
                            <asp:Label ID="lblMembershipNo" runat="server" />
                        </div>
                    </div>

                    <div class="profile-field">
                        <span class="profile-label">Firm Name</span>
                        <div class="profile-value">
                            <asp:Label ID="lblFirmName" runat="server" />
                        </div>
                    </div>

                    <div class="profile-field">
                        <span class="profile-label">Experience</span>
                        <div class="profile-value">
                            <asp:Label ID="lblExperience" runat="server" />
                        </div>
                    </div>

                    <div class="profile-field">
                        <span class="profile-label">Specialization</span>
                        <div class="profile-value">
                            <asp:Label ID="lblSpecialization" runat="server" />
                        </div>
                    </div>

                    <div class="profile-field">
                        <span class="profile-label">Office Address</span>
                        <div class="profile-value">
                            <asp:Label ID="lblOfficeAddress" runat="server" />
                        </div>
                    </div>

                </section>

            </div>

        </div>

    </div>

</asp:Content>
