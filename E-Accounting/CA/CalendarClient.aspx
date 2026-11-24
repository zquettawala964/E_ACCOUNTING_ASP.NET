<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="CalendarClient.aspx.cs" Inherits="E_Accounting.CA.CalendarClient" %>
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
            font-size: 18px;
            font-weight: 700;
            text-transform: uppercase;
            line-height: 1.3;
            overflow-wrap: anywhere;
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
        }

        .event-content {
            width: 100%;
            max-width: none;
            box-sizing: border-box;
            align-self: stretch;
        }

        .event-content h2 {
            color: #1F3B63;
            font-size: 28px;
            font-weight: 700;
            margin: 0 0 18px;
            overflow-wrap: anywhere;
        }

        /* SMALLER CLIENT CARDS */
        .client-card {
            display: flex;
            align-items: center;
            gap: 12px;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 7px;
            padding: 13px 15px;
            margin-bottom: 11px;
            /* expand cards to fill available horizontal space */
            width: 100%;
            box-sizing: border-box;
        }

        .client-icon {
            width: 40px;
            height: 40px;
            flex-shrink: 0;
            border-radius: 5px;
            background: #EEF1FA;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .client-icon svg {
            width: 21px;
            height: 21px;
        }

        .client-name {
            flex: 1;
            min-width: 0;
            font-size: 15px;
            font-weight: 600;
            color: #1F2A44;
            overflow-wrap: anywhere;
        }

        .client-name small {
            display: block;
            color: #6B7280;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: .5px;
            margin-top: 4px;
        }

        .client-check {
            margin-left: auto;
            flex-shrink: 0;
            display: flex;
            align-items: center;
        }

        .client-check input {
            width: 18px;
            height: 18px;
            cursor: pointer;
            accent-color: #1F3B63;
            margin: 0;
        }

        /* SMALLER SEND BUTTON */
        .send-button {
            display: block;
            margin: 16px 0 0 auto;
            padding: 10px 25px;
            color: #FFFFFF;
            background: #0B2545;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 13px;
            font-weight: 700;
        }

        .send-button:hover {
            background: #1F3B63;
        }

        .message {
            display: block;
            margin-top: 12px;
            color: #1F3B63;
            font-size: 12px;
            font-weight: 700;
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

            .event-content h2 {
                font-size: 23px;
                margin-bottom: 14px;
            }

            .client-card {
                padding: 10px;
                gap: 8px;
            }

            .client-icon {
                width: 34px;
                height: 34px;
            }

            .client-icon svg {
                width: 19px;
                height: 19px;
            }

            .client-name {
                font-size: 13px;
            }

            .client-name small {
                font-size: 9px;
            }

            .client-check input {
                width: 17px;
                height: 17px;
            }

            .send-button {
                padding: 9px 18px;
                font-size: 12px;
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

                    <span><%= Server.HtmlEncode(Request.QueryString["event"] ?? "Calendar") %></span>
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="client-content">
            <div class="event-content">

                <h2>
                    <asp:Label ID="lblEventTitle" runat="server"
                        Text="GST Filing Due Date" />
                </h2>

                <p style="font-size:12px; color:#6B7280; margin-bottom:16px;">
                    Select the clients who should receive this deadline and calendar reminder:
                </p>

                <asp:Label ID="lblMessage" runat="server"
                    CssClass="message" Visible="false"
                    style="display:block; padding:12px 16px; border-radius:6px; margin-bottom:14px; font-size:13px; font-weight:600;" />

                <asp:Repeater ID="rptClients" runat="server">
                    <ItemTemplate>
                        <div class="client-card">
                            <div class="client-icon">
                                <%# GetClientIconSvg(Eval("business_type")) %>
                            </div>

                            <div class="client-name">
                                <%# Eval("full_name") %>
                                <small><%# !string.IsNullOrEmpty(Eval("business_name").ToString()) ? Eval("business_name") + " &bull; " + Eval("business_type") : Eval("business_type") %></small>
                            </div>

                            <asp:HiddenField ID="hfClientId" runat="server" Value='<%# Eval("user_id") %>' />
                            <asp:CheckBox ID="chkSelectClient" runat="server" CssClass="client-check" />
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <asp:Panel ID="pnlNoClients" runat="server" Visible="false"
                    style="padding: 16px; background:#FFFFFF; border:1px dashed #DDE0E8; border-radius:6px; color:#6B7280; font-size:12px; margin-bottom:14px; text-align:center;">
                    No registered clients found.
                </asp:Panel>

                <asp:Button ID="btnSend" runat="server"
                    Text="Send Calendar Event ➤"
                    CssClass="send-button"
                    OnClick="btnSend_Click" />

            </div>
        </div>

    </div>
</asp:Content>

