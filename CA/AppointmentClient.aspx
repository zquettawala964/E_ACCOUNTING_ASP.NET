<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="AppointmentClient.aspx.cs" Inherits="E_Accounting.CA.AppointmentClient" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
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
        }

        .sidebar-back svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }

        .sidebar-client {
            font-size: 18px;
            font-weight: 700;
            line-height: 1.25;
            text-transform: uppercase;
            color: #111111;
            overflow-wrap: anywhere;
        }

        /* MAIN CONTENT - SMALLER */
        .client-content {
            flex: 1;
            min-width: 0;
            padding: 22px 24px 28px;
        }

        .appointment-content {
            width: 100%;
            max-width: none;
            box-sizing: border-box;
            align-self: stretch;
        }

        .appointment-content h2 {
            color: #1F3B63;
            font-size: 28px;
            font-weight: 700;
            margin: 0 0 16px;
        }

        /* SMALLER APPOINTMENT CARD */
        .appointment-card {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 7px;
            padding: 18px 20px;
            /* expand cards to fill the available width */
            width: 100%;
            max-width: none;
            box-sizing: border-box;
        }

        .details-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px;
        }

        .field-label {
            color: #6B7280;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: .5px;
            margin-bottom: 5px;
        }

        .field-value {
            color: #1F2A44;
            font-size: 16px;
            font-weight: 700;
            overflow-wrap: anywhere;
        }

        .reason {
            margin-top: 16px;
            padding-bottom: 16px;
            border-bottom: 1px solid #E2E5EF;
        }

        .reason .field-value {
            font-size: 13px;
            font-weight: 400;
            line-height: 1.5;
        }

        .status {
            display: block;
            margin-top: 12px;
            color: #1F3B63;
            font-size: 12px;
            font-weight: 700;
        }

        .actions {
            display: flex;
            gap: 9px;
            margin-top: 15px;
        }

        .action-button {
            flex: 1;
            padding: 10px 8px;
            border-radius: 6px;
            cursor: pointer;
            font-size: 12px;
            font-weight: 700;
        }

        .accept {
            background: #0B2545;
            border: 1px solid #0B2545;
            color: #FFFFFF;
        }

        .accept:hover {
            background: #1F3B63;
        }

        .reject {
            background: #FFFFFF;
            border: 1px solid #E34B4B;
            color: #E34B4B;
        }

        .reject:hover {
            background: #FDF0F0;
        }

        .reschedule {
            background: #FFFFFF;
            border: 1px solid #1F3B63;
            color: #1F3B63;
        }

        .reschedule:hover {
            background: #EEF1FA;
        }

        /* RESCHEDULE POPUP */
        .modal-background {
            position: fixed;
            inset: 0;
            background: rgba(0,0,0,.5);
            z-index: 3000;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 15px;
        }

        .modal-box {
            background: #FFFFFF;
            width: 100%;
            max-width: 420px;
            padding: 20px;
            border-radius: 8px;
            box-sizing: border-box;
            box-shadow: 0 8px 30px rgba(0,0,0,.25);
            max-height: 90vh;
            overflow-y: auto;
        }

        .modal-box h3 {
            color: #1F3B63;
            margin: 0 0 15px;
            font-size: 19px;
            font-weight: 700;
        }

        .form-field {
            margin-bottom: 13px;
        }

        .form-field label {
            display: block;
            font-size: 12px;
            font-weight: 700;
            color: #1F2A44;
            margin-bottom: 6px;
        }

        .form-input {
            width: 100%;
            box-sizing: border-box;
            padding: 10px 11px;
            border: 1px solid #DDE0E8;
            background: #FFFFFF;
            border-radius: 5px;
            font-size: 13px;
            color: #1F2A44;
            font-family: Arial, sans-serif;
        }

        .form-input:focus {
            outline: none;
            border-color: #1F3B63;
            box-shadow: 0 0 0 2px #EEF1FA;
        }

        .modal-actions {
            display: flex;
            justify-content: flex-end;
            gap: 8px;
            margin-top: 15px;
        }

        .save-button,
        .cancel-button {
            padding: 9px 15px;
            border-radius: 6px;
            cursor: pointer;
            font-size: 12px;
            font-weight: 700;
        }

        .save-button {
            background: #0B2545;
            border: 1px solid #0B2545;
            color: #FFFFFF;
        }

        .save-button:hover {
            background: #1F3B63;
        }

        .cancel-button {
            background: #FFFFFF;
            border: 1px solid #1F3B63;
            color: #1F3B63;
        }

        .cancel-button:hover {
            background: #EEF1FA;
        }

        .validation {
            display: block;
            color: #C62828;
            font-size: 11px;
            margin-top: 4px;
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

            .sidebar-client {
                font-size: 18px;
            }

            .client-content {
                padding: 14px 12px 22px;
            }

            .appointment-content h2 {
                font-size: 23px;
                margin-bottom: 13px;
            }

            .appointment-card {
                padding: 14px;
            }

            .details-grid {
                grid-template-columns: 1fr;
                gap: 12px;
            }

            .field-value {
                font-size: 14px;
            }

            .reason {
                margin-top: 13px;
                padding-bottom: 13px;
            }

            .reason .field-value {
                font-size: 12px;
            }

            .actions {
                flex-wrap: wrap;
                gap: 8px;
            }

            .action-button {
                flex: 1 1 100%;
                padding: 9px;
            }

            .modal-box {
                padding: 16px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="client-layout">

        <!-- SIDEBAR -->
        <aside class="client-sidebar">
            <div class="client-sidebar-inner">

                <a class="sidebar-back" href="Appointment.aspx">
                    <svg viewBox="0 0 24 24" fill="none"
                        stroke="currentColor" stroke-width="2.5"
                        stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7" />
                    </svg>

                    <span class="sidebar-client">
                        <asp:Label ID="lblClientName" runat="server" />
                    </span>
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="client-content">
            <div class="appointment-content">

                <h2>Appointments</h2>

                <asp:Label ID="lblMessage" runat="server" Visible="false"
                    style="display:block; padding:10px 14px; border-radius:6px; margin-bottom:16px; font-size:12px; font-weight:700;">
                </asp:Label>

                <asp:Repeater ID="rptAppointments" runat="server" OnItemCommand="rptAppointments_ItemCommand">
                    <ItemTemplate>
                        <div class="appointment-card" style="margin-bottom:16px;">

                            <div class="details-grid">
                                <div>
                                    <div class="field-label">APPOINTMENT TYPE</div>
                                    <div class="field-value">
                                        <%# Eval("appointment_type") %>
                                    </div>
                                </div>

                                <div>
                                    <div class="field-label">DATE &amp; TIME</div>
                                    <div class="field-value">
                                        <%# FormatDateTime(Eval("appointment_date"), Eval("start_time")) %>
                                    </div>
                                </div>
                            </div>

                            <div class="reason">
                                <div class="field-label">PURPOSE / REASON</div>
                                <div class="field-value">
                                    <%# Eval("reason") != DBNull.Value && !string.IsNullOrEmpty(Eval("reason").ToString()) ? Eval("reason") : Eval("appointment_type") %>
                                </div>
                            </div>

                            <div class="status" style="margin-top:10px;">
                                
                                Status: <%# GetStatusBadge(Eval("appointment_status")) %>
                            </div>

                            <div class="actions" style="margin-top:14px;">
                                <asp:Button ID="btnAccept" runat="server"
                                    Text="Accept"
                                    CssClass="action-button accept"
                                    CommandName="Accept"
                                    CommandArgument='<%# Eval("appointment_id") %>'
                                    Visible='<%# Eval("appointment_status").ToString() != "CONFIRMED" %>' />

                                <asp:Button ID="btnReject" runat="server"
                                    Text="Reject"
                                    CssClass="action-button reject"
                                    CommandName="Reject"
                                    CommandArgument='<%# Eval("appointment_id") %>'
                                    Visible='<%# Eval("appointment_status").ToString() != "REJECTED" %>' />

                                <asp:Button ID="btnReschedule" runat="server"
                                    Text="Reschedule"
                                    CssClass="action-button reschedule"
                                    CommandName="Reschedule"
                                    CommandArgument='<%# Eval("appointment_id") %>' />
                            </div>

                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <asp:Panel ID="pnlNoAppointments" runat="server" Visible="false"
                    style="background:#fff; border:1px solid #DDE0E8; border-radius:8px; padding:24px; text-align:center; color:#6B7280; font-size:13px;">
                    No appointments scheduled or requested for this client yet.
                </asp:Panel>

            </div>
        </div>

    </div>

    <!-- RESCHEDULE POPUP -->
    <asp:Panel ID="pnlReschedule" runat="server"
        CssClass="modal-background" Visible="false">

        <div class="modal-box">

            <asp:HiddenField ID="hfRescheduleApptId" runat="server" />

            <h3>Reschedule Appointment</h3>

            <div class="form-field">
                <label for="<%= txtAppointmentType.ClientID %>">
                    Appointment Type
                </label>

                <asp:DropDownList ID="txtAppointmentType" runat="server"
                    CssClass="form-input">
                    <asp:ListItem>Consultation / Audit</asp:ListItem>
                    <asp:ListItem>Tax Consultation</asp:ListItem>
                    <asp:ListItem>Financial Review</asp:ListItem>
                    <asp:ListItem>Document Verification</asp:ListItem>
                </asp:DropDownList>
            </div>

            <div class="form-field">
                <label for="<%= txtNewDate.ClientID %>">
                    New Appointment Date
                </label>

                <asp:TextBox ID="txtNewDate" runat="server"
                    TextMode="Date" CssClass="form-input" />

                <asp:RequiredFieldValidator ID="rfvNewDate"
                    runat="server"
                    ControlToValidate="txtNewDate"
                    ErrorMessage="New date is required."
                    Display="Dynamic"
                    ValidationGroup="ReschedGroup"
                    CssClass="validation" />
            </div>

            <div class="form-field">
                <label for="<%= txtNewTime.ClientID %>">
                    New Appointment Time
                </label>

                <asp:TextBox ID="txtNewTime" runat="server"
                    TextMode="Time" CssClass="form-input" />

                <asp:RequiredFieldValidator ID="rfvNewTime"
                    runat="server"
                    ControlToValidate="txtNewTime"
                    ErrorMessage="New time is required."
                    Display="Dynamic"
                    ValidationGroup="ReschedGroup"
                    CssClass="validation" />
            </div>

            <div class="form-field">
                <label for="<%= txtNewReason.ClientID %>">
                    Reason
                </label>

                <asp:TextBox ID="txtNewReason" runat="server"
                    TextMode="MultiLine" Rows="3"
                    CssClass="form-input"
                    placeholder="Enter reason for rescheduling" />

                <asp:RequiredFieldValidator ID="rfvNewReason"
                    runat="server"
                    ControlToValidate="txtNewReason"
                    ErrorMessage="Reason is required."
                    Display="Dynamic"
                    ValidationGroup="ReschedGroup"
                    CssClass="validation" />
            </div>

            <asp:Label ID="lblRescheduleMessage" runat="server"
                CssClass="status" />

            <div class="modal-actions">

                <asp:Button ID="btnCancel" runat="server"
                    Text="Cancel"
                    CssClass="cancel-button"
                    CausesValidation="false"
                    OnClick="btnCancel_Click" />

                <asp:Button ID="btnSaveReschedule" runat="server"
                    Text="Save Changes"
                    CssClass="save-button"
                    OnClick="btnSaveReschedule_Click"
                    ValidationGroup="ReschedGroup" />

            </div>

        </div>
    </asp:Panel>

</asp:Content>

