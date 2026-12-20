<%@ Page Title="Adjust Stock" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="StockAdjust.aspx.cs" Inherits="POSInventorySystem.StockAdjust" %>
<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2>Adjust Stock</h2>

    <asp:ValidationSummary ID="valSummary" runat="server" HeaderText="Please fix the following:" ForeColor="Red" />
    <asp:Label ID="lblMessage" runat="server" ForeColor="Green" EnableViewState="false" />
    <asp:Label ID="lblError" runat="server" ForeColor="Red" EnableViewState="false" />

    <asp:Panel ID="pnlForm" runat="server">
        <table>
            <tr><td><b>Product</b></td><td><asp:Label ID="lblProduct" runat="server" /></td></tr>
            <tr><td><b>SKU</b></td><td><asp:Label ID="lblSku" runat="server" /></td></tr>
            <tr><td><b>Current Stock</b></td><td><asp:Label ID="lblCurrent" runat="server" /></td></tr>
            <tr><td><b>Status</b></td><td><asp:Label ID="lblStatus" runat="server" Font-Bold="true" /></td></tr>
        </table>

        <h3>New Adjustment</h3>
        <table>
            <tr>
                <td>Type *</td>
                <td>
                    <asp:RadioButtonList ID="rblType" runat="server" RepeatDirection="Horizontal">
                        <asp:ListItem Text="Add stock (+)" Value="In" Selected="True" />
                        <asp:ListItem Text="Remove stock (-)" Value="Out" />
                    </asp:RadioButtonList>
                </td>
            </tr>
            <tr>
                <td>Quantity *</td>
                <td>
                    <asp:TextBox ID="txtQuantity" runat="server" />
                    <asp:RequiredFieldValidator ID="rfvQuantity" runat="server" ControlToValidate="txtQuantity"
                        ErrorMessage="Quantity is required." Text="*" ForeColor="Red" Display="Dynamic" />
                    <asp:CompareValidator ID="cvQuantity" runat="server" ControlToValidate="txtQuantity"
                        Operator="GreaterThan" ValueToCompare="0" Type="Integer"
                        ErrorMessage="Quantity must be a whole number greater than 0." Text="*" ForeColor="Red" Display="Dynamic" />
                </td>
            </tr>
            <tr>
                <td>Reason *</td>
                <td>
                    <asp:DropDownList ID="ddlReason" runat="server">
                        <asp:ListItem Text="-- Select reason --" Value="" />
                        <asp:ListItem Text="New delivery / restock" />
                        <asp:ListItem Text="Customer return" />
                        <asp:ListItem Text="Damaged" />
                        <asp:ListItem Text="Expired" />
                        <asp:ListItem Text="Lost / stolen" />
                        <asp:ListItem Text="Stock count correction" />
                        <asp:ListItem Text="Other" />
                    </asp:DropDownList>
                    <asp:RequiredFieldValidator ID="rfvReason" runat="server" ControlToValidate="ddlReason" InitialValue=""
                        ErrorMessage="Reason is required." Text="*" ForeColor="Red" Display="Dynamic" />
                </td>
            </tr>
            <tr>
                <td>Notes</td>
                <td><asp:TextBox ID="txtNotes" runat="server" MaxLength="200" Columns="40" placeholder="Optional details" /></td>
            </tr>
        </table>

        <asp:Button ID="btnSave" runat="server" Text="Save Adjustment" OnClick="btnSave_Click"
            UseSubmitBehavior="false"
            OnClientClick="if (typeof(Page_ClientValidate) === 'function' &amp;&amp; !Page_ClientValidate()) return false; this.disabled = true; this.value = 'Saving...';" />
        <asp:HyperLink ID="lnkInventory" runat="server" NavigateUrl="~/Inventory.aspx" Text="Back to inventory" />

        <h3>Recent Adjustments</h3>
        <asp:GridView ID="gvHistory" runat="server" AutoGenerateColumns="False"
            EmptyDataText="No adjustments recorded yet.">
            <Columns>
                <asp:BoundField DataField="AdjustedAt" HeaderText="Date" DataFormatString="{0:yyyy-MM-dd HH:mm}" />
                <asp:BoundField DataField="QuantityChange" HeaderText="Change" DataFormatString="{0:+#;-#;0}" />
                <asp:BoundField DataField="OldQuantity" HeaderText="Before" />
                <asp:BoundField DataField="NewQuantity" HeaderText="After" />
                <asp:BoundField DataField="Reason" HeaderText="Reason" />
                <asp:BoundField DataField="AdjustedBy" HeaderText="By" />
            </Columns>
        </asp:GridView>
    </asp:Panel>
</asp:Content>