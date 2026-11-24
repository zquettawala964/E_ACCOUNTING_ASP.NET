<%@ Page Title="Rate Us - E-Accounting" Language="C#" MasterPageFile="~/Client/Main.Master" AutoEventWireup="true" CodeBehind="RateUs.aspx.cs" Inherits="E_Accounting.Client.RateUs" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .star-rating-container {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 8px;
            margin: 10px 0 6px;
        }
        .star-btn {
            background: transparent;
            border: none;
            font-size: 32px;
            color: #d1d5db;
            cursor: pointer;
            transition: color 0.15s ease-in-out, transform 0.1s ease-in-out;
            padding: 0 4px;
            line-height: 1;
        }
        .star-btn:hover {
            transform: scale(1.15);
        }
        .star-btn.active {
            color: #f59e0b;
        }
        .rating-label-display {
            text-align: center;
            font-size: 13px;
            font-weight: 700;
            color: #1e3a8a;
            margin-bottom: 14px;
        }
        .alert-success {
            background-color: #ecfdf5;
            color: #065f46;
            border: 1px solid #a7f3d0;
        }
        .alert-danger {
            background-color: #fef2f2;
            color: #991b1b;
            border: 1px solid #fecaca;
        }
        .rating-minimal-summary {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 14px;
            margin-top: 14px;
            padding: 8px 14px;
            background: #ffffff;
            border: 1px solid #e5e7eb;
            border-radius: 6px;
            font-size: 11px;
            color: #64748b;
        }
        .rating-minimal-item {
            display: inline-flex;
            align-items: center;
            gap: 5px;
        }
        .rating-star-icon {
            color: #f59e0b;
            font-size: 13px;
        }
        .rating-score-highlight {
            font-weight: 700;
            color: #1e3a8a;
        }
        .rating-minimal-divider {
            display: inline-block;
            width: 1px;
            height: 12px;
            background: #d1d5db;
        }
        .user-rating-pill {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            background: #fef3c7;
            color: #92400e;
            font-weight: 700;
            padding: 3px 10px;
            border-radius: 12px;
            font-size: 12px;
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="settings-workspace">
        <aside class="settings-sidebar support-sidebar">
            <a class="settings-back" href="Home.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M19 12H5 M12 19l-7-7 7-7"
                          fill="none" stroke="currentColor"
                          stroke-width="2" stroke-linecap="round"
                          stroke-linejoin="round"/>
                </svg>
                HELP &amp; SUPPORT
            </a>

            <a class="settings-link" href="FAQ.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M4 4h13a2 2 0 0 1 2 2v13H6a2 2 0 0 0-2 2z"
                          fill="none" stroke="currentColor"
                          stroke-width="1.8" stroke-linejoin="round"/>
                    <path d="M8 8a3 3 0 1 1 4 2.83c-1 .4-1.5 1-1.5 2.17 M10.5 16h.01"
                          fill="none" stroke="currentColor"
                          stroke-width="1.8" stroke-linecap="round"/>
                </svg>
                FAQ
            </a>

            <a class="settings-link" href="UserGuide.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M3 5.5c3-1.5 6-.8 9 1.5v14c-3-2.3-6-3-9-1.5z M21 5.5c-3-1.5-6-.8-9 1.5v14c3-2.3 6-3 9-1.5z"
                          fill="none" stroke="currentColor"
                          stroke-width="1.8" stroke-linejoin="round"/>
                </svg>
                User Guide
            </a>

            <a class="settings-link" href="ContactUs.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <rect x="3" y="5" width="18" height="14" rx="1"
                          fill="none" stroke="currentColor" stroke-width="1.8"/>
                    <path d="m4 7 8 6 8-6"
                          fill="none" stroke="currentColor"
                          stroke-width="1.8" stroke-linejoin="round"/>
                </svg>
                Contact Us
            </a>

            <a class="settings-link" href="Feedback.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M4 4h16v13H9l-5 4z"
                          fill="none" stroke="currentColor"
                          stroke-width="1.8" stroke-linejoin="round"/>
                    <path d="M8 8h8 M8 11h8 M8 14h5"
                          fill="none" stroke="currentColor"
                          stroke-width="1.6" stroke-linecap="round"/>
                </svg>
                Feedback
            </a>

            <a class="settings-link active" href="RateUs.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="m12 3 2.8 5.7 6.2.9-4.5 4.4 1.1 6.2-5.6-3-5.6 3 1.1-6.2L3 9.6l6.2-.9z"
                          fill="none" stroke="currentColor"
                          stroke-width="1.8" stroke-linejoin="round"/>
                </svg>
                Rate Us
            </a>

            <a class="settings-link" href="AboutUs.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <circle cx="12" cy="12" r="9"
                            fill="none" stroke="currentColor" stroke-width="1.8"/>
                    <path d="M12 11v5 M12 8h.01"
                          fill="none" stroke="currentColor"
                          stroke-width="2" stroke-linecap="round"/>
                </svg>
                About Us
            </a>

            <a class="settings-link" href="TermsAndConditions.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="m14 4 6 6 M4 20l6-6 M7 3l14 14 M3 7l14 14 M5 5l4-4 M15 19l4-4"
                          fill="none" stroke="currentColor"
                          stroke-width="1.8" stroke-linecap="round"
                          stroke-linejoin="round"/>
                </svg>
                Terms and Condition
            </a>

            <a class="settings-link" href="PrivacyPolicy.aspx">
                <svg viewBox="0 0 24 24" aria-hidden="true">
                    <path d="M12 3 20 6v5c0 5-3.5 8-8 10-4.5-2-8-5-8-10V6z"
                          fill="none" stroke="currentColor"
                          stroke-width="1.8" stroke-linejoin="round"/>
                    <rect x="9" y="10" width="6" height="5" rx="1"
                          fill="none" stroke="currentColor" stroke-width="1.5"/>
                    <path d="M10 10V8.5a2 2 0 0 1 4 0V10"
                          fill="none" stroke="currentColor" stroke-width="1.5"/>
                </svg>
                Privacy Policy
            </a>
        </aside>

        <main class="settings-main">
            <h1 class="settings-title">Rate Us</h1>
            <p class="settings-description">We value your opinion. Please take a moment to rate your experience with E-Accounting.</p>

            <asp:Panel ID="pnlRatingMsg" runat="server" Visible="false" style="margin-bottom:14px;padding:12px 14px;border-radius:6px;font-size:12px;font-weight:600;">
                <asp:Label ID="lblRatingMessage" runat="server" />
            </asp:Panel>

            <section class="settings-card">
                <asp:Panel ID="pnlExistingRatingNotice" runat="server" Visible="false" style="margin-bottom:14px;padding:10px 12px;background:#f0f9ff;border:1px solid #bae6fd;border-radius:6px;font-size:12px;color:#0369a1;">
                    <div style="display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:8px;">
                        <span>You previously submitted a rating:</span>
                        <span class="user-rating-pill">
                            <asp:Literal ID="litPrevStars" runat="server" />
                            <asp:Literal ID="litPrevScore" runat="server" />
                        </span>
                    </div>
                    <div style="font-size:11px;color:#64748b;margin-top:4px;">
                        <asp:Literal ID="litPrevDate" runat="server" />
                    </div>
                </asp:Panel>

                <p style="text-align:center;color:#1e3a8a;font-size:13px;font-weight:700;margin-bottom:2px;">
                    How would you rate your experience?
                </p>

                <!-- Hidden field for server side -->
                <asp:HiddenField ID="hfRating" runat="server" Value="5" />

                <!-- Interactive Star Selector -->
                <div class="star-rating-container" id="starContainer">
                    <button type="button" class="star-btn" data-val="1" onclick="selectStar(1)">★</button>
                    <button type="button" class="star-btn" data-val="2" onclick="selectStar(2)">★</button>
                    <button type="button" class="star-btn" data-val="3" onclick="selectStar(3)">★</button>
                    <button type="button" class="star-btn" data-val="4" onclick="selectStar(4)">★</button>
                    <button type="button" class="star-btn" data-val="5" onclick="selectStar(5)">★</button>
                </div>
                <div id="ratingText" class="rating-label-display">5 - Excellent</div>

                <label class="settings-form-label" for="<%= txtRatingComments.ClientID %>">
                    Tell us more about your experience (optional)
                </label>
                <asp:TextBox ID="txtRatingComments" runat="server" TextMode="MultiLine" Rows="3" CssClass="settings-textarea" placeholder="What did you like or dislike? How can we make it better?" />

                <asp:Button ID="btnSubmitRating" runat="server" Text="Submit Review" CssClass="settings-button" OnClick="btnSubmitRating_Click" style="margin-top:12px;" />
            </section>

            <!-- Minimal Rating Summary after Settings Card -->
            <div class="rating-minimal-summary">
                <span class="rating-minimal-item">
                    <span class="rating-star-icon">★</span>
                    <span class="rating-score-highlight"><asp:Label ID="lblAvgRating" runat="server" Text="5.0" /> / 5.0</span>
                    <span>Average Rating</span>
                </span>
                <span class="rating-minimal-divider"></span>
                <span class="rating-minimal-item">
                    <span class="rating-score-highlight"><asp:Label ID="lblTotalRatings" runat="server" Text="0" /></span>
                    <span>Total Reviews</span>
                </span>
            </div>
        </main>
    </div>

    <script type="text/javascript">
        var labels = {
            1: "1 - Poor",
            2: "2 - Fair",
            3: "3 - Good",
            4: "4 - Very Good",
            5: "5 - Excellent"
        };

        function selectStar(score) {
            var hf = document.getElementById('<%= hfRating.ClientID %>');
            if (hf) {
                hf.value = score;
            }
            renderStars(score);
        }

        function renderStars(score) {
            var buttons = document.querySelectorAll('#starContainer .star-btn');
            buttons.forEach(function (btn) {
                var v = parseInt(btn.getAttribute('data-val'), 10);
                if (v <= score) {
                    btn.classList.add('active');
                } else {
                    btn.classList.remove('active');
                }
            });
            var lbl = document.getElementById('ratingText');
            if (lbl && labels[score]) {
                lbl.textContent = labels[score];
            }
        }

        // Initialize stars on page load based on hidden field value
        document.addEventListener('DOMContentLoaded', function () {
            var hf = document.getElementById('<%= hfRating.ClientID %>');
            var val = hf && hf.value ? parseInt(hf.value, 10) : 5;
            if (isNaN(val) || val < 1 || val > 5) val = 5;
            renderStars(val);
        });
    </script>

</asp:Content>
