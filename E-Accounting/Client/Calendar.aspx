<%@ Page Title="Calendar" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="Calendar.aspx.cs" Inherits="E_Accounting.Client.Calendar" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .calendar-day.has-event {
            background-color: #EEF4FF !important;
            color: #175CD3 !important;
            font-weight: 700;
            position: relative;
            cursor: pointer;
        }
        .calendar-day.has-event:hover {
            background-color: #DDEAFC !important;
        }
        .calendar-day.today {
            box-shadow: inset 0 0 0 1.5px #1F3B63;
        }
        .cal-dot {
            display: block;
            width: 4px;
            height: 4px;
            background: #175CD3;
            border-radius: 50%;
            margin: 2px auto 0;
        }
        .calendar-controls a.cal-nav-btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 26px;
            height: 26px;
            border: 1px solid #CBD5E1;
            border-radius: 4px;
            color: #1F2A44;
            text-decoration: none;
            font-size: 16px;
            font-weight: bold;
            background: #FFFFFF;
            transition: all 0.2s;
        }
        .calendar-controls a.cal-nav-btn:hover {
            background: #F1F5F9;
            color: #1F3B63;
            border-color: #94A3B8;
        }
        .due-date-card {
            transition: transform 0.15s, box-shadow 0.15s;
        }
        .due-date-card:hover {
            transform: translateY(-1px);
            box-shadow: 0 2px 6px rgba(0,0,0,0.06);
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="calendar-page">

        <!-- PAGE HEADING -->
        <h1 class="calendar-page-title">
            Calendar
        </h1>

        <p class="calendar-page-subtitle">
            Stay on top of your financial deadlines, statutory due dates, and scheduled consultations.
        </p>

        <!-- CALENDAR AND DUE DATES SIDE BY SIDE -->
        <div class="calendar-dashboard-grid">

            <!-- LEFT: CALENDAR -->
            <div class="calendar-main-section">
                <div class="calendar-card">
                    <div class="calendar-heading">
                        <h3><asp:Label ID="lblMonthYear" runat="server" /></h3>

                        <div class="calendar-controls">
                            <asp:HyperLink ID="lnkPrevMonth" runat="server" CssClass="cal-nav-btn" ToolTip="Previous month">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="15 18 9 12 15 6"></polyline></svg>
                            </asp:HyperLink>
                            <asp:HyperLink ID="lnkNextMonth" runat="server" CssClass="cal-nav-btn" ToolTip="Next month">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="9 18 15 12 9 6"></polyline></svg>
                            </asp:HyperLink>
                        </div>
                    </div>

                    <div class="calendar-grid" id="calendarGrid">
                        <asp:Literal ID="litCalendarGrid" runat="server" />
                    </div>
                </div>
            </div>

            <!-- RIGHT: ALL DUE DATES -->
            <div class="calendar-due-section">
                <h3 class="due-dates-heading">
                    <asp:Label ID="lblDueDatesTitle" runat="server" Text="All Due Dates" />
                </h3>

                <div class="due-dates-grid">
                    <asp:Repeater ID="rptDueDates" runat="server">
                        <ItemTemplate>
                            <div class="due-date-card">
                                <div class="due-date-top">
                                    <span><%# string.Format("{0:MMM dd}", Eval("start_datetime")).ToUpper() %></span>
                                    <span class='<%# "due-date-icon " + GetEventIconClass(Eval("event_type")) %>'>
                                        <%# GetEventIconSvg(Eval("event_type")) %>
                                    </span>
                                </div>
                                <strong><%# Eval("event_title") %></strong>
                                <span style="font-size:8px; color:#6B7280; margin-top:2px; display:block; line-height:1.2;">
                                    <%# Eval("event_description") %>
                                </span>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>

                <asp:Panel ID="pnlNoDueDates" runat="server" Visible="false"
                    style="padding: 16px; background: #FFFFFF; border: 1px dashed #D5D9E0; border-radius: 4px; color: #6B7280; font-size: 11px; text-align: center;">
                    No deadlines or scheduled events recorded for this month.
                </asp:Panel>
            </div>

        </div>

    </div>

</asp:Content>
