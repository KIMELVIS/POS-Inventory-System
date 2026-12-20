<%@ Page Title="Login" Language="C#" MasterPageFile="~/Site.Master"
    AutoEventWireup="true" CodeBehind="Login.aspx.cs"
    Inherits="POSInventorySystem.Login" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div class="login-form">

    <h2>Login</h2>

        <asp:ValidationSummary ID="ValidationSummary1"
            runat="server" ForeColor="Red" />

        <asp:Label ID="lblMessage" runat="server" ForeColor="Red"></asp:Label>

        <br /><br />

        <asp:Label runat="server" Text="Username"></asp:Label>
        <asp:TextBox ID="txtUsername" runat="server"></asp:TextBox>

        <asp:RequiredFieldValidator ID="rfvUsername"
            runat="server"
            ControlToValidate="txtUsername"
            ErrorMessage="Username is required."
            ForeColor="Red"
            Display="Dynamic">
        </asp:RequiredFieldValidator>

        <br /><br />

        <asp:Label runat="server" Text="Password"></asp:Label>
        <asp:TextBox ID="txtPassword" runat="server"
            TextMode="Password" MaxLength="128"></asp:TextBox>

        <asp:RequiredFieldValidator ID="rfvPassword"
            runat="server"
            ControlToValidate="txtPassword"
            ErrorMessage="Password is required."
            ForeColor="Red"
            Display="Dynamic">
        </asp:RequiredFieldValidator>

        <br /><br />

        <asp:Button ID="btnLogin" runat="server"
            Text="Login"
            OnClick="btnLogin_Click" />

        <br /><br />
        <asp:HyperLink ID="lnkInitialSetup" runat="server"
            NavigateUrl="~/AdminSetup.aspx"
            Text="Set up the initial administrator" />

    </div>

</asp:Content>
