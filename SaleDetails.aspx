<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="SaleDetails.aspx.cs" Inherits="POSInventorySystem.SaleDetails" %>
<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <h2>Sale Details</h2>

    <table cellpadding="4">
        <tr><td><b>Sale #</b></td><td><asp:Label ID="lblSaleId" runat="server"></asp:Label></td></tr>
        <tr><td><b>Date</b></td><td><asp:Label ID="lblDate" runat="server"></asp:Label></td></tr>
        <tr><td><b>Cashier</b></td><td><asp:Label ID="lblCashier" runat="server"></asp:Label></td></tr>
        <tr><td><b>Total</b></td><td><asp:Label ID="lblTotal" runat="server"></asp:Label></td></tr>
        <tr><td><b>Payment method</b></td><td><asp:Label ID="lblPayment" runat="server"></asp:Label></td></tr>
        <tr><td><b>Amount paid</b></td><td><asp:Label ID="lblPaid" runat="server"></asp:Label></td></tr>
        <tr><td><b>Change due</b></td><td><asp:Label ID="lblChange" runat="server"></asp:Label></td></tr>
    </table>

    <h3>Items</h3>
    <asp:GridView ID="gvItems" runat="server" AutoGenerateColumns="False" CellPadding="6" BackColor="White">
        <HeaderStyle BackColor="#1F2937" ForeColor="White" />
        <Columns>
            <asp:BoundField DataField="Name" HeaderText="Product" />
            <asp:BoundField DataField="Quantity" HeaderText="Qty" />
            <asp:BoundField DataField="UnitPrice" HeaderText="Unit price" DataFormatString="{0:N2}" HtmlEncode="False" />
            <asp:BoundField DataField="Total" HeaderText="Total" DataFormatString="{0:N2}" HtmlEncode="False" />
        </Columns>
    </asp:GridView>

    <p>
        <asp:HyperLink ID="lnkBack" runat="server" NavigateUrl="~/Sales.aspx">Back to history</asp:HyperLink>
        &nbsp;|&nbsp;
        <asp:HyperLink ID="lnkReceipt" runat="server">Print receipt</asp:HyperLink>
    </p>

</asp:Content>
