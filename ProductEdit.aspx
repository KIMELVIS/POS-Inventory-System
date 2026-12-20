<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ProductEdit.aspx.cs" Inherits="POSInventorySystem.ProductEdit" %>
<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2><asp:Literal ID="litTitle" runat="server" Text="New Product"></asp:Literal></h2>

    <asp:ValidationSummary ID="vsProduct" runat="server" ForeColor="Red" HeaderText="Please fix the following:" />
    <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>

    <table>
        <tr>
            <td>SKU *</td>
             <td>
                 <asp:TextBox ID="txtSku" runat="server" MaxLength="50"></asp:TextBox>
                 <asp:RequiredFieldValidator ID="rfvSku" runat="server" ControlToValidate="txtSku"
                Display="Dynamic" ForeColor="Red" Text="*" ErrorMessage="SKU is required." />
            </td>
        </tr>
        <tr>
            <td>Name *</td>
            <td>
                <asp:TextBox ID="txtName" runat="server" MaxLength="100"></asp:TextBox>
                <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName"
                    Display="Dynamic" ForeColor="Red" Text="*" ErrorMessage="Name is required." />
            </td>
        </tr>
        <tr>
            <td>Category *</td>
            <td>
                <asp:DropDownList ID="ddlCategory" runat="server" AppendDataBoundItems="True">
                    <asp:ListItem Value="">-- Select category --</asp:ListItem>
                </asp:DropDownList>
                <asp:RequiredFieldValidator ID="rfvCategory" runat="server" ControlToValidate="ddlCategory"
                    InitialValue="" Display="Dynamic" ForeColor="Red" Text="*" ErrorMessage="Category is required." />
            </td>
        </tr>
        <tr>
            <td>Unit Price *</td>
            <td>
                <asp:TextBox ID="txtPrice" runat="server"></asp:TextBox>
                <asp:RequiredFieldValidator ID="rfvPrice" runat="server" ControlToValidate="txtPrice"
                    Display="Dynamic" ForeColor="Red" Text="*" ErrorMessage="Unit price is required." />
                <asp:CompareValidator ID="cvPrice" runat="server" ControlToValidate="txtPrice"
                    Operator="GreaterThan" Type="Double" ValueToCompare="0"
                    Display="Dynamic" ForeColor="Red" Text="*" ErrorMessage="Unit price must be greater than 0." />
            </td>
        </tr>
        <tr>
            <td>Quantity in Stock *</td>
            <td>
                <asp:TextBox ID="txtQty" runat="server" Text="0"></asp:TextBox>
                <asp:RequiredFieldValidator ID="rfvQty" runat="server" ControlToValidate="txtQty"
                    Display="Dynamic" ForeColor="Red" Text="*" ErrorMessage="Quantity is required." />
                <asp:RangeValidator ID="rvQty" runat="server" ControlToValidate="txtQty"
                    Type="Integer" MinimumValue="0" MaximumValue="1000000"
                    Display="Dynamic" ForeColor="Red" Text="*" ErrorMessage="Quantity must be a whole number, 0 or more." />
            </td>
        </tr>
        <tr>
            <td>Description</td>
            <td><asp:TextBox ID="txtDesc" runat="server" TextMode="MultiLine" Rows="3" Columns="40" MaxLength="500"></asp:TextBox></td>
        </tr>
        <tr>
            <td>Active</td>
            <td><asp:CheckBox ID="chkActive" runat="server" Checked="True" /></td>
        </tr>
    </table>

    <asp:Button ID="btnSave" runat="server" Text="Save" />
    <asp:HyperLink ID="lnkCancel" runat="server" NavigateUrl="~/Products.aspx" Text="Cancel"></asp:HyperLink>
</asp:Content>