<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="Notifications.aspx.cs" Inherits="E_Accounting.CA.Notifications" %>

<asp:Content ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server">

    <style>
        * {
            box-sizing: border-box;
        }

        /* NOTIFICATIONS PAGE */
        .notifications-page {
            width: 100%;
            max-width: 100%;
            min-width: 0;
            padding: 14px 16px 28px;
            min-height: calc(100vh - 185px);
            font-family: Arial, Helvetica, sans-serif;
            overflow-x: hidden;
        }

        /* PAGE TITLE */
        .notifications-page .page-title {
            font-size: 27px;
            font-weight: 700;
            color: #123B65;
            margin: 0 0 8px;
            text-align: left;
        }

        .notifications-page .page-description {
            font-size: 13px;
            color: #52647A;
            margin: 0 0 16px;
            line-height: 1.5;
            text-align: left;
        }

        /* NOTIFICATION LIST */
        .notification-list {
            width: 100%;
            max-width: 100%;
            min-width: 0;
            margin: 0;
            background: #FFFFFF;
            border: 1px solid #D8DCE3;
            border-radius: 6px;
            overflow: hidden;
        }

        /* NOTIFICATION ITEM */
        .notification-item {
            display: flex;
            align-items: center;
            gap: 12px;
            width: 100%;
            min-width: 0;
            padding: 13px 15px;
            min-height: 66px;
            border-bottom: 1px solid #E1E5EB;
        }

        .notification-item:hover {
            background-color: #F8FAFE;
        }

        .notification-item:last-child {
            border-bottom: none;
        }

        /* NOTIFICATION ICON */
        .notification-symbol {
            width: 34px;
            height: 34px;
            flex: 0 0 34px;
            display: flex;
            justify-content: center;
            align-items: center;
            background: #EEF3FC;
            color: #123B65;
            border-radius: 6px;
            font-size: 18px;
        }

        .notification-symbol svg {
            width: 18px;
            height: 18px;
            display: block;
            fill: none;
            stroke: currentColor;
            stroke-width: 2;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        /* NOTIFICATION TEXT */
        .notification-text {
            flex: 1 1 auto;
            min-width: 0;
            overflow-wrap: anywhere;
        }

        .notification-text strong {
            display: block;
            max-width: 100%;
            font-size: 14px;
            line-height: 1.5;
            color: #172B43;
            font-weight: 600;
            overflow-wrap: anywhere;
            word-break: normal;
        }

        .notification-text p {
            font-size: 12px;
            line-height: 1.4;
            color: #68778A;
            margin: 3px 0 0;
            overflow-wrap: anywhere;
        }

        /* TABLET */
        @media (max-width: 768px) {
            .notifications-page {
                padding: 12px;
            }

            .notifications-page .page-title {
                font-size: 24px;
            }

            .notifications-page .page-description {
                font-size: 12px;
                margin-bottom: 14px;
            }

            .notification-item {
                gap: 10px;
                padding: 11px 12px;
                min-height: 60px;
            }

            .notification-symbol {
                width: 32px;
                height: 32px;
                flex-basis: 32px;
                font-size: 16px;
            }

            .notification-symbol svg {
                width: 17px;
                height: 17px;
            }

            .notification-text strong {
                font-size: 13px;
            }

            .notification-text p {
                font-size: 11px;
            }
        }

        /* MOBILE */
        @media (max-width: 480px) {
            .notifications-page {
                padding: 10px;
            }

            .notifications-page .page-title {
                font-size: 21px;
            }

            .notifications-page .page-description {
                font-size: 12px;
            }

            .notification-item {
                gap: 9px;
                padding: 10px;
                min-height: 56px;
            }

            .notification-symbol {
                width: 30px;
                height: 30px;
                flex-basis: 30px;
                font-size: 15px;
            }

            .notification-symbol svg {
                width: 16px;
                height: 16px;
            }

            .notification-text strong {
                font-size: 12px;
            }

            .notification-text p {
                font-size: 11px;
            }
        }
    </style>

    <div class="notifications-page">

        <h1 class="page-title">Notifications</h1>

        <p class="page-description">
            Stay updated with the latest tasks completed by your clients.
        </p>

        <div class="notification-list">

            <!-- CLIENT A : DOCUMENT -->
            <div class="notification-item">
                <div class="notification-symbol">
                    <svg viewBox="0 0 24 24">
                        <path d="M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7z"/>
                        <path d="M14 2v4a2 2 0 0 0 2 2h4"/>
                        <path d="M10 9H8"/>
                        <path d="M16 13H8"/>
                        <path d="M16 17H8"/>
                    </svg>
                </div>
                <div class="notification-text">
                    <strong>Client A completed GST Filing</strong>
                    <p>Today, 10:30 AM</p>
                </div>
            </div>

            <!-- CLIENT B : TICKET -->
            <div class="notification-item">
                <div class="notification-symbol">
                    <svg viewBox="0 0 24 24">
                        <path d="M2 9a3 3 0 0 1 0 6v2a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-2a3 3 0 0 1 0-6V7a2 2 0 0 0-2-2H4a2 2 0 0 0-2 2z"/>
                        <path d="M13 5v2"/>
                        <path d="M13 11v2"/>
                        <path d="M13 17v2"/>
                    </svg>
                </div>
                <div class="notification-text">
                    <strong>Client B resolved Support Ticket #1204</strong>
                    <p>Yesterday, 4:45 PM</p>
                </div>
            </div>

            <!-- CLIENT C : PAYROLL -->
            <div class="notification-item">
                <div class="notification-symbol">
                    <svg viewBox="0 0 24 24">
                        <rect x="2" y="6" width="20" height="12" rx="2"/>
                        <circle cx="12" cy="12" r="2"/>
                        <path d="M6 12h.01"/>
                        <path d="M18 12h.01"/>
                    </svg>
                </div>
                <div class="notification-text">
                    <strong>Client C processed Monthly Payroll</strong>
                    <p>Oct 23, 2026</p>
                </div>
            </div>

            <!-- CLIENT D : CALENDAR -->
            <div class="notification-item">
                <div class="notification-symbol">
                    <svg viewBox="0 0 24 24">
                        <path d="M8 2v4"/>
                        <path d="M16 2v4"/>
                        <rect x="3" y="4" width="18" height="18" rx="2"/>
                        <path d="M3 10h18"/>
                        <path d="M16 16h.01"/>
                    </svg>
                </div>
                <div class="notification-text">
                    <strong>Client D scheduled Audit Meeting</strong>
                    <p>Oct 25, 2026</p>
                </div>
            </div>

            <!-- CLIENT E : DOCUMENT -->
            <div class="notification-item">
                <div class="notification-symbol">
                    <svg viewBox="0 0 24 24">
                        <path d="M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7z"/>
                        <path d="M14 2v4a2 2 0 0 0 2 2h4"/>
                        <path d="M10 9H8"/>
                        <path d="M16 13H8"/>
                        <path d="M16 17H8"/>
                    </svg>
                </div>
                <div class="notification-text">
                    <strong>Client E uploaded Q3 Financial Statements</strong>
                    <p>Oct 24, 2026</p>
                </div>
            </div>

            <!-- CLIENT F : DOCUMENT -->
            <div class="notification-item">
                <div class="notification-symbol">
                    <svg viewBox="0 0 24 24">
                        <path d="M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7z"/>
                        <path d="M14 2v4a2 2 0 0 0 2 2h4"/>
                        <path d="M10 9H8"/>
                        <path d="M16 13H8"/>
                        <path d="M16 17H8"/>
                    </svg>
                </div>
                <div class="notification-text">
                    <strong>Client F submitted Annual Audit Report</strong>
                    <p>Oct 23, 2026</p>
                </div>
            </div>

        </div>

    </div>

</asp:Content>
