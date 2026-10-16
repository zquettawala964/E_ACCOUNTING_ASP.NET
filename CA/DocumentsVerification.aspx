<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="DocumentsVerification.aspx.cs" Inherits="E_Accounting.CA.DocumentsVerification" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        /* ===== LAYOUT ===== */
        .client-layout {
            display: flex;
            align-items: stretch;
            background: #F7F6FD;
            margin: -25px -20px -60px -20px;
            min-height: calc(100vh - 85px);
        }

        /* ===== SIDEBAR - UNCHANGED ===== */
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

        .sidebar-title {
            font-size: 18px;
            line-height: 1.25;
            font-weight: 700;
            text-transform: uppercase;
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
            margin-bottom: 14px;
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

        /* ===== MAIN CONTENT - SLIGHTLY SMALLER ===== */
        .client-content {
            flex: 1;
            min-width: 0;
            padding: 24px 24px 30px;
        }

        .verification-content {
            width: 100%;
            min-width: 0;
            font-family: Arial, Helvetica, sans-serif;
        }

        .verification-content h2 {
            color: #1F3B63;
            font-size: 30px;
            font-weight: 700;
            margin: 0 0 7px;
        }

        .subtitle {
            color: #6B7280;
            font-size: 12px;
            margin-bottom: 18px;
        }

        /* ===== DOCUMENT CARDS - SLIGHTLY SMALLER ===== */
        .document-row {
            display: flex;
            align-items: center;
            gap: 13px;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            padding: 13px 15px;
            border-radius: 8px;
            margin-bottom: 12px;
            flex-wrap: wrap;
        }

        .document-icon {
            width: 42px;
            height: 42px;
            flex-shrink: 0;
            border-radius: 6px;
            background-color: #EEF1FA;
            background-repeat: no-repeat;
            background-position: center;
            background-size: 21px 21px;
        }

        /* ID card icon */
        .document-icon.icon-id {
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%231F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3E%3Crect x='3' y='4' width='18' height='16' rx='2'/%3E%3Ccircle cx='9' cy='11' r='2'/%3E%3Cpath d='M6 17c0-2 1.5-3 3-3s3 1 3 3M15 9h3M15 13h3'/%3E%3C/svg%3E");
        }

        /* PAN / credit card icon */
        .document-icon.icon-card {
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%231F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3E%3Crect x='2' y='5' width='20' height='14' rx='2'/%3E%3Cpath d='M2 10h20'/%3E%3C/svg%3E");
        }

        .document-info {
            flex: 1;
            min-width: 140px;
            color: #1F2A44;
            font-size: 16px;
            font-weight: 700;
        }

        .document-info span {
            display: block;
            color: #6B7280;
            font-size: 11px;
            margin-top: 4px;
            font-weight: 600;
        }

        .document-info span.doc-status {
            font-size: 10px;
            color: #1F3B63;
        }

        /* ===== ACTION BUTTONS ===== */
        .document-actions {
            display: flex;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
        }

        .action-button {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-family: Arial, Helvetica, sans-serif;
            font-size: 12px;
            font-weight: 700;
            padding: 7px 16px;
            border-radius: 7px;
            cursor: pointer;
            background: #FFFFFF;
            text-decoration: none;
            box-sizing: border-box;
        }

        .view-button {
            border: 1px solid #1F3B63;
            color: #1F3B63;
        }

        .view-button:hover {
            background: #EEF1FA;
        }

        .verify-button {
            border: 1px solid #1F3B63;
            color: #FFFFFF;
            background: #1F3B63;
        }

        .verify-button:hover {
            background: #294D7B;
        }

        .reject-button {
            border: 1px solid #EF4444;
            color: #EF4444;
        }

        .reject-button:hover {
            background: #FEF2F2;
        }

        .status-message {
            display: block;
            margin-top: 10px;
            color: #1F3B63;
            font-size: 13px;
        }

        .empty-doc-card {
            background: #FFFFFF;
            border: 1px dashed #DDE0E8;
            border-radius: 8px;
            padding: 24px;
            text-align: center;
            color: #6B7280;
            font-size: 13px;
        }

        /* ===== RESPONSIVE ===== */
        @media (max-width: 600px) {
            .client-layout {
                margin: -15px -10px -40px -10px;
                min-height: calc(100vh - 70px);
            }

            .client-sidebar {
                width: 260px;
                min-width: 260px;
                flex: 0 0 260px;
            }

            .client-sidebar-inner {
                padding: 24px 18px;
            }

            .sidebar-title {
                font-size: 18px;
            }

            .side-link {
                font-size: 14px;
                padding: 10px 6px;
                margin-bottom: 14px;
            }

            .client-content {
                padding: 14px 12px;
            }

            .verification-content h2 {
                font-size: 25px;
            }

            .subtitle {
                font-size: 11px;
            }

            .document-row {
                padding: 11px;
                gap: 9px;
            }

            .document-icon {
                width: 38px;
                height: 38px;
                background-size: 19px 19px;
            }

            .document-info {
                font-size: 14px;
            }

            .document-actions {
                gap: 6px;
            }

            .action-button {
                padding: 6px 10px;
                font-size: 11px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="client-layout">

        <!-- SIDEBAR -->
        <aside class="client-sidebar">
            <div class="client-sidebar-inner">

                <a href="Documents.aspx" class="sidebar-back">
                    <svg viewBox="0 0 24 24" fill="none"
                        stroke="currentColor" stroke-width="2.5"
                        stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>

                    <asp:Label ID="lblClientName" runat="server"
                        CssClass="sidebar-title">CLIENT</asp:Label>
                </a>

                <asp:HyperLink ID="lnkVerification" runat="server"
                    NavigateUrl="DocumentsVerification.aspx"
                    CssClass="side-link active">
                    <svg viewBox="0 0 24 24" fill="none"
                        stroke="currentColor" stroke-width="2"
                        stroke-linecap="round" stroke-linejoin="round">
                        <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/>
                        <path d="M14 2v6h6M9 15l2 2 4-4"/>
                    </svg>
                    Documents Verification
                </asp:HyperLink>

                <asp:HyperLink ID="lnkShared" runat="server"
                    NavigateUrl="SharedDocuments.aspx"
                    CssClass="side-link">
                    <svg viewBox="0 0 24 24" fill="none"
                        stroke="currentColor" stroke-width="2"
                        stroke-linecap="round" stroke-linejoin="round">
                        <path d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z"/>
                    </svg>
                    Shared Document
                </asp:HyperLink>

                <asp:HyperLink ID="lnkAddDocument" runat="server"
                    NavigateUrl="AddDocument.aspx"
                    CssClass="side-link">
                    <svg viewBox="0 0 24 24" fill="none"
                        stroke="currentColor" stroke-width="2"
                        stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="10"/>
                        <path d="M12 8v8M8 12h8"/>
                    </svg>
                    Add Document
                </asp:HyperLink>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="client-content">
            <div class="verification-content">

                <h2>Documents Verification</h2>

                <div class="subtitle">
                    Review and verify essential identification documents submitted by the client.
                </div>

                <asp:Label ID="lblMessage" runat="server"
                    CssClass="status-message" Visible="false"
                    style="display:block; padding:12px 16px; border-radius:6px; margin-bottom:14px; font-size:13px; font-weight:600;"></asp:Label>

                <asp:Panel ID="pnlNoDocs" runat="server" Visible="false" CssClass="empty-doc-card">
                    No documents uploaded or requested for this client yet.
                </asp:Panel>

                <asp:Repeater ID="rptDocuments" runat="server"
                    OnItemCommand="rptDocuments_ItemCommand">
                    <ItemTemplate>
                        <div class="document-row">

                            <div class='document-icon <%# Eval("Name").ToString().ToUpper().Contains("PAN") ? "icon-card" : "icon-id" %>'></div>

                            <div class="document-info">
                                <%# Eval("Name") %>
                                <span><%# Eval("Description") %></span>
                                <span class="doc-status">
                                    Status: <%# Eval("Status") %>
                                </span>
                            </div>

                            <div class="document-actions">
                                <%# Convert.ToInt64(Eval("Id")) > 0 && !string.IsNullOrEmpty(Convert.ToString(Eval("FilePath"))) ?
                                    "<a href='" + ResolveUrl("~/DocumentViewer.aspx?id=" + Eval("Id") + "&action=view") + "' target='_blank' class='action-button view-button'>View</a>" +
                                    "<a href='" + ResolveUrl("~/DocumentViewer.aspx?id=" + Eval("Id") + "&action=download") + "' class='action-button view-button'>Download</a>" :
                                    "<span class='action-button view-button' style='opacity:0.5;cursor:default;'>Awaiting Upload</span>" %>

                                <asp:Button ID="btnVerify" runat="server"
                                    Text="Verify"
                                    CssClass="action-button verify-button"
                                    CommandName="VerifyDocument"
                                    CommandArgument='<%# Eval("Id") %>'
                                    Visible='<%# Convert.ToInt64(Eval("Id")) > 0 && Eval("Status").ToString() != "VERIFIED" %>' />

                                <asp:Button ID="btnReject" runat="server"
                                    Text="Reject"
                                    CssClass="action-button reject-button"
                                    CommandName="RejectDocument"
                                    CommandArgument='<%# Eval("Id") %>'
                                    Visible='<%# Convert.ToInt64(Eval("Id")) > 0 && Eval("Status").ToString() != "REJECTED" %>' />
                            </div>

                        </div>
                    </ItemTemplate>
                </asp:Repeater>

            </div>
        </div>

    </div>

</asp:Content>
