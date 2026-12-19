
using System;

namespace POSInventorySystem
{
    public partial class Categories : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        // Open the Add Category form
        protected void btnAddCategory_Click(object sender, EventArgs e)
        {
            pnlCategoryForm.Visible = true;

            hfCategoryId.Value = "";
            txtCategoryName.Text = "";
            txtDescription.Text = "";

            lblMessage.Text = "";
        }

        // Save Category
        protected void btnSaveCategory_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            lblMessage.Text =
                "Category form validated. Database saving will be connected once the database schema is available.";
        }

        // Cancel Add/Edit
        protected void btnCancelCategory_Click(object sender, EventArgs e)
        {
            pnlCategoryForm.Visible = false;

            hfCategoryId.Value = "";
            txtCategoryName.Text = "";
            txtDescription.Text = "";

            lblMessage.Text = "";
        }

        // Handle GridView actions
        protected void CategoriesGrid_RowCommand(
            object sender,
            System.Web.UI.WebControls.GridViewCommandEventArgs e)
        {
            if (e.CommandName == "EditCategory")
            {
                lblMessage.Text =
                    "Edit functionality is awaiting database integration.";
            }
            else if (e.CommandName == "DeactivateCategory")
            {
                lblMessage.Text =
                    "Deactivate functionality is awaiting database integration.";
            }
            else if (e.CommandName == "DeleteCategory")
            {
                lblMessage.Text =
                    "Delete protection is awaiting database integration.";
            }
        }
    }
}
