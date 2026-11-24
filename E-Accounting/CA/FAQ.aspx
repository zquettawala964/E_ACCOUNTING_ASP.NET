<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="FAQ.aspx.cs" Inherits="E_Accounting.CA.FAQ" %>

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

        /* SIDEBAR - ORIGINAL SIZE AND DESIGN */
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

        /* MAIN CONTENT */
        .settings-content {
            flex: 1;
            min-width: 0;
            padding: 22px 24px 28px;
        }

        /* allow inner settings area to stretch to available width next to fixed sidebar */
        .settings-inner {
            width: 100%;
            max-width: none;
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
            color: #6B7280;
            line-height: 1.5;
            margin-bottom: 18px;
        }

        /* FAQ CARD */
        .help-card {
            width: 100%;
            box-sizing: border-box;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 7px;
            padding: 16px 18px;
            margin-bottom: 12px;
            color: #1F2A44;
        }

        .faq-item {
            padding: 12px 0;
            border-bottom: 1px solid #ECECF2;
        }

        .faq-item:first-child {
            padding-top: 0;
        }

        .faq-item:last-child {
            border-bottom: 0;
            padding-bottom: 0;
        }

        .faq-item strong {
            display: block;
            font-size: 13px;
            font-weight: 700;
            color: #1F3B63;
            margin-bottom: 4px;
        }

        .faq-item p {
            margin: 0;
            font-size: 11px;
            color: #6B7280;
            line-height: 1.5;
        }

        /* MOBILE - KEEP SIDEBAR UNCHANGED */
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
                margin-bottom: 14px;
            }

            .help-card {
                padding: 12px;
            }

            .faq-item {
                padding: 10px 0;
            }

            .faq-item strong {
                font-size: 12px;
            }

            .faq-item p {
                font-size: 10px;
                line-height: 1.45;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="settings-layout">

        <!-- SIDEBAR -->
        <aside class="settings-sidebar">
            <div class="settings-sidebar-inner">

                <!-- BACK ARROW NOW OPENS EDIT PROFILE -->
                <a href="EditProfile.aspx" class="sidebar-back">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    <span>Help &amp; Support</span>
                </a>

                <!-- FAQ -->
                <a href="FAQ.aspx" class="side-link active">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="6" y="3" width="15" height="15" rx="2"/>
                        <path d="M3 7v12a2 2 0 0 0 2 2h12"/>
                        <path d="M11 9a2 2 0 1 1 3.2 1.6c-.7.5-1.2.9-1.2 1.6"/>
                        <path d="M13 15h.01"/>
                    </svg>
                    FAQ
                </a>

                <!-- USER GUIDE -->
                <a href="UserGuide.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M12 7v14"/>
                        <path d="M3 18a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1h5a4 4 0 0 1 4 4 4 4 0 0 1 4-4h5a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1h-6a3 3 0 0 0-3 3 3 3 0 0 0-3-3z"/>
                    </svg>
                    User Guide
                </a>

                <!-- CONTACT US -->
                <a href="ContactUs.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="2" y="4" width="20" height="16" rx="2"/>
                        <path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"/>
                    </svg>
                    Contact Us
                </a>

                <!-- FEEDBACK -->
                <a href="Feedback.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>
                        <path d="M7 8h10"/>
                        <path d="M7 12h6"/>
                    </svg>
                    Feedback
                </a>

                <!-- RATE US -->
                <a href="RateUs.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M11.525 2.295a.53.53 0 0 1 .95 0l2.31 4.679a2.123 2.123 0 0 0 1.595 1.16l5.166.756a.53.53 0 0 1 .294.904l-3.736 3.638a2.123 2.123 0 0 0-.611 1.878l.882 5.14a.53.53 0 0 1-.771.56l-4.618-2.428a2.122 2.122 0 0 0-1.973 0L6.396 21.01a.53.53 0 0 1-.77-.56l.881-5.139a2.122 2.122 0 0 0-.611-1.879L2.16 9.795a.53.53 0 0 1 .294-.906l5.165-.755a2.122 2.122 0 0 0 1.597-1.16z"/>
                    </svg>
                    Rate Us
                </a>

                <!-- ABOUT US -->
                <a href="AboutUs.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="10"/>
                        <path d="M12 16v-4"/>
                        <path d="M12 8h.01"/>
                    </svg>
                    About Us
                </a>

                <!-- TERMS AND CONDITIONS -->
                <a href="TermsAndConditions.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="m14.5 12.5-8 8a2.119 2.119 0 1 1-3-3l8-8"/>
                        <path d="m16 16 6-6"/>
                        <path d="m8 8 6-6"/>
                        <path d="m9 7 8 8"/>
                        <path d="m21 11-8-8"/>
                    </svg>
                    Terms and Conditions
                </a>

                <!-- PRIVACY POLICY -->
                <a href="PrivacyPolicy.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M20 13c0 5-3.5 7.5-7.66 8.95a1 1 0 0 1-.67-.01C7.5 20.5 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.5-1.2 6.24-2.72a1.17 1.17 0 0 1 1.52 0C14.51 3.81 17 5 19 5a1 1 0 0 1 1 1z"/>
                        <circle cx="12" cy="11" r="3"/>
                    </svg>
                    Privacy Policy
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="settings-content">
            <div class="settings-inner">

                <h2>FAQ</h2>
                <div class="subtitle">
                    Find answers to common questions about using E-Accounting.
                </div>

                <section class="help-card">

                    <div class="faq-item">
                        <strong>How do I file my GST?</strong>
                        <p>Navigate to the 'Taxation' module, select 'GST Filing', and follow the step-by-step wizard to upload your invoices and submit.</p>
                    </div>

                    <div class="faq-item">
                        <strong>Where can I view my recent tickets?</strong>
                        <p>You can find all your support requests in the 'Ticket Raise' section under the Features menu in the footer or sidebar.</p>
                    </div>

                    <div class="faq-item">
                        <strong>How to update bank details?</strong>
                        <p>Go to 'Edit Profile' in your settings, scroll down to the 'Financial Information' section, and update your account details there.</p>
                    </div>

                    <div class="faq-item">
                        <strong>Can I export my reports to Excel?</strong>
                        <p>Yes, every report in the 'Progress Report' section has an 'Export' button that allows you to download data in CSV or XLSX format.</p>
                    </div>

                    <div class="faq-item">
                        <strong>How do I schedule an appointment?</strong>
                        <p>Click on the 'Appointment' feature, select an available time slot from the calendar, and confirm your booking with an advisor.</p>
                    </div>

                </section>
            </div>
        </div>

    </div>
</asp:Content>
