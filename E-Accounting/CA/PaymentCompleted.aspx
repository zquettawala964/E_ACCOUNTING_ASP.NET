<%@ Page Title="Payment Completed" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="PaymentCompleted.aspx.cs" Inherits="E_Accounting.CA.PaymentCompleted" %>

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

        /* SIDEBAR */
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
        .client-content {
            flex: 1;
            min-width: 0;
            padding: 22px 24px 28px;
        }

        .payment-content {
            width: 100%;
            max-width: none;
            box-sizing: border-box;
            align-self: stretch;
        }

        .payment-content h2 {
            color: #1F3B63;
            font-size: 28px;
            font-weight: 700;
            margin: 0 0 6px;
        }

        .subtitle {
            font-size: 13px;
            line-height: 1.5;
            color: #6B7280;
            margin-bottom: 18px;
        }

        /* Top Action Bar */
        .pay-action-bar {
            display: flex;
            align-items: center;
            gap: 12px;
            flex-wrap: wrap;
            margin-bottom: 18px;
            background: #FFFFFF;
            padding: 12px 16px;
            border-radius: 8px;
            border: 1px solid #DDE0E8;
        }

        .pay-select {
            padding: 8px 12px;
            font-size: 13px;
            border: 1px solid #DDE0E8;
            border-radius: 6px;
            background: #FFFFFF;
            color: #1F2A44;
            min-width: 180px;
        }

        /* Stats Cards */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 12px;
            margin-bottom: 18px;
        }
        .stat-box {
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 14px 16px;
        }
        .stat-title {
            font-size: 11px;
            font-weight: 700;
            color: #6B7280;
            text-transform: uppercase;
            letter-spacing: .5px;
        }
        .stat-value {
            font-size: 22px;
            font-weight: 800;
            margin-top: 4px;
        }
        .stat-paid { color: #16A34A; }
        .stat-due { color: #C0172B; }
        .stat-total { color: #1F3B63; }

        /* CLIENT CARDS */
        .client-card {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 14px 16px;
            margin-bottom: 12px;
            color: #1F2A44;
            width: 100%;
            box-sizing: border-box;
            transition: transform .15s, border-color .15s;
        }
        .client-card:hover {
            border-color: #86EFAC;
            background: #FAFEF9;
        }

        .client-card .left {
            display: flex;
            align-items: center;
            gap: 12px;
            min-width: 0;
        }

        .client-icon {
            width: 40px;
            height: 40px;
            flex-shrink: 0;
            border-radius: 6px;
            background: #E3E9FA;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .client-icon svg {
            width: 21px;
            height: 21px;
        }

        .client-info {
            flex: 1;
            min-width: 0;
            font-size: 15px;
            font-weight: 600;
            color: #1F2A44;
        }

        .client-info small {
            display: block;
            color: #6B7280;
            font-size: 11px;
            font-weight: 600;
            letter-spacing: .3px;
            margin-top: 4px;
        }

        .inv-badge {
            font-size: 11px;
            color: #4B5563;
            background: #F3F4F6;
            padding: 2px 6px;
            border-radius: 4px;
            margin-left: 6px;
            font-weight: normal;
        }

        .client-card .right {
            text-align: right;
            flex-shrink: 0;
            display: flex;
            align-items: center;
            gap: 14px;
        }

        .amount-info {
            text-align: right;
        }

        .amount-val {
            font-size: 17px;
            font-weight: 800;
            color: #16A34A;
        }

        .pay-meta {
            font-size: 11px;
            color: #6B7280;
            margin-top: 2px;
        }

        .status-badge {
            width: 28px;
            height: 28px;
            flex-shrink: 0;
            border-radius: 6px;
            background: #DCFCE7;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .status-badge svg {
            width: 16px;
            height: 16px;
        }

        .empty-state {
            background: #FFFFFF;
            border: 1px dashed #DDE0E8;
            border-radius: 8px;
            padding: 40px 20px;
            text-align: center;
            color: #6B7280;
            font-size: 14px;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="client-layout">

        <!-- SIDEBAR -->
        <aside class="client-sidebar">
            <div class="client-sidebar-inner">

                <a href="PaymentPending.aspx" class="sidebar-back">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    <span>Payment</span>
                </a>

                <a href="PaymentPending.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="9"/>
                        <path d="M12 7v5l3 2"/>
                    </svg>
                    Pending Payment
                </a>

                <a href="PaymentCompleted.aspx" class="side-link active">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="9"/>
                        <path d="M8 12l3 3 5-6"/>
                    </svg>
                    Payment Completed
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="client-content">
            <div class="payment-content">

                <h2>Payment Completed</h2>

                <div class="subtitle">
                    View and manage clients who have successfully completed their professional consultation and filing payments.
                </div>

                <!-- ACTION BAR: Filter -->
                <div class="pay-action-bar">
                    <div style="display:flex; align-items:center; gap:8px;">
                        <label style="font-size:12px; font-weight:700; color:#374151;">Filter by Client:</label>
                        <asp:DropDownList ID="ddlClientFilter" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlClientFilter_SelectedIndexChanged" CssClass="pay-select">
                        </asp:DropDownList>
                    </div>

                    <div style="margin-left:auto;">
                        <a href="PaymentPending.aspx" style="font-size:13px; color:#1F3B63; font-weight:600; text-decoration:none;">
                            &larr; View Pending Invoices
                        </a>
                    </div>
                </div>

                <!-- STATS BREAKDOWN -->
                <div class="stats-grid">
                    <div class="stat-box">
                        <div class="stat-title">Total Collected</div>
                        <div class="stat-value stat-paid">
                            <asp:Literal ID="litTotalCompleted" runat="server">₹0.00</asp:Literal>
                        </div>
                    </div>

                    <div class="stat-box">
                        <div class="stat-title">Remaining Due</div>
                        <div class="stat-value stat-due">
                            <asp:Literal ID="litTotalDue" runat="server">₹0.00</asp:Literal>
                        </div>
                    </div>

                    <div class="stat-box">
                        <div class="stat-title">Completed Transactions</div>
                        <div class="stat-value stat-total">
                            <asp:Literal ID="litCompletedCount" runat="server">0</asp:Literal>
                        </div>
                    </div>
                </div>

                <!-- CLIENT SUMMARY BANNER IF FILTERED -->
                <asp:Panel ID="pnlClientDetails" runat="server" Visible="false" style="background:#ECFDF5; border:1px solid #A7F3D0; border-radius:8px; padding:12px 16px; margin-bottom:16px;">
                    <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:8px;">
                        <div>
                            <strong style="color:#065F46; font-size:15px;"><asp:Literal ID="litSelectedClientName" runat="server"></asp:Literal></strong>
                            <span style="color:#047857; font-size:12px; margin-left:8px;"><asp:Literal ID="litSelectedClientEmail" runat="server"></asp:Literal></span>
                        </div>
                        <div>
                            <a href="PaymentPending.aspx?client=<%= SelectedClientId %>" style="font-size:12px; color:#065F46; font-weight:600; text-decoration:underline;">
                                View Outstanding Invoices for this Client →
                            </a>
                        </div>
                    </div>
                </asp:Panel>

                <!-- REPEATER FOR COMPLETED PAYMENTS -->
                <asp:Repeater ID="rptCompletedPayments" runat="server">
                    <ItemTemplate>
                        <div class="client-card">
                            <div class="left">
                                <div class="client-icon">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="#1F3B63" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                        <rect x="4" y="2" width="16" height="20" rx="1"/>
                                        <path d="M9 22v-4h6v4M8 6h.01M12 6h.01M16 6h.01M8 10h.01M12 10h.01M16 10h.01M8 14h.01M12 14h.01M16 14h.01"/>
                                    </svg>
                                </div>

                                <div class="client-info">
                                    <%# Eval("ClientName") %>
                                    <span class="inv-badge"><%# Eval("PaymentNumber") %></span>
                                    <small><%# Eval("BusinessType") %> &bull; <%# Eval("Remarks") %></small>
                                </div>
                            </div>

                            <div class="right">
                                <div class="amount-info">
                                    <div class="amount-val">&#8377;<%# string.Format("{0:N2}", Eval("TotalAmount")) %></div>
                                    <div class="pay-meta">
                                        <%# Eval("PaymentMethod") %> &bull; <%# string.Format("{0:dd MMM yyyy}", Eval("PaymentDate")) %>
                                        <br />
                                        <span style="font-size:10px; color:#9CA3AF;">Ref: <%# Eval("TransactionId") %></span>
                                    </div>
                                </div>

                                <div class="status-badge" title="Payment Verified & Completed">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="#16A34A" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                                        <polyline points="20 6 9 17 4 12"/>
                                    </svg>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <asp:Panel ID="pnlNoCompleted" runat="server" Visible="false" CssClass="empty-state">
                    <svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="#9CA3AF" stroke-width="1.5" style="margin-bottom:8px;"><circle cx="12" cy="12" r="10"/><path d="M12 6v6l4 2"/></svg>
                    <div style="font-weight:600; font-size:15px; color:#4B5563;">No Completed Payments Found</div>
                    <p style="margin:4px 0 0; font-size:12px;">No payment receipts exist for this selection yet.</p>
                </asp:Panel>

            </div>
        </div>

    </div>

</asp:Content>
