
<%@ Page Title="Categories" Language="C#" MasterPageFile="~/Site.Master"
    AutoEventWireup="true" CodeBehind="Categories.aspx.cs"
    Inherits="POSInventorySystem.Categories" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h2>Categories Management</h2>

    <p>Manage product categories in the inventory system.</p>

    <asp:Label ID="lblMessage" runat="server" />

    <br /><br />

    <!-- Add Category Button -->
    <asp:Button ID="btnAddCategory" runat="server"
        Text="Add New Category"
        OnClick="btnAddCategory_Click" />

    <br /><br />

    <!-- Add/Edit Category Form -->
    <asp:Panel ID="pnlCategoryForm" runat="server" Visible="False">

        <h3>Category Details</h3>

        <asp:HiddenField ID="hfCategoryId" runat="server" />

        <asp:Label ID="lblCategoryName" runat="server"
            Text="Category Name:" />
        <br />

        <asp:TextBox ID="txtCategoryName" runat="server"
            Width="300px" MaxLength="100" />

        <asp:RequiredFieldValidator ID="rfvCategoryName"
            runat="server"
            ControlToValidate="txtCategoryName"
            ErrorMessage="Category name is required."
            ForeColor="Red"
            ValidationGroup="Category" />

        <br /><br />

        <asp:Label ID="lblDescription" runat="server"
            Text="Description:" />
        <br />

        <asp:TextBox ID="txtDescription" runat="server"
            TextMode="MultiLine"
            Rows="3"
            Width="300px" MaxLength="250" />

        <br /><br />

        <asp:Button ID="btnSaveCategory" runat="server"
            Text="Save Category"
            ValidationGroup="Category"
            OnClick="btnSaveCategory_Click" />

        <asp:Button ID="btnCancelCategory" runat="server"
            Text="Cancel"
            CausesValidation="False"
            OnClick="btnCancelCategory_Click" />

    </asp:Panel>

    <br />

    <!-- Categories GridView -->
    <asp:GridView ID="CategoriesGrid" runat="server"
        AutoGenerateColumns="False"
        DataKeyNames="CategoryId"
        EmptyDataText="No categories available."
        Width="100%"
        OnRowCommand="CategoriesGrid_RowCommand">

        <Columns>

            <asp:BoundField DataField="CategoryId"
                HeaderText="Category ID" />

            <asp:BoundField DataField="Name"
                HeaderText="Category Name" />

            <asp:BoundField DataField="Description"
                HeaderText="Description" />

            <asp:BoundField DataField="IsActive"
                HeaderText="Active" />

            <asp:BoundField DataField="CreatedAt"
                HeaderText="Date Created"
                DataFormatString="{0:dd/MM/yyyy}" />

            <asp:BoundField DataField="ProductCount"
                HeaderText="Product Count" />

            <asp:TemplateField HeaderText="Actions">

                <ItemTemplate>

                    <asp:Button ID="btnEdit" runat="server"
                        Text="Edit"
                        CommandName="EditCategory"
                        CommandArgument='<%# Eval("CategoryId") %>' />

                    <asp:Button ID="btnDeactivate" runat="server"
                        Text="Deactivate"
                        CommandName="DeactivateCategory"
                        CommandArgument='<%# Eval("CategoryId") %>'
                        Visible='<%# Convert.ToBoolean(Eval("IsActive")) %>' />

                    <asp:Button ID="btnActivate" runat="server"
                        Text="Activate"
                        CommandName="ActivateCategory"
                        CommandArgument='<%# Eval("CategoryId") %>'
                        Visible='<%# !Convert.ToBoolean(Eval("IsActive")) %>' />

                    <asp:Button ID="btnDelete" runat="server"
                        Text="Delete"
                        CommandName="DeleteCategory"
                        CommandArgument='<%# Eval("CategoryId") %>'
                        OnClientClick="return confirm('Are you sure you want to delete this category?');" />

                </ItemTemplate>

            </asp:TemplateField>

        </Columns>

    </asp:GridView>

</asp:Content>
