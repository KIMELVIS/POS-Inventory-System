<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Sales.aspx.cs" Inherits="POSInventorySystem.Sales" %>
<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <h2>Sales History</h2>

    <div class="report-filters">
        <asp:Label runat="server" AssociatedControlID="txtFromDate" Text="From" />
        <asp:TextBox ID="txtFromDate" runat="server" TextMode="Date" />
        <asp:Label runat="server" AssociatedControlID="txtToDate" Text="To" />
        <asp:TextBox ID="txtToDate" runat="server" TextMode="Date" />
        <asp:Label runat="server" AssociatedControlID="ddlPaymentFilter" Text="Payment" />
        <asp:DropDownList ID="ddlPaymentFilter" runat="server">
            <asp:ListItem Text="All methods" Value="" />
            <asp:ListItem Text="Cash" Value="Cash" />
            <asp:ListItem Text="M-Pesa" Value="M-Pesa" />
            <asp:ListItem Text="Card" Value="Card" />
        </asp:DropDownList>
        <asp:Button ID="btnApplyFilter" runat="server" Text="Apply filters" OnClick="btnApplyFilter_Click" />
        <asp:Button ID="btnClearFilter" runat="server" Text="Clear" CausesValidation="False" OnClick="btnClearFilter_Click" />
        <asp:Button ID="btnExportCsv" runat="server" Text="Download CSV" CausesValidation="False" OnClick="btnExportCsv_Click" />
    </div>
    <asp:Label ID="lblMessage" runat="server" CssClass="message-error" EnableViewState="False" />

    <asp:GridView ID="gvSales" runat="server" CssClass="data-grid" AutoGenerateColumns="False" AllowPaging="True" AllowSorting="True" PageSize="10"
        OnPageIndexChanging="gvSales_PageIndexChanging" OnSorting="gvSales_Sorting" CellPadding="6" BackColor="White"
        EmptyDataText="No sales match these filters.">
        <HeaderStyle BackColor="#1F2937" ForeColor="White" />
        <Columns>
            <asp:BoundField DataField="SaleId" HeaderText="Sale #" SortExpression="SaleId" />
            <asp:BoundField DataField="CashierName" HeaderText="Cashier" SortExpression="CashierName" />
            <asp:BoundField DataField="SaleDate" HeaderText="Date" DataFormatString="{0:dd MMM yyyy HH:mm}" SortExpression="SaleDate" />
            <asp:BoundField DataField="TotalAmount" HeaderText="Total (KSh)" DataFormatString="{0:N2}" SortExpression="TotalAmount" />
            <asp:BoundField DataField="PaymentMethod" HeaderText="Payment" SortExpression="PaymentMethod" />
            <asp:BoundField DataField="AmountPaid" HeaderText="Paid (KSh)" DataFormatString="{0:N2}" SortExpression="AmountPaid" />
            <asp:BoundField DataField="ChangeDue" HeaderText="Change (KSh)" DataFormatString="{0:N2}" SortExpression="ChangeDue" />
            <asp:HyperLinkField Text="Details" DataNavigateUrlFields="SaleId" DataNavigateUrlFormatString="SaleDetails.aspx?SaleId={0}" />
            <asp:HyperLinkField Text="Receipt" DataNavigateUrlFields="SaleId" DataNavigateUrlFormatString="Receipt.aspx?SaleId={0}" />
        </Columns>
    </asp:GridView>
</asp:Content>
