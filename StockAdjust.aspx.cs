using System;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Web;
using POSInventorySystem.DataAccess;
using POSInventorySystem.Helpers;

namespace POSInventorySystem
{
    public partial class StockAdjust : System.Web.UI.Page
    {
        private int productId;

        protected void Page_Load(object sender, EventArgs e)
        {
            Auth.RequireRole(this, Auth.ProductManagerRoles);

            if (!int.TryParse(Request.QueryString["id"], out productId))
            {
                Response.Redirect("~/Inventory.aspx", true);
                return;
            }

            if (!IsPostBack) LoadProduct();
        }

        private void LoadProduct()
        {
            try
            {
                DataRow row = ProductRepository.GetById(productId);
                if (row == null)
                {
                    lblError.Text = "Product #" + productId + " was not found.";
                    pnlForm.Visible = false;
                    return;
                }

                lblProduct.Text = HttpUtility.HtmlEncode(Convert.ToString(row["Name"]));
                lblSku.Text = HttpUtility.HtmlEncode(Convert.ToString(row["SKU"]));
                lblCurrent.Text = Convert.ToString(row["QuantityInStock"]);

                string status = Convert.ToString(row["StockStatus"]);
                lblStatus.Text = status;
                lblStatus.ForeColor = status == "Out" ? Color.Red
                                    : status == "Low" ? Color.OrangeRed
                                    : Color.Green;

                gvHistory.DataSource = InventoryRepository.GetRecentAdjustments(productId, 10);
                gvHistory.DataBind();
            }
            catch (SqlException ex)
            {
                lblError.Text = HttpUtility.HtmlEncode("Could not load the product: " + ex.Message);
                pnlForm.Visible = false;
            }
        }

        // Record a signed stock change with its reason and the current user's ID.
        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int quantity;
            if (!int.TryParse(txtQuantity.Text.Trim(), out quantity) || quantity <= 0)
            {
                lblError.Text = "Quantity must be a whole number greater than 0.";
                return;
            }

            int change = rblType.SelectedValue == "Out" ? -quantity : quantity;

            string reason = ddlReason.SelectedValue;
            string notes = txtNotes.Text.Trim();
            if (notes.Length > 0) reason = reason + ": " + notes;

            try
            {
                int newQty = InventoryRepository.AdjustStock(productId, change, reason, Auth.CurrentUserId.Value);
                lblMessage.Text = "Stock updated. New quantity: " + newQty + ".";

                txtQuantity.Text = "";
                txtNotes.Text = "";
                ddlReason.SelectedIndex = 0;
                rblType.SelectedValue = "In";
            }
            catch (InvalidOperationException ex)   // e.g. would go below zero
            {
                lblError.Text = HttpUtility.HtmlEncode(ex.Message);
            }
            catch (ArgumentException ex)           // missing or too-long reason
            {
                lblError.Text = HttpUtility.HtmlEncode(ex.Message);
            }
            catch (SqlException ex)
            {
                lblError.Text = HttpUtility.HtmlEncode("Could not save the adjustment: " + ex.Message);
            }

            LoadProduct();   // refresh current stock and history
        }
    }
}