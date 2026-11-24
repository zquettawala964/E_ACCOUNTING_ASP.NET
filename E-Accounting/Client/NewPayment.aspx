<%@ Page Title="New Payment" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="NewPayment.aspx.cs" Inherits="E_Accounting.Client.NewPayment" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <script src="https://checkout.razorpay.com/v1/checkout.js"></script>
    <style>
        .badge-pending {
            font-size: 11px;
            font-weight: 700;
            color: #B45309;
            background: #FEF3C7;
            padding: 2px 8px;
            border-radius: 9999px;
            margin-left: 8px;
        }
        .inv-ref {
            font-size: 11px;
            color: #6B7280;
            display: block;
            margin-top: 2px;
        }
        .alert-payment {
            padding: 12px 16px;
            border-radius: 8px;
            margin-bottom: 16px;
            font-size: 13px;
            font-weight: 600;
        }
        .alert-payment.alert-danger {
            background: #FEF2F2;
            color: #991B1B;
            border: 1px solid #FECACA;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="account-workspace payment-new">

        <aside class="account-sidebar">
            <a class="account-back" href="Home.aspx"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M19 12H5M12 19l-7-7 7-7"/></svg> PAYMENTS</a>

            <a class="account-nav active" href="NewPayment.aspx">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="2" y="5" width="20" height="14" rx="2"/><path d="M2 10h20"/></svg> New Payment
            </a>

            <a class="account-nav" href="PaymentHistory.aspx">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg> Payment History
            </a>
        </aside>

        <section class="account-main">

            <h1 class="account-title">New Payment</h1>

            <p class="account-description">
                Securely pay for your accounting services, consultations, and CA-generated invoices online via Razorpay.
            </p>

            <asp:PlaceHolder ID="phPaymentAlert" runat="server" Visible="false">
                <div class="alert-payment alert-danger">
                    <asp:Literal ID="litPaymentError" runat="server"></asp:Literal>
                </div>
            </asp:PlaceHolder>

            <!-- PENDING INVOICES FROM CA (DYNAMIC) -->
            <asp:PlaceHolder ID="phPendingInvoices" runat="server" Visible="false">
                <h3 style="font-size:16px; font-weight:700; color:#1F3B63; margin:16px 0 10px;">
                    Outstanding Invoices from your CA
                </h3>

                <asp:Repeater ID="rptPendingInvoices" runat="server">
                    <ItemTemplate>
                        <div class="account-panel payment-service-panel">
                            <label class="payment-service-label">
                                <input type="checkbox"
                                       class="payment-choice"
                                       data-name="<%# Eval("Remarks") %> (<%# Eval("PaymentNumber") %>)"
                                       data-amount="<%# Eval("Subtotal") %>"
                                       data-tax="<%# Eval("TaxAmount") %>"
                                       data-payment-id="<%# Eval("PaymentId") %>"
                                       checked />

                                <span class="account-icon">▤</span>

                                <span class="payment-service-details">
                                    <span class="account-service-name">
                                        <%# Eval("Remarks") %>
                                        <span class="badge-pending">DUE</span>
                                    </span>
                                    <span class="inv-ref">
                                        Invoice: <%# Eval("PaymentNumber") %> &bull; Issued on <%# string.Format("{0:dd MMM yyyy}", Eval("CreatedAt")) %>
                                    </span>
                                </span>
                            </label>

                            <div class="account-rule"></div>

                            <div class="account-service-name">₹<%# string.Format("{0:N2}", Eval("TotalAmount")) %></div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </asp:PlaceHolder>

            <!-- STANDARD COMPLIANCE SERVICES -->
            <h3 style="font-size:16px; font-weight:700; color:#1F3B63; margin:20px 0 10px;">
                Accounting & Compliance Services
            </h3>

            <!-- GST FILING -->
            <div class="account-panel payment-service-panel">
                <label class="payment-service-label">
                    <input type="checkbox"
                           class="payment-choice"
                           data-name="GST Filing Service"
                           data-amount="149"
                           data-tax="26.82"
                           data-payment-id="0"
                           id="chkGst" />

                    <span class="account-icon">▤</span>

                    <span class="payment-service-details">
                        <span class="account-service-name">GST Filing</span>
                        <span class="account-service-sub">Monthly returns, GSTR-1 & 3B compliance reporting.</span>
                    </span>
                </label>

                <div class="account-rule"></div>

                <div class="account-service-name">₹149.00</div>
            </div>

            <!-- INCOME TAX RETURN -->
            <div class="account-panel payment-service-panel">
                <label class="payment-service-label">
                    <input type="checkbox"
                           class="payment-choice"
                           data-name="Income Tax Return"
                           data-amount="299"
                           data-tax="53.82"
                           data-payment-id="0"
                           id="chkItr" />

                    <span class="account-icon">♙</span>

                    <span class="payment-service-details">
                        <span class="account-service-name">Income Tax Return</span>
                        <span class="account-service-sub">Annual personal or corporate ITR filing & computation.</span>
                    </span>
                </label>

                <div class="account-rule"></div>

                <div class="account-service-name">₹299.00</div>
            </div>

            <!-- AUDIT CONSULTATION -->
            <div class="account-panel payment-service-panel">
                <label class="payment-service-label">
                    <input type="checkbox"
                           class="payment-choice"
                           data-name="Audit & Advisory Consultation"
                           data-amount="499"
                           data-tax="89.82"
                           data-payment-id="0" />

                    <span class="account-icon">⚖</span>

                    <span class="payment-service-details">
                        <span class="account-service-name">Audit & Advisory Consultation</span>
                        <span class="account-service-sub">One-on-one professional session with your chartered accountant.</span>
                    </span>
                </label>

                <div class="account-rule"></div>

                <div class="account-service-name">₹499.00</div>
            </div>

            <!-- PAYMENT SUMMARY -->
            <div class="account-summary">

                <h3>Payment Summary</h3>

                <div id="paymentLines">
                </div>

                <div class="account-summary-line">
                    <span>Tax (GST)</span>
                    <span id="paymentTax">₹0.00</span>
                </div>

                <div class="account-total">
                    <span>Total Amount</span>
                    <span id="paymentTotal">₹0.00</span>
                </div>

                <button class="account-btn" type="button" id="btnPayNow" onclick="initiateRazorpayPayment()">
                    Pay via Razorpay &rarr;
                </button>

                <p id="paymentMessage" class="account-muted" aria-live="polite"></p>

            </div>

        </section>
    </div>

    <!-- Hidden Server Controls to record payment verification on postback -->
    <asp:HiddenField ID="hfRazorpayPaymentId" runat="server" />
    <asp:HiddenField ID="hfSelectedPaymentIds" runat="server" />
    <asp:HiddenField ID="hfTotalAmount" runat="server" />
    <asp:HiddenField ID="hfRemarks" runat="server" />
    <asp:Button ID="btnServerPaymentComplete" runat="server" style="display:none;" OnClick="btnServerPaymentComplete_Click" />

<script>
    var razorpayKeyId = "<%= RazorpayKeyId %>";
    var userFullName = "<%= UserFullName %>";
    var userEmail = "<%= UserEmail %>";
    var userPhone = "<%= UserPhone %>";

    function formatRupees(amount) {
        return "₹" + amount.toFixed(2);
    }

    function updatePayment() {
        var choices = document.querySelectorAll(".payment-choice");
        var lines = document.getElementById("paymentLines");
        var subtotal = 0;
        var totalTax = 0;
        var html = "";
        var count = 0;

        choices.forEach(function (choice) {
            if (choice.checked) {
                count++;
                var amount = parseFloat(choice.dataset.amount) || 0;
                var tax = parseFloat(choice.dataset.tax) || (amount * 0.18);
                subtotal += amount;
                totalTax += tax;

                html +=
                    '<div class="account-summary-line">' +
                    '<span>' + choice.dataset.name + '</span>' +
                    '<span>' + formatRupees(amount) + '</span>' +
                    '</div>';
            }
        });

        var grandTotal = subtotal + totalTax;

        lines.innerHTML = html ||
            '<div class="account-summary-line">' +
            '<span>No services selected</span>' +
            '<span>₹0.00</span>' +
            '</div>';

        document.getElementById("paymentTax").textContent = formatRupees(totalTax);
        document.getElementById("paymentTotal").textContent = formatRupees(grandTotal);
        document.getElementById("paymentMessage").textContent = "";

        return {
            subtotal: subtotal,
            tax: totalTax,
            total: grandTotal,
            count: count
        };
    }

    document.querySelectorAll(".payment-choice").forEach(function (choice) {
        choice.addEventListener("change", updatePayment);
    });

    function initiateRazorpayPayment() {
        var summary = updatePayment();
        var message = document.getElementById("paymentMessage");

        if (summary.count === 0 || summary.total <= 0) {
            message.textContent = "Please select at least one invoice or service to pay.";
            message.style.color = "#C0172B";
            return;
        }

        if (!razorpayKeyId) {
            message.textContent = "Razorpay Key ID is not configured.";
            message.style.color = "#C0172B";
            return;
        }

        var selectedPaymentIds = [];
        var selectedNames = [];

        document.querySelectorAll(".payment-choice").forEach(function (choice) {
            if (choice.checked) {
                var pid = choice.dataset.paymentId;
                if (pid && pid !== "0") {
                    selectedPaymentIds.push(pid);
                }
                selectedNames.push(choice.dataset.name);
            }
        });

        var amountInPaise = Math.round(summary.total * 100);

        var options = {
            "key": razorpayKeyId,
            "amount": amountInPaise,
            "currency": "INR",
            "name": "E-Accounting Portal",
            "description": selectedNames.join(", ").substring(0, 100),
            "image": "https://img.icons8.com/color/96/000000/ledger.png",
            "handler": function (response) {
                // Payment was successful in Razorpay modal
                document.getElementById("<%= hfRazorpayPaymentId.ClientID %>").value = response.razorpay_payment_id;
                document.getElementById("<%= hfSelectedPaymentIds.ClientID %>").value = selectedPaymentIds.join(",");
                document.getElementById("<%= hfTotalAmount.ClientID %>").value = summary.total.toFixed(2);
                document.getElementById("<%= hfRemarks.ClientID %>").value = selectedNames.join(", ");

                message.style.color = "#16A34A";
                message.textContent = "Payment successful (" + response.razorpay_payment_id + ")! Updating records...";

                // Trigger server postback to persist into dbo.payments
                document.getElementById("<%= btnServerPaymentComplete.ClientID %>").click();
            },
            "prefill": {
                "name": userFullName,
                "email": userEmail,
                "contact": userPhone
            },
            "theme": {
                "color": "#1F3B63"
            },
            "modal": {
                "ondismiss": function() {
                    message.style.color = "#6B7280";
                    message.textContent = "Payment was cancelled or checkout closed.";
                }
            }
        };

        var rzp = new Razorpay(options);
        rzp.on('payment.failed', function (response) {
            message.style.color = "#C0172B";
            message.textContent = "Payment failed: " + response.error.description;
        });

        rzp.open();
    }

    // Initialize initial calculations
    // If pending invoices exist, uncheck default GST/ITR so the pending invoice is selected by default
    var hasPending = <%= (phPendingInvoices.Visible ? "true" : "false") %>;
    if (hasPending) {
        var chkG = document.getElementById("chkGst");
        if (chkG) chkG.checked = false;
        var chkI = document.getElementById("chkItr");
        if (chkI) chkI.checked = false;
    } else {
        var chkG = document.getElementById("chkGst");
        if (chkG) chkG.checked = true;
    }
    updatePayment();
</script>

</asp:Content>
