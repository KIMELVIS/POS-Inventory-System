<%@ Page Title="Categories" Language="C#" MasterPageFile="~/Site.Master"
    AutoEventWireup="true" CodeBehind="Categories.aspx.cs"
    Inherits="POSInventorySystem.Categories" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h2>Categories Management</h2>

    <p>Manage product categories in the inventory system.</p>

    <asp:Button ID="btnAddCategory" runat="server"
        Text="Add New Category" />

    <br /><br />

    <asp:GridView ID="CategoriesGrid" runat="server"
        AutoGenerateColumns="true"
        EmptyDataText="No categories available."
        Width="100%">
    </asp:GridView>

</asp:Content>