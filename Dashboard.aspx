<%@ Page Title="Dashboard" Language="C#" MasterPageFile="~/Site.Master"
    AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs"
    Inherits="POSInventorySystem.Dashboard" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <h2>Dashboard</h2>
    <p>Welcome to the POS Inventory Management System.</p>

    <div class="dashboard-cards">
        <div class="dashboard-card">
            <h3>Sales Total</h3>
            <h2><asp:Label ID="lblSalesTotal" runat="server" Text="KSh 0.00" /></h2>
        </div>
        <div class="dashboard-card">
            <h3>Sale Count</h3>
            <h2><asp:Label ID="lblSaleCount" runat="server" Text="0" /></h2>
        </div>
        <div class="dashboard-card">
            <h3>Active Products</h3>
            <h2><asp:Label ID="lblActiveProducts" runat="server" Text="0" /></h2>
        </div>
        <div class="dashboard-card">
            <h3>Stock Count</h3>
            <h2><asp:Label ID="lblStockCount" runat="server" Text="0" /></h2>
        </div>
    </div>

    <div class="dashboard-section">
        <h3>Sales Overview (Last 7 Days)</h3>
        <asp:GridView ID="gvSalesOverview" runat="server" AutoGenerateColumns="False"
            CssClass="recent-sales-table" EmptyDataText="No sales records available.">
            <Columns>
                <asp:BoundField DataField="SaleDay" HeaderText="Day" />
                <asp:BoundField DataField="TotalAmount" HeaderText="Sales" DataFormatString="KSh {0:N2}" />
            </Columns>
        </asp:GridView>
    </div>

    <div class="dashboard-section">
        <h3>Recent 5 Sales</h3>
        <asp:GridView ID="gvRecentSales" runat="server" AutoGenerateColumns="False"
            CssClass="recent-sales-table" EmptyDataText="No sales records available.">
            <Columns>
                <asp:BoundField DataField="SaleId" HeaderText="Sale ID" />
                <asp:BoundField DataField="SaleDate" HeaderText="Date" DataFormatString="{0:dd MMM yyyy HH:mm}" />
                <asp:BoundField DataField="TotalAmount" HeaderText="Amount" DataFormatString="KSh {0:N2}" />
                <asp:HyperLinkField Text="Details" DataNavigateUrlFields="SaleId"
                    DataNavigateUrlFormatString="SaleDetails.aspx?SaleId={0}" />
            </Columns>
        </asp:GridView>
    </div>

    <div class="dashboard-section">
        <h3>Quick Links</h3>
        <div class="quick-links">
            <asp:HyperLink runat="server" NavigateUrl="~/Products.aspx" Text="Products" />
            <asp:HyperLink runat="server" NavigateUrl="~/Categories.aspx" Text="Categories" />
            <asp:HyperLink runat="server" NavigateUrl="~/Inventory.aspx" Text="Inventory" />
            <asp:HyperLink runat="server" NavigateUrl="~/POSCheckout.aspx" Text="POS Checkout" />
            <asp:HyperLink runat="server" NavigateUrl="~/Sales.aspx" Text="Sales History" />
        </div>
    </div>
</asp:Content>
