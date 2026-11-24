<%@ Page Title="" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="ReceivedDocuments.aspx.cs" Inherits="E_Accounting.Client.ReceivedDocuments" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">

     <style>

        /* =========================================
           RECEIVED DOCUMENTS PAGE
           ========================================= */

        .received-page {
            display: flex;
            width: 100%;
            min-height: 190px;
            background: #f0f2ff;
            color: #1d3b67;
            font-family: Arial, Helvetica, sans-serif;
        }

        /* LEFT SIDEBAR */

        .received-sidebar {
            width: 155px;
            min-width: 155px;
            background: #ffffff;
            border-right: 1px solid #dce0e8;
            padding-bottom: 15px;
        }

        .received-back {
            display: block;
            padding: 13px 12px;
            margin-bottom: 10px;
            color: #111111;
            font-size: 13px;
            font-weight: bold;
            text-decoration: none;
        }

        .received-back:hover {
            color: #1d3b67;
        }

        .received-sidebar-link {
            display: flex;
            align-items: center;
            gap: 7px;
            padding: 11px 12px;
            color: #111111;
            font-size: 11px;
            text-decoration: none;
        }

        .received-sidebar-link:hover,
        .received-sidebar-link.active {
            background: #f0f2ff;
            color: #1d3b67;
        }

        /* MAIN CONTENT */

        .received-main {
            flex: 1;
            min-width: 0;
            padding: 10px 14px 15px;
        }

        .received-title {
            margin: 0;
            color: #1d3b67;
            font-size: 21px;
            font-weight: bold;
            line-height: 1.3;
        }

        .received-description {
            margin: 3px 0 15px;
            color: #555b68;
            font-size: 9px;
            line-height: 1.5;
        }

        /* TOP ALERT BANNER */
        .received-alert {
            display: block;
            padding: 10px 14px;
            border-radius: 6px;
            margin-bottom: 14px;
            font-size: 12px;
            font-weight: 600;
        }

        /* TWO SECTIONS */

        .received-sections {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 12px;
        }

        .received-section {
            min-width: 0;
        }

        .received-section-title {
            margin: 0 0 10px;
            color: #102f59;
            font-size: 14px;
            font-weight: bold;
        }

        .received-cards-list {
            display: flex;
            flex-direction: column;
            gap: 10px;
        }

        /* DOCUMENT CARD */

        .received-card {
            min-width: 0;
            padding: 10px;
            background: #ffffff;
            border: 1px solid #d8dce5;
            border-radius: 4px;
            box-shadow: 0 1px 2px rgba(0, 0, 0, 0.03);
        }

        .received-card-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 4px;
        }

        .received-card-icon {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 26px;
            height: 26px;
            border-radius: 4px;
            background: #e8ebf2;
            color: #1d3b67;
        }

        .received-card-icon svg {
            width: 18px;
            height: 18px;
        }

        .received-card-title {
            margin: 6px 0 3px;
            color: #20283a;
            font-size: 12px;
            font-weight: 700;
        }

        .received-card-meta {
            margin: 0 0 10px;
            color: #6B7280;
            font-size: 10px;
        }

        /* BUTTONS */

        .received-card-actions {
            display: flex;
            gap: 6px;
        }

        .received-button {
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

        .received-button-primary {
            background: #1d3b67;
            color: #ffffff;
        }

        .received-button:hover {
            background: #e9edff;
            color: #1d3b67;
        }

        .received-button-primary:hover {
            background: #173052;
            color: #ffffff;
        }

        .received-empty-card {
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

            .received-page {
                min-height: 0;
            }

            .received-sidebar {
                width: 125px;
                min-width: 125px;
            }

            .received-back {
                font-size: 11px;
                padding: 12px 8px;
            }

            .received-sidebar-link {
                font-size: 10px;
                padding: 10px 8px;
            }

            .received-main {
                padding: 12px 10px;
            }

            .received-sections {
                grid-template-columns: 1fr;
                gap: 18px;
            }

            .received-title {
                font-size: 19px;
            }

        }

        @media (max-width: 420px) {

            .received-sidebar {
                width: 105px;
                min-width: 105px;
            }

            .received-sidebar-link {
                align-items: flex-start;
                font-size: 9px;
            }

            .received-main {
                padding: 10px 7px;
            }

        }

    </style>

</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

   <div class="received-page">

        <!-- LEFT SIDEBAR -->

        <aside class="received-sidebar">

            <a href="Home.aspx" class="received-back">
                <span class="received-back-arrow"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" style="width:14px;height:14px;display:inline-block;vertical-align:middle;margin-right:4px;"><path d="M19 12H5M12 19l-7-7 7-7"/></svg></span>
                <span>DOCUMENTS</span>
            </a>

            <a href="Documents.aspx"
               class="received-sidebar-link">

                <span>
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
               class="received-sidebar-link active">

                <span>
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

        <main class="received-main">

            <h1 class="received-title">
                Received Documents
            </h1>

            <p class="received-description">
                Manage and organize your essential business and personal documentation.
            </p>

            <!-- TOP ALERT BANNER -->
            <asp:Label ID="lblAlert" runat="server" Visible="false" CssClass="received-alert" />

            <div class="received-sections">

                <!-- PRIORITY ATTENTION (Recent Shared Documents) -->

                <section class="received-section">

                    <h2 class="received-section-title">
                        Priority Attention
                    </h2>

                    <div class="received-cards-list">

                        <asp:Panel ID="pnlNoAttention" runat="server" Visible="false" CssClass="received-empty-card">
                            No recent documents received from your CA.
                        </asp:Panel>

                        <asp:Repeater ID="rptAttention" runat="server" OnItemCommand="rptDocuments_ItemCommand">
                            <ItemTemplate>
                                <div class="received-card">
                                    <div class="received-card-header">
                                        <div class="received-card-icon">
                                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                                <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/>
                                                <path d="M14 2v6h6M8 13h8M8 17h8"/>
                                            </svg>
                                        </div>
                                    </div>

                                    <h3 class="received-card-title">
                                        <%# Eval("document_title") %>
                                    </h3>

                                    <div class="received-card-meta">
                                        <%# Eval("original_file_name") %> &bull; <%# FormatFileSize(Eval("file_size_bytes")) %>
                                    </div>

                                    <div class="received-card-actions">
                                        <a href='<%# ResolveUrl("~/DocumentViewer.aspx?id=" + Eval("document_id") + "&action=view") %>' target='_blank' class='received-button received-button-primary'>View</a>
                                        <a href='<%# ResolveUrl("~/DocumentViewer.aspx?id=" + Eval("document_id") + "&action=download") %>' class='received-button'>Download</a>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>

                    </div>

                </section>

                <!-- PRIORITY ARCHIVES (Older Shared Documents) -->

                <section class="received-section">

                    <h2 class="received-section-title">
                        Priority Archives
                    </h2>

                    <div class="received-cards-list">

                        <asp:Panel ID="pnlNoArchives" runat="server" Visible="false" CssClass="received-empty-card">
                            No archived compliance files.
                        </asp:Panel>

                        <asp:Repeater ID="rptArchives" runat="server" OnItemCommand="rptDocuments_ItemCommand">
                            <ItemTemplate>
                                <div class="received-card">
                                    <div class="received-card-header">
                                        <div class="received-card-icon">
                                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                                <path d="M5 3v18h14V3l-2 2-2-2-3 2-2-2-3 2z"/>
                                                <path d="M9 9h6M9 13h6M9 17h4"/>
                                                <circle cx="16" cy="17" r=".5"/>
                                            </svg>
                                        </div>
                                    </div>

                                    <h3 class="received-card-title">
                                        <%# Eval("document_title") %>
                                    </h3>

                                    <div class="received-card-meta">
                                        <%# Eval("original_file_name") %> &bull; <%# FormatFileSize(Eval("file_size_bytes")) %>
                                    </div>

                                    <div class="received-card-actions">
                                        <a href='<%# ResolveUrl("~/DocumentViewer.aspx?id=" + Eval("document_id") + "&action=view") %>' target='_blank' class='received-button received-button-primary'>View</a>
                                        <a href='<%# ResolveUrl("~/DocumentViewer.aspx?id=" + Eval("document_id") + "&action=download") %>' class='received-button'>Download</a>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>

                    </div>

                </section>

            </div>

        </main>

    </div>

</asp:Content>
