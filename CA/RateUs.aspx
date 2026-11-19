<%@ Page Title="Rate Us - E-Accounting" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="RateUs.aspx.cs" Inherits="E_Accounting.CA.RateUs" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .settings-layout {
            display: flex;
            align-items: stretch;
            background: #F7F6FD;
            margin: -25px -20px -60px -20px;
            min-height: calc(100vh - 85px);
            font-family: Arial, sans-serif;
        }

        /* SIDEBAR */
        .settings-sidebar {
            width: 260px;
            min-width: 260px;
            flex: 0 0 260px;
            background: #FFFFFF;
            border-right: 1px solid #DDE0E8;
        }

        .settings-sidebar-inner {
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
        .settings-content {
            flex: 1;
            min-width: 0;
            padding: 22px 24px 28px;
            box-sizing: border-box;
        }

        .settings-inner {
            width: 100%;
            max-width: none;
            box-sizing: border-box;
            align-self: stretch;
        }

        .settings-content h2 {
            color: #1F3B63;
            font-size: 28px;
            font-weight: 700;
            margin: 0 0 6px;
        }

        .subtitle {
            font-size: 12px;
            color: #6B7280;
            line-height: 1.5;
            margin-bottom: 18px;
        }

        /* CARDS */
        .help-card {
            width: 100%;
            box-sizing: border-box;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 7px;
            padding: 18px;
            margin-bottom: 18px;
            color: #1F2A44;
        }

        .card-header-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 14px;
            flex-wrap: wrap;
            gap: 8px;
        }

        .card-title-text {
            font-size: 15px;
            font-weight: 700;
            color: #1F3B63;
        }

        /* ANALYTICS GRID */
        .analytics-grid {
            display: grid;
            grid-template-columns: 200px 1fr;
            gap: 24px;
            align-items: center;
            margin-bottom: 8px;
        }

        .score-box {
            text-align: center;
            padding: 16px;
            background: #F7F6FD;
            border-radius: 8px;
            border: 1px solid #E2E8F0;
        }

        .big-score {
            font-size: 42px;
            font-weight: 800;
            color: #1F3B63;
            line-height: 1;
        }

        .stars-gold {
            color: #f59e0b;
            font-size: 20px;
            margin: 6px 0;
            letter-spacing: 2px;
        }

        .total-text {
            font-size: 12px;
            color: #64748b;
            font-weight: 600;
        }

        .bar-row {
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 12px;
            margin-bottom: 6px;
        }

        .bar-label {
            width: 45px;
            color: #334155;
            font-weight: 600;
        }

        .bar-track {
            flex: 1;
            height: 9px;
            background: #e2e8f0;
            border-radius: 5px;
            overflow: hidden;
        }

        .bar-fill {
            height: 100%;
            background: #f59e0b;
            border-radius: 5px;
        }

        .bar-count {
            width: 35px;
            text-align: right;
            color: #64748b;
            font-weight: 600;
        }

        /* REVIEW ITEMS */
        .review-card {
            background: #fafafc;
            border: 1px solid #e2e8f0;
            border-radius: 6px;
            padding: 12px 14px;
            margin-bottom: 10px;
            transition: border-color 0.15s ease;
        }

        .review-card:hover {
            border-color: #cbd5e1;
            background: #ffffff;
        }

        .review-top {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 6px;
            flex-wrap: wrap;
            gap: 8px;
        }

        .reviewer-name {
            font-weight: 700;
            font-size: 13px;
            color: #1e293b;
        }

        .review-date {
            font-size: 11px;
            color: #64748b;
        }

        .review-comment {
            font-size: 12px;
            color: #334155;
            line-height: 1.5;
            white-space: pre-wrap;
            word-break: break-word;
        }

        /* INTERACTIVE STARS FOR CA SUBMISSION */
        .star-pick-row {
            display: flex;
            justify-content: center;
            gap: 6px;
            margin: 8px 0 12px;
        }

        .star-pick-btn {
            background: transparent;
            border: none;
            font-size: 30px;
            color: #cbd5e1;
            cursor: pointer;
            transition: color 0.15s ease, transform 0.1s ease;
            line-height: 1;
            padding: 0 3px;
        }

        .star-pick-btn:hover {
            transform: scale(1.15);
        }

        .star-pick-btn.active {
            color: #f59e0b;
        }

        .field label {
            display: block;
            font-size: 12px;
            font-weight: 700;
            color: #1F3B63;
            margin-bottom: 6px;
        }

        .field textarea {
            width: 100%;
            box-sizing: border-box;
            padding: 9px 10px;
            border: 1px solid #DDE0E8;
            border-radius: 5px;
            min-height: 75px;
            resize: vertical;
            font-family: Arial, sans-serif;
            font-size: 12px;
            color: #1F2A44;
        }

        .btn {
            background: #0F2A4A;
            color: #FFFFFF;
            border: none;
            border-radius: 5px;
            padding: 10px 20px;
            font-size: 12px;
            font-weight: 700;
            font-family: inherit;
            cursor: pointer;
            transition: background 0.15s ease;
        }

        .btn:hover {
            background: #1F3B63;
        }

        .alert-success {
            background-color: #ecfdf5;
            color: #065f46;
            border: 1px solid #a7f3d0;
            padding: 10px 14px;
            border-radius: 5px;
            margin-bottom: 12px;
            font-size: 12px;
            font-weight: 600;
        }

        .alert-danger {
            background-color: #fef2f2;
            color: #991b1b;
            border: 1px solid #fecaca;
            padding: 10px 14px;
            border-radius: 5px;
            margin-bottom: 12px;
            font-size: 12px;
            font-weight: 600;
        }

        @media (max-width: 768px) {
            .analytics-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="settings-layout">

        <!-- SIDEBAR -->
        <aside class="settings-sidebar">
            <div class="settings-sidebar-inner">

                <a href="EditProfile.aspx" class="sidebar-back">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M19 12H5M12 19l-7-7 7-7"/>
                    </svg>
                    <span>Help &amp; Support</span>
                </a>

                <!-- FAQ -->
                <a href="FAQ.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="6" y="3" width="15" height="15" rx="2"/>
                        <path d="M3 7v12a2 2 0 0 0 2 2h12"/>
                        <path d="M11 9a2 2 0 1 1 3.2 1.6c-.7.5-1.2.9-1.2 1.6"/>
                        <path d="M13 15h.01"/>
                    </svg>
                    FAQ
                </a>

                <!-- USER GUIDE -->
                <a href="UserGuide.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M12 7v14"/>
                        <path d="M3 18a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1h5a4 4 0 0 1 4 4 4 4 0 0 1 4-4h5a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1h-6a3 3 0 0 0-3 3 3 3 0 0 0-3-3z"/>
                    </svg>
                    User Guide
                </a>

                <!-- CONTACT US -->
                <a href="ContactUs.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <rect x="2" y="4" width="20" height="16" rx="2"/>
                        <path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"/>
                    </svg>
                    Contact Us
                </a>

                <!-- FEEDBACK -->
                <a href="Feedback.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>
                        <path d="M7 8h10"/>
                        <path d="M7 12h6"/>
                    </svg>
                    Feedback
                </a>

                <!-- RATE US -->
                <a href="RateUs.aspx" class="side-link active">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M11.525 2.295a.53.53 0 0 1 .95 0l2.31 4.679a2.123 2.123 0 0 0 1.595 1.16l5.166.756a.53.53 0 0 1 .294.904l-3.736 3.638a2.123 2.123 0 0 0-.611 1.878l.882 5.14a.53.53 0 0 1-.771.56l-4.618-2.428a2.122 2.122 0 0 0-1.973 0L6.396 21.01a.53.53 0 0 1-.77-.56l.881-5.139a2.122 2.122 0 0 0-.611-1.879L2.16 9.795a.53.53 0 0 1 .294-.906l5.165-.755a2.122 2.122 0 0 0 1.597-1.16z"/>
                    </svg>
                    Rate Us
                </a>

                <!-- ABOUT US -->
                <a href="AboutUs.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="10"/>
                        <path d="M12 16v-4"/>
                        <path d="M12 8h.01"/>
                    </svg>
                    About Us
                </a>

                <!-- TERMS AND CONDITIONS -->
                <a href="TermsAndConditions.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="m14.5 12.5-8 8a2.119 2.119 0 1 1-3-3l8-8"/>
                        <path d="m16 16 6-6"/>
                        <path d="m8 8 6-6"/>
                        <path d="m9 7 8 8"/>
                        <path d="m21 11-8-8"/>
                    </svg>
                    Terms and Conditions
                </a>

                <!-- PRIVACY POLICY -->
                <a href="PrivacyPolicy.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M20 13c0 5-3.5 7.5-7.66 8.95a1 1 0 0 1-.67-.01C7.5 20.5 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.5-1.2 6.24-2.72a1.17 1.17 0 0 1 1.52 0C14.51 3.81 17 5 19 5a1 1 0 0 1 1 1z"/>
                        <circle cx="12" cy="11" r="3"/>
                    </svg>
                    Privacy Policy
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <main class="settings-content">
            <div class="settings-inner">

                <h2>Ratings &amp; Reviews</h2>
                <div class="subtitle">
                    Live client satisfaction metrics, star distributions, and portal rating submissions.
                </div>

                <asp:Panel ID="pnlRatingMsg" runat="server" Visible="false">
                    <asp:Label ID="lblRatingMessage" runat="server" />
                </asp:Panel>

                <!-- SECTION 1: OVERALL METRICS -->
                <section class="help-card">
                    <div class="card-header-bar">
                        <span class="card-title-text">Client Ratings Overview</span>
                    </div>

                    <div class="analytics-grid">
                        <div class="score-box">
                            <div class="big-score"><asp:Label ID="lblAvgRatingBig" runat="server" Text="5.0" /></div>
                            <div class="stars-gold"><asp:Literal ID="litStarsBig" runat="server" Text="★★★★★" /></div>
                            <div class="total-text"><asp:Label ID="lblTotalCountText" runat="server" Text="0 total reviews" /></div>
                        </div>

                        <div>
                            <div class="bar-row">
                                <span class="bar-label">5 ★</span>
                                <div class="bar-track"><div class="bar-fill" id="bar5" runat="server" style="width:0%;"></div></div>
                                <span class="bar-count"><asp:Label ID="lblCount5" runat="server" Text="0" /></span>
                            </div>
                            <div class="bar-row">
                                <span class="bar-label">4 ★</span>
                                <div class="bar-track"><div class="bar-fill" id="bar4" runat="server" style="width:0%;"></div></div>
                                <span class="bar-count"><asp:Label ID="lblCount4" runat="server" Text="0" /></span>
                            </div>
                            <div class="bar-row">
                                <span class="bar-label">3 ★</span>
                                <div class="bar-track"><div class="bar-fill" id="bar3" runat="server" style="width:0%;"></div></div>
                                <span class="bar-count"><asp:Label ID="lblCount3" runat="server" Text="0" /></span>
                            </div>
                            <div class="bar-row">
                                <span class="bar-label">2 ★</span>
                                <div class="bar-track"><div class="bar-fill" id="bar2" runat="server" style="width:0%;"></div></div>
                                <span class="bar-count"><asp:Label ID="lblCount2" runat="server" Text="0" /></span>
                            </div>
                            <div class="bar-row">
                                <span class="bar-label">1 ★</span>
                                <div class="bar-track"><div class="bar-fill" id="bar1" runat="server" style="width:0%;"></div></div>
                                <span class="bar-count"><asp:Label ID="lblCount1" runat="server" Text="0" /></span>
                            </div>
                        </div>
                    </div>
                </section>

                <!-- SECTION 2: SUBMIT CA RATING -->
                <section class="help-card">
                    <div class="card-header-bar">
                        <span class="card-title-text">Rate Your Experience</span>
                    </div>

                    <asp:HiddenField ID="hfCaRating" runat="server" Value="5" />

                    <div class="star-pick-row" id="caStarContainer">
                        <button type="button" class="star-pick-btn" data-v="1" onclick="setCaStar(1)">★</button>
                        <button type="button" class="star-pick-btn" data-v="2" onclick="setCaStar(2)">★</button>
                        <button type="button" class="star-pick-btn" data-v="3" onclick="setCaStar(3)">★</button>
                        <button type="button" class="star-pick-btn" data-v="4" onclick="setCaStar(4)">★</button>
                        <button type="button" class="star-pick-btn" data-v="5" onclick="setCaStar(5)">★</button>
                    </div>
                    <div id="caRatingLabel" style="text-align:center;font-size:12px;font-weight:700;color:#1F3B63;margin-bottom:12px;">5 - Excellent</div>

                    <div class="field">
                        <label for="<%= txtCaReviewComments.ClientID %>">Your Comments (Optional)</label>
                        <asp:TextBox ID="txtCaReviewComments" runat="server" TextMode="MultiLine" placeholder="What did you like or dislike about the portal?" />
                    </div>

                    <asp:Button ID="btnSubmitCaRating" runat="server" Text="Submit Review" CssClass="btn" OnClick="btnSubmitCaRating_Click" />
                </section>

                <!-- SECTION 3: RECENT REVIEWS FROM USERS -->
                <section class="help-card">
                    <div class="card-header-bar">
                        <span class="card-title-text">Recent Client Reviews</span>
                        <asp:Label ID="lblReviewsListCount" runat="server" style="font-size:11px;font-weight:700;background:#EEF1FA;color:#1F3B63;padding:3px 10px;border-radius:12px;" />
                    </div>

                    <asp:Repeater ID="rptRecentReviews" runat="server">
                        <ItemTemplate>
                            <div class="review-card">
                                <div class="review-top">
                                    <div style="display:flex;align-items:center;gap:8px;">
                                        <span class="reviewer-name"><%# HttpUtility.HtmlEncode(Eval("user_name")) %></span>
                                        <span style="color:#f59e0b;font-size:14px;"><%# GetStarString(Eval("rating")) %></span>
                                    </div>
                                    <span class="review-date"><%# FormatDate(Eval("rated_at")) %></span>
                                </div>
                                <div class="review-comment">
                                    <%# !string.IsNullOrWhiteSpace(Eval("comments") as string) ? HttpUtility.HtmlEncode(Eval("comments")) : "<span style=\"color:#94a3b8;font-style:italic;\">No written comment provided.</span>" %>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>

                    <asp:Panel ID="pnlNoReviews" runat="server" Visible="false" style="text-align:center;padding:24px 0;color:#64748b;font-size:12px;">
                        No reviews submitted yet.
                    </asp:Panel>
                </section>

            </div>
        </main>

    </div>

    <script type="text/javascript">
        var starTexts = {
            1: "1 - Poor",
            2: "2 - Fair",
            3: "3 - Good",
            4: "4 - Very Good",
            5: "5 - Excellent"
        };

        function setCaStar(val) {
            var hf = document.getElementById('<%= hfCaRating.ClientID %>');
            if (hf) hf.value = val;
            updateCaStars(val);
        }

        function updateCaStars(val) {
            var btns = document.querySelectorAll('#caStarContainer .star-pick-btn');
            btns.forEach(function (b) {
                var itemVal = parseInt(b.getAttribute('data-v'), 10);
                if (itemVal <= val) {
                    b.classList.add('active');
                } else {
                    b.classList.remove('active');
                }
            });
            var lbl = document.getElementById('caRatingLabel');
            if (lbl && starTexts[val]) {
                lbl.textContent = starTexts[val];
            }
        }

        document.addEventListener('DOMContentLoaded', function () {
            var hf = document.getElementById('<%= hfCaRating.ClientID %>');
            var val = hf && hf.value ? parseInt(hf.value, 10) : 5;
            if (isNaN(val) || val < 1 || val > 5) val = 5;
            updateCaStars(val);
        });
    </script>

</asp:Content>
