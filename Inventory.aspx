<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Inventory.aspx.cs" Inherits="POSInventorySystem.Inventory" %>
<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2>Inventory</h2>

    <asp:Label ID="lblMessage" runat="server"></asp:Label>
    <br />
    <asp:GridView ID="gvInventory" runat="server" AllowPaging="True" PageSize="15" AllowSorting="True"
        AutoGenerateColumns="False" DataKeyNames="ProductId"
        OnPageIndexChanging="gvInventory_PageIndexChanging" OnSorting="gvInventory_Sorting"
        OnRowDataBound="gvInventory_RowDataBound">
        <Columns>
            <asp:BoundField DataField="ProductId" HeaderText="Product ID" SortExpression="ProductId" />
            <asp:BoundField DataField="Name" HeaderText="Name" SortExpression="Name" />
            <asp:BoundField DataField="UnitPrice" DataFormatString="{0:N2}" HeaderText="Unit Price" SortExpression="UnitPrice" />
            <asp:BoundField DataField="QuantityInStock" HeaderText="In Stock" SortExpression="QuantityInStock" />
            <asp:TemplateField HeaderText="Status" SortExpression="Status">
                <ItemTemplate>
                    <asp:Label ID="lblStatus" runat="server" Text='<%# Eval("Status") %>' />
                </ItemTemplate>
            </asp:TemplateField>
            <asp:TemplateField HeaderText="Action">
                <ItemTemplate>
                    <asp:HyperLink ID="lnkAdjust" runat="server" Text="Adjust stock"
                        NavigateUrl='<%# "~/StockAdjust.aspx?id=" + Eval("ProductId") %>' />
                </ItemTemplate>
            </asp:TemplateField>
        </Columns>
        <EmptyDataTemplate>
            <div style="padding:20px; text-align:center; color:#666;">No products found.</div>
        </EmptyDataTemplate>
    </asp:GridView>
</asp:Content>