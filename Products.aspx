<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Products.aspx.cs" Inherits="POSInventorySystem.Products" %>
<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2>Products</h2>
    <asp:Label ID="lblMessage" runat="server"></asp:Label>
    <br />
    <asp:TextBox ID="txtSearch" runat="server" MaxLength="100"></asp:TextBox>
    <asp:DropDownList ID="ddlCategory" runat="server" AppendDataBoundItems="True">
        <asp:ListItem Value="0">All Categories</asp:ListItem>
    </asp:DropDownList>
    <asp:CheckBox ID="chkInactive" runat="server" Text="Show Inactive" />
    <asp:Button ID="btnSearch" runat="server" Text="Search" />
    <asp:Button ID="btnClear" runat="server" CausesValidation="False" Text="Clear" />
    <asp:HyperLink ID="lnkNew" runat="server" Text="+ New Product" NavigateUrl="~/ProductEdit.aspx"></asp:HyperLink>
    <br />
    <asp:GridView ID="gvProducts" runat="server" AllowPaging="True" PageSize="10" AllowSorting="True"
        AutoGenerateColumns="False" DataKeyNames="ProductId">
        <Columns>
            <asp:BoundField DataField="ProductId" HeaderText="Product ID" SortExpression="ProductId" />
            <asp:BoundField DataField="SKU" HeaderText="SKU" SortExpression="SKU" />
            <asp:BoundField DataField="CategoryId" HeaderText="Category ID" SortExpression="CategoryId" />
            <asp:BoundField DataField="CategoryName" HeaderText="Category" SortExpression="CategoryName" />
            <asp:BoundField DataField="Name" HeaderText="Name" SortExpression="Name" />
            <asp:BoundField DataField="Description" HeaderText="Description" />
            <asp:BoundField DataField="UnitPrice" DataFormatString="{0:N2}" HeaderText="Unit Price" SortExpression="UnitPrice" />
            <asp:TemplateField HeaderText="In Stock" SortExpression="QuantityInStock">
                <ItemTemplate>
                    <asp:Label ID="lblQty" runat="server" Text='<%# Eval("QuantityInStock") %>' />
                    <asp:Label ID="lblLow" runat="server" Visible="false" ForeColor="White" BackColor="OrangeRed" Text=" LOW " />
                    <asp:Label ID="lblOut" runat="server" Visible="false" ForeColor="White" BackColor="Black" Text=" OUT " />
                </ItemTemplate>
            </asp:TemplateField>
            <asp:CheckBoxField DataField="IsActive" HeaderText="Active" ReadOnly="True" SortExpression="IsActive" />
            <asp:BoundField DataField="CreatedAt" DataFormatString="{0:yyyy-MM-dd HH:mm}" HeaderText="Created" SortExpression="CreatedAt" />
            <asp:BoundField DataField="UpdatedAt" DataFormatString="{0:yyyy-MM-dd HH:mm}" HeaderText="Updated" NullDisplayText="-" SortExpression="UpdatedAt" />
            <asp:TemplateField HeaderText="Actions">
                <ItemTemplate>
                    <asp:HyperLink ID="lnkDetails" runat="server" Text="Details" NavigateUrl='<%# "~/ProductDetails.aspx?id=" + Eval("ProductId") %>' />
                    <asp:HyperLink ID="lnkEdit" runat="server" Text="| Edit" NavigateUrl='<%# "~/ProductEdit.aspx?id=" + Eval("ProductId") %>' />
                    <asp:LinkButton ID="btnDeactivate" runat="server" Text="| Deactivate"
                        CommandName="Deactivate" CommandArgument='<%# Eval("ProductId") %>'
                        CausesValidation="false"
                        OnClientClick="return confirm('Deactivate this product?');" />
                </ItemTemplate>
            </asp:TemplateField>
        </Columns>
        <EmptyDataTemplate>
            <div style="padding:20px; text-align:center; color:#666;">No products found. Try a different search or clear the filters.</div>
        </EmptyDataTemplate>
    </asp:GridView>
</asp:Content>