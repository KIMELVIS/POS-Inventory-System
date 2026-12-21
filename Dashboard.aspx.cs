using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using POSInventorySystem.Helpers;

namespace POSInventorySystem
{
    public partial class Dashboard : Page
    {
        private string ConnectionString
        {
            get { return ConfigurationManager.ConnectionStrings["POSInventory"].ConnectionString; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            Auth.RequireLogin(this);
            if (IsPostBack) return;

            LoadSummary();
            LoadSalesOverview();
            LoadRecentSales();
        }

        private void LoadSummary()
        {
            string userFilter = SalesHelper.IsPrivileged(Session["Role"]) ? string.Empty : " WHERE UserId = @UserId";
            using (var connection = new SqlConnection(ConnectionString))
            {
                connection.Open();
                using (var sales = new SqlCommand(
                    "SELECT ISNULL(SUM(TotalAmount), 0), COUNT(*) FROM dbo.Sales" + userFilter,
                    connection))
                {
                    if (userFilter.Length != 0)
                        sales.Parameters.Add("@UserId", SqlDbType.Int).Value = Auth.CurrentUserId.Value;
                    using (SqlDataReader reader = sales.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            lblSalesTotal.Text = "KSh " + Convert.ToDecimal(reader.GetValue(0)).ToString("N2");
                            lblSaleCount.Text = Convert.ToInt32(reader.GetValue(1)).ToString();
                        }
                    }
                }

                using (var products = new SqlCommand(
                    "SELECT COUNT(*), ISNULL(SUM(QuantityInStock), 0) FROM dbo.Products WHERE IsActive = 1",
                    connection))
                using (SqlDataReader reader = products.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        lblActiveProducts.Text = Convert.ToInt32(reader.GetValue(0)).ToString();
                        lblStockCount.Text = Convert.ToInt64(reader.GetValue(1)).ToString();
                    }
                }
            }
        }

        private void LoadSalesOverview()
        {
            var totals = new DataTable();
            totals.Columns.Add("SaleDay", typeof(string));
            totals.Columns.Add("TotalAmount", typeof(decimal));

            DateTime firstDay = DateTime.Today.AddDays(-6);
            // Use an exclusive tomorrow boundary so all times on the seventh day are included.
            string userFilter = SalesHelper.IsPrivileged(Session["Role"]) ? string.Empty : " AND UserId = @UserId";
            using (var connection = new SqlConnection(ConnectionString))
            using (var command = new SqlCommand(
                "SELECT CAST(SaleDate AS date) AS SaleDay, SUM(TotalAmount) AS TotalAmount FROM dbo.Sales " +
                "WHERE SaleDate >= @FirstDay AND SaleDate < @Tomorrow" + userFilter +
                " GROUP BY CAST(SaleDate AS date)", connection))
            {
                command.Parameters.Add("@FirstDay", SqlDbType.DateTime).Value = firstDay;
                command.Parameters.Add("@Tomorrow", SqlDbType.DateTime).Value = DateTime.Today.AddDays(1);
                if (userFilter.Length != 0)
                    command.Parameters.Add("@UserId", SqlDbType.Int).Value = Auth.CurrentUserId.Value;
                var daily = new DataTable();
                using (var adapter = new SqlDataAdapter(command)) adapter.Fill(daily);

                for (int day = 0; day < 7; day++)
                {
                    DateTime date = firstDay.AddDays(day);
                    decimal total = 0m;
                    foreach (DataRow sale in daily.Rows)
                    {
                        if (Convert.ToDateTime(sale["SaleDay"]).Date == date)
                        {
                            total = Convert.ToDecimal(sale["TotalAmount"]);
                            break;
                        }
                    }
                    totals.Rows.Add(date.ToString("ddd dd MMM"), total);
                }
            }

            gvSalesOverview.DataSource = totals;
            gvSalesOverview.DataBind();
        }

        private void LoadRecentSales()
        {
            string userFilter = SalesHelper.IsPrivileged(Session["Role"]) ? string.Empty : " WHERE UserId = @UserId";
            using (var connection = new SqlConnection(ConnectionString))
            using (var command = new SqlCommand(
                "SELECT TOP (5) SaleId, SaleDate, TotalAmount FROM dbo.Sales" + userFilter + " ORDER BY SaleDate DESC",
                connection))
            {
                if (userFilter.Length != 0)
                    command.Parameters.Add("@UserId", SqlDbType.Int).Value = Auth.CurrentUserId.Value;
                var recentSales = new DataTable();
                using (var adapter = new SqlDataAdapter(command)) adapter.Fill(recentSales);
                gvRecentSales.DataSource = recentSales;
                gvRecentSales.DataBind();
            }
        }
    }
}
