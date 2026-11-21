<%@ Page Title="Payment History" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="PaymentHistory.aspx.cs" Inherits="E_Accounting.Client.PaymentHistory" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .payment-status-badge {
            font-size: 10px;
            font-weight: 700;
            text-transform: uppercase;
            padding: 3px 8px;
            border-radius: 9999px;
            letter-spacing: .4px;
        }
        .badge-completed {
            background: #DCFCE7;
            color: #166534;
        }
        .alert-success-payment {
            background: #ECFDF5;
            border: 1px solid #A7F3D0;
            color: #065F46;
            padding: 14px 18px;
            border-radius: 8px;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 12px;
            font-weight: 600;
        }
        .alert-success-payment svg {
            width: 24px;
            height: 24px;
            flex-shrink: 0;
            color: #10B981;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="account-workspace payment-history">

        <aside class="account-sidebar">
            <a class="account-back" href="Home.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M19 12H5M12 19l-7-7 7-7"/></svg> PAYMENTS</a>

            <a class="account-nav" href="NewPayment.aspx">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="2" y="5" width="20" height="14" rx="2"/><path d="M2 10h20"/></svg> New Payment
            </a>

            <a class="account-nav active" href="PaymentHistory.aspx">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg> Payment History
            </a>
        </aside>

        <section class="account-main">

            <asp:PlaceHolder ID="phSuccessBanner" runat="server" Visible="false">
                <div class="alert-success-payment">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/>
                        <polyline points="22 4 12 14.01 9 11.01"/>
                    </svg>
                    <div>
                        <div style="font-size:15px; font-weight:700;">Payment Successful!</div>
                        <div style="font-size:12px; font-weight:normal; margin-top:2px;">
                            Your payment with Transaction ID <asp:Literal ID="litTxnId" runat="server"></asp:Literal> has been confirmed and updated in your account history.
                        </div>
                    </div>
                </div>
            </asp:PlaceHolder>

            <h1 class="account-title">Payment History</h1>

            <p class="account-description">
                Track and manage your past transactions, service fees, and CA invoice receipts.
            </p>

            <!-- SEARCH -->
            <input class="account-search"
                   id="historySearch"
                   type="search"
                   placeholder="Search payments, transactions, or services..."
                   oninput="filterPayments()"
                   aria-label="Search payment history" />

            <!-- TRANSACTION CARDS -->
            <div id="historyItems">

                <asp:Repeater ID="rptPaymentHistory" runat="server">
                    <ItemTemplate>
                        <div class="account-panel payment-history-item" style="display:flex; justify-content:space-between; align-items:center;">
                            <div>
                                <div class="account-history-title">
                                    <%# Eval("Remarks") %>
                                    <span class="payment-status-badge badge-completed"><%# Eval("PaymentStatus") %></span>
                                </div>

                                <div class="account-history-meta">
                                    <%# string.Format("{0:dd MMM yyyy, hh:mm tt}", Eval("PaymentDate")) %> &bull; 
                                    Method: <%# Eval("PaymentMethod") %> &bull; 
                                    Trans ID: #<%# Eval("TransactionId") %> &bull; 
                                    Ref: <%# Eval("PaymentNumber") %>
                                </div>
                            </div>

                            <div class="account-history-amount" style="text-align:right;">
                                ₹<%# string.Format("{0:N2}", Eval("TotalAmount")) %>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <asp:Panel ID="pnlNoPaymentsInDb" runat="server" Visible="false" style="text-align:center; padding:40px 20px; color:#6B7280;">
                    <svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="#9CA3AF" stroke-width="1.5" style="margin-bottom:8px;"><circle cx="12" cy="12" r="10"/><path d="M12 6v6l4 2"/></svg>
                    <div style="font-weight:600; font-size:15px; color:#4B5563;">No Payment Records Found</div>
                    <p style="margin:4px 0 0; font-size:12px;">You haven't made any payments yet. Invoices and service payments will show here once completed.</p>
                </asp:Panel>

                <p id="noPayments" class="account-muted" style="display:none; text-align:center; padding:20px;">
                    No matching payments found for your search filter.
                </p>

            </div>

        </section>
    </div>

<script>
function filterPayments() {
    var query = document.getElementById("historySearch").value.toLowerCase().trim();
    var items = document.querySelectorAll(".payment-history-item");
    var visibleCount = 0;

    items.forEach(function (item) {
        var matches = item.textContent.toLowerCase().indexOf(query) !== -1;
        item.style.display = matches ? "" : "none";

        if (matches) {
            visibleCount++;
        }
    });

    var noSearch = document.getElementById("noPayments");
    if (noSearch) {
        noSearch.style.display = (items.length > 0 && visibleCount === 0) ? "block" : "none";
    }
}
</script>
</asp:Content>
