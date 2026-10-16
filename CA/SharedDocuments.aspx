<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="SharedDocuments.aspx.cs" Inherits="E_Accounting.CA.SharedDocuments" %>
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

        /* ===== SIDEBAR ===== */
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

        /* ===== MAIN CONTENT ===== */
        .client-content {
            flex: 1;
            min-width: 0;
            padding: 24px 24px 30px;
        }

        .shared-content {
            width: 100%;
            min-width: 0;
            font-family: Arial, Helvetica, sans-serif;
        }

        .shared-header-bar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 12px;
            margin-bottom: 6px;
        }

        .shared-content h2 {
            color: #1F3B63;
            font-size: 30px;
            font-weight: 700;
            margin: 0;
        }

        .filter-group {
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .filter-label {
            font-size: 12px;
            font-weight: 600;
            color: #1F3B63;
        }

        .filter-select {
            padding: 6px 12px;
            border: 1px solid #DDE0E8;
            background: #FFFFFF;
            border-radius: 6px;
            font-size: 12px;
            color: #1F3B63;
            font-weight: 600;
            outline: none;
        }

        .subtitle {
            font-size: 12px;
            color: #6B7280;
            margin-bottom: 16px;
        }

        /* ===== SHARE UPLOAD CARD ===== */
        .share-card {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 16px 18px;
            margin-bottom: 20px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
        }

        .share-card-title {
            font-size: 15px;
            font-weight: 700;
            color: #1F3B63;
            margin: 0 0 4px;
        }

        .share-card-desc {
            font-size: 11px;
            color: #6B7280;
            margin: 0 0 14px;
        }

        .share-form-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 12px;
            margin-bottom: 12px;
        }

        .form-control {
            width: 100%;
            padding: 8px 12px;
            border: 1px solid #DDE0E8;
            background: #F9F7FF;
            border-radius: 6px;
            font-size: 12px;
            color: #1F2A44;
            box-sizing: border-box;
            outline: none;
        }

        .form-control:focus {
            border-color: #1F3B63;
            background: #FFFFFF;
        }

        .target-options-box {
            background: #F9F7FF;
            border: 1px solid #DDE0E8;
            border-radius: 6px;
            padding: 12px 14px;
            margin-bottom: 14px;
        }

        .target-title {
            font-size: 12px;
            font-weight: 700;
            color: #1F3B63;
            margin-bottom: 8px;
        }

        .rbl-targets label {
            font-size: 12px;
            font-weight: 600;
            color: #1F2A44;
            margin-right: 18px;
            cursor: pointer;
        }

        .rbl-targets input[type="radio"] {
            margin-right: 6px;
            accent-color: #1F3B63;
            cursor: pointer;
        }

        .clients-multiselect-container {
            margin-top: 10px;
            padding-top: 10px;
            border-top: 1px dashed #DDE0E8;
        }

        .clients-multiselect-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 8px;
        }

        .clients-scroll-box {
            max-height: 140px;
            overflow-y: auto;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 6px;
            padding: 8px 12px;
        }

        .cbl-clients table {
            width: 100%;
        }

        .cbl-clients td {
            padding: 4px 0;
        }

        .cbl-clients label {
            font-size: 12px;
            color: #1F2A44;
            margin-left: 8px;
            cursor: pointer;
        }

        .cbl-clients input[type="checkbox"] {
            accent-color: #1F3B63;
            cursor: pointer;
        }

        .share-actions {
            display: flex;
            justify-content: flex-end;
            margin-top: 10px;
        }

        /* ===== DOCUMENT ROWS ===== */
        .shared-row {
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

        .shared-icon {
            width: 42px;
            height: 42px;
            flex-shrink: 0;
            border-radius: 6px;
            background-color: #EEF1FA;
            background-repeat: no-repeat;
            background-position: center;
            background-size: 21px 21px;
        }

        .shared-icon.icon-file {
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%231F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3E%3Cpath d='M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z'/%3E%3Cpath d='M14 2v6h6M8 13h8M8 17h8'/%3E%3C/svg%3E");
        }

        .shared-icon.icon-wallet {
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%231F3B63' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3E%3Cpath d='M20 12V8a2 2 0 0 0-2-2H5a2 2 0 0 1 0-4h12v4'/%3E%3Cpath d='M3 5v14a2 2 0 0 0 2 2h13a2 2 0 0 0 2-2v-4'/%3E%3Cpath d='M18 12a2 2 0 0 0 0 4h4v-4z'/%3E%3C/svg%3E");
        }

        .shared-name {
            flex: 1;
            min-width: 140px;
            color: #1F2A44;
            font-size: 15px;
            font-weight: 700;
        }

        .shared-name span {
            display: block;
            color: #6B7280;
            font-size: 11px;
            margin-top: 3px;
            font-weight: 600;
        }

        .client-pill {
            display: inline-block;
            background: #EEF1FA;
            color: #1F3B63;
            padding: 2px 8px;
            border-radius: 4px;
            font-size: 10px;
            font-weight: 700;
            margin-top: 4px;
        }

        .shared-button,
        .view-link {
            display: inline-block;
            font-family: Arial, Helvetica, sans-serif;
            font-size: 12px;
            font-weight: 700;
            padding: 8px 18px;
            border-radius: 6px;
            cursor: pointer;
            text-decoration: none;
            text-align: center;
        }

        .shared-button {
            border: 1px solid #0F2A4A;
            background: #0F2A4A;
            color: #FFFFFF;
        }

        .shared-button:hover {
            background: #1F3B63;
        }

        .view-link {
            border: 1px solid #1F3B63;
            background: #FFFFFF;
            color: #1F3B63;
        }

        .view-link:hover {
            background: #EEF1FA;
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

        .message {
            display: block;
            color: #1F3B63;
            font-size: 13px;
            margin-bottom: 14px;
        }

        @media (max-width: 650px) {
            .share-form-grid {
                grid-template-columns: 1fr;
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
                    CssClass="side-link active">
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
            <div class="shared-content">

                <div class="shared-header-bar">
                    <h2>Shared Documents</h2>
                    <div class="filter-group">
                        <span class="filter-label">Filter View:</span>
                        <asp:DropDownList ID="ddlFilterClient" runat="server"
                            CssClass="filter-select"
                            AutoPostBack="true"
                            OnSelectedIndexChanged="ddlFilterClient_SelectedIndexChanged">
                        </asp:DropDownList>
                    </div>
                </div>

                <div class="subtitle">
                    Manage and share important tax filings, audit sheets, and compliance documents with your clients.
                </div>

                <asp:Label ID="lblMessage" runat="server"
                    CssClass="message" Visible="false"
                    style="display:block; padding:12px 16px; border-radius:6px; margin-bottom:14px; font-size:13px; font-weight:600;"></asp:Label>

                <!-- SHARE DOCUMENT FORM CARD -->
                <div class="share-card">
                    <div class="share-card-title">Share a Document</div>
                    <div class="share-card-desc">Upload a document and select which client(s) will receive it in their portal.</div>

                    <div class="share-form-grid">
                        <div>
                            <label style="font-size:11px; font-weight:700; color:#1F3B63; display:block; margin-bottom:4px;">Document Title (Optional):</label>
                            <asp:TextBox ID="txtDocTitle" runat="server" CssClass="form-control" placeholder="e.g. GST Computation Sheet, ITR Filing" />
                        </div>
                        <div>
                            <label style="font-size:11px; font-weight:700; color:#1F3B63; display:block; margin-bottom:4px;">Select File:</label>
                            <asp:FileUpload ID="fileShared" runat="server" CssClass="form-control" accept=".pdf,.doc,.docx,.xls,.xlsx,.jpg,.jpeg,.png" />
                        </div>
                    </div>

                    <!-- CLIENT TARGET SELECTION -->
                    <div class="target-options-box">
                        <div class="target-title">Target Client(s):</div>

                        <asp:RadioButtonList ID="rblShareTarget" runat="server"
                            RepeatDirection="Horizontal"
                            CssClass="rbl-targets"
                            AutoPostBack="true"
                            OnSelectedIndexChanged="rblShareTarget_SelectedIndexChanged">
                            <asp:ListItem Value="CURRENT" Text="Current Selected Client" Selected="True" />
                            <asp:ListItem Value="ALL" Text="All Registered Clients" />
                            <asp:ListItem Value="MULTIPLE" Text="Select Specific Client(s)" />
                        </asp:RadioButtonList>

                        <asp:Panel ID="pnlClientSelection" runat="server" Visible="false" CssClass="clients-multiselect-container">
                            <div class="clients-multiselect-header">
                                <span style="font-size:11px; font-weight:700; color:#1F3B63;">Select Recipient Clients:</span>
                                <div>
                                    <asp:CheckBox ID="chkSelectAllClients" runat="server" Text="Select All"
                                        AutoPostBack="true" OnCheckedChanged="chkSelectAllClients_CheckedChanged"
                                        style="font-size:11px; font-weight:600; color:#1F3B63;" />
                                </div>
                            </div>
                            <div class="clients-scroll-box">
                                <asp:CheckBoxList ID="cblTargetClients" runat="server"
                                    CssClass="cbl-clients"
                                    RepeatLayout="Table">
                                </asp:CheckBoxList>
                            </div>
                        </asp:Panel>
                    </div>

                    <div class="share-actions">
                        <asp:Button ID="btnUpload" runat="server"
                            Text="Upload & Share"
                            CssClass="shared-button"
                            OnClick="btnUpload_Click" />
                    </div>
                </div>

                <!-- LIST OF SHARED DOCUMENTS -->
                <asp:Panel ID="pnlNoDocs" runat="server" Visible="false" CssClass="empty-doc-card">
                    No documents have been shared for the selected view.
                </asp:Panel>

                <asp:Repeater ID="rptShared" runat="server">
                    <ItemTemplate>
                        <div class="shared-row">

                            <div class='shared-icon <%# Eval("Name").ToString().ToUpper().Contains("GST") ? "icon-file" : "icon-wallet" %>'></div>

                            <div class="shared-name">
                                <%# Eval("Name") %>
                                <span class="client-pill">Client: <%# Eval("ClientName") %></span>
                                <span><%# Eval("FileName") %></span>
                            </div>

                            <a href='<%# ResolveUrl("~/DocumentViewer.aspx?id=" + Eval("DocumentId") + "&action=view") %>'
                                target="_blank"
                                class="view-link">View</a>
                            <a href='<%# ResolveUrl("~/DocumentViewer.aspx?id=" + Eval("DocumentId") + "&action=download") %>'
                                class="view-link"
                                style="margin-left:6px;">Download</a>

                        </div>
                    </ItemTemplate>
                </asp:Repeater>

            </div>
        </div>

    </div>

</asp:Content>
