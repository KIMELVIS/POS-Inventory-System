<%@ Page Title="Dashboard" Language="C#" MasterPageFile="~/Site.Master"
    AutoEventWireup="true" CodeBehind="Default.aspx.cs"
    Inherits="POSInventorySystem._Default" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

    <h2>Dashboard</h2>
    <p>Welcome to the POS Inventory Management System.</p>

    <!-- Summary Cards -->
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

    <!-- 7-Day Sales Chart -->
    <div class="dashboard-section">
        <h3>Sales Overview (Last 7 Days)</h3>

        <div class="chart-placeholder">
            <p>7-day sales chart will appear here once sales data is connected.</p>
        </div>
    </div>

    <!-- Recent Sales -->
    <div class="dashboard-section">
        <h3>Recent 5 Sales</h3>

        <table class="recent-sales-table">
            <thead>
                <tr>
                    <th>Sale ID</th>
                    <th>Date</th>
                    <th>Amount</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td colspan="3">No sales records available.</td>
                </tr>
            </tbody>
        </table>
    </div>

    <!-- Quick Links -->
    <div class="dashboard-section">
        <h3>Quick Links</h3>

        <div class="quick-links">
            <asp:HyperLink runat="server" NavigateUrl="~/Products.aspx"
                Text="Products" />
            <asp:HyperLink runat="server" NavigateUrl="~/Categories.aspx"
                Text="Categories" />
            <asp:HyperLink runat="server" NavigateUrl="~/Inventory.aspx"
                Text="Inventory" />
            <asp:HyperLink runat="server" NavigateUrl="~/POSCheckout.aspx"
                Text="POS Checkout" />
            <asp:HyperLink runat="server" NavigateUrl="~/Sales.aspx"
                Text="Sales History" />
        </div>
    </div>

    <!-- Keep existing controls for the current Default.aspx.cs code -->
    <div style="display:none;">
        <asp:GridView ID="CategoriesGrid" runat="server"
            AutoGenerateColumns="true" />

        <asp:GridView ID="ProductsGrid" runat="server"
            AutoGenerateColumns="true" />
    </div>

</asp:Content>