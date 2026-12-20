<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ProductDetails.aspx.cs" Inherits="POSInventorySystem.ProductDetails" %>
<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2>Product Details</h2>

    <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>

    <asp:Panel ID="pnlDetails" runat="server">
        <table>
            <tr><td><b>Product ID</b></td><td><asp:Label ID="lblId" runat="server"></asp:Label></td></tr>
            <tr><td><b>SKU</b></td><td><asp:Label ID="lblSku" runat="server"></asp:Label></td></tr>
            <tr><td><b>Name</b></td><td><asp:Label ID="lblName" runat="server"></asp:Label></td></tr>
            <tr><td><b>Category</b></td><td><asp:Label ID="lblCategory" runat="server"></asp:Label></td></tr>
            <tr><td><b>Description</b></td><td><asp:Label ID="lblDesc" runat="server"></asp:Label></td></tr>
            <tr><td><b>Unit Price</b></td><td><asp:Label ID="lblPrice" runat="server"></asp:Label></td></tr>
            <tr><td><b>Quantity in Stock</b></td><td><asp:Label ID="lblQty" runat="server"></asp:Label></td></tr>
            <tr><td><b>Stock Status</b></td><td><asp:Label ID="lblStatus" runat="server"></asp:Label></td></tr>
            <tr><td><b>Active</b></td><td><asp:Label ID="lblActive" runat="server"></asp:Label></td></tr>
            <tr><td><b>Created</b></td><td><asp:Label ID="lblCreated" runat="server"></asp:Label></td></tr>
            <tr><td><b>Last Updated</b></td><td><asp:Label ID="lblUpdated" runat="server"></asp:Label></td></tr>
        </table>
        <br />
        <asp:HyperLink ID="lnkEdit" runat="server" NavigateUrl="~/ProductEdit.aspx" Text="Edit"></asp:HyperLink>
        |
        <asp:HyperLink ID="lnkBack" runat="server" NavigateUrl="~/Products.aspx" Text="Back to list"></asp:HyperLink>
    </asp:Panel>
</asp:Content>