<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="E_Accounting.Client.Login" %><!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="content/site.css" rel="stylesheet" />
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Login - E-Accounting</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: Arial, Helvetica, sans-serif;
            background-color: #FAF8FF;
            color: #1F3B63;
            min-height: 100vh;
        }

        .page {
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 15px;
        }

        .logo-link {
            width: 65px;
            height: 65px;
            background-color: #1F3B63;
            border-radius: 7px;
            display: flex;
            justify-content: center;
            align-items: center;
            text-decoration: none;
            margin-bottom: 10px;
        }

        .logo-text {
            color: white;
            font-size: 32px;
            font-weight: 700;
        }

        .title {
            font-size: 36px;
            font-weight: 700;
            letter-spacing: -1px;
            margin-bottom: 14px;
            text-align: center;
        }

        .login-card {
            width: 350px;
            max-width: 100%;
            background-color: white;
            border: 1px solid #D8D8DF;
            border-radius: 7px;
            padding: 25px 25px 23px;
            box-shadow: 0 5px 12px rgba(0, 0, 0, 0.10);
        }

        .card-title {
            text-align: center;
            font-size: 16px;
            font-weight: 600;
            margin-bottom: 16px;
        }

        .field {
            margin-bottom: 9px;
        }

        .field label {
            display: block;
            font-size: 11px;
            font-weight: bold;
            color: #444;
            margin-bottom: 5px;
            letter-spacing: .3px;
        }

        .input-box {
            position: relative;
        }

        .input-box input {
            display: block;
            width: 100%;
            height: 38px;
            border: 1px solid #D5D8DE;
            padding: 0 34px;
            font-size: 13px;
            color: #222;
            outline: none;
            background: #FFFFFF;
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
            top: 10px;
            pointer-events: none;
            line-height: 0;
        }

        .input-icon svg,
        .eye-icon svg {
            width: 17px;
            height: 17px;
        }

        .eye-icon {
            position: absolute;
            right: 8px;
            top: 10px;
            color: #727983;
            cursor: pointer;
            user-select: none;
            line-height: 0;
        }

        .forgot {
            display: block;
            text-align: right;
            margin-top: 3px;
            margin-bottom: 12px;
            color: #1F3B63;
            font-size: 11px;
            text-decoration: none;
        }

        .forgot:hover,
        .signup-text a:hover,
        .footer-links a:hover {
            text-decoration: underline;
        }

        .login-button {
            display: block;
            width: 100%;
            height: 40px;
            border: none;
            background-color: #1F3B63;
            color: white;
            font-size: 13px;
            cursor: pointer;
            border-radius: 4px;
        }

        .login-button:hover {
            background-color: #294B79;
        }

        .message {
            display: block;
            color: #B42318;
            font-size: 11px;
            margin-top: 8px;
            line-height: 1.4;
        }

        .divider {
            border: none;
            border-top: 1px solid #DCDDE1;
            margin-top: 15px;
            margin-bottom: 11px;
        }

        .signup-text {
            text-align: center;
            font-size: 11px;
            color: #555;
        }

        .signup-text a {
            color: #1F3B63;
            text-decoration: none;
            font-weight: 500;
        }

        .footer {
            margin-top: 25px;
            text-align: center;
            color: #555;
            font-size: 11px;
        }

        .footer-links {
            margin-bottom: 8px;
        }

        .footer-links a {
            color: #555;
            text-decoration: none;
            margin: 0 5px;
        }

        .copyright {
            color: #222;
            font-size: 10px;
            font-weight: 500;
        }

        @media (max-width: 480px) {
            .title {
                font-size: 30px;
            }

            .login-card {
                width: 350px;
                padding: 22px 18px;
            }

            .logo-link {
                width: 58px;
                height: 58px;
            }

            .logo-text {
                font-size: 29px;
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

            <div class="login-card">

                <div class="card-title">LOGIN</div>

                <div class="field">
                    <label for="<%= txtEmail.ClientID %>">EMAIL ADDRESS</label>

                    <div class="input-box">
                        <span class="input-icon">
                            <svg viewBox="0 0 24 24" fill="none"
                                xmlns="http://www.w3.org/2000/svg"
                                aria-hidden="true">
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
                        ID="rfvLoginEmail"
                        runat="server"
                        ControlToValidate="txtEmail"
                        ErrorMessage="Email is required"
                        ForeColor="#B42318"
                        Display="Dynamic"
                        CssClass="message">
                    </asp:RequiredFieldValidator>

                    <asp:RegularExpressionValidator
                        ID="revLoginEmail"
                        runat="server"
                        ControlToValidate="txtEmail"
                        ErrorMessage="Email is invalid"
                        ForeColor="#B42318"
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
                                xmlns="http://www.w3.org/2000/svg"
                                aria-hidden="true">
                                <rect x="3.5" y="10" width="17" height="9"
                                    rx="1.5" stroke="#969DA3"
                                    stroke-width="1.5"
                                    stroke-linecap="round"
                                    stroke-linejoin="round" />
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

                        <span id="eyeToggle"
                            class="eye-icon"
                            onclick="showPassword()"
                            title="Show or hide password"
                            role="button"
                            tabindex="0"
                            aria-label="Show or hide password"
                            onkeydown="if(event.key==='Enter'||event.key===' '){event.preventDefault();showPassword();}">

                            <svg id="eyeIcon"
                                viewBox="0 0 24 24"
                                fill="none"
                                xmlns="http://www.w3.org/2000/svg"
                                aria-hidden="true">
                                <path d="M2 12C3.5 7.5 7 5 12 5C17 5 20.5 7.5 22 12C20.5 16.5 17 19 12 19C7 19 3.5 16.5 2 12Z"
                                    stroke="#969DA3" stroke-width="1.5"
                                    stroke-linecap="round"
                                    stroke-linejoin="round" />
                                <path d="M12 15.5C13.933 15.5 15.5 13.933 15.5 12C15.5 10.067 13.933 8.5 12 8.5C10.067 8.5 8.5 10.067 8.5 12C8.5 13.933 10.067 15.5 12 15.5Z"
                                    stroke="#969DA3" stroke-width="1.5"
                                    stroke-linecap="round"
                                    stroke-linejoin="round" />
                                <path d="M3 3L21 21"
                                    stroke="#969DA3" stroke-width="1.5"
                                    stroke-linecap="round"
                                    stroke-linejoin="round" />
                            </svg>
                        </span>
                    </div>

                    <asp:RequiredFieldValidator
                        ID="rfvLoginPassword"
                        runat="server"
                        ControlToValidate="txtPassword"
                        ErrorMessage="Password is required"
                        ForeColor="#B42318"
                        Display="Dynamic"
                        CssClass="message">
                    </asp:RequiredFieldValidator>
                </div>

                <a href="ForgotPassword.aspx" class="forgot">
                    Forgot Password?
                </a>

                <asp:Button
                    ID="btnLogin"
                    runat="server"
                    Text="LOGIN"
                    CssClass="login-button"
                    OnClick="btnLogin_Click" />

                <asp:Label
                    ID="lblMessage"
                    runat="server"
                    CssClass="message"
                    EnableViewState="false"
                    Style="display:block; text-align:center; margin-top:8px; font-size:12px; font-weight:600;">
                </asp:Label>

                <hr class="divider" />

                <div class="signup-text">
                    Don't have an account?
                    <a href="SignUp.aspx">Sign Up</a>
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
        function showPassword() {
            var password = document.getElementById(
                '<%= txtPassword.ClientID %>'
            );

    var eyeIcon = document.getElementById('eyeIcon');

    if (password && eyeIcon) {
        var willShow = password.type === 'password';

        password.type = willShow ? 'text' : 'password';

        if (willShow) {
            eyeIcon.innerHTML =
                '<path d="M2 12C3.5 7.5 7 5 12 5C17 5 20.5 7.5 22 12C20.5 16.5 17 19 12 19C7 19 3.5 16.5 2 12Z" stroke="#969DA3" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>' +
                '<path d="M12 15.5C13.933 15.5 15.5 13.933 15.5 12C15.5 10.067 13.933 8.5 12 8.5C10.067 8.5 8.5 10.067 8.5 12C8.5 13.933 10.067 15.5 12 15.5Z" stroke="#969DA3" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>';
        } else {
            eyeIcon.innerHTML =
                '<path d="M2 12C3.5 7.5 7 5 12 5C17 5 20.5 7.5 22 12C20.5 16.5 17 19 12 19C7 19 3.5 16.5 2 12Z" stroke="#969DA3" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>' +
                '<path d="M12 15.5C13.933 15.5 15.5 13.933 15.5 12C15.5 10.067 13.933 8.5 12 8.5C10.067 8.5 8.5 10.067 8.5 12C8.5 13.933 10.067 15.5 12 15.5Z" stroke="#969DA3" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>' +
                '<path d="M3 3L21 21" stroke="#969DA3" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>';
        }
    }
}
</script>

</body>
</html>

