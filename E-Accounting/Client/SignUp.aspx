<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="SignUp.aspx.cs" Inherits="E_Accounting.Client.SignUp" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="content/site.css" rel="stylesheet" />
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Sign Up - E-Accounting</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        html {
            min-height: 100%;
        }

        body {
            font-family: Arial, Helvetica, sans-serif;
            background-color: #FAF8FF;
            color: #1F3B63;
            min-height: 100vh;
        }

        #form1 {
            min-height: 100vh;
        }

        .page {
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 10px;
        }

        .logo-link {
            width: 58px;
            height: 58px;
            background-color: #1F3B63;
            border-radius: 7px;
            display: flex;
            justify-content: center;
            align-items: center;
            text-decoration: none;
            margin-bottom: 8px;
            flex-shrink: 0;
        }

        .logo-text {
            color: white;
            font-size: 29px;
            font-weight: 700;
        }

        .title {
            font-size: 32px;
            font-weight: 700;
            letter-spacing: -1px;
            margin-bottom: 11px;
            text-align: center;
        }

        .signup-card {
            width: 320px;
            max-width: 100%;
            background-color: white;
            border: 1px solid #D8D8DF;
            border-radius: 7px;
            padding: 20px 20px 18px;
            box-shadow: 0 5px 12px rgba(0, 0, 0, 0.10);
        }

        .card-title {
            text-align: center;
            font-size: 15px;
            font-weight: 600;
            margin-bottom: 12px;
        }

        .field {
            margin-bottom: 7px;
        }

        .field label {
            display: block;
            font-size: 10px;
            font-weight: bold;
            color: #444;
            margin-bottom: 4px;
            letter-spacing: .3px;
        }

        .input-box {
            position: relative;
            width: 100%;
        }

        .input-box input {
            display: block;
            width: 100%;
            height: 35px;
            border: 1px solid #D5D8DE;
            padding: 0 30px;
            font-size: 12px;
            color: #222;
            outline: none;
            background: #FFFFFF;
            border-radius: 0;
        }

        .input-box input:focus {
            border-color: #1F3B63;
        }

        .input-box input::placeholder {
            color: #B8BBC6;
        }

        .input-icon {
            position: absolute;
            left: 8px;
            top: 9px;
            width: 16px;
            height: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            pointer-events: none;
            z-index: 1;
        }

        .input-icon svg,
        .eye-icon svg {
            width: 16px;
            height: 16px;
            display: block;
        }

        .eye-icon {
            position: absolute;
            right: 8px;
            top: 9px;
            width: 16px;
            height: 16px;
            cursor: pointer;
            user-select: none;
            line-height: 0;
        }

        .message {
            display: block;
            color: #B42318;
            font-size: 10px;
            margin-top: 5px;
            line-height: 1.4;
        }

        .signup-button {
            display: block;
            width: 100%;
            height: 36px;
            border: none;
            background-color: #1F3B63;
            color: white;
            font-size: 12px;
            cursor: pointer;
            border-radius: 4px;
            margin-top: 9px;
        }

        .signup-button:hover {
            background-color: #294B79;
        }

        .divider {
            border: none;
            border-top: 1px solid #DCDDE1;
            margin-top: 12px;
            margin-bottom: 9px;
        }

        .login-text {
            text-align: center;
            font-size: 10px;
            color: #555;
        }

        .login-text a {
            color: #1F3B63;
            text-decoration: none;
            font-weight: 500;
        }

        .login-text a:hover,
        .footer-links a:hover {
            text-decoration: underline;
        }

        .footer {
            margin-top: 18px;
            text-align: center;
            color: #555;
            font-size: 10px;
        }

        .footer-links {
            margin-bottom: 7px;
        }

        .footer-links a {
            color: #555;
            text-decoration: none;
            margin: 0 5px;
        }

        .copyright {
            color: #222;
            font-size: 9px;
            font-weight: 500;
        }

        @media (max-width: 480px) {
            .title {
                font-size: 28px;
            }

            .signup-card {
                width: 320px;
                padding: 18px 16px;
            }

            .logo-link {
                width: 54px;
                height: 54px;
            }

            .logo-text {
                font-size: 27px;
            }
        }
    </style>
</head>

<body>
    <form id="form1" runat="server">

        <div class="page">

            <a href="Login.aspx" class="logo-link">
                <span class="logo-text">EA</span>
            </a>

            <div class="title">E-ACCOUNTING</div>

            <div class="signup-card">

                <div class="card-title">SIGN UP</div>

                <div class="field">
                    <label for="<%= txtFullName.ClientID %>">FULL NAME</label>

                    <div class="input-box">
                        <span class="input-icon">
                            <svg viewBox="0 0 24 24" fill="none"
                                xmlns="http://www.w3.org/2000/svg">
                                <circle cx="12" cy="8" r="3.5"
                                    stroke="#969DA3" stroke-width="1.5" />
                                <path d="M5 20C5 16.686 8.134 14 12 14C15.866 14 19 16.686 19 20"
                                    stroke="#969DA3" stroke-width="1.5"
                                    stroke-linecap="round" />
                            </svg>
                        </span>

                        <asp:TextBox
                            ID="txtFullName"
                            runat="server"
                            MaxLength="100"
                            placeholder="Enter your full name">
                        </asp:TextBox>
                    </div>

                    <asp:RequiredFieldValidator
                        ID="rfvSignFullName"
                        runat="server"
                        ControlToValidate="txtFullName"
                        ErrorMessage="Name is required"
                        Display="Dynamic"
                        CssClass="message">
                    </asp:RequiredFieldValidator>
                </div>

                <div class="field">
                    <label for="<%= txtEmail.ClientID %>">EMAIL ADDRESS</label>

                    <div class="input-box">
                        <span class="input-icon">
                            <svg viewBox="0 0 24 24" fill="none"
                                xmlns="http://www.w3.org/2000/svg">
                                <path d="M3 6.5C3 5.67392 3.67392 5 4.5 5H19.5C20.3261 5 21 5.67392 21 6.5V17.5C21 18.3261 20.3261 19 19.5 19H4.5C3.67392 19 3 18.3261 3 17.5V6.5Z"
                                    stroke="#969DA3" stroke-width="1.5"
                                    stroke-linecap="round"
                                    stroke-linejoin="round" />
                                <path d="M21 6L12 12.5L3 6"
                                    stroke="#969DA3" stroke-width="1.5"
                                    stroke-linecap="round"
                                    stroke-linejoin="round" />
                            </svg>
                        </span>

                        <asp:TextBox
                            ID="txtEmail"
                            runat="server"
                            TextMode="Email"
                            MaxLength="100"
                            placeholder="name@company.com">
                        </asp:TextBox>
                    </div>

                    <asp:RequiredFieldValidator
                        ID="rfvSignEmail"
                        runat="server"
                        ControlToValidate="txtEmail"
                        ErrorMessage="Email is required"
                        Display="Dynamic"
                        CssClass="message">
                    </asp:RequiredFieldValidator>

                    <asp:RegularExpressionValidator
                        ID="revSignEmail"
                        runat="server"
                        ControlToValidate="txtEmail"
                        ErrorMessage="Email is invalid"
                        Display="Dynamic"
                        CssClass="message"
                        ValidationExpression="\w+([-+.']\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*">
                    </asp:RegularExpressionValidator>
                </div>

                <div class="field">
                    <label for="<%= txtPassword.ClientID %>">PASSWORD</label>

                    <div class="input-box">
                        <span class="input-icon">
                            <svg viewBox="0 0 24 24" fill="none"
                                xmlns="http://www.w3.org/2000/svg">
                                <rect x="3.5" y="10" width="17" height="9"
                                    rx="1.5" stroke="#969DA3"
                                    stroke-width="1.5" />
                                <path d="M7 10V8.5C7 6.01472 9.01472 4 11.5 4C13.9853 4 16 6.01472 16 8.5V10"
                                    stroke="#969DA3" stroke-width="1.5"
                                    stroke-linecap="round"
                                    stroke-linejoin="round" />
                            </svg>
                        </span>

                        <asp:TextBox
                            ID="txtPassword"
                            runat="server"
                            TextMode="Password"
                            MaxLength="100"
                            placeholder="Enter password">
                        </asp:TextBox>

                        <span class="eye-icon"
                            onclick="showPassword('txtPassword','eyeIcon1')"
                            title="Show or hide password"
                            role="button"
                            tabindex="0"
                            onkeydown="if(event.key==='Enter'||event.key===' '){event.preventDefault();showPassword('txtPassword','eyeIcon1');}">

                            <svg id="eyeIcon1"
                                viewBox="0 0 24 24" fill="none"
                                xmlns="http://www.w3.org/2000/svg">
                                <path d="M2 12C3.5 7.5 7 5 12 5C17 5 20.5 7.5 22 12C20.5 16.5 17 19 12 19C7 19 3.5 16.5 2 12Z"
                                    stroke="#969DA3" stroke-width="1.5" />
                                <path d="M12 15.5C13.933 15.5 15.5 13.933 15.5 12C15.5 10.067 13.933 8.5 12 8.5C10.067 8.5 8.5 10.067 8.5 12C8.5 13.933 10.067 15.5 12 15.5Z"
                                    stroke="#969DA3" stroke-width="1.5" />
                                <path d="M3 3L21 21"
                                    stroke="#969DA3" stroke-width="1.5" />
                            </svg>
                        </span>
                    </div>

                    <asp:RequiredFieldValidator
                        ID="rfvSignPassword"
                        runat="server"
                        ControlToValidate="txtPassword"
                        ErrorMessage="Password is required"
                        Display="Dynamic"
                        CssClass="message">
                    </asp:RequiredFieldValidator>
                </div>

                <div class="field">
                    <label for="<%= txtConfirmPassword.ClientID %>">CONFIRM PASSWORD</label>

                    <div class="input-box">
                        <span class="input-icon">
                            <svg viewBox="0 0 24 24" fill="none"
                                xmlns="http://www.w3.org/2000/svg">
                                <rect x="3.5" y="10" width="17" height="9"
                                    rx="1.5" stroke="#969DA3"
                                    stroke-width="1.5" />
                                <path d="M7 10V8.5C7 6.01472 9.01472 4 11.5 4C13.9853 4 16 6.01472 16 8.5V10"
                                    stroke="#969DA3" stroke-width="1.5"
                                    stroke-linecap="round"
                                    stroke-linejoin="round" />
                            </svg>
                        </span>

                        <asp:TextBox
                            ID="txtConfirmPassword"
                            runat="server"
                            TextMode="Password"
                            MaxLength="100"
                            placeholder="Confirm your password">
                        </asp:TextBox>

                        <span class="eye-icon"
                            onclick="showPassword('txtConfirmPassword','eyeIcon2')"
                            title="Show or hide password"
                            role="button"
                            tabindex="0"
                            onkeydown="if(event.key==='Enter'||event.key===' '){event.preventDefault();showPassword('txtConfirmPassword','eyeIcon2');}">

                            <svg id="eyeIcon2"
                                viewBox="0 0 24 24" fill="none"
                                xmlns="http://www.w3.org/2000/svg">
                                <path d="M2 12C3.5 7.5 7 5 12 5C17 5 20.5 7.5 22 12C20.5 16.5 17 19 12 19C7 19 3.5 16.5 2 12Z"
                                    stroke="#969DA3" stroke-width="1.5" />
                                <path d="M12 15.5C13.933 15.5 15.5 13.933 15.5 12C15.5 10.067 13.933 8.5 12 8.5C10.067 8.5 8.5 10.067 8.5 12C8.5 13.933 10.067 15.5 12 15.5Z"
                                    stroke="#969DA3" stroke-width="1.5" />
                                <path d="M3 3L21 21"
                                    stroke="#969DA3" stroke-width="1.5" />
                            </svg>
                        </span>
                    </div>

                    <asp:RequiredFieldValidator
                        ID="rfvSignConfirm"
                        runat="server"
                        ControlToValidate="txtConfirmPassword"
                        ErrorMessage="Confirm password is required"
                        Display="Dynamic"
                        CssClass="message">
                    </asp:RequiredFieldValidator>

                    <asp:CompareValidator
                        ID="cvSignPassword"
                        runat="server"
                        ControlToValidate="txtConfirmPassword"
                        ControlToCompare="txtPassword"
                        ErrorMessage="Passwords do not match"
                        Display="Dynamic"
                        CssClass="message">
                    </asp:CompareValidator>
                </div>

                <asp:Button
                    ID="btnSignUp"
                    runat="server"
                    Text="SIGN UP"
                    CssClass="signup-button"
                    OnClick="btnSignUp_Click" />

                <asp:Label
                    ID="lblMessage"
                    runat="server"
                    CssClass="message"
                    EnableViewState="false"
                    Style="display:block; text-align:center; margin-top:8px; font-size:12px; font-weight:600;">
                </asp:Label>

                <hr class="divider" />

                <div class="login-text">
                    Already have an account?
                    <a href="Login.aspx">Login</a>
                </div>

            </div>

            <div class="footer">
                <div class="footer-links">
                    <a href="PrivacyPolicy.aspx">Privacy Policy</a>
                    <a href="TermsAndConditions.aspx">Terms of Service</a>
                </div>

                <div class="copyright">
                    &copy; 2026 E-ACCOUNTING
                </div>
            </div>

        </div>

    </form>

    <script type="text/javascript">
        function showPassword(textBoxId, eyeIconId) {
            var password = document.getElementById(
                '<%= txtPassword.ClientID %>'
            );

            var confirmPassword = document.getElementById(
                '<%= txtConfirmPassword.ClientID %>'
            );

    var eyeIcon = document.getElementById(eyeIconId);

    var input = textBoxId === 'txtPassword'
        ? password
        : confirmPassword;

    if (input && eyeIcon) {
        var willShow = input.type === 'password';

        input.type = willShow ? 'text' : 'password';

        if (willShow) {
            eyeIcon.innerHTML =
                '<path d="M2 12C3.5 7.5 7 5 12 5C17 5 20.5 7.5 22 12C20.5 16.5 17 19 12 19C7 19 3.5 16.5 2 12Z" stroke="#969DA3" stroke-width="1.5"/>' +
                '<path d="M12 15.5C13.933 15.5 15.5 13.933 15.5 12C15.5 10.067 13.933 8.5 12 8.5C10.067 8.5 8.5 10.067 8.5 12C8.5 13.933 10.067 15.5 12 15.5Z" stroke="#969DA3" stroke-width="1.5"/>';
        } else {
            eyeIcon.innerHTML =
                '<path d="M2 12C3.5 7.5 7 5 12 5C17 5 20.5 7.5 22 12C20.5 16.5 17 19 12 19C7 19 3.5 16.5 2 12Z" stroke="#969DA3" stroke-width="1.5"/>' +
                '<path d="M12 15.5C13.933 15.5 15.5 13.933 15.5 12C15.5 10.067 13.933 8.5 12 8.5C10.067 8.5 8.5 10.067 8.5 12C8.5 13.933 10.067 15.5 12 15.5Z" stroke="#969DA3" stroke-width="1.5"/>' +
                '<path d="M3 3L21 21" stroke="#969DA3" stroke-width="1.5"/>';
        }
    }
}
</script>

</body>
</html>

