<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="DocumentProgress.aspx.cs" Inherits="E_Accounting.CA.DocumentProgress" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .client-layout {
            display: flex;
            align-items: stretch;
            background: #F7F6FD;
            margin: -25px -20px -60px -20px;
            min-height: calc(100vh - 85px);
            font-family: Arial, sans-serif;
        }

        /* SIDEBAR - UNCHANGED */
        .client-sidebar {
            width: 260px;
            min-width: 260px;
            flex: 0 0 260px;
            background: #FFFFFF;
            border-right: 1px solid #DDE0E8;
        }

        .client-sidebar-inner {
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
            margin-bottom: 28px;
        }

        .sidebar-back svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }

        .sidebar-client {
            font-size: 18px;
            font-weight: 700;
            line-height: 1.25;
            text-transform: uppercase;
            color: #111111;
            overflow-wrap: anywhere;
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

        /* MAIN CONTENT - REDUCED */
        .client-content {
            flex: 1;
            min-width: 0;
            padding: 24px 24px 30px;
        }

        .progress-content h2 {
            color: #1F3B63;
            font-size: 30px;
            font-weight: 700;
            margin: 0 0 6px;
        }

        .subtitle {
            font-size: 12px;
            line-height: 1.5;
            color: #6B7280;
            margin-bottom: 16px;
        }

        .search-box {
            position: relative;
            margin-bottom: 16px;
        }

        .search-box svg {
            position: absolute;
            left: 12px;
            top: 50%;
            transform: translateY(-50%);
            width: 16px;
            height: 16px;
        }

        .search {
            width: 100%;
            box-sizing: border-box;
            padding: 10px 12px 10px 36px;
            border: 1px solid #DDE0E8;
            background: #FFFFFF;
            border-radius: 6px;
            font-size: 12px;
        }

        .section-title {
            display: flex;
            align-items: center;
            gap: 6px;
            font-size: 11px;
            font-weight: 700;
            letter-spacing: .4px;
            margin: 16px 0 8px;
        }

        .section-title svg {
            width: 13px;
            height: 13px;
        }

        .rejected-title {
            color: #C62828;
        }

        .pending-title {
            color: #1F3B63;
        }

        .approved-title {
            color: #33945A;
        }

        .document-card {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 11px 13px;
            margin-bottom: 9px;
            border-radius: 8px;
            border: 1px solid #E2E5EF;
        }

        .rejected {
            background: #FBEAEE;
        }

        .pending {
            background: #FFFFFF;
        }

        .approved {
            background: #EDF8E9;
        }

        .doc-icon {
            width: 36px;
            height: 36px;
            flex-shrink: 0;
            border-radius: 6px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .doc-icon svg {
            width: 19px;
            height: 19px;
        }

        .rejected .doc-icon {
            background: #F8D0D8;
        }

        .pending .doc-icon {
            background: #CFE0F8;
        }

        .approved .doc-icon {
            background: #C9E8C4;
        }

        .doc-info {
            flex: 1;
            min-width: 0;
        }

        .doc-info strong {
            display: block;
            font-size: 14px;
            color: #1F2A44;
            margin-bottom: 3px;
        }

        .doc-info .company {
            display: block;
            font-size: 10px;
            color: #4B5563;
        }

        .doc-date {
            align-self: center;
            font-size: 10px;
            color: #6B7280;
            white-space: nowrap;
        }

        @media (max-width: 600px) {
            .client-layout {
                margin: -15px -10px -40px -10px;
                min-height: calc(100vh - 70px);
            }

            /* SIDEBAR - SAME SIZE AND STYLING */
            .client-sidebar {
                width: 260px;
                min-width: 260px;
                flex: 0 0 260px;
            }

            .client-sidebar-inner {
                padding: 24px 18px;
            }

            .sidebar-back {
                font-size: inherit;
            }

            .sidebar-client {
                font-size: 18px;
            }

            .side-link {
                font-size: 14px;
                padding: 10px 6px;
                margin-bottom: 18px;
            }

            .side-link svg {
                width: 20px;
                height: 20px;
            }

            /* ONLY MAIN CONTENT GETS SMALLER */
            .client-content {
                padding: 14px 12px;
            }

            .progress-content h2 {
                font-size: 25px;
            }

            .subtitle {
                font-size: 11px;
                margin-bottom: 12px;
            }

            .search-box {
                margin-bottom: 12px;
            }

            .search {
                padding: 9px 10px 9px 32px;
                font-size: 11px;
            }

            .section-title {
                font-size: 10px;
                margin: 13px 0 7px;
            }

            .document-card {
                gap: 8px;
                padding: 9px;
                margin-bottom: 7px;
            }

            .doc-icon {
                width: 32px;
                height: 32px;
            }

            .doc-icon svg {
                width: 17px;
                height: 17px;
            }

            .doc-info strong {
                font-size: 12px;
            }

            .doc-info .company {
                font-size: 9px;
            }

            .doc-date {
                display: none;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="client-layout">

        <!-- SIDEBAR -->
        <aside class="client-sidebar">
            <div class="client-sidebar-inner">

                <a class="sidebar-back" href="ProgressReport.aspx">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    <span class="sidebar-client">
                        <asp:Label ID="lblClientName" runat="server" Text="ARAVIND<br />ENTERPRISE" />
                    </span>
                </a>

                <asp:HyperLink ID="lnkDocuments" runat="server" CssClass="side-link active">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/>
                        <path d="M14 2v6h6M8 13h8M8 17h8"/>
                    </svg>
                    Documents
                </asp:HyperLink>

                <asp:HyperLink ID="lnkTickets" runat="server" CssClass="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M3 8a2 2 0 0 0 0 4v4a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-4a2 2 0 0 1 0-4V6a2 2 0 0 0-2-2H5a2 2 0 0 0-2 2z"/>
                        <path d="M13 4v2M13 9v2M13 15v2"/>
                    </svg>
                    Tickets
                </asp:HyperLink>

                <asp:HyperLink ID="lnkAppointments" runat="server" CssClass="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="3" y="5" width="18" height="16" rx="1"/>
                        <path d="M7 2v4M17 2v4M3 10h18"/>
                    </svg>
                    Appointment
                </asp:HyperLink>

                <asp:HyperLink ID="lnkServices" runat="server" CssClass="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="2" y="6" width="20" height="12" rx="2"/>
                        <circle cx="12" cy="12" r="2.5"/>
                        <path d="M6 12h.01M18 12h.01"/>
                    </svg>
                    Services
                </asp:HyperLink>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="client-content">
            <div class="progress-content">

                <h2>Document Progress</h2>
                <div class="subtitle">Track and manage inbound financial records.</div>

                <div class="search-box">
                    <svg viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="11" cy="11" r="7"/>
                        <path d="M21 21l-4.3-4.3"/>
                    </svg>
                    <asp:TextBox ID="txtSearch" runat="server" CssClass="search" placeholder="Search documents or clients..." AutoPostBack="true" OnTextChanged="txtSearch_TextChanged" />
                </div>

                <div class="section-title rejected-title">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="9"/>
                        <path d="M12 8v5M12 16h.01"/>
                    </svg>
                    REJECTED DOCUMENTS
                </div>

                <asp:Repeater ID="rptRejected" runat="server">
                    <ItemTemplate>
                        <div class="document-card rejected">
                            <div class="doc-icon">
                                <svg viewBox="0 0 24 24" fill="none" stroke="#C62828" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                                    <path d="M12 5v9M12 18h.01"/>
                                </svg>
                            </div>
                            <div class="doc-info">
                                <strong><%# Eval("document_title") %></strong>
                                <span class="company"><%# GetDocSubtitle(Eval("verification_remarks"), Eval("original_file_name"), Eval("client_label")) %></span>
                            </div>
                            <span class="doc-date"><%# string.Format("{0:MMM dd, yyyy}", Eval("uploaded_at")) %></span>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:Panel ID="pnlNoRejected" runat="server" Visible="false"
                    style="padding: 12px; background: #FFF8F8; border: 1px dashed #FDA29B; border-radius: 6px; color: #B42318; font-size: 12px; margin-bottom: 14px;">
                    No rejected documents for this client.
                </asp:Panel>

                <div class="section-title pending-title">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/>
                        <path d="M14 2v6h6"/>
                    </svg>
                    PENDING REVIEW
                </div>

                <asp:Repeater ID="rptPending" runat="server">
                    <ItemTemplate>
                        <div class="document-card pending">
                            <div class="doc-icon">
                                <svg viewBox="0 0 24 24" fill="none" stroke="#1F3B63" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <rect x="2" y="6" width="20" height="12" rx="2"/>
                                    <circle cx="12" cy="12" r="2.5"/>
                                </svg>
                            </div>
                            <div class="doc-info">
                                <strong><%# Eval("document_title") %></strong>
                                <span class="company"><%# GetDocSubtitle(Eval("document_type_name"), Eval("original_file_name"), Eval("client_label")) %></span>
                            </div>
                            <span class="doc-date"><%# string.Format("{0:MMM dd, yyyy}", Eval("uploaded_at")) %></span>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:Panel ID="pnlNoPending" runat="server" Visible="false"
                    style="padding: 12px; background: #F8F9FC; border: 1px dashed #D0D5DD; border-radius: 6px; color: #475467; font-size: 12px; margin-bottom: 14px;">
                    No pending documents for this client.
                </asp:Panel>

                <div class="section-title approved-title">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="9"/>
                        <path d="M8 12l3 3 5-6"/>
                    </svg>
                    VERIFIED DOCUMENTS
                </div>

                <asp:Repeater ID="rptApproved" runat="server">
                    <ItemTemplate>
                        <div class="document-card approved">
                            <div class="doc-icon">
                                <svg viewBox="0 0 24 24" fill="none" stroke="#33945A" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <circle cx="12" cy="12" r="9"/>
                                    <path d="M8 12l3 3 5-6"/>
                                </svg>
                            </div>
                            <div class="doc-info">
                                <strong><%# Eval("document_title") %></strong>
                                <span class="company"><%# GetDocSubtitle(Eval("document_type_name"), Eval("original_file_name"), Eval("client_label")) %></span>
                            </div>
                            <span class="doc-date"><%# string.Format("{0:MMM dd, yyyy}", Eval("uploaded_at")) %></span>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:Panel ID="pnlNoApproved" runat="server" Visible="false"
                    style="padding: 12px; background: #F6FEF9; border: 1px dashed #A6F4C5; border-radius: 6px; color: #027A48; font-size: 12px; margin-bottom: 14px;">
                    No verified documents for this client yet.
                </asp:Panel>

            </div>
        </div>

    </div>
</asp:Content>
