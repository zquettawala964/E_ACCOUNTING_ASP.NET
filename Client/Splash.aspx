<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Splash.aspx.cs" Inherits="E_Accounting.Client.Splash" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">

<head runat="server">
    <link href="content/site.css" rel="stylesheet" />
    <title>E-ACCOUNTING</title>

    <meta name="viewport" content="width=device-width, initial-scale=1.0" />

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        html, body {
            width: 100%;
            height: 100%;
        }

        body {
            font-family: Arial, Helvetica, sans-serif;
            background-color: #FFFFFF;
            color: #1F3B63;
            overflow: hidden;
        }

        /* MAIN SPLASH SCREEN */
        .splash-container {
            width: 100%;
            height: 100vh;
            height: 100dvh;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            position: relative;
            background-color: #FFFFFF;
        }

        /* CENTER CONTENT */
        .splash-content {
            width: 100%;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            text-align: center;
            transform: scale(0.67);
            transform-origin: center center;
        }

        /* EA LOGO */
        .logo-link {
            width: 120px;
            height: 120px;
            background-color: #1F3B63;
            border-radius: 16px;
            display: flex;
            justify-content: center;
            align-items: center;
            text-decoration: none;
            transition: transform 0.2s ease;
        }

        .logo-link:hover {
            transform: scale(1.05);
        }

        .logo-text {
            color: #FFFFFF;
            font-size: 70px;
            font-weight: 600;
            letter-spacing: 1px;
        }

        /* APPLICATION NAME */
        .application-name {
            margin-top: 30px;
            color: #1F3B63;
            font-size: 72px;
            font-weight: 700;
            letter-spacing: 3px;
            text-align: center;
            white-space: nowrap;
        }

        /* HORIZONTAL LINE */
        .separator {
            width: 300px;
            height: 4px;
            background-color: #1F3B63;
            margin-top: 60px;
            border-radius: 3px;
        }

        /* FOOTER */
        .footer {
            position: absolute;
            bottom: 18px;
            left: 0;
            width: 100%;
            text-align: center;
            color: #686868;
            font-size: 14px;
            font-weight: 600;
        }

        /* MOBILE SCREEN */
        @media (max-width: 600px) {
            .splash-content {
                transform: scale(0.55);
            }

            .footer {
                bottom: 14px;
                font-size: 13px;
            }
        }
    </style>
</head>

<body>
    <form id="form1" runat="server">

        <div class="splash-container">

            <div class="splash-content">

                <!-- EA LOGO: CLICK TO OPEN LOGIN -->
                <a href="Login.aspx"
                   class="logo-link"
                   title="Go to Login">
                    <span class="logo-text">EA</span>
                </a>

                <!-- APPLICATION NAME -->
                <div class="application-name">
                    E-ACCOUNTING
                </div>

                <!-- HORIZONTAL LINE -->
                <div class="separator"></div>

            </div>

            <!-- FOOTER -->
            <div class="footer">
                &#169; 2026 E - ACCOUNTING
            </div>

        </div>

    </form>
</body>
</html>


