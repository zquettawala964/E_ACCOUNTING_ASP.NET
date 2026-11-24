<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Verification.aspx.cs" Inherits="E_Accounting.Client.Verification" %><!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="content/site.css" rel="stylesheet" />
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Verification - E-Accounting</title>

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
            background-color: white;
            border: 1px solid #D8D8DF;
            border-radius: 7px;
            padding: 25px 25px 23px;
            box-shadow: 0 5px 12px rgba(0, 0, 0, 0.09);
        }

        .card-title {
            text-align: center;
            font-size: 17px;
            font-weight: 700;
            margin-bottom: 12px;
        }

        .description {
            text-align: center;
            color: #555;
            font-size: 12px;
            line-height: 18px;
            margin-bottom: 18px;
        }

        .otp-container {
            display: flex;
            justify-content: center;
            gap: 7px;
            margin-bottom: 16px;
        }

        .otp {
            width: 36px;
            height: 38px;
            border: 1px solid #D5D8DE;
            text-align: center;
            font-size: 16px;
            color: #1F3B63;
            outline: none;
            border-radius: 4px;
            padding: 3px;
        }

        .otp:first-child {
            border: 2px solid #1F3B63;
        }

        .otp:focus {
            border: 2px solid #1F3B63;
        }

        .verify-button {
            display: block;
            width: 100%;
            height: 40px;
            background-color: #1F3B63;
            color: white;
            border: none;
            cursor: pointer;
            font-size: 12px;
            border-radius: 4px;
        }

        .verify-button:hover {
            background-color: #294B79;
        }

        .message {
            display: block;
            color: #B42318;
            font-size: 10px;
            line-height: 1.4;
            margin-top: 5px;
        }

        .divider {
            border: none;
            border-top: 1px solid #DCDDE1;
            margin: 16px 0 12px;
        }

        .resend {
            text-align: center;
            font-size: 11px;
            color: #555;
        }

        .resend a {
            color: #1F3B63;
            text-decoration: none;
            font-weight: 600;
            margin-left: 3px;
        }

        .resend a:hover {
            text-decoration: underline;
        }

        .footer {
            margin-top: 25px;
            color: #222;
            font-size: 10px;
            font-weight: 500;
            text-align: center;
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
                padding: 22px 16px;
            }

            .otp-container {
                gap: 6px;
            }

            .otp {
                width: 35px;
                height: 36px;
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
                    VERIFICATION
                </div>

                <div class="description">
                    Please enter the 6-digit code sent to your email.
                </div>

                <div class="otp-container">

                    <asp:TextBox
                        ID="txtOtp1"
                        runat="server"
                        MaxLength="1"
                        CssClass="otp">
                    </asp:TextBox>

                    <asp:RequiredFieldValidator
                        ID="rfvOtp1"
                        runat="server"
                        ControlToValidate="txtOtp1"
                        ErrorMessage=""
                        Display="Dynamic"
                        ValidationGroup="VerifyGroup">
                    </asp:RequiredFieldValidator>

                    <asp:TextBox
                        ID="txtOtp2"
                        runat="server"
                        MaxLength="1"
                        CssClass="otp">
                    </asp:TextBox>

                    <asp:RequiredFieldValidator
                        ID="rfvOtp2"
                        runat="server"
                        ControlToValidate="txtOtp2"
                        ErrorMessage=""
                        Display="Dynamic"
                        ValidationGroup="VerifyGroup">
                    </asp:RequiredFieldValidator>

                    <asp:TextBox
                        ID="txtOtp3"
                        runat="server"
                        MaxLength="1"
                        CssClass="otp">
                    </asp:TextBox>

                    <asp:RequiredFieldValidator
                        ID="rfvOtp3"
                        runat="server"
                        ControlToValidate="txtOtp3"
                        ErrorMessage=""
                        Display="Dynamic"
                        ValidationGroup="VerifyGroup">
                    </asp:RequiredFieldValidator>

                    <asp:TextBox
                        ID="txtOtp4"
                        runat="server"
                        MaxLength="1"
                        CssClass="otp">
                    </asp:TextBox>

                    <asp:RequiredFieldValidator
                        ID="rfvOtp4"
                        runat="server"
                        ControlToValidate="txtOtp4"
                        ErrorMessage=""
                        Display="Dynamic"
                        ValidationGroup="VerifyGroup">
                    </asp:RequiredFieldValidator>

                    <asp:TextBox
                        ID="txtOtp5"
                        runat="server"
                        MaxLength="1"
                        CssClass="otp">
                    </asp:TextBox>

                    <asp:RequiredFieldValidator
                        ID="rfvOtp5"
                        runat="server"
                        ControlToValidate="txtOtp5"
                        ErrorMessage=""
                        Display="Dynamic"
                        ValidationGroup="VerifyGroup">
                    </asp:RequiredFieldValidator>

                    <asp:TextBox
                        ID="txtOtp6"
                        runat="server"
                        MaxLength="1"
                        CssClass="otp">
                    </asp:TextBox>

                    <asp:RequiredFieldValidator
                        ID="rfvOtp6"
                        runat="server"
                        ControlToValidate="txtOtp6"
                        ErrorMessage=""
                        Display="Dynamic"
                        ValidationGroup="VerifyGroup">
                    </asp:RequiredFieldValidator>

                </div>

                <asp:Button
                    ID="btnVerify"
                    runat="server"
                    CssClass="verify-button"
                    Text="VERIFY"
                    OnClick="btnVerify_Click"
                    CausesValidation="true"
                    ValidationGroup="VerifyGroup" />

                <asp:Label
                    ID="lblVerifyMessage"
                    runat="server"
                    CssClass="message"
                    EnableViewState="false">
                </asp:Label>

                <hr class="divider" />

                <div class="resend">
                    Don't receive a code?
                    <asp:LinkButton ID="btnResend" runat="server" OnClick="btnResend_Click" CausesValidation="false">Resend code</asp:LinkButton>
                </div>

            </div>

            <div class="footer">
                &copy; 2026 E-ACCOUNTING
            </div>

        </div>

    </form>

    <script type="text/javascript">
        (function () {
            // Collect all OTP inputs in order
            var inputs = document.querySelectorAll('.otp-container input.otp');

            inputs.forEach(function (input, idx) {
                // Auto-focus first box on load
                if (idx === 0) input.focus();

                input.addEventListener('keydown', function (e) {
                    // On Backspace with empty field, go to previous
                    if (e.key === 'Backspace' && input.value === '' && idx > 0) {
                        inputs[idx - 1].focus();
                        inputs[idx - 1].select();
                    }
                });

                input.addEventListener('input', function () {
                    // Keep only last typed character (handles paste of single char)
                    var val = input.value.replace(/[^0-9]/g, '');
                    input.value = val ? val[val.length - 1] : '';

                    // Move to next box if a digit was entered
                    if (input.value && idx < inputs.length - 1) {
                        inputs[idx + 1].focus();
                        inputs[idx + 1].select();
                    }
                });

                input.addEventListener('paste', function (e) {
                    e.preventDefault();
                    var pasted = (e.clipboardData || window.clipboardData).getData('text').replace(/[^0-9]/g, '');
                    // Fill boxes from current position
                    for (var i = 0; i < pasted.length && idx + i < inputs.length; i++) {
                        inputs[idx + i].value = pasted[i];
                    }
                    var nextIdx = Math.min(idx + pasted.length, inputs.length - 1);
                    inputs[nextIdx].focus();
                });

                input.addEventListener('focus', function () {
                    input.select();
                });
            });
        })();
    </script>
</body>
</html>

