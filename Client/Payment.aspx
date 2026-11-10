<%@ Page Title="" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="Payment.aspx.cs" Inherits="E_Accounting.Client.Payment" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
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
                Securely pay for your accounting services and manage filings.
            </p>

            <!-- GST FILING -->
            <div class="account-panel payment-service-panel">

                <label class="payment-service-label">
                    <input type="checkbox"
                           class="payment-choice"
                           data-name="GST Filing"
                           data-amount="149"
                           checked />

                    <span class="account-icon">▤</span>

                    <span class="payment-service-details">
                        <span class="account-service-name">GST Filing</span>
                        <span class="account-service-sub">Monthly returns and compliance reporting.</span>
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
                           checked />

                    <span class="account-icon">♙</span>

                    <span class="payment-service-details">
                        <span class="account-service-name">Income Tax Return</span>
                        <span class="account-service-sub">Annual personal or corporate tax filing.</span>
                    </span>
                </label>

                <div class="account-rule"></div>

                <div class="account-service-name">₹299.00</div>

            </div>

            <!-- PAYMENT SUMMARY -->
            <div class="account-summary">

                <h3>Payment Summary</h3>

                <div id="paymentLines">
                    <div class="account-summary-line">
                        <span>GST Filing Service</span>
                        <span>₹149.00</span>
                    </div>

                    <div class="account-summary-line">
                        <span>Income Tax Return</span>
                        <span>₹299.00</span>
                    </div>
                </div>

                <div class="account-summary-line">
                    <span>Processing Fee</span>
                    <span id="processingFee">₹2.50</span>
                </div>

                <div class="account-summary-line">
                    <span>Tax (18%)</span>
                    <span id="paymentTax">₹26.82</span>
                </div>

                <div class="account-total">
                    <span>Total Amount</span>
                    <span id="paymentTotal">₹477.32</span>
                </div>

                <button class="account-btn" type="button" onclick="payNow()">
                    Pay Now →
                </button>

                <p id="paymentMessage" class="account-muted" aria-live="polite"></p>

            </div>

        </section>
    </div>

<script>
function formatRupees(amount) {
    return "₹" + amount.toFixed(2);
}

function updatePayment() {
    var choices = document.querySelectorAll(".payment-choice");
    var lines = document.getElementById("paymentLines");
    var subtotal = 0;
    var html = "";

    choices.forEach(function (choice) {
        if (choice.checked) {
            var amount = Number(choice.dataset.amount);
            subtotal += amount;

            html +=
                '<div class="account-summary-line">' +
                '<span>' + choice.dataset.name + '</span>' +
                '<span>' + formatRupees(amount) + '</span>' +
                '</div>';
        }
    });

    var fee = subtotal > 0 ? 2.50 : 0;
    var tax = (subtotal + fee) * 0.18;
    var total = subtotal + fee + tax;

    lines.innerHTML = html ||
        '<div class="account-summary-line">' +
        '<span>No services selected</span>' +
        '<span>₹0.00</span>' +
        '</div>';

    document.getElementById("processingFee").textContent = formatRupees(fee);
    document.getElementById("paymentTax").textContent = formatRupees(tax);
    document.getElementById("paymentTotal").textContent = formatRupees(total);
    document.getElementById("paymentMessage").textContent = "";
}

document.querySelectorAll(".payment-choice").forEach(function (choice) {
    choice.addEventListener("change", updatePayment);
});

function payNow() {
    var choices = document.querySelectorAll(".payment-choice");
    var hasSelection = false;

    choices.forEach(function (choice) {
        if (choice.checked) {
            hasSelection = true;
        }
    });

    var message = document.getElementById("paymentMessage");

    if (!hasSelection) {
        message.textContent = "Please select at least one service.";
        return;
    }

    var total = document.getElementById("paymentTotal").textContent;

    // Demo only: no real payment is processed.
    message.textContent =
        "Total payable: " + total +
        ". Connect a payment gateway to complete checkout.";
}

updatePayment();
</script>

</asp:Content>

