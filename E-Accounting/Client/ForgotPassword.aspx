<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ForgotPassword.aspx.cs" Inherits="E_Accounting.Client.ForgotPassword" %><!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Forgot Password - E-Accounting</title>

    <link href="content/site.css" rel="stylesheet" />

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

        #form1 {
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

        .logo {
            width: 65px;
            height: 65px;
            background-color: #1F3B63;
            border-radius: 7px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 32px;
            font-weight: 700;
            margin-bottom: 10px;
            flex-shrink: 0;
        }

        .title {
            font-size: 36px;
            font-weight: 700;
            letter-spacing: -1px;
            margin-bottom: 14px;
            text-align: center;
        }

        .card {
            width: 350px;
            max-width: 100%;
            background: white;
            border: 1px solid #D8D8DF;
            border-radius: 7px;
            padding: 25px 25px 23px;
            box-shadow: 0 5px 12px rgba(0, 0, 0, 0.09);
        }

        .card-title {
            text-align: center;
            font-size: 17px;
            font-weight: 700;
            margin-bottom: 10px;
        }

        .description {
            text-align: center;
            color: #555;
            font-size: 12px;
            line-height: 18px;
            margin-bottom: 18px;
        }

        .label {
            display: block;
            font-size: 11px;
            font-weight: bold;
            color: #444;
            margin-bottom: 6px;
        }

        .input-box {
            position: relative;
            width: 100%;
        }

        .input-box input {
            display: block;
            width: 100%;
            height: 38px;
            border: 1px solid #D5D8DE;
            padding: 0 12px 0 34px;
            font-size: 12px;
            color: #222;
            outline: none;
            background: white;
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
            left: 10px;
            top: 11px;
            width: 16px;
            height: 16px;
            color: #737983;
            display: flex;
            align-items: center;
            justify-content: center;
            pointer-events: none;
        }

        .input-icon svg {
            width: 16px;
            height: 16px;
        }

        .message {
            display: block;
            color: #B42318;
            font-size: 10px;
            line-height: 1.4;
            margin-top: 5px;
        }

        .send-button {
            display: block;
            width: 100%;
            height: 40px;
            margin-top: 12px;
            background-color: #1F3B63;
            color: white;
            font-size: 12px;
            border: none;
            cursor: pointer;
            border-radius: 4px;
        }

        .send-button:hover {
            background-color: #294B79;
        }

        .divider {
            border: none;
            border-top: 1px solid #DCDDE1;
            margin: 16px 0 12px;
        }

        .back-login {
            display: block;
            text-align: center;
            font-size: 11px;
            color: #333;
            text-decoration: none;
        }

        .back-login:hover {
            color: #1F3B63;
        }

        .footer {
            margin-top: 25px;
            text-align: center;
            color: #222;
            font-size: 10px;
            font-weight: 500;
        }

        @media (max-width: 480px) {
            .title {
                font-size: 30px;
            }

            .logo {
                width: 58px;
                height: 58px;
                font-size: 29px;
            }

            .card {
                width: 350px;
                padding: 22px 20px;
            }
        }
    </style>
</head>

<body>
    <form id="form1" runat="server">

        <div class="page">

            <div class="logo">
                EA
            </div>

            <div class="title">
                E-ACCOUNTING
            </div>

            <div class="card">

                <div class="card-title">
                    FORGOT PASSWORD
                </div>

                <div class="description">
                    Enter your email address to receive a
                    <br />
                    password reset link.
                </div>

                <label class="label" for="<%= txtEmail.ClientID %>">
                    EMAIL ADDRESS
                </label>

                <div class="input-box">

                    <span class="input-icon">
                        <svg viewBox="0 0 24 24" fill="none"
                            xmlns="http://www.w3.org/2000/svg">

                            <rect x="3" y="5" width="18" height="14"
                                rx="1.5" stroke="#969DA3"
                                stroke-width="1.5" />

                            <path d="M3.5 6L12 12.5L20.5 6"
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
                    ID="rfvForgotEmail"
                    runat="server"
                    ControlToValidate="txtEmail"
                    ErrorMessage="Email is required"
                    Display="Dynamic"
                    CssClass="message">
                </asp:RequiredFieldValidator>

                <asp:RegularExpressionValidator
                    ID="revForgotEmail"
                    runat="server"
                    ControlToValidate="txtEmail"
                    ErrorMessage="Email is invalid"
                    Display="Dynamic"
                    CssClass="message"
                    ValidationExpression="\w+([-+.']\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*">
                </asp:RegularExpressionValidator>

                <asp:Button
                    ID="btnSendLink"
                    runat="server"
                    CssClass="send-button"
                    Text="SEND LINK &#8594;"
                    OnClick="btnSendLink_Click" />

                <asp:Label
                    ID="lblForgotMessage"
                    runat="server"
                    CssClass="message"
                    EnableViewState="false">
                </asp:Label>

                <hr class="divider" />

                <a href="Login.aspx" class="back-login">
                    &#8592; Back to Login
                </a>

            </div>

            <div class="footer">
                &#169; 2026 E - ACCOUNTING
            </div>

        </div>

    </form>
</body>
</html>

