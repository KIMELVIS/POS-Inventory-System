using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace POSInventorySystem
{
    public partial class SaleDetails : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            

            if (Session["UserId"] == null) { Response.Redirect("~/Login.aspx"); return; }

            int saleId;
            if (!int.TryParse(Request.QueryString["SaleId"], out saleId))
            {
                Response.Redirect("~/Sales.aspx");
                return;
            }

            DataTable sale = SalesHelper.GetSale(saleId);
            if (sale.Rows.Count == 0) { Response.Redirect("~/Sales.aspx"); return; }
            DataRow s = sale.Rows[0];

            // access control: owner, admin or manager only
            if (!SalesHelper.CanView(Session["UserId"], Session["Role"], Convert.ToInt32(s["UserId"])))
            {
                Response.Redirect("~/AccessDenied.aspx");
                return;
            }

            if (!IsPostBack)
            {
                lblSaleId.Text = saleId.ToString();
                lblDate.Text = Convert.ToDateTime(s["SaleDate"]).ToString("dd MMM yyyy HH:mm");
                lblCashier.Text = s["FullName"].ToString();
                lblTotal.Text = Convert.ToDecimal(s["TotalAmount"]).ToString("N2");
                lblPayment.Text = s["PaymentMethod"].ToString();
                lblPaid.Text = Convert.ToDecimal(s["AmountPaid"]).ToString("N2");
                lblChange.Text = Convert.ToDecimal(s["ChangeDue"]).ToString("N2");

                gvItems.DataSource = SalesHelper.GetItems(saleId);
                gvItems.DataBind();
                lnkReceipt.NavigateUrl = "~/Receipt.aspx?SaleId=" + saleId;
            }
        }
    }
}