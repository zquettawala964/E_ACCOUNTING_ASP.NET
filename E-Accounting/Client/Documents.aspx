<%@ Page Title="" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="Documents.aspx.cs" Inherits="E_Accounting.Client.Documents" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">

   <style>

        /* =========================================
           MY DOCUMENTS PAGE
           ========================================= */

        .documents-page {
            display: flex;
            width: 100%;
            min-height: 190px;
            background: #f0f2ff;
            color: #1d3b67;
            font-family: Arial, Helvetica, sans-serif;
        }

        /* LEFT DOCUMENT SIDEBAR */

        .documents-sidebar {
            width: 155px;
            min-width: 155px;
            background: #ffffff;
            border-right: 1px solid #dce0e8;
            padding-bottom: 15px;
        }

        .documents-back {
            display: block;
            padding: 13px 12px;
            margin-bottom: 10px;
            color: #111111;
            font-size: 13px;
            font-weight: bold;
            text-decoration: none;
        }

        .documents-back:hover {
            color: #1d3b67;
        }

        .documents-sidebar-link {
            display: flex;
            align-items: center;
            gap: 7px;
            padding: 11px 12px;
            color: #111111;
            font-size: 11px;
            text-decoration: none;
        }

        .documents-sidebar-link:hover,
        .documents-sidebar-link.active {
            background: #f0f2ff;
            color: #1d3b67;
        }

        .documents-sidebar-icon {
            font-size: 13px;
        }

        /* MAIN DOCUMENT CONTENT */

        .documents-main {
            flex: 1;
            min-width: 0;
            padding: 10px 14px 15px;
        }

        .documents-title {
            margin: 0;
            color: #1d3b67;
            font-size: 21px;
            font-weight: bold;
            line-height: 1.3;
        }

        .documents-description {
            margin: 3px 0 15px;
            color: #555b68;
            font-size: 9px;
            line-height: 1.5;
        }

        /* TOP ALERT BANNER */
        .document-alert {
            display: block;
            padding: 10px 14px;
            border-radius: 6px;
            margin-bottom: 14px;
            font-size: 12px;
            font-weight: 600;
        }

        /* UPLOAD SECTION CARD */
        .document-upload-card {
            background: #ffffff;
            border: 1px solid #d8dce5;
            border-radius: 6px;
            padding: 12px 14px;
            margin-bottom: 16px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.03);
        }

        .document-upload-card-title {
            margin: 0 0 8px;
            font-size: 13px;
            font-weight: bold;
            color: #102f59;
        }

        .document-upload-fields {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            align-items: center;
        }

        .document-control {
            padding: 5px 8px;
            border: 1px solid #1d3b67;
            border-radius: 4px;
            font-size: 11px;
            color: #1d3b67;
            background: #fff;
            outline: none;
        }

        /* TWO DOCUMENT SECTIONS */

        .documents-sections {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 12px;
        }

        .document-section {
            min-width: 0;
        }

        .document-section-title {
            margin: 0 0 10px;
            color: #102f59;
            font-size: 14px;
            font-weight: bold;
        }

        .document-cards-list {
            display: flex;
            flex-direction: column;
            gap: 10px;
        }

        /* DOCUMENT CARD */

        .document-card {
            min-width: 0;
            padding: 10px;
            background: #ffffff;
            border: 1px solid #d8dce5;
            border-radius: 4px;
            box-shadow: 0 1px 2px rgba(0, 0, 0, 0.03);
        }

        .document-card-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 4px;
        }

        .document-card-icon {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 26px;
            height: 26px;
            border-radius: 4px;
            background: #e8ebf2;
            color: #1d3b67;
        }

        .document-card-icon svg {
            width: 18px;
            height: 18px;
        }

        .doc-badge {
            display: inline-block;
            font-size: 9px;
            font-weight: bold;
            padding: 2px 7px;
            border-radius: 4px;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }

        .badge-requested {
            background: #FEF3C7;
            color: #92400E;
            border: 1px solid #FDE68A;
        }

        .badge-under_review {
            background: #DBEAFE;
            color: #1E40AF;
            border: 1px solid #BFDBFE;
        }

        .badge-verified {
            background: #D1FAE5;
            color: #065F46;
            border: 1px solid #A7F3D0;
        }

        .badge-rejected {
            background: #FEE2E2;
            color: #991B1B;
            border: 1px solid #FECACA;
        }

        .badge-pending {
            background: #F3F4F6;
            color: #4B5563;
            border: 1px solid #E5E7EB;
        }

        .document-card-title {
            margin: 6px 0 4px;
            color: #20283a;
            font-size: 12px;
            font-weight: 700;
        }

        .document-card-meta {
            margin: 0 0 10px;
            color: #6B7280;
            font-size: 10px;
        }

        /* CARD BUTTONS */

        .document-card-actions {
            display: flex;
            gap: 6px;
        }

        .document-button {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            flex: 1;
            min-width: 0;
            min-height: 24px;
            padding: 4px 8px;
            border: 1px solid #1d3b67;
            border-radius: 4px;
            background: #ffffff;
            color: #1d3b67;
            font-family: Arial, Helvetica, sans-serif;
            font-size: 10px;
            font-weight: bold;
            text-align: center;
            text-decoration: none;
            cursor: pointer;
            box-sizing: border-box;
        }

        .document-button-primary {
            background: #1d3b67;
            color: #ffffff;
        }

        .document-button:hover {
            background: #e9edff;
            color: #1d3b67;
        }

        .document-button-primary:hover {
            background: #173052;
            color: #ffffff;
        }

        .document-empty-card {
            background: #ffffff;
            border: 1px dashed #d8dce5;
            border-radius: 4px;
            padding: 16px;
            text-align: center;
            color: #6B7280;
            font-size: 11px;
        }

        /* RESPONSIVE */

        @media (max-width: 650px) {

            .documents-page {
                min-height: 0;
            }

            .documents-sidebar {
                width: 125px;
                min-width: 125px;
            }

            .documents-back {
                font-size: 11px;
                padding: 12px 8px;
            }

            .documents-sidebar-link {
                font-size: 10px;
                padding: 10px 8px;
            }

            .documents-main {
                padding: 12px 10px;
            }

            .documents-sections {
                grid-template-columns: 1fr;
                gap: 18px;
            }

            .documents-title {
                font-size: 19px;
            }

        }

        @media (max-width: 420px) {

            .documents-sidebar {
                width: 105px;
                min-width: 105px;
            }

            .documents-sidebar-link {
                align-items: flex-start;
                font-size: 9px;
            }

            .documents-main {
                padding: 10px 7px;
            }

        }

    </style>

</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

  <div class="documents-page">

        <!-- LEFT SIDEBAR -->

        <aside class="documents-sidebar">

            <a href="Home.aspx" class="documents-back">
                <span class="documents-back-arrow"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" style="width:14px;height:14px;display:inline-block;vertical-align:middle;margin-right:4px;"><path d="M19 12H5M12 19l-7-7 7-7"/></svg></span>
                <span>DOCUMENTS</span>
            </a>

            <a href="Documents.aspx"
               class="documents-sidebar-link active">

                <span class="documents-sidebar-icon">
                    <svg xmlns="http://www.w3.org/2000/svg"
                         width="18" height="18" viewBox="0 0 24 24"
                         fill="none" stroke="currentColor"
                         stroke-width="2" stroke-linecap="round"
                         stroke-linejoin="round">
                        <path d="M3 6.5A1.5 1.5 0 0 1 4.5 5H10l2 2h7.5A1.5 1.5 0 0 1 21 8.5v10a1.5 1.5 0 0 1-1.5 1.5h-15A1.5 1.5 0 0 1 3 18.5z"/>
                    </svg>
                </span>

                <span>My Documents</span>

            </a>

            <a href="ReceivedDocuments.aspx"
               class="documents-sidebar-link">

                <span class="documents-sidebar-icon">
                    <svg xmlns="http://www.w3.org/2000/svg"
                         width="18" height="18" viewBox="0 0 24 24"
                         fill="none" stroke="currentColor"
                         stroke-width="2" stroke-linecap="round"
                         stroke-linejoin="round">
                        <rect x="3" y="5" width="18" height="14" rx="1.5"/>
                        <path d="M3 12h4l2 3h6l2-3h4"/>
                    </svg>
                </span>

                <span>Received Documents</span>

            </a>

        </aside>

        <!-- MAIN CONTENT -->

        <main class="documents-main">

            <h1 class="documents-title">
                My Documents
            </h1>

            <p class="documents-description">
                Manage and organize your essential business and personal documentation.
            </p>

            <!-- TOP ALERT BANNER -->
            <asp:Label ID="lblAlert" runat="server" Visible="false" CssClass="document-alert" />

            <!-- UPLOAD DOCUMENT CARD -->
            <div class="document-upload-card">
                <div class="document-upload-card-title">Upload New Document</div>
                <div class="document-upload-fields">
                    <asp:DropDownList ID="ddlDocType" runat="server" CssClass="document-control" onchange="onDocTypeChanged()">
                        <asp:ListItem Value="Aadhaar Card" Text="Aadhaar Card" />
                        <asp:ListItem Value="PAN Card" Text="PAN Card" />
                        <asp:ListItem Value="Bank Statement" Text="Bank Statement" />
                        <asp:ListItem Value="GST Certificate" Text="GST Certificate" />
                        <asp:ListItem Value="Income Proof" Text="Income Proof / Form 16" />
                        <asp:ListItem Value="Other" Text="Other Document" />
                    </asp:DropDownList>

                    <asp:TextBox ID="txtCustomDocName" runat="server" placeholder="Enter document name" CssClass="document-control" style="display:none;" />

                    <asp:FileUpload ID="fileUpload" runat="server" CssClass="document-control" accept=".pdf,.jpg,.jpeg,.png,.doc,.docx" />

                    <asp:Button ID="btnUploadDoc" runat="server" Text="Upload" CssClass="document-button document-button-primary" style="flex:0 0 auto; padding:5px 16px; min-height:28px;" OnClick="btnUploadDoc_Click" />
                </div>
            </div>

            <div class="documents-sections">

                <!-- PRIORITY ATTENTION (Requests & Under Review) -->

                <section class="document-section">

                    <h2 class="document-section-title">
                        Priority Attention
                    </h2>

                    <div class="document-cards-list">

                        <asp:Panel ID="pnlNoPriority" runat="server" Visible="false" CssClass="document-empty-card">
                            No pending requests. All submitted documents are up to date.
                        </asp:Panel>

                        <asp:Repeater ID="rptPriorityAttention" runat="server">
                            <ItemTemplate>
                                <div class="document-card">
                                    <div class="document-card-header">
                                        <div class="document-card-icon">
                                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                                <rect x="3" y="7" width="18" height="14" rx="1"/>
                                                <path d="M9 7V3h6v4"/>
                                                <circle cx="8" cy="12" r="1.5"/>
                                                <path d="M6 17v-1a2 2 0 0 1 4 0v1"/>
                                                <path d="M13 12h4M13 16h4"/>
                                            </svg>
                                        </div>
                                        <span class='doc-badge <%# GetStatusBadgeClass(Eval("Status").ToString()) %>'>
                                            <%# FormatStatusText(Eval("Status").ToString()) %>
                                        </span>
                                    </div>

                                    <h3 class="document-card-title">
                                        <%# Eval("Title") %>
                                    </h3>

                                    <div class="document-card-meta">
                                        <%# !string.IsNullOrEmpty(Convert.ToString(Eval("OriginalFileName"))) ? Eval("OriginalFileName") : "Requested by CA" %>
                                    </div>

                                    <div class="document-card-actions">
                                        <%# Convert.ToInt64(Eval("DocumentId")) > 0 ? 
                                            "<a href='" + ResolveUrl("~/DocumentViewer.aspx?id=" + Eval("DocumentId") + "&action=view") + "' target='_blank' class='document-button document-button-primary'>View</a>" +
                                            "<a href='" + ResolveUrl("~/DocumentViewer.aspx?id=" + Eval("DocumentId") + "&action=download") + "' class='document-button'>Download</a>" : 
                                            "" %>

                                        <button type="button" class="document-button" onclick="selectUploadFor('<%# Eval("Title") %>')">
                                            <%# Convert.ToInt64(Eval("DocumentId")) > 0 ? "Re-Upload" : "Upload" %>
                                        </button>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>

                    </div>

                </section>

                <!-- PRIORITY ARCHIVES (Verified Documents) -->

                <section class="document-section">

                    <h2 class="document-section-title">
                        Priority Archives
                    </h2>

                    <div class="document-cards-list">

                        <asp:Panel ID="pnlNoArchives" runat="server" Visible="false" CssClass="document-empty-card">
                            No verified documents archived yet.
                        </asp:Panel>

                        <asp:Repeater ID="rptPriorityArchives" runat="server">
                            <ItemTemplate>
                                <div class="document-card">
                                    <div class="document-card-header">
                                        <div class="document-card-icon">
                                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                                <path d="M5 3v18h14V3l-2 2-2-2-3 2-2-2-3 2z"/>
                                                <path d="M9 9h6M9 13h6M9 17h4"/>
                                                <circle cx="16" cy="17" r=".5"/>
                                            </svg>
                                        </div>
                                        <span class="doc-badge badge-verified">
                                            VERIFIED
                                        </span>
                                    </div>

                                    <h3 class="document-card-title">
                                        <%# Eval("Title") %>
                                    </h3>

                                    <div class="document-card-meta">
                                        Verified &bull; <%# Eval("OriginalFileName") %>
                                    </div>

                                    <div class="document-card-actions">
                                        <a href='<%# ResolveUrl("~/DocumentViewer.aspx?id=" + Eval("DocumentId") + "&action=view") %>' target="_blank" class="document-button document-button-primary">
                                            View
                                        </a>

                                        <a href='<%# ResolveUrl("~/DocumentViewer.aspx?id=" + Eval("DocumentId") + "&action=download") %>' class="document-button">
                                            Download
                                        </a>

                                        <button type="button" class="document-button" onclick="selectUploadFor('<%# Eval("Title") %>')">
                                            Re-Upload
                                        </button>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>

                    </div>

                </section>

            </div>

        </main>

    </div>

    <script type="text/javascript">
        function onDocTypeChanged() {
            var ddl = document.getElementById('<%= ddlDocType.ClientID %>');
            var txt = document.getElementById('<%= txtCustomDocName.ClientID %>');
            if (ddl && txt) {
                txt.style.display = (ddl.value === "Other") ? "inline-block" : "none";
            }
        }

        function selectUploadFor(docName) {
            var ddl = document.getElementById('<%= ddlDocType.ClientID %>');
            var txt = document.getElementById('<%= txtCustomDocName.ClientID %>');
            var fu = document.getElementById('<%= fileUpload.ClientID %>');
            if (!ddl) return;

            var found = false;
            for (var i = 0; i < ddl.options.length; i++) {
                if (ddl.options[i].value.toLowerCase() === docName.toLowerCase()) {
                    ddl.selectedIndex = i;
                    found = true;
                    break;
                }
            }

            if (!found) {
                ddl.value = "Other";
                if (txt) {
                    txt.style.display = "inline-block";
                    txt.value = docName;
                }
            } else {
                if (txt) txt.style.display = "none";
            }

            if (fu) {
                fu.scrollIntoView({ behavior: 'smooth', block: 'center' });
                fu.click();
            }
        }
    </script>

</asp:Content>
