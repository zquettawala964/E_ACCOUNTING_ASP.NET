<%@ Page Title="Feedback - E-Accounting" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="Feedback.aspx.cs" Inherits="E_Accounting.CA.Feedback" %>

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

        /* SIDEBAR */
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
            box-sizing: border-box;
        }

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

        /* CARDS & FORMS */
        .help-card {
            width: 100%;
            box-sizing: border-box;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 7px;
            padding: 16px 18px;
            margin-bottom: 18px;
            color: #1F2A44;
        }

        .card-header-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 14px;
            flex-wrap: wrap;
            gap: 8px;
        }

        .card-title-text {
            font-size: 15px;
            font-weight: 700;
            color: #1F3B63;
        }

        .field {
            margin-bottom: 12px;
        }

        .field label {
            display: block;
            font-size: 12px;
            font-weight: 700;
            color: #1F3B63;
            margin-bottom: 6px;
        }

        .field select,
        .field input,
        .field textarea {
            width: 100%;
            box-sizing: border-box;
            padding: 9px 10px;
            border: 1px solid #DDE0E8;
            border-radius: 5px;
            background: #FFFFFF;
            font-family: Arial, sans-serif;
            font-size: 12px;
            color: #1F2A44;
        }

        .field textarea {
            min-height: 80px;
            resize: vertical;
        }

        .btn {
            background: #0F2A4A;
            color: #FFFFFF;
            border: none;
            border-radius: 5px;
            padding: 10px 20px;
            font-size: 12px;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
            transition: background 0.15s ease-in-out;
        }

        .btn:hover {
            background: #1F3B63;
        }

        .alert-success {
            background-color: #ecfdf5;
            color: #065f46;
            border: 1px solid #a7f3d0;
            padding: 10px 14px;
            border-radius: 5px;
            margin-bottom: 12px;
            font-size: 12px;
            font-weight: 600;
        }

        .alert-danger {
            background-color: #fef2f2;
            color: #991b1b;
            border: 1px solid #fecaca;
            padding: 10px 14px;
            border-radius: 5px;
            margin-bottom: 12px;
            font-size: 12px;
            font-weight: 600;
        }

        /* INBOX TABLE & BADGES */
        .feedback-item-card {
            background: #fdfdfd;
            border: 1px solid #e2e8f0;
            border-radius: 6px;
            padding: 14px;
            margin-bottom: 12px;
            transition: border-color 0.15s ease;
        }

        .feedback-item-card:hover {
            border-color: #cbd5e1;
            background: #ffffff;
        }

        .feedback-meta {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 6px;
            flex-wrap: wrap;
            gap: 8px;
        }

        .user-badge {
            font-weight: 700;
            font-size: 12px;
            color: #1e293b;
        }

        .role-pill {
            font-size: 10px;
            padding: 2px 6px;
            border-radius: 4px;
            background: #e2e8f0;
            color: #334155;
            font-weight: 600;
            margin-left: 4px;
        }

        .cat-pill {
            font-size: 11px;
            padding: 2px 8px;
            border-radius: 12px;
            background: #eff6ff;
            color: #1d4ed8;
            font-weight: 700;
        }

        .status-pill {
            font-size: 10px;
            padding: 2px 8px;
            border-radius: 10px;
            font-weight: 700;
            text-transform: uppercase;
        }
        .status-submitted    { background: #fef3c7; color: #92400e; }
        .status-under-review { background: #dbeafe; color: #1e40af; }
        .status-responded    { background: #e0e7ff; color: #3730a3; }
        .status-closed       { background: #dcfce7; color: #166534; }

        .action-link {
            font-size: 11px;
            font-weight: 600;
            color: #2563eb;
            text-decoration: none;
            margin-left: 8px;
            cursor: pointer;
        }
        .action-link:hover {
            text-decoration: underline;
        }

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
            .settings-content {
                padding: 14px 12px 22px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="settings-layout">

        <!-- SIDEBAR -->
        <aside class="settings-sidebar">
            <div class="settings-sidebar-inner">

                <a href="EditProfile.aspx" class="sidebar-back">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    <span>Help &amp; Support</span>
                </a>

                <!-- FAQ -->
                <a href="FAQ.aspx" class="side-link">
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
                <a href="Feedback.aspx" class="side-link active">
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
        <main class="settings-content">
            <div class="settings-inner">

                <h2>Feedback Management</h2>
                <div class="subtitle">
                    Submit portal feedback and review client feedback submissions from the database.
                </div>

                <asp:Panel ID="pnlFeedbackMsg" runat="server" Visible="false">
                    <asp:Label ID="lblFeedbackMessage" runat="server" />
                </asp:Panel>

                <!-- SECTION 1: SUBMIT FEEDBACK -->
                <section class="help-card">
                    <div class="card-header-bar">
                        <span class="card-title-text">Submit Your Feedback</span>
                    </div>

                    <div class="field">
                        <label for="<%= ddlCaCategory.ClientID %>">Category</label>
                        <asp:DropDownList ID="ddlCaCategory" runat="server">
                            <asp:ListItem Text="General Suggestion" Value="SUGGESTION" />
                            <asp:ListItem Text="Bug Report / Issue" Value="BUG_REPORT" />
                            <asp:ListItem Text="Service Experience" Value="SERVICE" />
                            <asp:ListItem Text="Customer Support" Value="SUPPORT" />
                            <asp:ListItem Text="General Feedback" Value="GENERAL" />
                            <asp:ListItem Text="Other" Value="OTHER" />
                        </asp:DropDownList>
                    </div>

                    <div class="field">
                        <label for="<%= txtCaSubject.ClientID %>">Subject (Optional)</label>
                        <asp:TextBox ID="txtCaSubject" runat="server" placeholder="Brief summary of your feedback..." MaxLength="200" />
                    </div>

                    <div class="field">
                        <label for="<%= txtCaComments.ClientID %>">Comments <span style="color:#ef4444;">*</span></label>
                        <asp:TextBox ID="txtCaComments" runat="server" TextMode="MultiLine" placeholder="Tell us more about your experience or suggestion..." />
                        <asp:RequiredFieldValidator ID="rfvCaComments" runat="server" ControlToValidate="txtCaComments"
                            ErrorMessage="Comments are required." Display="Dynamic" ForeColor="#B42318" Font-Size="12px"
                            ValidationGroup="CaFeedbackGroup" />
                    </div>

                    <asp:Button ID="btnSubmitCaFeedback" runat="server" Text="Submit Feedback" CssClass="btn"
                        OnClick="btnSubmitCaFeedback_Click" ValidationGroup="CaFeedbackGroup" />
                </section>

                <!-- SECTION 2: CLIENT FEEDBACK INBOX -->
                <section class="help-card">
                    <div class="card-header-bar">
                        <span class="card-title-text">User Feedback Submissions</span>
                        <div style="display:flex;align-items:center;gap:10px;">
                            <asp:DropDownList ID="ddlFilterStatus" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlFilterStatus_SelectedIndexChanged" style="padding:4px 8px;font-size:11px;border:1px solid #DDE0E8;border-radius:4px;">
                                <asp:ListItem Text="All Statuses" Value="ALL" />
                                <asp:ListItem Text="Submitted" Value="SUBMITTED" />
                                <asp:ListItem Text="Under Review" Value="UNDER_REVIEW" />
                                <asp:ListItem Text="Responded" Value="RESPONDED" />
                                <asp:ListItem Text="Closed" Value="CLOSED" />
                            </asp:DropDownList>
                            <asp:Label ID="lblInboxCount" runat="server" style="font-size:11px;font-weight:700;background:#EEF1FA;color:#1F3B63;padding:3px 10px;border-radius:12px;" />
                        </div>
                    </div>

                    <asp:Repeater ID="rptFeedbackInbox" runat="server" OnItemCommand="rptFeedbackInbox_ItemCommand">
                        <ItemTemplate>
                            <div class="feedback-item-card">
                                <div class="feedback-meta">
                                    <div style="display:flex;align-items:center;gap:6px;flex-wrap:wrap;">
                                        <span class="user-badge"><%# HttpUtility.HtmlEncode(Eval("user_name")) %></span>
                                        <span class="role-pill"><%# Eval("user_type") %></span>
                                        <span class="cat-pill"><%# FormatCategoryDisplay(Eval("feedback_category")) %></span>
                                        <span class='<%# GetStatusClass(Eval("feedback_status").ToString()) %>'>
                                            <%# FormatStatusDisplay(Eval("feedback_status")) %>
                                        </span>
                                    </div>
                                    <div style="font-size:11px;color:#64748b;">
                                        <%# FormatDate(Eval("submitted_at")) %>
                                    </div>
                                </div>
                                <%# !string.IsNullOrWhiteSpace(Eval("subject") as string) ? "<div style=\"font-size:13px;font-weight:700;color:#0f172a;margin-bottom:4px;\">" + HttpUtility.HtmlEncode(Eval("subject")) + "</div>" : "" %>
                                <div style="font-size:12px;color:#334155;line-height:1.5;margin-bottom:8px;white-space:pre-wrap;word-break:break-word;">
                                    <%# HttpUtility.HtmlEncode(Eval("comments")) %>
                                </div>
                                <div style="display:flex;justify-content:space-between;align-items:center;padding-top:6px;border-top:1px dashed #e2e8f0;">
                                    <span style="font-size:11px;color:#64748b;"><%# HttpUtility.HtmlEncode(Eval("user_email")) %></span>
                                    <div>
                                        <asp:LinkButton ID="btnMarkReview" runat="server" CssClass="action-link" CommandName="SetUnderReview" CommandArgument='<%# Eval("feedback_id") %>' Visible='<%# Eval("feedback_status").ToString().ToUpper() == "SUBMITTED" %>'>
                                            Under Review
                                        </asp:LinkButton>
                                        <asp:LinkButton ID="btnMarkResponded" runat="server" CssClass="action-link" CommandName="SetResponded" CommandArgument='<%# Eval("feedback_id") %>' Visible='<%# Eval("feedback_status").ToString().ToUpper() != "RESPONDED" && Eval("feedback_status").ToString().ToUpper() != "CLOSED" %>'>
                                            Mark Responded
                                        </asp:LinkButton>
                                        <asp:LinkButton ID="btnMarkClosed" runat="server" CssClass="action-link" CommandName="SetClosed" CommandArgument='<%# Eval("feedback_id") %>' Visible='<%# Eval("feedback_status").ToString().ToUpper() != "CLOSED" %>'>
                                            Close
                                        </asp:LinkButton>
                                    </div>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>

                    <asp:Panel ID="pnlNoFeedbackData" runat="server" Visible="false" style="text-align:center;padding:24px 0;color:#64748b;font-size:12px;">
                        No feedback records found.
                    </asp:Panel>
                </section>

            </div>
        </main>

    </div>

</asp:Content>
