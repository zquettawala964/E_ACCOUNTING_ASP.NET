<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="AddDocument.aspx.cs" Inherits="E_Accounting.CA.AddDocument" %>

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

        /* ===== SIDEBAR - SAME SIZE AS DOCUMENTS VERIFICATION ===== */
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

        .request-content {
            width: 100%;
            min-width: 0;
            font-family: Arial, Helvetica, sans-serif;
        }

        .request-content h2 {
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

        /* ===== CHECKBOX CARDS - SLIGHTLY SMALLER ===== */
        .request-card {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 14px 16px;
            margin-bottom: 12px;
        }

        .request-card:hover {
            background: #F7F9FF;
        }

        .request-card input[type="checkbox"] {
            width: 18px;
            height: 18px;
            margin: 0 12px 0 0;
            vertical-align: middle;
            cursor: pointer;
            accent-color: #1F3B63;
        }

        .request-card label {
            color: #1F2A44;
            font-size: 15px;
            font-weight: 700;
            vertical-align: middle;
            cursor: pointer;
        }

        .request-card .doc-desc {
            display: block;
            color: #6B7280;
            font-size: 11px;
            margin: 5px 0 0 30px;
        }

        .request-button {
            display: block;
            margin: 18px 0 0 auto;
            background: #0F2A4A;
            color: #FFFFFF;
            padding: 10px 22px;
            border: none;
            border-radius: 7px;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
        }

        .request-button:hover {
            background: #1F3B63;
        }

        .message {
            display: block;
            margin-top: 10px;
            font-size: 13px;
            color: #1F3B63;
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

            .request-content h2 {
                font-size: 25px;
            }

            .subtitle {
                font-size: 11px;
            }

            .request-card {
                padding: 11px;
            }

            .request-card input[type="checkbox"] {
                width: 17px;
                height: 17px;
                margin-right: 8px;
            }

            .request-card label {
                font-size: 14px;
            }

            .request-card .doc-desc {
                font-size: 10px;
                margin-left: 25px;
            }

            .request-button {
                padding: 8px 14px;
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

                    <asp:Label ID="lblClientName" runat="server" CssClass="sidebar-title">CLIENT</asp:Label>
                </a>

                <asp:HyperLink ID="lnkVerification" runat="server"
                    NavigateUrl="DocumentsVerification.aspx"
                    CssClass="side-link">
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
                    CssClass="side-link active">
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
            <div class="request-content">

                <h2>Add Document</h2>

                <div class="subtitle">
                    Select the documents required from the client for verification and filing.
                </div>

                <asp:Label ID="lblMessage" runat="server"
                    CssClass="message" Visible="false"
                    style="display:block; padding:12px 16px; border-radius:6px; margin-bottom:14px; font-size:13px; font-weight:600;"></asp:Label>

                <div class="request-card">
                    <asp:CheckBox ID="chkPAN" runat="server" Text="PAN Card" />
                    <span class="doc-desc">
                        Permanent Account Number card for identity verification.
                    </span>
                </div>

                <div class="request-card">
                    <asp:CheckBox ID="chkAadhaar" runat="server" Text="Aadhaar Card" />
                    <span class="doc-desc">
                        Unique identification document for address and identity proof.
                    </span>
                </div>

                <div class="request-card">
                    <asp:CheckBox ID="chkBank" runat="server" Text="Bank Statement" />
                    <span class="doc-desc">
                        Last 6 months of bank transactions for financial assessment.
                    </span>
                </div>

                <div class="request-card">
                    <asp:CheckBox ID="chkGST" runat="server" Text="GST Certificate" />
                    <span class="doc-desc">
                        Goods and Services Tax registration certificate for business verification.
                    </span>
                </div>

                <asp:Button ID="btnRequest" runat="server"
                    Text="Request Documents"
                    CssClass="request-button"
                    OnClick="btnRequest_Click" />

            </div>
        </div>

    </div>

</asp:Content>
