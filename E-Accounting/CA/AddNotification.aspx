<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="AddNotification.aspx.cs" Inherits="E_Accounting.CA.AddNotification" %>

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
            gap: 8px;
            text-decoration: none;
            color: #111111;
            font-size: 18px;
            font-weight: 700;
            text-transform: uppercase;
            line-height: 1.3;
            margin-bottom: 24px;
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

        .side-link svg,
        .sidebar-back svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }

        .side-link:hover,
        .side-link.active {
            background: #EEF1FA;
            color: #1F3B63;
        }

        /* ===== MAIN CONTENT - SMALLER ===== */
        .client-content {
            flex: 1;
            min-width: 0;
            padding: 18px 20px 22px;
            display: flex;
            flex-direction: column;
        }

        .add-page {
            flex: 1;
            display: flex;
            flex-direction: column;
            font-family: Arial, sans-serif;
        }

        .add-page h2 {
            color: #19385e;
            font-size: 27px;
            font-weight: 700;
            margin: 0 0 5px;
        }

        .add-subtitle {
            color: #666;
            font-size: 11px;
            margin-bottom: 13px;
        }

        /* ===== FORM CARD ===== */
        .form-card {
            align-self: stretch;
            width: 100%;
            max-width: none;
            box-sizing: border-box;
            display: flex;
            flex-direction: column;
            background: #FFFFFF;
            border: 1px solid #e0e4ef;
            border-radius: 7px;
            padding: 16px;
            overflow-wrap: break-word;
        }

        .form-title {
            color: #19385e;
            font-size: 16px;
            font-weight: bold;
            margin-bottom: 13px;
        }

        .form-group {
            margin-bottom: 12px;
        }

        .form-group label {
            display: block;
            color: #19385e;
            font-size: 11px;
            font-weight: bold;
            margin-bottom: 5px;
        }

        .form-control {
            width: 100%;
            box-sizing: border-box;
            padding: 9px 10px;
            border: 1px solid #dfe3ee;
            background: #F9F7FF;
            border-radius: 4px;
            font-family: Arial, Helvetica, sans-serif;
            font-size: 12px;
            color: #30394A;
        }

        textarea.form-control {
            min-height: 85px;
            resize: vertical;
        }

        .form-row {
            display: flex;
            gap: 12px;
        }

        .form-row .form-group {
            flex: 1;
            min-width: 0;
        }

        .add-submit {
            display: block;
            align-self: flex-end;
            margin-top: 2px;
            background: #19385e;
            color: #FFFFFF;
            padding: 9px 16px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-size: 12px;
        }

        .add-submit:hover {
            background: #294D7B;
        }

        .status-message {
            display: block;
            margin-top: 8px;
            font-size: 12px;
            color: #19385e;
        }

        /* ===== CLIENT CHECKLIST BOX ===== */
        .client-selector-box {
            background: #F9F7FF;
            border: 1px solid #dfe3ee;
            border-radius: 5px;
            padding: 10px 14px;
            max-height: 180px;
            overflow-y: auto;
        }

        .client-check-selector {
            list-style: none;
            margin: 0;
            padding: 0;
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .client-check-selector li {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 12px;
            color: #1F3B63;
        }

        .client-check-selector input[type="checkbox"] {
            width: 16px;
            height: 16px;
            cursor: pointer;
        }

        .client-check-selector label {
            margin: 0;
            cursor: pointer;
            font-weight: 500;
        }

        /* ===== MOBILE: SIDEBAR SIZE PRESERVED ===== */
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
                margin-bottom: 24px;
            }

            .side-link {
                font-size: 14px;
                padding: 10px 6px;
                margin-bottom: 14px;
            }

            .client-content {
                padding: 12px 10px;
            }

            .add-page h2 {
                font-size: 22px;
            }

            .add-subtitle {
                font-size: 10px;
            }

            .form-card {
                padding: 12px;
            }

            .form-title {
                font-size: 14px;
            }

            .form-group label {
                font-size: 10px;
            }

            .form-control {
                padding: 8px;
                font-size: 11px;
            }

            textarea.form-control {
                min-height: 70px;
            }

            .form-row {
                flex-direction: column;
                gap: 0;
            }

            .add-submit {
                font-size: 11px;
                padding: 8px 12px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="client-layout">

        <!-- SIDEBAR -->
        <aside class="client-sidebar">
            <div class="client-sidebar-inner">

                <a href="Dashboard.aspx" class="sidebar-back">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    <span>Notification Push</span>
                </a>

                <a href="NotificationPush.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/>
                        <path d="M13.73 21a2 2 0 0 1-3.46 0"/>
                    </svg>
                    All Notifications
                </a>

                <a href="AddNotification.aspx" class="side-link active">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M12 5v14M5 12h14"/>
                    </svg>
                    Add Notification
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="client-content">

            <div class="add-page">

                <h2>Add Notification</h2>

                <div class="add-subtitle">
                    Create and broadcast updates to your clients regarding tax filings, audits, and payments.
                </div>

                <asp:Label ID="lblMessage"
                    runat="server"
                    CssClass="status-message"
                    Visible="false">
                </asp:Label>

                <div class="form-card">

                    <div class="form-title">Notification Details</div>

                    <div class="form-group">
                        <label for="<%= txtTitle.ClientID %>">Notification Title</label>

                        <asp:TextBox ID="txtTitle"
                            runat="server"
                            CssClass="form-control"
                            placeholder="Enter title">
                        </asp:TextBox>

                        <asp:RequiredFieldValidator
                            ID="valTitle"
                            runat="server"
                            ControlToValidate="txtTitle"
                            ErrorMessage="Please enter a notification title."
                            ForeColor="Red"
                            Font-Size="Small"
                            Display="Dynamic"
                            ValidationGroup="NotifyGroup">
                        </asp:RequiredFieldValidator>
                    </div>

                    <div class="form-group">
                        <label for="<%= txtMessage.ClientID %>">Message</label>

                        <asp:TextBox ID="txtMessage"
                            runat="server"
                            TextMode="MultiLine"
                            Rows="4"
                            CssClass="form-control"
                            placeholder="Type your message here...">
                        </asp:TextBox>

                        <asp:RequiredFieldValidator
                            ID="valMessage"
                            runat="server"
                            ControlToValidate="txtMessage"
                            ErrorMessage="Please enter a message."
                            ForeColor="Red"
                            Font-Size="Small"
                            Display="Dynamic"
                            ValidationGroup="NotifyGroup">
                        </asp:RequiredFieldValidator>
                    </div>

                    <div class="form-row">

                        <div class="form-group">
                            <label for="<%= ddlService.ClientID %>">Notification Type / Category</label>

                            <asp:DropDownList ID="ddlService"
                                runat="server"
                                CssClass="form-control">
                                <asp:ListItem Text="General Announcement" Value="GENERAL" />
                                <asp:ListItem Text="Income Tax Filing Reminder" Value="DOCUMENT" />
                                <asp:ListItem Text="GST Return Filing Reminder" Value="SERVICE" />
                                <asp:ListItem Text="Audit Document Request" Value="DOCUMENT" />
                                <asp:ListItem Text="TDS / Payment Reminder" Value="PAYMENT" />
                                <asp:ListItem Text="Appointment Reminder" Value="APPOINTMENT" />
                                <asp:ListItem Text="Support Ticket Update" Value="TICKET" />
                            </asp:DropDownList>
                        </div>

                        <div class="form-group">
                            <label for="<%= ddlRecipient.ClientID %>">Recipient Target</label>

                            <asp:DropDownList ID="ddlRecipient"
                                runat="server"
                                CssClass="form-control"
                                AutoPostBack="true"
                                OnSelectedIndexChanged="ddlRecipient_SelectedIndexChanged">
                                <asp:ListItem Text="All Registered Clients" Value="ALL_CLIENTS" />
                                <asp:ListItem Text="Specific Clients (Select Below)" Value="SELECTED_CLIENTS" />
                            </asp:DropDownList>
                        </div>

                    </div>

                    <asp:Panel ID="pnlSpecificClients" runat="server" Visible="false" CssClass="form-group">
                        <label>Select Clients to Receive This Broadcast</label>
                        <div class="client-selector-box">
                            <asp:CheckBoxList ID="chkClients" runat="server" RepeatLayout="UnorderedList" CssClass="client-check-selector" />
                        </div>
                    </asp:Panel>

                    <asp:Button ID="btnAddNotification"
                        runat="server"
                        Text="Add Notification"
                        CssClass="add-submit"
                        OnClick="btnAddNotification_Click"
                        ValidationGroup="NotifyGroup" />

                </div>

            </div>

        </div>

    </div>

</asp:Content>

