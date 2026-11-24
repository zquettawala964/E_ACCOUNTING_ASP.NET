<%@ Page Title="Appointments - E-Accounting" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="Appointment.aspx.cs" Inherits="E_Accounting.Client.Appointment" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .appointment-status-badge {
            display: inline-block;
            padding: 3px 8px;
            border-radius: 12px;
            font-size: 10px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.3px;
        }
        .status-confirmed {
            background: #ECFDF3;
            color: #027A48;
            border: 1px solid #A6F4C5;
        }
        .status-requested {
            background: #FFFAEB;
            color: #B54708;
            border: 1px solid #FEDF89;
        }
        .status-upcoming {
            background: #EFF8FF;
            color: #175CD3;
            border: 1px solid #B2DDFF;
        }
        .status-rejected {
            background: #FEF3F2;
            color: #B42318;
            border: 1px solid #FECDCA;
        }
        .status-completed {
            background: #F2F4F7;
            color: #344054;
            border: 1px solid #D0D5DD;
        }
        .appt-card {
            background: #FAFAFF;
            border: 1px solid #E1E5EE;
            border-radius: 6px;
            padding: 12px;
            margin-bottom: 10px;
            transition: all 0.2s;
        }
        .appt-card:hover {
            background: #F0F4FF;
            border-color: #CBD5E1;
        }
        .appt-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 6px;
        }
        .appt-title {
            color: #1F3B63;
            font-size: 13px;
            font-weight: 700;
        }
        .appt-meta {
            color: #6B7280;
            font-size: 11px;
            line-height: 1.4;
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
            margin-top: 4px;
        }
        .appt-meta span {
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }
        .validation-error {
            color: #B42318;
            font-size: 11px;
            display: block;
            margin-top: 3px;
        }

        /* CLIENT ACCOUNT SWITCHER BANNER */
        .account-switcher-bar {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 12px 18px;
            margin-bottom: 18px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 12px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.04);
        }
        .account-badge-info {
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .account-badge-icon {
            width: 42px;
            height: 42px;
            border-radius: 8px;
            background: #EEF2F8;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #1F3B63;
            flex-shrink: 0;
        }
        .account-selector-control {
            display: flex;
            align-items: center;
            gap: 10px;
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="account-workspace">

        <section class="account-main">

            <h1 class="account-title">Appointments</h1>

            <p class="account-description">
                Schedule and manage your professional accounting consultations and advisor meetings with your Chartered Accountant.
            </p>

            <!-- ACTIVE CLIENT ACCOUNT SELECTOR / INDICATOR -->
            <div class="account-switcher-bar">
                <div class="account-badge-info">
                    <div class="account-badge-icon">
                        <asp:Literal ID="litClientIcon" runat="server">
                            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#1F3B63" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <circle cx="12" cy="8" r="4"></circle>
                                <path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1z"></path>
                            </svg>
                        </asp:Literal>
                    </div>
                    <div>
                        <div style="font-size:11px; font-weight:700; color:#6B7280; text-transform:uppercase; letter-spacing:0.5px;">Active Client Account</div>
                        <div style="font-size:16px; font-weight:700; color:#1F3B63;">
                            <asp:Label ID="lblCurrentClientName" runat="server" Text="Client Account" />
                        </div>
                        <div style="font-size:12px; color:#4B5563; margin-top:2px;">
                            <asp:Label ID="lblCurrentClientSubtitle" runat="server" Text="Private Client" />
                        </div>
                    </div>
                </div>

                <div class="account-selector-control">
                    <label for="<%= ddlSwitchAccount.ClientID %>" style="font-size:12px; font-weight:700; color:#374151;">Switch Account:</label>
                    <asp:DropDownList ID="ddlSwitchAccount" runat="server" AutoPostBack="true"
                        OnSelectedIndexChanged="ddlSwitchAccount_SelectedIndexChanged"
                        style="padding:7px 12px; border:1px solid #CBD5E1; border-radius:6px; font-size:13px; font-weight:600; color:#1F2A44; background:#FAFAFF; cursor:pointer;">
                    </asp:DropDownList>
                </div>
            </div>

            <asp:Label ID="lblAppointmentMessage" runat="server" Visible="false"
                style="display:block; padding:12px 16px; border-radius:6px; margin-bottom:16px; font-size:13px; font-weight:700;">
            </asp:Label>

            <div class="account-grid">

                <!-- BOOK APPOINTMENT -->
                <div class="account-panel">

                    <h2 class="account-panel-title" style="display:flex;align-items:center;gap:6px;">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#253B5B" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg>
                        Book New Appointment
                    </h2>

                    <div class="account-rule"></div>

                    <div>

                        <label class="account-field-label" for="<%= ddlConsultationType.ClientID %>">
                            Services / Consultation Type
                        </label>
                        <asp:DropDownList ID="ddlConsultationType" runat="server" CssClass="account-select">
                            <asp:ListItem Value="">Select consultation type</asp:ListItem>
                            <asp:ListItem>Tax Strategy Consultation</asp:ListItem>
                            <asp:ListItem>Annual Audit Review</asp:ListItem>
                            <asp:ListItem>Quarterly GST Filing</asp:ListItem>
                            <asp:ListItem>Payroll Audit</asp:ListItem>
                            <asp:ListItem>ITR Verification & Advisory Consultation</asp:ListItem>
                            <asp:ListItem>GST Compliance & Notice Assessment</asp:ListItem>
                            <asp:ListItem>Financial Statement Review</asp:ListItem>
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvType" runat="server"
                            ControlToValidate="ddlConsultationType" InitialValue=""
                            ErrorMessage="Please select a service type."
                            Display="Dynamic" CssClass="validation-error" ValidationGroup="ApptGroup" />

                        <div class="account-two-fields">

                            <div>
                                <label class="account-field-label" for="<%= txtPreferredDate.ClientID %>">
                                    Preferred Date
                                </label>
                                <asp:TextBox ID="txtPreferredDate" runat="server" TextMode="Date" CssClass="account-input" />
                                <asp:RequiredFieldValidator ID="rfvDate" runat="server"
                                    ControlToValidate="txtPreferredDate"
                                    ErrorMessage="Please select a date."
                                    Display="Dynamic" CssClass="validation-error" ValidationGroup="ApptGroup" />
                            </div>

                            <div>
                                <label class="account-field-label" for="<%= txtPreferredTime.ClientID %>">
                                    Preferred Time
                                </label>
                                <asp:TextBox ID="txtPreferredTime" runat="server" TextMode="Time" CssClass="account-input" />
                                <asp:RequiredFieldValidator ID="rfvTime" runat="server"
                                    ControlToValidate="txtPreferredTime"
                                    ErrorMessage="Please select a time."
                                    Display="Dynamic" CssClass="validation-error" ValidationGroup="ApptGroup" />
                            </div>

                        </div>

                        <label class="account-field-label" for="<%= ddlMeetingMode.ClientID %>">
                            Meeting Mode
                        </label>
                        <asp:DropDownList ID="ddlMeetingMode" runat="server" CssClass="account-select">
                            <asp:ListItem Value="ONLINE">Online Video Consultation (Google Meet)</asp:ListItem>
                            <asp:ListItem Value="IN_PERSON">In-Person Office Visit</asp:ListItem>
                        </asp:DropDownList>

                        <label class="account-field-label" for="<%= txtAppointmentNotes.ClientID %>">
                            Additional Notes / Purpose
                        </label>
                        <asp:TextBox ID="txtAppointmentNotes" runat="server" TextMode="MultiLine" Rows="3"
                            CssClass="account-textarea" placeholder="Briefly describe the purpose of the meeting..." />

                        <asp:Button ID="btnRequestAppointment" runat="server"
                            Text="Request Appointment"
                            CssClass="account-btn"
                            OnClick="btnRequestAppointment_Click"
                            ValidationGroup="ApptGroup" />

                    </div>
                </div>

                <!-- REQUESTED APPOINTMENTS -->
                <div class="account-panel">

                    <h2 class="account-panel-title" style="display:flex;align-items:center;gap:6px;">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#253B5B" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path><polyline points="14 2 14 8 20 8"></polyline><line x1="16" y1="13" x2="8" y2="13"></line><line x1="16" y1="17" x2="8" y2="17"></line></svg>
                        Requested & Upcoming Appointments
                    </h2>

                    <div class="account-rule"></div>

                    <div id="appointmentList" style="max-height: 480px; overflow-y: auto; padding-right: 2px;">

                        <asp:Repeater ID="rptAppointments" runat="server">
                            <ItemTemplate>
                                <div class="appt-card">
                                    <div class="appt-header">
                                        <div class="appt-title">
                                            <%# Eval("appointment_type") %>
                                        </div>
                                        <span class='<%# "appointment-status-badge " + GetStatusClass(Eval("appointment_status")) %>'>
                                            <%# Eval("appointment_status") %>
                                        </span>
                                    </div>

                                    <div class="appt-meta">
                                        <span>
                                            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="4" width="18" height="18" rx="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg>
                                            <%# FormatAppointmentDate(Eval("appointment_date"), Eval("start_time")) %>
                                        </span>
                                        <span>
                                            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path><circle cx="12" cy="10" r="3"></circle></svg>
                                            <%# Eval("meeting_mode") %>
                                        </span>
                                        <span>
                                            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path><circle cx="12" cy="7" r="4"></circle></svg>
                                            <%# Eval("ca_name") %>
                                        </span>
                                    </div>

                                    <%# Eval("reason") != DBNull.Value && !string.IsNullOrEmpty(Eval("reason").ToString()) 
                                        ? "<div style='font-size:11px;color:#475467;margin-top:6px;border-top:1px dashed #E2E8F0;padding-top:4px;'>Note: " + Eval("reason") + "</div>" 
                                        : "" %>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>

                        <asp:Panel ID="pnlNoAppointments" runat="server" Visible="false"
                            style="padding: 24px 12px; text-align: center; color: #6B7280; font-size: 12px;">
                            No appointments found for this account. Book your first appointment using the form on the left!
                        </asp:Panel>

                    </div>
                </div>

            </div>
        </section>
    </div>

    <script>
    (function () {
        var dateInput = document.getElementById("<%= txtPreferredDate.ClientID %>");
        if (dateInput) {
            var today = new Date();
            var localDate = new Date(today.getTime() - today.getTimezoneOffset() * 60000).toISOString().slice(0, 10);
            dateInput.min = localDate;
        }
    })();
    </script>

</asp:Content>
