<%@ Page Title="User Management" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Users.aspx.cs" Inherits="POSInventorySystem.Users" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <h2>User Management</h2>
    <p>Create staff accounts, assign roles, and manage access.</p>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <h3>Create User</h3>
    <table class="form-table">
        <tr>
            <td><asp:Label runat="server" AssociatedControlID="txtFullName" Text="Full name" /></td>
            <td>
                <asp:TextBox ID="txtFullName" runat="server" MaxLength="100" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFullName" ValidationGroup="CreateUser" ErrorMessage="Full name is required." Text="*" ForeColor="Red" />
            </td>
        </tr>
        <tr>
            <td><asp:Label runat="server" AssociatedControlID="txtUsername" Text="Username" /></td>
            <td>
                <asp:TextBox ID="txtUsername" runat="server" MaxLength="50" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername" ValidationGroup="CreateUser" ErrorMessage="Username is required." Text="*" ForeColor="Red" />
            </td>
        </tr>
        <tr>
            <td><asp:Label runat="server" AssociatedControlID="txtEmail" Text="Email" /></td>
            <td>
                <asp:TextBox ID="txtEmail" runat="server" MaxLength="100" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail" ValidationGroup="CreateUser" ErrorMessage="Email is required." Text="*" ForeColor="Red" />
                <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail" ValidationGroup="CreateUser" ValidationExpression="^[^\s@]+@[^\s@]+\.[^\s@]+$" ErrorMessage="Enter a valid email address." Text="*" ForeColor="Red" />
            </td>
        </tr>
        <tr>
            <td><asp:Label runat="server" AssociatedControlID="txtPassword" Text="Temporary password" /></td>
            <td>
                <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" MaxLength="128" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword" ValidationGroup="CreateUser" ErrorMessage="Password is required." Text="*" ForeColor="Red" />
                <asp:RegularExpressionValidator runat="server" ControlToValidate="txtPassword" ValidationGroup="CreateUser" ValidationExpression="^.{8,128}$" ErrorMessage="Password must be 8 to 128 characters." Text="*" ForeColor="Red" />
            </td>
        </tr>
        <tr>
            <td><asp:Label runat="server" AssociatedControlID="ddlNewRole" Text="Role" /></td>
            <td>
                <asp:DropDownList ID="ddlNewRole" runat="server">
                    <asp:ListItem Text="Cashier" Value="Cashier" />
                    <asp:ListItem Text="Manager" Value="Manager" />
                    <asp:ListItem Text="Admin" Value="Admin" />
                </asp:DropDownList>
            </td>
        </tr>
    </table>
    <asp:Button ID="btnCreateUser" runat="server" Text="Create User" ValidationGroup="CreateUser" OnClick="btnCreateUser_Click" />

    <h3>Existing Users</h3>
    <asp:GridView ID="gvUsers" runat="server" AutoGenerateColumns="False" DataKeyNames="UserId" EmptyDataText="No users found." Width="100%" OnRowCommand="gvUsers_RowCommand">
        <Columns>
            <asp:BoundField DataField="FullName" HeaderText="Name" />
            <asp:BoundField DataField="Username" HeaderText="Username" />
            <asp:BoundField DataField="Email" HeaderText="Email" />
            <asp:TemplateField HeaderText="Role">
                <ItemTemplate>
                    <asp:DropDownList ID="ddlRole" runat="server" SelectedValue='<%# Eval("Role") %>'>
                        <asp:ListItem Text="Cashier" Value="Cashier" />
                        <asp:ListItem Text="Manager" Value="Manager" />
                        <asp:ListItem Text="Admin" Value="Admin" />
                    </asp:DropDownList>
                    <asp:Button ID="btnSaveRole" runat="server" Text="Save Role" CommandName="ChangeRole" CommandArgument='<%# Eval("UserId") %>' />
                </ItemTemplate>
            </asp:TemplateField>
            <asp:BoundField DataField="IsActive" HeaderText="Active" />
            <asp:BoundField DataField="CreatedAt" HeaderText="Created" DataFormatString="{0:dd MMM yyyy}" />
            <asp:TemplateField HeaderText="Access">
                <ItemTemplate>
                    <asp:Button ID="btnDeactivate" runat="server" Text="Deactivate" CommandName="DeactivateUser" CommandArgument='<%# Eval("UserId") %>' Visible='<%# Convert.ToBoolean(Eval("IsActive")) %>' OnClientClick="return confirm('Deactivate this user?');" />
                    <asp:Button ID="btnActivate" runat="server" Text="Activate" CommandName="ActivateUser" CommandArgument='<%# Eval("UserId") %>' Visible='<%# !Convert.ToBoolean(Eval("IsActive")) %>' />
                </ItemTemplate>
            </asp:TemplateField>
        </Columns>
    </asp:GridView>
</asp:Content>
