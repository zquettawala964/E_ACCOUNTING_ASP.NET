<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="Calendar.aspx.cs" Inherits="E_Accounting.CA.Calendar" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        /* MAIN LAYOUT */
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

        /* SMALLER MAIN CONTENT */
        .client-content {
            flex: 1;
            min-width: 0;
            padding: 24px 24px 30px;
        }

        .calendar-content h2 {
            color: #1F3B63;
            font-size: 30px;
            font-weight: 700;
            margin: 0 0 6px;
        }

        .subtitle {
            font-size: 12px;
            color: #6B7280;
            margin-bottom: 14px;
            line-height: 1.5;
        }

        /* ADD CALENDAR BUTTON */
        .add-button {
            display: inline-block;
            background: #1F3B63;
            color: #FFFFFF;
            text-decoration: none;
            border-radius: 6px;
            padding: 9px 14px;
            font-size: 12px;
            font-weight: 700;
            margin-bottom: 14px;
        }

        .add-button:hover {
            background: #162C4B;
        }

        /* CALENDAR BOX */
        .calendar-box {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 7px;
            padding: 12px;
            margin-bottom: 20px;
        }

        .month-heading {
            display: flex;
            align-items: center;
            gap: 5px;
            color: #1F2A44;
            font-size: 16px;
            font-weight: 700;
            margin-bottom: 10px;
        }

        .month-heading .month-title {
            flex: 1;
            order: 1;
        }

        .month-heading a {
            color: #1F2A44;
            text-decoration: none;
            font-size: 20px;
            line-height: 1;
            padding: 0 6px;
        }

        .month-heading a:first-child {
            order: 2;
        }

        .month-heading a:last-child {
            order: 3;
        }

        .month-heading a:hover {
            color: #1F3B63;
        }

        /* CALENDAR TABLE */
        .calendar-table {
            width: 100%;
            border-collapse: collapse;
            table-layout: fixed;
            font-size: 12px;
        }

        .calendar-table th {
            background: #EDF0FB;
            color: #6B7280;
            padding: 7px 3px;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: .3px;
            border: 1px solid #E0E3ED;
        }

        .calendar-table td {
            height: 38px;
            border: 1px solid #E0E3ED;
            padding: 5px;
            vertical-align: top;
            background: #FAFAFF;
            color: #1F2A44;
        }

        .calendar-table td:empty {
            background: #C9CBD6;
        }

        .calendar-table td a {
            color: #1F2A44;
            text-decoration: none;
            display: block;
        }

        .calendar-table td a:hover {
            font-weight: 700;
            color: #1F3B63;
        }

        /* DUE DATES */
        .due-heading {
            font-size: 18px;
            font-weight: 700;
            color: #1F2A44;
            margin-bottom: 10px;
        }

        .due-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 10px;
        }

        .due-card {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 7px;
            padding: 11px 13px;
            color: #1F2A44;
            text-decoration: none;
            min-width: 0;
        }

        .due-card:hover {
            background: #F7F9FF;
        }

        .due-card small {
            display: block;
            color: #6B7280;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: .4px;
            margin-bottom: 4px;
        }

        .due-card strong {
            display: block;
            font-size: 13px;
            color: #1F2A44;
            line-height: 1.4;
        }

        .due-card svg {
            width: 19px;
            height: 19px;
            flex-shrink: 0;
            color: #1F3B63;
        }

        .due-card.urgent svg {
            color: #C62828;
        }

        /* ADDED EVENTS */
        .custom-event {
            padding: 10px 13px;
            margin-top: 8px;
            background: #EDF8E9;
            border: 1px solid #CCE6CA;
            border-radius: 7px;
            font-size: 13px;
            color: #1F2A44;
        }

        .custom-event span {
            display: block;
            color: #4B5563;
            font-size: 11px;
            margin-top: 4px;
        }

        /* RESPONSIVE MAIN CONTENT ONLY */
        @media (max-width: 900px) {
            .calendar-table td {
                height: 34px;
                padding: 4px;
            }

            .due-grid {
                gap: 8px;
            }

            .due-card {
                padding: 10px;
            }
        }

        @media (max-width: 600px) {
            .client-layout {
                margin: -15px -10px -40px -10px;
                min-height: calc(100vh - 70px);
            }

            /* SIDEBAR REMAINS SAME SIZE */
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

            /* SHRINK CONTENT ONLY */
            .client-content {
                padding: 14px 12px;
            }

            .calendar-content h2 {
                font-size: 25px;
                margin-bottom: 5px;
            }

            .subtitle {
                font-size: 11px;
                margin-bottom: 12px;
            }

            .add-button {
                padding: 8px 10px;
                font-size: 11px;
                margin-bottom: 12px;
            }

            .calendar-box {
                padding: 8px;
                margin-bottom: 16px;
            }

            .month-heading {
                font-size: 14px;
                margin-bottom: 8px;
            }

            .month-heading a {
                font-size: 18px;
                padding: 0 4px;
            }

            .calendar-table {
                font-size: 10px;
            }

            .calendar-table th {
                font-size: 8px;
                padding: 5px 1px;
                letter-spacing: 0;
            }

            .calendar-table td {
                height: 28px;
                padding: 2px;
            }

            .due-heading {
                font-size: 16px;
                margin-bottom: 9px;
            }

            .due-grid {
                grid-template-columns: 1fr;
                gap: 8px;
            }

            .due-card {
                padding: 10px;
            }

            .due-card small {
                font-size: 9px;
            }

            .due-card strong {
                font-size: 12px;
            }

            .due-card svg {
                width: 17px;
                height: 17px;
            }

            .custom-event {
                padding: 9px 10px;
                font-size: 12px;
            }

            .custom-event span {
                font-size: 10px;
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
                    <svg viewBox="0 0 24 24" fill="none"
                         stroke="currentColor" stroke-width="2.5"
                         stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    <span>Calendar</span>
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="client-content">
            <div class="calendar-content">

                <h2>Calendar</h2>

                <div class="subtitle">
                    Stay on top of your financial deadlines and upcoming consultations.
                </div>

                <a class="add-button" href="AddCalendar.aspx">
                    + Add Calendar
                </a>

                <!-- MONTH CALENDAR -->
                <div class="calendar-box">

                    <div class="month-heading">

                        <asp:Label
                            ID="lblMonth"
                            runat="server"
                            CssClass="month-title" />

                        <asp:HyperLink
                            ID="lnkPrevious"
                            runat="server"
                            ToolTip="Previous month">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="15 18 9 12 15 6"></polyline></svg>
                        </asp:HyperLink>

                        <asp:HyperLink
                            ID="lnkNext"
                            runat="server"
                            ToolTip="Next month">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                        </asp:HyperLink>

                    </div>

                    <asp:Literal
                        ID="litCalendar"
                        runat="server" />

                </div>

                <!-- DUE DATES -->
                <div class="due-heading">All Due Dates</div>

                <div class="due-grid">
                    <asp:Repeater ID="rptDueDates" runat="server">
                        <ItemTemplate>
                            <a class='<%# "due-card " + (Eval("event_type").ToString().Contains("GST") ? "urgent" : "") %>'
                               href='<%# "CalendarClient.aspx?event_id=" + Eval("event_id") + "&event=" + Server.UrlEncode(Eval("event_title").ToString()) %>'>
                                <div>
                                    <small><%# string.Format("{0:MMM dd}", Eval("start_datetime")).ToUpper() %></small>
                                    <strong><%# Eval("event_title") %></strong>
                                    <span style="font-size:10px; color:#6B7280; display:block; margin-top:2px;">
                                        <%# Eval("client_name") != DBNull.Value && !string.IsNullOrEmpty(Eval("client_name").ToString()) ? "Client: " + Eval("client_name") : "All Clients" %>
                                    </span>
                                </div>
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <polyline points="9 18 15 12 9 6"></polyline>
                                </svg>
                            </a>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>

                <asp:Panel ID="pnlNoDueDates" runat="server" Visible="false"
                    style="padding: 14px; background: #FFFFFF; border: 1px dashed #DDE0E8; border-radius: 6px; color: #6B7280; font-size: 12px; text-align: center; margin-top: 10px;">
                    No due dates recorded for this month. Click "+ Add Calendar" above to schedule a new deadline.
                </asp:Panel>

            </div>
        </div>

    </div>

</asp:Content>

