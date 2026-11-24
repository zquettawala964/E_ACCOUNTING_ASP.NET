<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="DocumentViewer.aspx.cs" Inherits="E_Accounting.DocumentViewer" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title><%= DocumentTitle %> - Document Preview</title>
    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            padding: 0;
            background-color: #eef2f6;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
            color: #1f2937;
        }

        /* TOP NAVIGATION / TOOLBAR */
        .viewer-toolbar {
            position: sticky;
            top: 0;
            z-index: 1000;
            background: #ffffff;
            border-bottom: 1px solid #d1d5db;
            padding: 10px 24px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            box-shadow: 0 1px 4px rgba(0, 0, 0, 0.05);
        }

        .viewer-title-group {
            display: flex;
            align-items: center;
            gap: 12px;
            min-width: 0;
        }

        .viewer-icon {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 36px;
            height: 36px;
            background: #e0e7ff;
            color: #1d3b67;
            border-radius: 6px;
            flex-shrink: 0;
        }

        .viewer-icon svg {
            width: 20px;
            height: 20px;
        }

        .viewer-title-text {
            min-width: 0;
        }

        .viewer-filename {
            font-size: 15px;
            font-weight: 700;
            color: #111827;
            margin: 0;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            max-width: 480px;
        }

        .viewer-badge {
            display: inline-block;
            font-size: 10px;
            font-weight: 700;
            text-transform: uppercase;
            padding: 2px 7px;
            border-radius: 4px;
            background: #dbeafe;
            color: #1e40af;
            letter-spacing: 0.5px;
            margin-top: 3px;
        }

        .viewer-actions {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .btn-toolbar {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-size: 12px;
            font-weight: 600;
            padding: 7px 14px;
            border-radius: 6px;
            text-decoration: none;
            cursor: pointer;
            transition: all 0.15s ease;
        }

        .btn-toolbar-primary {
            background: #1d3b67;
            color: #ffffff;
            border: 1px solid #1d3b67;
        }

        .btn-toolbar-primary:hover {
            background: #152b4d;
            color: #ffffff;
        }

        .btn-toolbar-secondary {
            background: #ffffff;
            color: #374151;
            border: 1px solid #d1d5db;
        }

        .btn-toolbar-secondary:hover {
            background: #f3f4f6;
            color: #111827;
        }

        /* DOCUMENT PREVIEW CONTAINER */
        .viewer-body {
            padding: 30px 16px 60px;
            display: flex;
            justify-content: center;
        }

        .doc-page-canvas {
            width: 100%;
            max-width: 850px;
            min-height: 1000px;
            background: #ffffff;
            border-radius: 4px;
            padding: 56px 64px;
            box-shadow: 0 4px 18px rgba(0, 0, 0, 0.08);
            border: 1px solid #e5e7eb;
            font-family: "Calibri", "Segoe UI", Arial, sans-serif;
            font-size: 14pt;
            line-height: 1.6;
            color: #2b2b2b;
            word-wrap: break-word;
        }

        /* DOCUMENT CONTENT TYPOGRAPHY */
        .doc-page-canvas h1,
        .doc-page-canvas h2,
        .doc-page-canvas h3,
        .doc-page-canvas h4 {
            color: #111827;
            margin-top: 24px;
            margin-bottom: 12px;
            font-weight: 700;
            line-height: 1.3;
        }

        .doc-page-canvas h1 { font-size: 24pt; border-bottom: 1px solid #e5e7eb; padding-bottom: 6px; }
        .doc-page-canvas h2 { font-size: 18pt; }
        .doc-page-canvas h3 { font-size: 14pt; }
        .doc-page-canvas h4 { font-size: 12pt; }

        .doc-page-canvas p {
            margin: 0 0 12px 0;
            line-height: 1.65;
        }

        .doc-page-canvas table {
            width: 100%;
            border-collapse: collapse;
            margin: 18px 0;
            font-size: 11pt;
        }

        .doc-page-canvas table,
        .doc-page-canvas th,
        .doc-page-canvas td {
            border: 1px solid #9ca3af;
        }

        .doc-page-canvas th {
            background-color: #f3f4f6;
            font-weight: 700;
            padding: 8px 12px;
            text-align: left;
        }

        .doc-page-canvas td {
            padding: 8px 12px;
            vertical-align: top;
        }

        .doc-page-canvas ul,
        .doc-page-canvas ol {
            margin: 0 0 14px 24px;
            padding: 0;
        }

        .doc-page-canvas li {
            margin-bottom: 5px;
            line-height: 1.6;
        }

        .doc-page-canvas img {
            max-width: 100%;
            height: auto;
            display: block;
            margin: 14px auto;
        }

        /* PRINT STYLES */
        @media print {
            .viewer-toolbar {
                display: none !important;
            }
            .viewer-body {
                padding: 0 !important;
            }
            .doc-page-canvas {
                box-shadow: none !important;
                border: none !important;
                padding: 0 !important;
                max-width: 100% !important;
            }
        }

        /* RESPONSIVE */
        @media (max-width: 650px) {
            .viewer-toolbar {
                flex-direction: column;
                align-items: flex-start;
                gap: 10px;
                padding: 10px 14px;
            }
            .viewer-actions {
                width: 100%;
                justify-content: flex-end;
            }
            .doc-page-canvas {
                padding: 24px 20px;
            }
        }
    </style>

    <!-- Optional docx client preview library enhancement -->
    <script src="https://cdn.jsdelivr.net/npm/docx-preview@0.1.15/dist/docx-preview.min.js"></script>
</head>
<body>
    <form id="form1" runat="server">

        <asp:Panel ID="pnlError" runat="server" Visible="false" style="padding: 30px; text-align: center;">
            <asp:Label ID="lblError" runat="server" ForeColor="#991B1B" style="font-size: 15px; font-weight: bold; background: #FEE2E2; border: 1px solid #FECACA; padding: 14px 20px; border-radius: 6px; display: inline-block;" />
        </asp:Panel>

        <asp:Panel ID="pnlWordViewer" runat="server" Visible="false">
            <!-- TOOLBAR -->
            <header class="viewer-toolbar">
                <div class="viewer-title-group">
                    <div class="viewer-icon">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/>
                            <path d="M14 2v6h6M8 13h8M8 17h8"/>
                        </svg>
                    </div>
                    <div class="viewer-title-text">
                        <h1 class="viewer-filename"><%= DocumentTitle %></h1>
                        <span class="viewer-badge"><%= DocumentFormatLabel %></span>
                    </div>
                </div>

                <div class="viewer-actions">
                    <button type="button" class="btn-toolbar btn-toolbar-secondary" onclick="window.print()">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="6 9 6 2 18 2 18 9"/>
                            <path d="M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"/>
                            <rect x="6" y="14" width="12" height="8"/>
                        </svg>
                        Print
                    </button>

                    <a href="DocumentViewer.aspx?id=<%= DocumentId %>&action=download" class="btn-toolbar btn-toolbar-primary">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/>
                            <polyline points="7 10 12 15 17 10"/>
                            <line x1="12" y1="15" x2="12" y2="3"/>
                        </svg>
                        Download Original
                    </a>
                </div>
            </header>

            <!-- DOCUMENT VIEWER BODY -->
            <div class="viewer-body">
                <article class="doc-page-canvas" id="docCanvas">
                    <!-- High fidelity rendered document content -->
                    <asp:Literal ID="litDocContent" runat="server" />
                </article>
            </div>

            <!-- Client-side enhancement if docx-preview is loaded -->
            <script type="text/javascript">
                (function () {
                    var docId = <%= DocumentId %>;
                    var docExt = '<%= DocumentExtension %>'.toLowerCase();

                    if (docExt === '.docx' && typeof docx !== 'undefined' && docx.renderAsync) {
                        fetch('DocumentViewer.aspx?id=' + docId + '&action=raw')
                            .then(function (res) {
                                if (res.ok) return res.arrayBuffer();
                                throw new Error('Network error');
                            })
                            .then(function (buffer) {
                                var container = document.getElementById('docCanvas');
                                if (container) {
                                    container.innerHTML = ''; // Replace fallback with full canvas
                                    docx.renderAsync(buffer, container, null, {
                                        className: 'docx-rendered',
                                        inWrapper: false,
                                        ignoreWidth: false,
                                        ignoreHeight: false
                                    }).catch(function (err) {
                                        console.warn('docx-preview fallback active:', err);
                                    });
                                }
                            })
                            .catch(function (err) {
                                // Server-side rendered HTML fallback remains displayed cleanly
                                console.log('Using server-side preview fallback.');
                            });
                    }
                })();
            </script>
        </asp:Panel>

    </form>
</body>
</html>
