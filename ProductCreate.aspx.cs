using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Web;
using POSInventorySystem.DataAccess;
using POSInventorySystem.Helpers;

namespace POSInventorySystem
{
    public partial class ProductCreate : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Auth.RequireRole(this, Auth.ProductManagerRoles);

            if (!IsPostBack)
            {
                try
                {
                    ddlCategory.DataSource = ProductRepository.GetActiveCategories();
                    ddlCategory.DataBind();
                }
                catch (SqlException ex)
                {
                    ShowErrors(new List<string> { "Could not load categories: " + ex.Message });
                }
            }
        }

        // Parse and validate the submitted fields before creating the product record.
        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            List<string> errors = new List<string>();
            decimal price;
            int qty, categoryId;

            if (!decimal.TryParse(txtPrice.Text.Trim(), NumberStyles.Number, CultureInfo.CurrentCulture, out price))
                errors.Add("Unit price is not a valid number.");
            if (!int.TryParse(txtQty.Text.Trim(), out qty))
                errors.Add("Quantity must be a whole number.");
            if (!int.TryParse(ddlCategory.SelectedValue, out categoryId))
                errors.Add("Category is required.");

            if (errors.Count > 0)
            {
                ShowErrors(errors);
                return;
            }

            ProductInput input = new ProductInput
            {
                Sku = txtSku.Text,
                Name = txtName.Text,
                CategoryId = categoryId,
                UnitPrice = price,
                QuantityInStock = qty,
                Description = txtDesc.Text,
                IsActive = chkActive.Checked
            };

            int newId;
            try
            {
                errors = ProductRepository.Validate(input, null);
                if (errors.Count > 0)
                {
                    ShowErrors(errors);
                    return;
                }
                newId = ProductRepository.Create(input, Auth.CurrentUserId.Value);
            }
            catch (SqlException ex)
            {
                ShowErrors(new List<string> { "Could not save the product: " + ex.Message });
                return;
            }
            catch (InvalidOperationException ex)
            {
                ShowErrors(new List<string> { ex.Message });
                return;
            }

            Response.Redirect("~/ProductDetails.aspx?id=" + newId + "&msg=created", false);
            Context.ApplicationInstance.CompleteRequest();
        }

        private void ShowErrors(List<string> errors)
        {
            lblError.Text = string.Join("<br />", errors.Select(x => HttpUtility.HtmlEncode(x)));
        }
    }
}
