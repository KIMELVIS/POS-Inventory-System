<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Sales.aspx.cs" Inherits="POSInventorySystem.Sales" %>
<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <h2>Sales History</h2>

    <asp:GridView ID="gvSales" runat="server" AutoGenerateColumns="False" AllowPaging="True" PageSize="10"
        OnPageIndexChanging="gvSales_PageIndexChanging" CellPadding="6" BackColor="White"
        EmptyDataText="No sales found.">
        <HeaderStyle BackColor="#1F2937" ForeColor="White" />
        <Columns>
            <asp:BoundField DataField="SaleId" HeaderText="Sale #" />
            <asp:BoundField DataField="UserId" HeaderText="User" />
            <asp:BoundField DataField="SaleDate" HeaderText="Date" DataFormatString="{0:dd MMM yyyy HH:mm}" HtmlEncode="False" />
            <asp:BoundField DataField="TotalAmount" HeaderText="Total" DataFormatString="{0:N2}" HtmlEncode="False" />
            <asp:BoundField DataField="PaymentMethod" HeaderText="Payment" />
            <asp:BoundField DataField="AmountPaid" HeaderText="Paid" DataFormatString="{0:N2}" HtmlEncode="False" />
            <asp:BoundField DataField="ChangeDue" HeaderText="Change" DataFormatString="{0:N2}" HtmlEncode="False" />
            <asp:HyperLinkField Text="Details" DataNavigateUrlFields="SaleId" DataNavigateUrlFormatString="SaleDetails.aspx?SaleId={0}" />
            <asp:HyperLinkField Text="Receipt" DataNavigateUrlFields="SaleId" DataNavigateUrlFormatString="Receipt.aspx?SaleId={0}" />
        </Columns>
    </asp:GridView>
</asp:Content>
