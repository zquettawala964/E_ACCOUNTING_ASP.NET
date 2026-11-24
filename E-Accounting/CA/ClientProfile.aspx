<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="ClientProfile.aspx.cs" Inherits="E_Accounting.CA.ClientProfile" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <style>
        * {
            box-sizing: border-box;
        }

        html {
            scroll-behavior: smooth;
        }

        /* LAYOUT (SAME AS CONTACT US) */
        .settings-layout {
            display: flex;
            align-items: stretch;
            background: #F7F6FD;
            margin: -25px -20px -60px -20px;
            min-height: calc(100vh - 85px);
            font-family: Arial, sans-serif;
        }

        /* SIDEBAR - SAME SIZE AS CONTACT US */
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

        /* MAIN CONTENT */
        .settings-content {
            flex: 1;
            min-width: 0;
            padding: 22px 24px 28px;
            box-sizing: border-box;
        }

        .settings-inner {
            width: 100%;
            max-width: none;
            box-sizing: border-box;
            align-self: stretch;
        }

        /* PAGE TITLE */
        .profile-page-title {
            color: #1F3B63;
            font-size: 28px;
            margin: 0 0 14px;
            font-weight: 700;
        }

        /* BUSINESS BANNER */
        .business-banner {
            display: flex;
            align-items: center;
            gap: 12px;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 7px;
            padding: 12px;
            margin-bottom: 12px;
            min-width: 0;
        }

        .business-photo {
            width: 58px;
            height: 58px;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
            background: #E9EEF8;
            color: #1F3B63;
            border-radius: 6px;
            font-size: 28px;
        }

        .business-photo svg {
            width: 30px;
            height: 30px;
            display: block;
            fill: none;
            stroke: currentColor;
            stroke-width: 1.8;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        .business-banner h2 {
            font-size: 17px;
            color: #1F3B63;
            margin: 0 0 4px;
            overflow-wrap: anywhere;
        }

        .business-banner p {
            font-size: 11px;
            color: #737987;
            margin: 0 0 6px;
        }

        .profile-tag {
            display: inline-block;
            padding: 4px 6px;
            background: #EDF2FF;
            color: #1F3B63;
            font-size: 10px;
            margin: 2px 4px 0 0;
            border-radius: 4px;
        }

        /* DETAILS GRID */
        .details-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 12px;
            width: 100%;
            min-width: 0;
        }

        .details-panel {
            min-width: 0;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 7px;
            overflow: hidden;
        }

        .details-heading {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 10px 12px;
            background: #DCE8FF;
            color: #1F3B63;
            font-size: 12px;
            font-weight: bold;
        }

        .details-heading svg {
            width: 16px;
            height: 16px;
            flex-shrink: 0;
            display: block;
            fill: none;
            stroke: currentColor;
            stroke-width: 2;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        .details-row {
            padding: 8px 10px;
            min-width: 0;
        }

        .details-label {
            display: block;
            font-size: 10px;
            text-transform: uppercase;
            color: #707785;
            margin-bottom: 4px;
            font-weight: 600;
        }

        .details-value {
            display: block;
            background: #F3F3FC;
            border: 1px solid #E1E3F0;
            padding: 7px 8px;
            font-size: 12px;
            line-height: 1.4;
            color: #30394A;
            overflow-wrap: anywhere;
            border-radius: 4px;
        }

        /* TABLET */
        @media (max-width: 900px) {
            .details-grid {
                grid-template-columns: 1fr;
            }
        }

        /* MOBILE - SIDEBAR SIZE REMAINS UNCHANGED */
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

            .profile-page-title {
                font-size: 23px;
            }

            .business-banner {
                gap: 10px;
                padding: 10px;
            }

            .business-photo {
                width: 48px;
                height: 48px;
                font-size: 24px;
            }

            .business-photo svg {
                width: 26px;
                height: 26px;
            }

            .business-banner h2 {
                font-size: 15px;
            }

            .details-grid {
                gap: 10px;
            }
        }
    </style>

    <div class="settings-layout">

        <!-- SIDEBAR -->
        <aside class="settings-sidebar">
            <div class="settings-sidebar-inner">

                <a href="Clients.aspx" class="sidebar-back" title="Back to Clients">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    <span>
                        <asp:Literal ID="litSideName" runat="server" Text="ARAVIND ENTERPRISE" />
                    </span>
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <main class="settings-content">
            <div class="settings-inner">

                <h1 class="profile-page-title">
                    <asp:Literal ID="litProfileTitle" runat="server" />
                </h1>

                <div class="business-banner">

                    <div class="business-photo">
                        <asp:Literal ID="litBusinessPhotoIcon" runat="server" />
                    </div>

                    <div style="min-width:0; flex:1;">
                        <h2>
                            <asp:Literal ID="litContactName" runat="server" />
                        </h2>

                        <p>
                            <asp:Literal ID="litDesignation" runat="server" />
                        </p>

                        <span class="profile-tag">Client</span>
                        <span class="profile-tag">Verified Details</span>
                        <asp:Literal ID="litStatTags" runat="server" />
                    </div>

                    <div style="display:flex; gap:8px; flex-shrink:0;">
                        <a href="Clients.aspx" class="view-profile-btn" style="background:#EEF1FA; color:#1F3B63; border:1px solid #DDE0E8;">&larr; Back to Clients</a>
                        <a href="AddServices.aspx" class="view-profile-btn">+ Assign Service</a>
                    </div>

                </div>

                <div class="details-grid">

                    <!-- PERSONAL INFORMATION -->
                    <div class="details-panel" id="personal">
                        <div class="details-heading">
                            <svg viewBox="0 0 24 24">
                                <path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"/>
                                <circle cx="12" cy="7" r="4"/>
                            </svg>
                            PERSONAL INFORMATION
                        </div>

                        <div class="details-row">
                            <span class="details-label">Full Name</span>
                            <asp:Literal ID="litFullName" runat="server" />
                        </div>

                        <div class="details-row">
                            <span class="details-label">Email Address</span>
                            <asp:Literal ID="litEmail" runat="server" />
                        </div>

                        <div class="details-row">
                            <span class="details-label">Contact Number</span>
                            <asp:Literal ID="litPhone" runat="server" />
                        </div>

                        <div class="details-row">
                            <span class="details-label">Address</span>
                            <asp:Literal ID="litAddress" runat="server" />
                        </div>
                    </div>

                    <!-- BUSINESS INFORMATION -->
                    <div class="details-panel" id="business">
                        <div class="details-heading">
                            <svg viewBox="0 0 24 24">
                                <rect x="4" y="2" width="16" height="20" rx="2"/>
                                <path d="M9 22v-4h6v4"/>
                                <path d="M8 6h.01"/>
                                <path d="M16 6h.01"/>
                                <path d="M12 6h.01"/>
                                <path d="M8 10h.01"/>
                                <path d="M16 10h.01"/>
                                <path d="M12 10h.01"/>
                                <path d="M8 14h.01"/>
                                <path d="M16 14h.01"/>
                                <path d="M12 14h.01"/>
                            </svg>
                            BUSINESS INFORMATION
                        </div>

                        <div class="details-row">
                            <span class="details-label">Business Name</span>
                            <asp:Literal ID="litBusinessName" runat="server" />
                        </div>

                        <div class="details-row">
                            <span class="details-label">Business Type</span>
                            <asp:Literal ID="litBusinessType" runat="server" />
                        </div>

                        <div class="details-row">
                            <span class="details-label">Industry</span>
                            <asp:Literal ID="litIndustry" runat="server" />
                        </div>

                        <div class="details-row">
                            <span class="details-label">GST Number</span>
                            <asp:Literal ID="litGST" runat="server" />
                        </div>
                    </div>

                    <!-- TAX AND FILING DETAILS -->
                    <div class="details-panel" id="tax">
                        <div class="details-heading">
                            <svg viewBox="0 0 24 24">
                                <path d="M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7z"/>
                                <path d="M14 2v4a2 2 0 0 0 2 2h4"/>
                                <path d="M10 9H8"/>
                                <path d="M16 13H8"/>
                                <path d="M16 17H8"/>
                            </svg>
                            TAX AND FILING DETAILS
                        </div>

                        <div class="details-row">
                            <span class="details-label">GSTIN Status</span>
                            <span class="details-value">Registered</span>
                        </div>

                        <div class="details-row">
                            <span class="details-label">Filing Frequency</span>
                            <span class="details-value">Monthly / Quarterly</span>
                        </div>

                        <div class="details-row">
                            <span class="details-label">Next Filing Date</span>
                            <span class="details-value">15 November 2026</span>
                        </div>
                    </div>

                    <!-- ACCOUNT DETAILS -->
                    <div class="details-panel" id="account">
                        <div class="details-heading">
                            <svg viewBox="0 0 24 24">
                                <path d="M3 21h18"/>
                                <path d="M5 21V10"/>
                                <path d="M9 21V10"/>
                                <path d="M15 21V10"/>
                                <path d="M19 21V10"/>
                                <path d="M12 3 2 9h20z"/>
                            </svg>
                            ACCOUNT DETAILS
                        </div>

                        <div class="details-row">
                            <span class="details-label">Account Status</span>
                            <span class="details-value">Active</span>
                        </div>

                        <div class="details-row">
                            <span class="details-label">Service Plan</span>
                            <span class="details-value">Standard Business</span>
                        </div>

                        <div class="details-row">
                            <span class="details-label">Client ID</span>
                            <asp:Literal ID="litClientId" runat="server" />
                        </div>
                    </div>

                </div>

            </div>
        </main>

    </div>

</asp:Content>
