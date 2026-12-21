using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Web;
using System.Web.UI.WebControls;
using POSInventorySystem.DataAccess;
using POSInventorySystem.Helpers;

namespace POSInventorySystem
{

    public partial class ProductEdit : System.Web.UI.Page
    {
        private int? productId;

        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);
            btnSave.Click += btnSave_Click;

            // Preventing a doublesubmit therefore validate first, then disable the button.
            btnSave.UseSubmitBehavior = false;
            btnSave.OnClientClick =
                "if (typeof(Page_ClientValidate) === 'function' && !Page_ClientValidate()) return false;" +
                "this.disabled = true; this.value = 'Saving...';";
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            Auth.RequireRole(this, Auth.ProductManagerRoles);

            int id;
            if (int.TryParse(Request.QueryString["id"], out id)) productId = id;

            litTitle.Text = productId.HasValue ? "Edit Product" : "New Product";

            if (!IsPostBack)
            {
                if (productId.HasValue) LoadProduct(productId.Value);
                else LoadCategories(ProductRepository.GetActiveCategories(), null);
            }
        }

        private void LoadCategories(DataTable categories, int? selectedId)
        {
            ddlCategory.DataSource = categories;
            ddlCategory.DataTextField = "Name";
            ddlCategory.DataValueField = "CategoryId";
            ddlCategory.DataBind();

            if (selectedId.HasValue)
            {
                ListItem item = ddlCategory.Items.FindByValue(selectedId.Value.ToString());
                if (item != null) item.Selected = true;
            }
        }

        private void LoadProduct(int id)
        {
            DataRow row;
            try
            {
                row = ProductRepository.GetById(id);
                if (row == null)
                {
                    ShowNotFound();
                    return;
                }
                int categoryId = Convert.ToInt32(row["CategoryId"]);
                LoadCategories(ProductRepository.GetCategoriesForEdit(categoryId), categoryId);
            }
            catch (SqlException ex)
            {
                ShowErrors(new List<string> { "Could not load the product: " + ex.Message });
                btnSave.Visible = false;
                return;
            }

            txtSku.Text = Convert.ToString(row["SKU"]);
            txtName.Text = Convert.ToString(row["Name"]);
            txtPrice.Text = Convert.ToDecimal(row["UnitPrice"]).ToString("0.00", CultureInfo.CurrentCulture);
            txtQty.Text = Convert.ToString(row["QuantityInStock"]);
            txtDesc.Text = Convert.ToString(row["Description"]);
            chkActive.Checked = Convert.ToBoolean(row["IsActive"]);

            lnkCancel.NavigateUrl = "~/ProductDetails.aspx?id=" + id;
        }

        // Revalidate the product and save it as either an update or a new record based on the requested ID.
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

            int savedId;
            string msg;
            try
            {
                if (productId.HasValue && ProductRepository.GetById(productId.Value) == null)
                {
                    ShowNotFound();
                    return;
                }

                errors = ProductRepository.Validate(input, productId);
                if (errors.Count > 0)
                {
                    ShowErrors(errors);
                    return;
                }

                if (productId.HasValue)
                {
                    ProductRepository.Update(productId.Value, input, Auth.CurrentUserId.Value);
                    savedId = productId.Value;
                    msg = "updated";
                }
                else
                {
                    savedId = ProductRepository.Create(input, Auth.CurrentUserId.Value);
                    msg = "created";
                }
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

            Response.Redirect("~/ProductDetails.aspx?id=" + savedId + "&msg=" + msg, false);
            Context.ApplicationInstance.CompleteRequest();
        }

        private void ShowNotFound()
        {
            ShowErrors(new List<string> { "Product #" + productId + " was not found." });
            btnSave.Visible = false;
        }

        private void ShowErrors(List<string> errors)
        {
            lblError.Text = string.Join("<br />", errors.Select(x => HttpUtility.HtmlEncode(x)));
        }
    }
}
