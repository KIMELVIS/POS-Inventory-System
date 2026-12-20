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
    public partial class Sales : System.Web.UI.Page
    {
        string cs = ConfigurationManager.ConnectionStrings["POSInventory"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            

            if (Session["UserId"] == null) { Response.Redirect("~/Login.aspx"); return; }
            if (!IsPostBack) { LoadSales(); }
        }

        void LoadSales()
        {
            // Admin and Manager see every sale. A Cashier sees only their own.
            bool all = SalesHelper.IsPrivileged(Session["Role"]);
            string sql = "select SaleId, UserId, SaleDate, TotalAmount, PaymentMethod, AmountPaid, ChangeDue from Sales";
            if (!all) { sql += " where UserId = @u"; }
            sql += " order by SaleDate desc";

            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlDataAdapter da = new SqlDataAdapter(sql, con);
                if (!all) { da.SelectCommand.Parameters.AddWithValue("@u", Convert.ToInt32(Session["UserId"])); }
                DataTable dt = new DataTable();
                da.Fill(dt);
                gvSales.DataSource = dt;
                gvSales.DataBind();
            }
        }

        protected void gvSales_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvSales.PageIndex = e.NewPageIndex;
            LoadSales();
        }
    }
}