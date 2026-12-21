using System;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;
using POSInventorySystem.DataAccess;
using POSInventorySystem.Helpers;

namespace POSInventorySystem
{
    public partial class ProductDetails : Page
    {
        // Load one product's details and expose editing only to product managers.
        protected void Page_Load(object sender, EventArgs e)
        {
            Auth.RequireLogin(this);
            if (IsPostBack) return;

            int productId;
            if (!int.TryParse(Request.QueryString["id"], out productId))
            {
                ShowNotFound();
                return;
            }

            try
            {
                DataRow product = ProductRepository.GetById(productId);
                if (product == null)
                {
                    ShowNotFound();
                    return;
                }

                lblId.Text = productId.ToString();
                lblSku.Text = HttpUtility.HtmlEncode(Convert.ToString(product["SKU"]));
                lblName.Text = HttpUtility.HtmlEncode(Convert.ToString(product["Name"]));
                lblCategory.Text = HttpUtility.HtmlEncode(Convert.ToString(product["CategoryName"]));
                lblDesc.Text = HttpUtility.HtmlEncode(product["Description"] == DBNull.Value ? string.Empty : Convert.ToString(product["Description"]));
                lblPrice.Text = "KSh " + Convert.ToDecimal(product["UnitPrice"]).ToString("N2");
                lblQty.Text = Convert.ToString(product["QuantityInStock"]);
                lblStatus.Text = Convert.ToString(product["StockStatus"]);
                lblActive.Text = Convert.ToBoolean(product["IsActive"]) ? "Yes" : "No";
                lblCreated.Text = Convert.ToDateTime(product["CreatedAt"]).ToString("dd MMM yyyy HH:mm");
                lblUpdated.Text = Convert.ToDateTime(product["UpdatedAt"]).ToString("dd MMM yyyy HH:mm");
                lnkEdit.NavigateUrl = "~/ProductEdit.aspx?id=" + productId;
                lnkEdit.Visible = Auth.CanManageProducts;

                string message = Request.QueryString["msg"];
                if (message == "created" || message == "updated")
                {
                    lblError.Text = message == "created" ? "Product created." : "Product updated.";
                    lblError.ForeColor = System.Drawing.Color.Green;
                }
            }
            catch (SqlException ex)
            {
                lblError.Text = HttpUtility.HtmlEncode("Could not load the product: " + ex.Message);
                pnlDetails.Visible = false;
            }
        }

        private void ShowNotFound()
        {
            lblError.Text = "Product was not found.";
            pnlDetails.Visible = false;
        }
    }
}
