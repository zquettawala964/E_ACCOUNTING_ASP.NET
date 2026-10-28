<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="AddCalendar.aspx.cs" Inherits="E_Accounting.CA.AddCalendar" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        /* ensure full-height environment so vertical flex sizing works reliably */
        html, body, form { height: 100%; }

        .client-layout {
            display: flex;
            align-items: stretch;
            background: #F7F6FD;
            margin: -25px -20px -60px -20px;
            min-height: calc(100vh - 85px);
            font-family: Arial, sans-serif;
        }

        /* SIDEBAR - KEEP EXACT SIZE */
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
            font-size: 18px;
            font-weight: 700;
            text-transform: uppercase;
            line-height: 1.3;
        }

        .sidebar-back svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }

        /* MAIN CONTENT - SMALLER */
        .client-content {
            flex: 1;
            min-width: 0;
            padding: 22px 24px 28px;
            /* make content a vertical flex container so children can stretch */
            display: flex;
            flex-direction: column;
        }

        .add-content {
            width: 100%;
            max-width: 100%;
        }

        .add-content h2 {
            color: #1F3B63;
            font-size: 28px;
            font-weight: 700;
            margin: 0 0 6px;
        }

        .subtitle {
            font-size: 12px;
            color: #6B7280;
            margin-bottom: 18px;
            line-height: 1.5;
        }

        /* FORM CARD */
        .form-card {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 20px 22px;
            align-self: stretch;
            width: 100%;
            max-width: none;
            box-sizing: border-box;
            overflow-wrap: break-word;
        }

        .field {
            margin-bottom: 16px;
        }

        .field label {
            display: block;
            font-size: 13px;
            font-weight: 700;
            color: #1F2A44;
            margin-bottom: 6px;
        }

        .text-input {
            width: 100%;
            box-sizing: border-box;
            padding: 10px 12px;
            border: 1px solid #DDE0E8;
            background: #FFFFFF;
            border-radius: 5px;
            font-size: 13px;
            color: #1F2A44;
            font-family: Arial, sans-serif;
        }

        .text-input:focus {
            outline: none;
            border-color: #1F3B63;
            box-shadow: 0 0 0 2px #EEF1FA;
        }

        .save-button {
            background: #1F3B63;
            color: #FFFFFF;
            border: none;
            padding: 10px 18px;
            border-radius: 5px;
            cursor: pointer;
            font-size: 13px;
            font-weight: 700;
        }

        .save-button:hover {
            background: #162C4B;
        }

        .message {
            display: block;
            margin-top: 12px;
            font-size: 13px;
            color: #1F3B63;
            font-weight: 700;
        }

        .validation {
            display: block;
            color: #C62828;
            font-size: 12px;
            margin-top: 5px;
        }

        /* MOBILE - SIDEBAR SIZE UNCHANGED */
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

            .sidebar-back {
                font-size: 18px;
            }

            .client-content {
                padding: 14px 12px 22px;
            }

            .add-content h2 {
                font-size: 23px;
            }

            .subtitle {
                font-size: 11px;
                margin-bottom: 14px;
            }

            .form-card {
                padding: 14px;
            }

            .field {
                margin-bottom: 14px;
            }

            .field label {
                font-size: 12px;
            }

            .text-input {
                font-size: 12px;
                padding: 9px 10px;
            }

            .save-button {
                font-size: 12px;
                padding: 9px 13px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="client-layout">

        <!-- SIDEBAR -->
        <aside class="client-sidebar">
            <div class="client-sidebar-inner">
                <a href="Calendar.aspx" class="sidebar-back">
                    <svg viewBox="0 0 24 24" fill="none"
                        stroke="currentColor" stroke-width="2.5"
                        stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7" />
                    </svg>
                    <span>Calendar</span>
                </a>
            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="client-content">
            <div class="add-content">

                <h2>Add Calendar</h2>
                <div class="subtitle">
                    Create a calendar event by entering its title and date.
                </div>

                <asp:Label ID="lblMessage" runat="server"
                    CssClass="message" Visible="false"
                    style="display:block; padding:12px 16px; border-radius:6px; margin-bottom:14px; font-size:13px; font-weight:600;" />

                <div class="form-card">
                    <div class="form-inner">

                    <div class="field">
                        <label for="<%= txtTitle.ClientID %>">Event Title</label>

                        <asp:TextBox ID="txtTitle" runat="server"
                            CssClass="text-input"
                            MaxLength="100"
                            placeholder="Enter event title (e.g. GSTR-3B Return Deadline)" />

                        <asp:RequiredFieldValidator ID="rfvCalTitle"
                            runat="server"
                            ControlToValidate="txtTitle"
                            ErrorMessage="Event title is required."
                            Display="Dynamic"
                            ValidationGroup="CalGroup"
                            CssClass="validation" />
                    </div>

                    <div class="field">
                        <label for="<%= ddlEventType.ClientID %>">Event Category</label>
                        <asp:DropDownList ID="ddlEventType" runat="server" CssClass="text-input">
                            <asp:ListItem Value="GST_DUE_DATE" Text="GST Filing Due Date" />
                            <asp:ListItem Value="TAX_DUE_DATE" Text="Income Tax / Advance Tax Due Date" />
                            <asp:ListItem Value="PAYMENT_DUE_DATE" Text="Payment Due Date" />
                            <asp:ListItem Value="PAYROLL" Text="Payroll &amp; EPF Processing" />
                            <asp:ListItem Value="AUDIT_REVIEW" Text="Audit Review" />
                            <asp:ListItem Value="APPOINTMENT" Text="Client Consultation / Meeting" />
                            <asp:ListItem Value="OTHER" Text="General Compliance Reminder" />
                        </asp:DropDownList>
                    </div>

                    <div class="field">
                        <label for="<%= ddlClient.ClientID %>">Assign to Client</label>
                        <asp:DropDownList ID="ddlClient" runat="server" CssClass="text-input">
                            <asp:ListItem Value="0" Text="-- All Clients / General Calendar --" />
                        </asp:DropDownList>
                    </div>

                    <div class="field">
                        <label for="<%= txtDate.ClientID %>">Calendar Date</label>

                        <asp:TextBox ID="txtDate" runat="server"
                            TextMode="Date"
                            CssClass="text-input" />

                        <asp:RequiredFieldValidator ID="rfvCalDate"
                            runat="server"
                            ControlToValidate="txtDate"
                            ErrorMessage="Event date is required."
                            Display="Dynamic"
                            ValidationGroup="CalGroup"
                            CssClass="validation" />
                    </div>

                    <div class="field">
                        <label for="<%= txtDescription.ClientID %>">Description / Instructions (Optional)</label>
                        <asp:TextBox ID="txtDescription" runat="server"
                            TextMode="MultiLine" Rows="3"
                            CssClass="text-input"
                            placeholder="Provide any additional compliance notes or deadlines..." />
                    </div>

                    <asp:Button ID="btnSave" runat="server"
                        Text="Add Calendar Event"
                        CssClass="save-button"
                        OnClick="btnSave_Click"
                        ValidationGroup="CalGroup" />

                    </div> <!-- .form-inner -->
                </div>
            </div>
        </div>

    </div>
</asp:Content>

