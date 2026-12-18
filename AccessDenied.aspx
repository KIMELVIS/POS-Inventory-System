<%@ Page Title="Access Denied" Language="C#" MasterPageFile="~/Site.Master"
    AutoEventWireup="true" CodeBehind="AccessDenied.aspx.cs"
    Inherits="POSInventorySystem.AccessDenied" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h2>Access Denied</h2>

    <p>You do not have permission to access this page.</p>

    <p>Please contact your administrator if you believe this is a mistake.</p>

    <asp:HyperLink ID="lnkLogin" runat="server"
        NavigateUrl="~/Login.aspx"
        Text="Return to Login" />

</asp:Content>
