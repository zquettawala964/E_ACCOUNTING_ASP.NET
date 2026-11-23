<%@ Page Title="Feedback - E-Accounting" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="Feedback.aspx.cs" Inherits="E_Accounting.Client.Feedback" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .feedback-item {
            padding: 12px;
            border: 1px solid #e5e7eb;
            border-radius: 6px;
            margin-bottom: 10px;
            background: #ffffff;
            transition: border-color .15s ease-in-out;
        }
        .feedback-item:hover {
            border-color: #cbd5e1;
        }
        .feedback-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 6px;
            gap: 8px;
            flex-wrap: wrap;
        }
        .feedback-category-badge {
            display: inline-block;
            font-size: 11px;
            font-weight: 700;
            padding: 2px 8px;
            border-radius: 12px;
            background: #eef2ff;
            color: #1e3a8a;
        }
        .feedback-date {
            font-size: 11px;
            color: #64748b;
        }
        .feedback-status-badge {
            display: inline-block;
            font-size: 10px;
            font-weight: 700;
            padding: 2px 7px;
            border-radius: 10px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        .status-submitted    { background: #fef3c7; color: #92400e; }
        .status-under-review { background: #dbeafe; color: #1e40af; }
        .status-responded    { background: #e0e7ff; color: #3730a3; }
        .status-closed       { background: #dcfce7; color: #166534; }
        .feedback-subject {
            font-size: 13px;
            font-weight: 700;
            color: #0f172a;
            margin-bottom: 4px;
        }
        .feedback-body {
            font-size: 12px;
            color: #334155;
            line-height: 1.5;
            white-space: pre-wrap;
            word-break: break-word;
        }
        .alert-success {
            background-color: #ecfdf5;
            color: #065f46;
            border: 1px solid #a7f3d0;
        }
        .alert-danger {
            background-color: #fef2f2;
            color: #991b1b;
            border: 1px solid #fecaca;
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="settings-workspace">
        <aside class="settings-sidebar support-sidebar">
            <a class="settings-back" href="Home.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M19 12H5 M12 19l-7-7 7-7"
                          fill="none" stroke="currentColor"
                          stroke-width="2" stroke-linecap="round"
                          stroke-linejoin="round"/>
                </svg>
                HELP &amp; SUPPORT
            </a>

            <a class="settings-link" href="FAQ.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M4 4h13a2 2 0 0 1 2 2v13H6a2 2 0 0 0-2 2z"
                          fill="none" stroke="currentColor"
                          stroke-width="1.8" stroke-linejoin="round"/>
                    <path d="M8 8a3 3 0 1 1 4 2.83c-1 .4-1.5 1-1.5 2.17 M10.5 16h.01"
                          fill="none" stroke="currentColor"
                          stroke-width="1.8" stroke-linecap="round"/>
                </svg>
                FAQ
            </a>

            <a class="settings-link" href="UserGuide.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M3 5.5c3-1.5 6-.8 9 1.5v14c-3-2.3-6-3-9-1.5z M21 5.5c-3-1.5-6-.8-9 1.5v14c3-2.3 6-3 9-1.5z"
                          fill="none" stroke="currentColor"
                          stroke-width="1.8" stroke-linejoin="round"/>
                </svg>
                User Guide
            </a>

            <a class="settings-link" href="ContactUs.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <rect x="3" y="5" width="18" height="14" rx="1"
                          fill="none" stroke="currentColor" stroke-width="1.8"/>
                    <path d="m4 7 8 6 8-6"
                          fill="none" stroke="currentColor"
                          stroke-width="1.8" stroke-linejoin="round"/>
                </svg>
                Contact Us
            </a>

            <a class="settings-link active" href="Feedback.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M4 4h16v13H9l-5 4z"
                          fill="none" stroke="currentColor"
                          stroke-width="1.8" stroke-linejoin="round"/>
                    <path d="M8 8h8 M8 11h8 M8 14h5"
                          fill="none" stroke="currentColor"
                          stroke-width="1.6" stroke-linecap="round"/>
                </svg>
                Feedback
            </a>

            <a class="settings-link" href="RateUs.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="m12 3 2.8 5.7 6.2.9-4.5 4.4 1.1 6.2-5.6-3-5.6 3 1.1-6.2L3 9.6l6.2-.9z"
                          fill="none" stroke="currentColor"
                          stroke-width="1.8" stroke-linejoin="round"/>
                </svg>
                Rate Us
            </a>

            <a class="settings-link" href="AboutUs.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <circle cx="12" cy="12" r="9"
                            fill="none" stroke="currentColor" stroke-width="1.8"/>
                    <path d="M12 11v5 M12 8h.01"
                          fill="none" stroke="currentColor"
                          stroke-width="2" stroke-linecap="round"/>
                </svg>
                About Us
            </a>

            <a class="settings-link" href="TermsAndConditions.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="m14 4 6 6 M4 20l6-6 M7 3l14 14 M3 7l14 14 M5 5l4-4 M15 19l4-4"
                          fill="none" stroke="currentColor"
                          stroke-width="1.8" stroke-linecap="round"
                          stroke-linejoin="round"/>
                </svg>
                Terms and Condition
            </a>

            <a class="settings-link" href="PrivacyPolicy.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M12 3 20 6v5c0 5-3.5 8-8 10-4.5-2-8-5-8-10V6z"
                          fill="none" stroke="currentColor"
                          stroke-width="1.8" stroke-linejoin="round"/>
                    <rect x="9" y="10" width="6" height="5" rx="1"
                          fill="none" stroke="currentColor" stroke-width="1.5"/>
                    <path d="M10 10V8.5a2 2 0 0 1 4 0V10"
                          fill="none" stroke="currentColor" stroke-width="1.5"/>
                </svg>
                Privacy Policy
            </a>
        </aside>

        <main class="settings-main">
            <h1 class="settings-title">Feedback</h1>
            <p class="settings-description">Your feedback helps us improve. Let us know your thoughts, suggestions, or issues.</p>

            <asp:Panel ID="pnlFeedbackMsg" runat="server" Visible="false" style="margin-bottom:14px;padding:12px 14px;border-radius:6px;font-size:12px;font-weight:600;">
                <asp:Label ID="lblFeedbackMessage" runat="server" />
            </asp:Panel>

            <section class="settings-card">
                <label class="settings-form-label" for="<%= ddlCategory.ClientID %>">Category</label>
                <asp:DropDownList ID="ddlCategory" runat="server" CssClass="settings-select">
                    <asp:ListItem Text="General Suggestion" Value="SUGGESTION" />
                    <asp:ListItem Text="Bug Report / Issue" Value="BUG_REPORT" />
                    <asp:ListItem Text="Service Experience" Value="SERVICE" />
                    <asp:ListItem Text="Customer Support" Value="SUPPORT" />
                    <asp:ListItem Text="General Feedback" Value="GENERAL" />
                    <asp:ListItem Text="Other" Value="OTHER" />
                </asp:DropDownList>

                <label class="settings-form-label" for="<%= txtSubject.ClientID %>" style="margin-top:10px;">Subject (Optional)</label>
                <asp:TextBox ID="txtSubject" runat="server" CssClass="settings-input" placeholder="Brief subject or summary..." MaxLength="200" />

                <label class="settings-form-label" for="<%= txtComments.ClientID %>" style="margin-top:10px;">Comments <span style="color:#ef4444;">*</span></label>
                <asp:TextBox ID="txtComments" runat="server" TextMode="MultiLine" Rows="4" CssClass="settings-textarea" placeholder="Tell us more about your experience or suggestion..." />
                <asp:RequiredFieldValidator ID="rfvComments" runat="server" ControlToValidate="txtComments"
                    ErrorMessage="Comments are required." Display="Dynamic" ForeColor="#B42318" Font-Size="11px"
                    ValidationGroup="ClientFeedbackGroup" />

                <asp:Button ID="btnSubmitFeedback" runat="server" Text="Submit Feedback" CssClass="settings-button"
                    OnClick="btnSubmitFeedback_Click" ValidationGroup="ClientFeedbackGroup" style="margin-top:12px;" />
            </section>

            <section class="settings-card" style="margin-top:16px;">
                <h3 class="settings-card-title" style="margin-bottom:12px;display:flex;align-items:center;justify-content:space-between;">
                    <span>My Submitted Feedback</span>
                    <asp:Label ID="lblHistoryCount" runat="server" style="font-size:11px;font-weight:600;background:#e9edff;color:#1d3b67;padding:2px 8px;border-radius:12px;" />
                </h3>

                <asp:Repeater ID="rptFeedbackHistory" runat="server">
                    <ItemTemplate>
                        <div class="feedback-item">
                            <div class="feedback-header">
                                <div style="display:flex;align-items:center;gap:6px;">
                                    <span class="feedback-category-badge"><%# FormatCategoryDisplay(Eval("feedback_category")) %></span>
                                    <span class='<%# GetStatusBadgeClass(Eval("feedback_status").ToString()) %>'>
                                        <%# FormatStatusDisplay(Eval("feedback_status")) %>
                                    </span>
                                </div>
                                <span class="feedback-date"><%# FormatDate(Eval("submitted_at")) %></span>
                            </div>
                            <%# !string.IsNullOrWhiteSpace(Eval("subject") as string) ? "<div class=\"feedback-subject\">" + HttpUtility.HtmlEncode(Eval("subject")) + "</div>" : "" %>
                            <div class="feedback-body"><%# HttpUtility.HtmlEncode(Eval("comments")) %></div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <asp:Panel ID="pnlNoFeedback" runat="server" Visible="false" style="text-align:center;padding:18px 0;color:#64748b;font-size:12px;">
                    You have not submitted any feedback yet.
                </asp:Panel>
            </section>
        </main>
    </div>

</asp:Content>
