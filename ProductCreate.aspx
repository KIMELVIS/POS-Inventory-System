<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ProductCreate.aspx.cs" Inherits="POSInventorySystem.ProductCreate" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <h2>New Product</h2>

    <asp:ValidationSummary ID="valSummary" runat="server" HeaderText="Please fix the following:" CssClass="msg-error" ForeColor="Red" />
    <asp:Label ID="lblError" runat="server" CssClass="msg-error" EnableViewState="false" />

    <table class="form-table">
        <tr>
            <td><asp:Label runat="server" AssociatedControlID="txtSku" Text="SKU *" /></td>
            <td>
                <asp:TextBox ID="txtSku" runat="server" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtSku"
                    ErrorMessage="SKU is required." Text="*" ForeColor="Red" Display="Dynamic" />
            </td>
        </tr>
        <tr>
            <td><asp:Label runat="server" AssociatedControlID="txtName" Text="Name *" /></td>
            <td>
                <asp:TextBox ID="txtName" runat="server" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtName"
                    ErrorMessage="Name is required." Text="*" ForeColor="Red" Display="Dynamic" />
            </td>
        </tr>
        <tr>
            <td><asp:Label runat="server" AssociatedControlID="ddlCategory" Text="Category *" /></td>
            <td>
                <asp:DropDownList ID="ddlCategory" runat="server" AppendDataBoundItems="true"
                    DataTextField="Name" DataValueField="CategoryId">
                    <asp:ListItem Text="-- Select category --" Value="" />
                </asp:DropDownList>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="ddlCategory" InitialValue=""
                    ErrorMessage="Category is required." Text="*" ForeColor="Red" Display="Dynamic" />
            </td>
        </tr>
        <tr>
            <td><asp:Label runat="server" AssociatedControlID="txtPrice" Text="Unit Price *" /></td>
            <td>
                <asp:TextBox ID="txtPrice" runat="server" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPrice"
                    ErrorMessage="Unit price is required." Text="*" ForeColor="Red" Display="Dynamic" />
                <asp:CompareValidator runat="server" ControlToValidate="txtPrice" Operator="GreaterThan"
                    ValueToCompare="0" Type="Double"
                    ErrorMessage="Unit price must be a number greater than 0." Text="*" ForeColor="Red" Display="Dynamic" />
            </td>
        </tr>
        <tr>
            <td><asp:Label runat="server" AssociatedControlID="txtQty" Text="Quantity in Stock *" /></td>
            <td>
                <asp:TextBox ID="txtQty" runat="server" Text="0" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtQty"
                    ErrorMessage="Quantity is required." Text="*" ForeColor="Red" Display="Dynamic" />
                <asp:CompareValidator runat="server" ControlToValidate="txtQty" Operator="GreaterThanEqual"
                    ValueToCompare="0" Type="Integer"
                    ErrorMessage="Quantity must be a whole number, 0 or more." Text="*" ForeColor="Red" Display="Dynamic" />
            </td>
        </tr>
        <tr>
            <td><asp:Label runat="server" AssociatedControlID="txtDesc" Text="Description" /></td>
            <td><asp:TextBox ID="txtDesc" runat="server" TextMode="MultiLine" Rows="3" Columns="40" MaxLength="500" /></td>
        </tr>
        <tr>
            <td>Active</td>
            <td><asp:CheckBox ID="chkActive" runat="server" Checked="true" /></td>
        </tr>
    </table>

    <asp:Button ID="btnSave" runat="server" Text="Save Product" OnClick="btnSave_Click"
        UseSubmitBehavior="false"
        OnClientClick="if (typeof(Page_ClientValidate) === 'function' &amp;&amp; !Page_ClientValidate()) return false; this.disabled = true; this.value = 'Saving...';" />
</asp:Content>
