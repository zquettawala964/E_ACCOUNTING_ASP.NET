<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ResetPassword.aspx.cs" Inherits="E_Accounting.Client.ResetPassword" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Reset Password - E-Accounting</title>
    <link href="content/site.css" rel="stylesheet" />
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: Arial, Helvetica, sans-serif; background-color: #FAF8FF; color: #1F3B63; min-height: 100vh; }
        #form1 { min-height: 100vh; }
        .page { min-height: 100vh; display: flex; flex-direction: column; align-items: center; justify-content: center; padding: 15px; }
        .logo { width: 65px; height: 65px; background-color: #1F3B63; border-radius: 7px; display: flex; align-items: center; justify-content: center; color: white; font-size: 32px; font-weight: 700; margin-bottom: 10px; flex-shrink: 0; }
        .title { font-size: 36px; font-weight: 700; letter-spacing: -1px; margin-bottom: 14px; text-align: center; }
        .card { width: 350px; max-width: 100%; background: white; border: 1px solid #D8D8DF; border-radius: 7px; padding: 25px 25px 23px; box-shadow: 0 5px 12px rgba(0, 0, 0, 0.09); }
        .card-title { text-align: center; font-size: 17px; font-weight: 700; margin-bottom: 10px; }
        .description { text-align: center; color: #555; font-size: 12px; line-height: 18px; margin-bottom: 18px; }
        .field { margin-bottom: 12px; }
        .label { display: block; font-size: 11px; font-weight: bold; color: #444; margin-bottom: 6px; }
        .input-box { position: relative; width: 100%; }
        .input-box input { display: block; width: 100%; height: 38px; border: 1px solid #D5D8DE; padding: 0 34px; font-size: 13px; color: #222; outline: none; border-radius: 4px; }
        .input-box input:focus { border-color: #1F3B63; }
        .input-icon { position: absolute; left: 9px; top: 11px; width: 16px; height: 16px; display: flex; align-items: center; justify-content: center; pointer-events: none; }
        .input-icon svg, .eye-icon svg { width: 16px; height: 16px; display: block; }
        .eye-icon { position: absolute; right: 9px; top: 11px; width: 16px; height: 16px; cursor: pointer; user-select: none; }
        .message { display: block; color: #B42318; font-size: 11px; margin-top: 5px; }
        .send-button { display: block; width: 100%; height: 38px; border: none; background-color: #1F3B63; color: white; font-size: 12px; font-weight: bold; cursor: pointer; border-radius: 4px; margin-top: 15px; }
        .send-button:hover { background-color: #294B79; }
        .divider { border: none; border-top: 1px solid #DCDDE1; margin-top: 16px; margin-bottom: 12px; }
        .back-login { display: block; text-align: center; color: #1F3B63; text-decoration: none; font-size: 11px; font-weight: 600; }
        .back-login:hover { text-decoration: underline; }
        .footer { margin-top: 25px; color: #222; font-size: 10px; font-weight: 500; text-align: center; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="page">
            <div class="logo">EA</div>
            <div class="title">E-ACCOUNTING</div>
            <div class="card">
                <div class="card-title">RESET PASSWORD</div>
                <div class="description">Enter your new password below.</div>

                <div class="field">
                    <label class="label" for="<%= txtNewPassword.ClientID %>">NEW PASSWORD</label>
                    <div class="input-box">
                        <span class="input-icon">
                            <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                                <rect x="3.5" y="10" width="17" height="9" rx="1.5" stroke="#969DA3" stroke-width="1.5" />
                                <path d="M7 10V8.5C7 6.01472 9.01472 4 11.5 4C13.9853 4 16 6.01472 16 8.5V10" stroke="#969DA3" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" />
                            </svg>
                        </span>
                        <asp:TextBox ID="txtNewPassword" runat="server" TextMode="Password" placeholder="Enter new password"></asp:TextBox>
                        <span class="eye-icon" onclick="togglePassword('txtNewPassword','eyeIcon1')">
                            <svg id="eyeIcon1" viewBox="0 0 24 24" fill="none" stroke="#969DA3" stroke-width="1.5"><path d="M2 12C3.5 7.5 7 5 12 5C17 5 20.5 7.5 22 12C20.5 16.5 17 19 12 19C7 19 3.5 16.5 2 12Z"/><circle cx="12" cy="12" r="3.5"/></svg>
                        </span>
                    </div>
                    <asp:RequiredFieldValidator ID="rfvNewPassword" runat="server" ControlToValidate="txtNewPassword" ErrorMessage="New password is required" Display="Dynamic" CssClass="message" ValidationGroup="ResetGroup"></asp:RequiredFieldValidator>
                </div>

                <div class="field">
                    <label class="label" for="<%= txtConfirmPassword.ClientID %>">CONFIRM PASSWORD</label>
                    <div class="input-box">
                        <span class="input-icon">
                            <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                                <rect x="3.5" y="10" width="17" height="9" rx="1.5" stroke="#969DA3" stroke-width="1.5" />
                                <path d="M7 10V8.5C7 6.01472 9.01472 4 11.5 4C13.9853 4 16 6.01472 16 8.5V10" stroke="#969DA3" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" />
                            </svg>
                        </span>
                        <asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password" placeholder="Confirm new password"></asp:TextBox>
                        <span class="eye-icon" onclick="togglePassword('txtConfirmPassword','eyeIcon2')">
                            <svg id="eyeIcon2" viewBox="0 0 24 24" fill="none" stroke="#969DA3" stroke-width="1.5"><path d="M2 12C3.5 7.5 7 5 12 5C17 5 20.5 7.5 22 12C20.5 16.5 17 19 12 19C7 19 3.5 16.5 2 12Z"/><circle cx="12" cy="12" r="3.5"/></svg>
                        </span>
                    </div>
                    <asp:RequiredFieldValidator ID="rfvConfirmPassword" runat="server" ControlToValidate="txtConfirmPassword" ErrorMessage="Confirm password is required" Display="Dynamic" CssClass="message" ValidationGroup="ResetGroup"></asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cvConfirmPassword" runat="server" ControlToValidate="txtConfirmPassword" ControlToCompare="txtNewPassword" ErrorMessage="Passwords do not match" Display="Dynamic" CssClass="message" ValidationGroup="ResetGroup"></asp:CompareValidator>
                </div>

                <asp:Button ID="btnResetPassword" runat="server" CssClass="send-button" Text="RESET PASSWORD &#8594;" OnClick="btnResetPassword_Click" ValidationGroup="ResetGroup" />

                <asp:Label ID="lblMessage" runat="server" CssClass="message" EnableViewState="false" Style="display:block; text-align:center; margin-top:8px; font-size:12px; font-weight:600;"></asp:Label>

                <hr class="divider" />
                <a href="Login.aspx" class="back-login">&#8592; Back to Login</a>
            </div>
            <div class="footer">&#169; 2026 E-ACCOUNTING</div>
        </div>
    </form>
    <script type="text/javascript">
        function togglePassword(inputId, iconId) {
            var input = document.getElementById(inputId);
            if (input) {
                input.type = input.type === 'password' ? 'text' : 'password';
            }
        }
    </script>
</body>
</html>
