<%@ Page Title="Pending Payments" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="PaymentPending.aspx.cs" Inherits="E_Accounting.CA.PaymentPending" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .pay-layout {
            display: flex;
            align-items: stretch;
            background: #F7F6FD;
            margin: -25px -20px -60px -20px;
            min-height: calc(100vh - 85px);
            font-family: Arial, sans-serif;
        }

        /* ===== SIDEBAR ===== */
        .pay-sidebar {
            width: 260px;
            min-width: 260px;
            flex: 0 0 260px;
            background: #FFFFFF;
            border-right: 1px solid #DDE0E8;
        }

        .pay-sidebar-inner {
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

        /* ===== MAIN CONTENT ===== */
        .pay-content {
            flex: 1;
            min-width: 0;
            padding: 22px 24px 28px;
            width: 100%;
            max-width: none;
            box-sizing: border-box;
            align-self: stretch;
        }

        .pay-header-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 12px;
            margin-bottom: 14px;
        }

        .pay-content h1 {
            color: #1F3B63;
            font-size: 28px;
            font-weight: 700;
            margin: 0;
        }

        .pay-sub {
            font-size: 13px;
            line-height: 1.5;
            color: #6B7280;
            margin: 4px 0 16px;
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

        .pay-btn-primary {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            background: #1F3B63;
            color: #FFFFFF;
            font-weight: 600;
            font-size: 13px;
            padding: 9px 16px;
            border-radius: 6px;
            border: none;
            cursor: pointer;
            text-decoration: none;
        }
        .pay-btn-primary:hover {
            background: #152843;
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
        .stat-due { color: #C0172B; }
        .stat-paid { color: #16A34A; }
        .stat-total { color: #1F3B63; }

        /* Invoice Modal / Panel */
        .invoice-card {
            background: #FFFFFF;
            border: 1px solid #C7D2FE;
            border-radius: 8px;
            padding: 18px 20px;
            margin-bottom: 20px;
            box-shadow: 0 4px 12px rgba(31, 59, 99, 0.06);
        }
        .invoice-title {
            font-size: 16px;
            font-weight: 700;
            color: #1F3B63;
            margin-bottom: 14px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .invoice-form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 14px;
            margin-bottom: 14px;
        }
        .form-group label {
            display: block;
            font-size: 12px;
            font-weight: 600;
            color: #4B5563;
            margin-bottom: 4px;
        }
        .form-control {
            width: 100%;
            padding: 8px 10px;
            font-size: 13px;
            border: 1px solid #D1D5DB;
            border-radius: 6px;
            box-sizing: border-box;
        }

        /* ===== PAYMENT CARDS ===== */
        .pay-card {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 8px;
            padding: 14px 16px;
            margin-bottom: 12px;
            width: 100%;
            box-sizing: border-box;
            transition: transform .15s, border-color .15s;
            text-decoration: none;
        }
        .pay-card:hover {
            border-color: #A5B4FC;
            background: #FAFAFE;
        }

        .pay-card .left {
            display: flex;
            align-items: center;
            gap: 12px;
            min-width: 0;
        }

        .pay-card .icon {
            width: 40px;
            height: 40px;
            flex-shrink: 0;
            border-radius: 6px;
            background-color: #EEF1FA;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #1F3B63;
        }

        .pay-card .name {
            font-weight: 700;
            font-size: 15px;
            color: #1F2A44;
        }

        .pay-card .type {
            font-size: 11px;
            font-weight: 600;
            color: #6B7280;
            margin-top: 3px;
        }

        .pay-card .inv-num {
            font-size: 11px;
            color: #4B5563;
            background: #F3F4F6;
            padding: 2px 6px;
            border-radius: 4px;
            margin-left: 6px;
        }

        .pay-card .right {
            text-align: right;
            flex-shrink: 0;
        }

        .pay-card .label {
            font-size: 10px;
            letter-spacing: .5px;
            color: #6B7280;
            text-transform: uppercase;
            font-weight: 600;
        }

        .pay-card .amount {
            font-size: 17px;
            font-weight: 800;
            color: #C0172B;
            margin-top: 2px;
        }

        .pay-card .due-date {
            font-size: 11px;
            color: #9CA3AF;
            margin-top: 2px;
        }

        .alert-box {
            padding: 12px 16px;
            border-radius: 6px;
            font-size: 13px;
            margin-bottom: 16px;
            font-weight: 600;
        }
        .alert-success { background: #ECFDF5; color: #065F46; border: 1px solid #A7F3D0; }
        .alert-danger { background: #FEF2F2; color: #991B1B; border: 1px solid #FECACA; }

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

    <div class="pay-layout">

        <!-- SIDEBAR -->
        <aside class="pay-sidebar">
            <div class="pay-sidebar-inner">

                <a href="Dashboard.aspx" class="sidebar-back">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    Payment
                </a>

                <a href="PaymentPending.aspx" class="side-link active">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="9"/>
                        <path d="M12 7v5l3 2"/>
                    </svg>
                    Pending Payment
                </a>

                <a href="PaymentCompleted.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="9"/>
                        <path d="M8 12l3 3 5-6"/>
                    </svg>
                    Payment Completed
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="pay-content">

            <asp:PlaceHolder ID="phAlert" runat="server" Visible="false">
                <div id="divAlert" runat="server" class="alert-box">
                    <asp:Literal ID="litAlertMsg" runat="server"></asp:Literal>
                </div>
            </asp:PlaceHolder>

            <div class="pay-header-row">
                <div>
                    <h1>Pending Payment</h1>
                    <p class="pay-sub">
                        View and manage client invoices with outstanding dues. Create custom invoices that automatically appear in the client's payment portal.
                    </p>
                </div>
            </div>

            <!-- ACTION BAR: Filter + Create Invoice Button -->
            <div class="pay-action-bar">
                <div style="display:flex; align-items:center; gap:8px;">
                    <label style="font-size:12px; font-weight:700; color:#374151;">Filter by Client:</label>
                    <asp:DropDownList ID="ddlClientFilter" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlClientFilter_SelectedIndexChanged" CssClass="pay-select">
                    </asp:DropDownList>
                </div>

                <div style="margin-left:auto; display:flex; gap:8px;">
                    <asp:Button ID="btnToggleInvoice" runat="server" Text="+ Create Invoice" CssClass="pay-btn-primary" OnClick="btnToggleInvoice_Click" />
                </div>
            </div>

            <!-- INVOICE CREATION SECTION (EXPANDABLE) -->
            <asp:Panel ID="pnlCreateInvoice" runat="server" Visible="false" CssClass="invoice-card">
                <div class="invoice-title">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1F3B63" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/></svg>
                    Create New Client Invoice
                </div>

                <div class="invoice-form-grid">
                    <div class="form-group">
                        <label>Select Client *</label>
                        <asp:DropDownList ID="ddlInvoiceClient" runat="server" CssClass="form-control" AutoPostBack="false">
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvInvoiceClient" runat="server" ControlToValidate="ddlInvoiceClient"
                            InitialValue="" ErrorMessage="Please select a client." Display="Dynamic"
                            ForeColor="#B42318" Font-Size="11px" ValidationGroup="InvoiceGroup" />
                    </div>

                    <div class="form-group">
                        <label>Service / Description *</label>
                        <asp:TextBox ID="txtServiceDescription" runat="server" CssClass="form-control" placeholder="e.g. GST Filing - Q3 / Annual Audit" MaxLength="150"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvServiceDescription" runat="server" ControlToValidate="txtServiceDescription"
                            ErrorMessage="Service description is required." Display="Dynamic"
                            ForeColor="#B42318" Font-Size="11px" ValidationGroup="InvoiceGroup" />
                    </div>

                    <div class="form-group">
                        <label>Subtotal Amount (₹) *</label>
                        <asp:TextBox ID="txtSubtotal" runat="server" CssClass="form-control" placeholder="e.g. 5000"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfvSubtotal" runat="server" ControlToValidate="txtSubtotal"
                            ErrorMessage="Subtotal amount is required." Display="Dynamic"
                            ForeColor="#B42318" Font-Size="11px" ValidationGroup="InvoiceGroup" />
                        <asp:RegularExpressionValidator ID="revSubtotal" runat="server" ControlToValidate="txtSubtotal"
                            ValidationExpression="^\d+(\.\d{1,2})?$" ErrorMessage="Enter a valid positive amount (e.g. 5000 or 5000.00)."
                            Display="Dynamic" ForeColor="#B42318" Font-Size="11px" ValidationGroup="InvoiceGroup" />
                    </div>

                    <div class="form-group">
                        <label>Tax Rate (GST)</label>
                        <asp:DropDownList ID="ddlTaxRate" runat="server" CssClass="form-control">
                            <asp:ListItem Value="18" Selected="True">18% GST</asp:ListItem>
                            <asp:ListItem Value="12">12% GST</asp:ListItem>
                            <asp:ListItem Value="5">5% GST</asp:ListItem>
                            <asp:ListItem Value="0">0% (Nil / Exempt)</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                </div>

                <div style="display:flex; justify-content:flex-end; gap:8px;">
                    <asp:Button ID="btnCancelInvoice" runat="server" Text="Cancel" CssClass="pay-btn-primary" style="background:#6B7280;" OnClick="btnCancelInvoice_Click" CausesValidation="false" />
                    <asp:Button ID="btnGenerateInvoice" runat="server" Text="Generate & Send Invoice" CssClass="pay-btn-primary" OnClick="btnGenerateInvoice_Click" ValidationGroup="InvoiceGroup" />
                </div>
            </asp:Panel>

            <!-- STATS BREAKDOWN FOR CURRENT VIEW -->
            <div class="stats-grid">
                <div class="stat-box">
                    <div class="stat-title">Total Outstanding Due</div>
                    <div class="stat-value stat-due">
                        <asp:Literal ID="litTotalDue" runat="server">₹0.00</asp:Literal>
                    </div>
                </div>

                <div class="stat-box">
                    <div class="stat-title">Completed Payments</div>
                    <div class="stat-value stat-paid">
                        <asp:Literal ID="litTotalCompleted" runat="server">₹0.00</asp:Literal>
                    </div>
                </div>

                <div class="stat-box">
                    <div class="stat-title">Pending Invoices</div>
                    <div class="stat-value stat-total">
                        <asp:Literal ID="litPendingCount" runat="server">0</asp:Literal>
                    </div>
                </div>
            </div>

            <!-- CLIENT SPECIFIC SUMMARY BANNER IF CLIENT SELECTED -->
            <asp:Panel ID="pnlClientDetails" runat="server" Visible="false" style="background:#EEF2FF; border:1px solid #C7D2FE; border-radius:8px; padding:12px 16px; margin-bottom:16px;">
                <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:8px;">
                    <div>
                        <strong style="color:#1F3B63; font-size:15px;"><asp:Literal ID="litSelectedClientName" runat="server"></asp:Literal></strong>
                        <span style="color:#4B5563; font-size:12px; margin-left:8px;"><asp:Literal ID="litSelectedClientEmail" runat="server"></asp:Literal></span>
                    </div>
                    <div>
                        <a href="PaymentCompleted.aspx?client=<%= SelectedClientId %>" style="font-size:12px; color:#1F3B63; font-weight:600; text-decoration:underline;">
                            View Completed Payments for this Client →
                        </a>
                    </div>
                </div>
            </asp:Panel>

            <!-- REPEATER FOR PENDING INVOICES -->
            <asp:Repeater ID="rptPendingPayments" runat="server">
                <ItemTemplate>
                    <div class="pay-card">
                        <div class="left">
                            <div class="icon">
                                <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <rect x="4" y="2" width="16" height="20" rx="1"/>
                                    <path d="M9 22v-4h6v4M8 6h.01M12 6h.01M16 6h.01M8 10h.01M12 10h.01M16 10h.01M8 14h.01M12 14h.01M16 14h.01"/>
                                </svg>
                            </div>
                            <div>
                                <div class="name">
                                    <%# Eval("ClientName") %>
                                    <span class="inv-num"><%# Eval("PaymentNumber") %></span>
                                </div>
                                <div class="type">
                                    <%# Eval("BusinessType") %> &bull; <%# Eval("Remarks") %>
                                </div>
                            </div>
                        </div>

                        <div class="right">
                            <div class="label">Balance Due</div>
                            <div class="amount">&#8377;<%# string.Format("{0:N2}", Eval("TotalAmount")) %></div>
                            <div class="due-date">Created: <%# string.Format("{0:dd MMM yyyy}", Eval("CreatedAt")) %></div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <asp:Panel ID="pnlNoPending" runat="server" Visible="false" CssClass="empty-state">
                <svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="#9CA3AF" stroke-width="1.5" style="margin-bottom:8px;"><circle cx="12" cy="12" r="10"/><path d="M12 6v6l4 2"/></svg>
                <div style="font-weight:600; font-size:15px; color:#4B5563;">No Pending Payments Found</div>
                <p style="margin:4px 0 0; font-size:12px;">All invoices for this selection have been cleared or none have been generated yet.</p>
            </asp:Panel>

        </div>

    </div>

</asp:Content>
