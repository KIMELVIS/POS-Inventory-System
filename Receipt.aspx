<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Receipt.aspx.cs" Inherits="POSInventorySystem.Receipt" %>
<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
<style type="text/css">
        .receipt { max-width: 420px; margin: 20px auto; background: #fff; padding: 20px; border: 1px dashed #999; }
        .receipt h2, .receipt p { text-align: center; margin: 4px 0; }
        @media print {
            .noprint, .navbar, footer { display: none !important; }
            .receipt { border: none; margin: 0; max-width: 100%; }
        }
</style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div class="receipt">
        <h2>POS Inventory System</h2>
        <p>Sales Receipt</p>
        <hr />
        <table cellpadding="3">
            <tr><td>Sale #</td><td><asp:Label ID="lblSaleId" runat="server"></asp:Label></td></tr>
            <tr><td>Date</td><td><asp:Label ID="lblDate" runat="server"></asp:Label></td></tr>
            <tr><td>Cashier</td><td><asp:Label ID="lblCashier" runat="server"></asp:Label></td></tr>
            <tr><td>Payment</td><td><asp:Label ID="lblPayment" runat="server"></asp:Label></td></tr>
        </table>
        <hr />
        <asp:GridView ID="gvItems" runat="server" AutoGenerateColumns="False" CellPadding="4" GridLines="None">
            <Columns>
                <asp:BoundField DataField="Name" HeaderText="Item" />
                <asp:BoundField DataField="Quantity" HeaderText="Qty" />
                <asp:BoundField DataField="UnitPrice" HeaderText="Price" DataFormatString="{0:N2}" HtmlEncode="False" />
                <asp:BoundField DataField="Total" HeaderText="Total" DataFormatString="{0:N2}" HtmlEncode="False" />
            </Columns>
        </asp:GridView>
        <hr />
        <table cellpadding="3">
            <tr><td><b>Total</b></td><td><asp:Label ID="lblTotal" runat="server" Font-Bold="True"></asp:Label></td></tr>
            <tr><td>Amount paid</td><td><asp:Label ID="lblPaid" runat="server"></asp:Label></td></tr>
            <tr><td>Change</td><td><asp:Label ID="lblChange" runat="server"></asp:Label></td></tr>
        </table>
        <hr />
        <p>Thank you for shopping with us!</p>
    </div>

    <p style="text-align: center;">
        <asp:Button ID="btnPrint" runat="server" Text="Print receipt" CssClass="noprint" OnClientClick="window.print(); return false;" />
        &nbsp;
        <asp:HyperLink ID="lnkBack" runat="server" CssClass="noprint" NavigateUrl="~/Sales.aspx">Back to history</asp:HyperLink>
    </p>

</asp:Content>
