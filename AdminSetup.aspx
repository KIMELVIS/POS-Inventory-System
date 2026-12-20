<%@ Page Title="Initial Administrator Setup" Language="C#" MasterPageFile="~/Site.Master"
    AutoEventWireup="true" CodeBehind="AdminSetup.aspx.cs"
    Inherits="POSInventorySystem.AdminSetup" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h2>Initial Administrator Setup</h2>
    <p>This setup is available only before the first user account is created, and only from this computer.</p>

    <asp:Label ID="lblMessage" runat="server" ForeColor="Red" />
    <asp:ValidationSummary ID="ValidationSummary1" runat="server" ForeColor="Red" ValidationGroup="Setup" />

    <asp:Panel ID="pnlSetup" runat="server">
        <p>
            <asp:Label ID="lblUsername" runat="server" AssociatedControlID="txtUsername" Text="Username" /><br />
            <asp:TextBox ID="txtUsername" runat="server" MaxLength="50" />
            <asp:RequiredFieldValidator ID="rfvUsername" runat="server" ControlToValidate="txtUsername"
                ErrorMessage="Username is required." ValidationGroup="Setup" ForeColor="Red" Display="Dynamic" />
        </p>
        <p>
            <asp:Label ID="lblPassword" runat="server" AssociatedControlID="txtPassword" Text="Password (at least 8 characters)" /><br />
            <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" MaxLength="128" />
            <asp:RequiredFieldValidator ID="rfvPassword" runat="server" ControlToValidate="txtPassword"
                ErrorMessage="Password is required." ValidationGroup="Setup" ForeColor="Red" Display="Dynamic" />
        </p>
        <asp:Button ID="btnCreateAdmin" runat="server" Text="Create administrator"
            OnClick="btnCreateAdmin_Click" ValidationGroup="Setup" />
    </asp:Panel>

</asp:Content>
