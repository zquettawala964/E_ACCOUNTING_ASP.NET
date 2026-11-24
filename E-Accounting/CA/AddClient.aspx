<%@ Page Title="" Language="C#" MasterPageFile="~/CA/Site.Master" AutoEventWireup="true" CodeBehind="AddClient.aspx.cs" Inherits="E_Accounting.CA.AddClient" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <style>
        * {
            box-sizing: border-box;
        }

        /* LAYOUT */
        .client-layout {
            display: flex;
            align-items: stretch;
            background: #F7F6FD;
            margin: -25px -20px -60px -20px;
            min-height: calc(100vh - 85px);
        }

        /* SIDEBAR - EXACT ORIGINAL SIZE */
        .client-sidebar {
            width: 260px;
            min-width: 260px;
            flex: 0 0 260px;
            background: #FFFFFF;
            border-right: 1px solid #DDE0E8;
        }

        .client-sidebar-inner {
            position: sticky;
            top: 0;
            padding: 24px 18px;
        }

        .sidebar-back {
            display: flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
            color: #111111;
            font-size: 18px;
            font-weight: 700;
            text-transform: uppercase;
            margin-bottom: 24px;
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
            margin-bottom: 14px;
            border-radius: 6px;
        }

        .side-link svg,
        .sidebar-back svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }

        .side-link:hover,
        .side-link.active {
            background: #EEF1FA;
            color: #1F3B63;
        }

        /* MAIN CONTENT - SMALLER */
        .client-content {
            flex: 1 1 auto;
            min-width: 0;
            padding: 20px 22px 26px;
        }

        .add-back {
            display: inline-block;
            color: #26364C;
            text-decoration: none;
            font-size: 12px;
            font-weight: bold;
            margin-bottom: 9px;
        }

        .add-title {
            font-size: 26px;
            line-height: 1.3;
            color: #1F3B63;
            margin: 0 0 6px;
            font-weight: 700;
        }

        .add-description {
            font-size: 12px;
            line-height: 1.5;
            color: #737987;
            margin: 0 0 14px;
        }

        .add-form {
            width: 100%;
            min-width: 0;
            background: #FFFFFF;
            border: 1px solid #DDE0E8;
            border-radius: 7px;
            padding: 16px;
        }

        .form-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 12px 14px;
        }

        .form-field {
            min-width: 0;
        }

        .form-field label {
            display: block;
            font-size: 11px;
            font-weight: bold;
            color: #30394A;
            margin-bottom: 5px;
        }

        .form-input,
        .form-select,
        .form-textarea {
            display: block;
            width: 100%;
            min-width: 0;
            border: 1px solid #DDE0E8;
            background: #F9F7FF;
            padding: 9px 10px;
            font-family: Arial, Helvetica, sans-serif;
            font-size: 12px;
            line-height: 1.4;
            color: #30394A;
            border-radius: 4px;
        }

        .form-textarea {
            resize: vertical;
            min-height: 75px;
        }

        .full-width {
            grid-column: 1 / -1;
        }

        .validation {
            display: block;
            color: #C0392B;
            font-size: 10px;
            margin-top: 4px;
        }

        .form-actions {
            display: flex;
            flex-wrap: wrap;
            gap: 9px;
            margin-top: 16px;
        }

        .form-button {
            border: none;
            padding: 9px 15px;
            font-family: Arial, Helvetica, sans-serif;
            font-size: 12px;
            cursor: pointer;
            text-decoration: none;
            border-radius: 5px;
            display: inline-block;
        }

        .primary-button {
            background: #1F3B63;
            color: #FFFFFF;
        }

        .primary-button:hover {
            background: #294D7B;
        }

        .secondary-button {
            background: #E9ECF5;
            color: #1F3B63;
        }

        .form-message {
            display: block;
            margin-top: 9px;
            font-size: 12px;
            color: #1F3B63;
            overflow-wrap: anywhere;
        }

        /* RESPONSIVE MAIN CONTENT ONLY */
        @media (max-width: 900px) {
            .client-content {
                padding: 16px;
            }

            .add-form {
                padding: 13px;
            }

            .form-grid {
                gap: 11px;
            }
        }

        @media (max-width: 600px) {
            .client-layout {
                margin: -15px -10px -40px -10px;
                min-height: calc(100vh - 70px);
            }

            /* Sidebar remains unchanged */
            .client-sidebar {
                width: 260px;
                min-width: 260px;
                flex: 0 0 260px;
            }

            .client-sidebar-inner {
                padding: 24px 18px;
            }

            .sidebar-back {
                font-size: 18px;
                margin-bottom: 24px;
            }

            .side-link {
                font-size: 14px;
                margin-bottom: 14px;
            }

            .client-content {
                padding: 12px 10px;
            }

            .add-title {
                font-size: 22px;
            }

            .add-description {
                font-size: 11px;
            }

            .add-form {
                padding: 11px;
            }

            .form-grid {
                grid-template-columns: minmax(0, 1fr);
                gap: 11px;
            }

            .full-width {
                grid-column: auto;
            }

            .form-actions {
                gap: 8px;
            }
        }
    </style>

    <div class="client-layout">

        <!-- SIDEBAR - UNCHANGED -->
        <aside class="client-sidebar">
            <div class="client-sidebar-inner">

                <a href="Dashboard.aspx" class="sidebar-back">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M19 12H5M12 19l-7-7 7-7"/></svg>
                    Clients
                </a>

                <a href="Clients.aspx" class="side-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/></svg>
                    All Clients
                </a>

                <a href="AddClient.aspx" class="side-link active">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M19 8v6M22 11h-6"/></svg>
                    Add Client
                </a>

            </div>
        </aside>

        <!-- MAIN CONTENT -->
        <div class="client-content">

            <h1 class="add-title">Add Client</h1>

            <p class="add-description">
                Manage and view your clients and their business details.
            </p>

            <asp:Label ID="lblMessage" runat="server"
                CssClass="form-message" Visible="false"
                style="display:block; padding:12px 16px; border-radius:6px; margin-bottom:14px; font-size:13px; font-weight:600;" />

            <div class="add-form">

                <div class="form-grid">

                    <div class="form-field">
                        <label for="<%= txtBusinessName.ClientID %>">Business Name</label>
                        <asp:TextBox ID="txtBusinessName" runat="server"
                            CssClass="form-input"
                            placeholder="Enter business name" />
                        <asp:RequiredFieldValidator ID="rfvBusinessName" runat="server"
                            ControlToValidate="txtBusinessName"
                            ErrorMessage="Business name is required."
                            Display="Dynamic" CssClass="validation"
                            ValidationGroup="AddClientGroup" />
                    </div>

                    <div class="form-field">
                        <label for="<%= ddlBusinessType.ClientID %>">Business Type</label>
                        <asp:DropDownList ID="ddlBusinessType" runat="server"
                            CssClass="form-select">
                            <asp:ListItem Text="Private Limited" Value="Private Limited" />
                            <asp:ListItem Text="Partnership" Value="Partnership" />
                            <asp:ListItem Text="Proprietorship" Value="Proprietorship" />
                            <asp:ListItem Text="Individual / Personal" Value="Individual" />
                            <asp:ListItem Text="LLP (Limited Liability Partnership)" Value="LLP" />
                            <asp:ListItem Text="Public Limited" Value="Public Limited" />
                            <asp:ListItem Text="Other" Value="Other" />
                        </asp:DropDownList>
                    </div>

                    <div class="form-field">
                        <label for="<%= txtContactPerson.ClientID %>">Contact Person</label>
                        <asp:TextBox ID="txtContactPerson" runat="server"
                            CssClass="form-input"
                            placeholder="Enter contact person" />
                        <asp:RequiredFieldValidator ID="rfvContactPerson" runat="server"
                            ControlToValidate="txtContactPerson"
                            ErrorMessage="Contact person is required."
                            Display="Dynamic" CssClass="validation"
                            ValidationGroup="AddClientGroup" />
                    </div>

                    <div class="form-field">
                        <label for="<%= txtEmail.ClientID %>">Email Address</label>
                        <asp:TextBox ID="txtEmail" runat="server"
                            CssClass="form-input"
                            TextMode="Email"
                            placeholder="Enter email address" />
                        <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
                            ControlToValidate="txtEmail"
                            ErrorMessage="Email is required."
                            Display="Dynamic" CssClass="validation"
                            ValidationGroup="AddClientGroup" />
                        <asp:RegularExpressionValidator ID="revEmail" runat="server"
                            ControlToValidate="txtEmail"
                            ErrorMessage="Email is invalid."
                            Display="Dynamic" CssClass="validation"
                            ValidationExpression="\w+([-+.']\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*"
                            ValidationGroup="AddClientGroup" />
                    </div>

                    <div class="form-field">
                        <label for="<%= txtPhone.ClientID %>">Phone Number</label>
                        <asp:TextBox ID="txtPhone" runat="server"
                            CssClass="form-input"
                            TextMode="Phone"
                            placeholder="+91 00000 00000" />
                        <asp:RegularExpressionValidator ID="revPhone" runat="server"
                            ControlToValidate="txtPhone"
                            ErrorMessage="Phone number is invalid."
                            Display="Dynamic" CssClass="validation"
                            ValidationExpression="^\+?[0-9\s-]{7,20}$"
                            ValidationGroup="AddClientGroup" />
                    </div>

                    <div class="form-field">
                        <label for="<%= txtGST.ClientID %>">GST Number (Optional)</label>
                        <asp:TextBox ID="txtGST" runat="server"
                            CssClass="form-input"
                            placeholder="Enter 15-digit GST number" />
                        <asp:RegularExpressionValidator ID="revGST" runat="server"
                            ControlToValidate="txtGST"
                            ErrorMessage="GST must be 15 characters."
                            Display="Dynamic" CssClass="validation"
                            ValidationExpression="^[0-9A-Za-z]{15}$"
                            ValidationGroup="AddClientGroup" />
                    </div>

                    <div class="form-field">
                        <label for="<%= txtPAN.ClientID %>">PAN Number (Optional)</label>
                        <asp:TextBox ID="txtPAN" runat="server"
                            CssClass="form-input"
                            placeholder="Enter 10-digit PAN number" />
                        <asp:RegularExpressionValidator ID="revPAN" runat="server"
                            ControlToValidate="txtPAN"
                            ErrorMessage="PAN must be 10 characters."
                            Display="Dynamic" CssClass="validation"
                            ValidationExpression="^[0-9A-Za-z]{10}$"
                            ValidationGroup="AddClientGroup" />
                    </div>

                    <div class="form-field">
                        <label for="<%= txtCity.ClientID %>">City</label>
                        <asp:TextBox ID="txtCity" runat="server"
                            CssClass="form-input"
                            placeholder="Enter city (e.g. Mumbai, Surat)" />
                    </div>

                    <div class="form-field full-width">
                        <label for="<%= txtAddress.ClientID %>">Address</label>
                        <asp:TextBox ID="txtAddress" runat="server"
                            CssClass="form-textarea"
                            TextMode="MultiLine"
                            Rows="3"
                            placeholder="Enter full business address" />
                    </div>

                </div>

                <div class="form-actions">
                    <asp:Button ID="btnAddClient" runat="server"
                        Text="Add Client"
                        CssClass="form-button primary-button"
                        OnClick="btnAddClient_Click"
                        ValidationGroup="AddClientGroup" />

                    <asp:HyperLink ID="lnkCancel" runat="server"
                        NavigateUrl="Clients.aspx"
                        CssClass="form-button secondary-button">
                        Cancel
                    </asp:HyperLink>
                </div>

            </div>

        </div>
    </div>

</asp:Content>

