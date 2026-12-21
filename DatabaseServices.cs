using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;

namespace POSInventorySystem.Helpers
{
    public static class Auth
    {
        public static readonly string[] ProductManagerRoles = { "Admin", "Manager" };

        public static int? CurrentUserId
        {
            get
            {
                object value = HttpContext.Current == null ? null : HttpContext.Current.Session["UserId"];
                int userId;
                return int.TryParse(Convert.ToString(value), out userId) ? userId : (int?)null;
            }
        }

        public static bool CanManageProducts
        {
            get
            {
                object value = HttpContext.Current == null ? null : HttpContext.Current.Session["Role"];
                string role = Convert.ToString(value);
                return role == "Admin" || role == "Manager";
            }
        }

        public static void RequireLogin(Page page)
        {
            if (!CurrentUserId.HasValue)
            {
                page.Response.Redirect("~/Login.aspx", true);
            }
        }

        // Enforce role checks on the server even when a page control is hidden in the UI.
        public static void RequireRole(Page page, params string[] roles)
        {
            RequireLogin(page);
            string currentRole = Convert.ToString(page.Session["Role"]);
            foreach (string role in roles)
            {
                if (string.Equals(currentRole, role, StringComparison.Ordinal))
                {
                    return;
                }
            }

            page.Response.Redirect("~/AccessDenied.aspx", true);
        }
    }
}

namespace POSInventorySystem.DataAccess
{
    public sealed class ProductInput
    {
        public string Sku { get; set; }
        public string Name { get; set; }
        public int CategoryId { get; set; }
        public decimal UnitPrice { get; set; }
        public int QuantityInStock { get; set; }
        public string Description { get; set; }
        public bool IsActive { get; set; }
    }

    public static class ProductRepository
    {
        private static string ConnectionString
        {
            get { return ConfigurationManager.ConnectionStrings["POSInventory"].ConnectionString; }
        }

        public static DataTable GetActiveCategories()
        {
            return ReadTable("SELECT CategoryId, Name FROM dbo.Categories WHERE IsActive = 1 ORDER BY Name", null);
        }

        public static DataTable GetCategoriesForEdit(int currentCategoryId)
        {
            using (var connection = new SqlConnection(ConnectionString))
            using (var command = new SqlCommand(
                "SELECT CategoryId, Name FROM dbo.Categories WHERE IsActive = 1 OR CategoryId = @CategoryId ORDER BY Name",
                connection))
            {
                command.Parameters.Add("@CategoryId", SqlDbType.Int).Value = currentCategoryId;
                return ReadTable(command);
            }
        }

        // Apply the product-list filters and return a stock-status label for display.
        public static DataTable Search(string search, int? categoryId, bool includeInactive)
        {
            const string sql =
                "SELECT p.ProductId, p.SKU, p.CategoryId, c.Name AS CategoryName, p.Name, p.Description, " +
                "p.UnitPrice, p.QuantityInStock, p.IsActive, p.CreatedAt, p.UpdatedAt, " +
                "CASE WHEN p.QuantityInStock <= 0 THEN 'Out' WHEN p.QuantityInStock <= 5 THEN 'Low' ELSE 'In Stock' END AS StockStatus " +
                "FROM dbo.Products p INNER JOIN dbo.Categories c ON c.CategoryId = p.CategoryId " +
                "WHERE (@Search = '' OR p.Name LIKE @Pattern OR p.SKU LIKE @Pattern) " +
                "AND (@CategoryId IS NULL OR p.CategoryId = @CategoryId) " +
                "AND (@IncludeInactive = 1 OR p.IsActive = 1)";

            using (var connection = new SqlConnection(ConnectionString))
            using (var command = new SqlCommand(sql, connection))
            {
                string term = (search ?? string.Empty).Trim();
                command.Parameters.Add("@Search", SqlDbType.VarChar, 100).Value = term;
                command.Parameters.Add("@Pattern", SqlDbType.VarChar, 202).Value = "%" + term + "%";
                command.Parameters.Add("@CategoryId", SqlDbType.Int).Value = (object)categoryId ?? DBNull.Value;
                command.Parameters.Add("@IncludeInactive", SqlDbType.Bit).Value = includeInactive;
                return ReadTable(command);
            }
        }

        public static DataRow GetById(int productId)
        {
            DataTable products = ReadTable(
                "SELECT p.*, c.Name AS CategoryName, CASE WHEN p.QuantityInStock <= 0 THEN 'Out' WHEN p.QuantityInStock <= 5 THEN 'Low' ELSE 'In Stock' END AS StockStatus " +
                "FROM dbo.Products p INNER JOIN dbo.Categories c ON c.CategoryId = p.CategoryId WHERE p.ProductId = @ProductId",
                delegate(SqlCommand command)
                {
                    command.Parameters.Add("@ProductId", SqlDbType.Int).Value = productId;
                });

            return products.Rows.Count == 0 ? null : products.Rows[0];
        }

        // Validate field limits and database-backed category/SKU rules before a product is saved.
        public static List<string> Validate(ProductInput input, int? productId)
        {
            var errors = new List<string>();
            string sku = (input.Sku ?? string.Empty).Trim();
            string name = (input.Name ?? string.Empty).Trim();
            string description = (input.Description ?? string.Empty).Trim();

            if (sku.Length == 0 || sku.Length > 50) errors.Add("SKU is required and must be 50 characters or fewer.");
            if (name.Length == 0 || name.Length > 100) errors.Add("Name is required and must be 100 characters or fewer.");
            if (description.Length > 500) errors.Add("Description must be 500 characters or fewer.");
            if (input.UnitPrice <= 0 || input.UnitPrice > 99999999.99m) errors.Add("Unit price must be greater than 0 and within the supported range.");
            if (input.QuantityInStock < 0) errors.Add("Quantity in stock cannot be negative.");

            if (errors.Count != 0) return errors;

            using (var connection = new SqlConnection(ConnectionString))
            using (var command = new SqlCommand(
                "SELECT COUNT(*) FROM dbo.Categories WHERE CategoryId = @CategoryId AND (IsActive = 1 OR @CurrentCategoryId = CategoryId); " +
                "SELECT COUNT(*) FROM dbo.Products WHERE SKU = @SKU AND (@ProductId IS NULL OR ProductId <> @ProductId)",
                connection))
            {
                command.Parameters.Add("@CategoryId", SqlDbType.Int).Value = input.CategoryId;
                command.Parameters.Add("@CurrentCategoryId", SqlDbType.Int).Value = (object)productId ?? DBNull.Value;
                command.Parameters.Add("@SKU", SqlDbType.VarChar, 50).Value = sku;
                command.Parameters.Add("@ProductId", SqlDbType.Int).Value = (object)productId ?? DBNull.Value;
                connection.Open();
                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (!reader.Read() || Convert.ToInt32(reader.GetValue(0)) == 0)
                        errors.Add("Select an active category.");
                    if (reader.NextResult() && reader.Read() && Convert.ToInt32(reader.GetValue(0)) > 0)
                        errors.Add("A product with this SKU already exists.");
                }
            }

            return errors;
        }

        public static int Create(ProductInput input, int userId)
        {
            using (var connection = new SqlConnection(ConnectionString))
            {
                connection.Open();
                using (SqlTransaction transaction = connection.BeginTransaction(IsolationLevel.Serializable))
                {
                    // Recheck SKU uniqueness and allocate the key under the same transaction to avoid concurrent duplicates.
                    EnsureSkuAvailable(connection, transaction, input.Sku, null);
                    int productId = NextId(connection, transaction, "dbo.Products", "ProductId");
                    using (var command = new SqlCommand(
                        "INSERT INTO dbo.Products (ProductId, CategoryId, SKU, Name, Description, UnitPrice, QuantityInStock, IsActive, CreatedAt, UpdatedAt) " +
                        "VALUES (@ProductId, @CategoryId, @SKU, @Name, @Description, @UnitPrice, @Quantity, @IsActive, GETDATE(), GETDATE())",
                        connection, transaction))
                    {
                        AddProductParameters(command, input);
                        command.Parameters.Add("@ProductId", SqlDbType.Int).Value = productId;
                        command.ExecuteNonQuery();
                    }

                    transaction.Commit();
                    return productId;
                }
            }
        }

        public static void Update(int productId, ProductInput input, int userId)
        {
            using (var connection = new SqlConnection(ConnectionString))
            {
                connection.Open();
                using (SqlTransaction transaction = connection.BeginTransaction(IsolationLevel.Serializable))
                {
                    EnsureSkuAvailable(connection, transaction, input.Sku, productId);
                    using (var command = new SqlCommand(
                        "UPDATE dbo.Products SET CategoryId = @CategoryId, SKU = @SKU, Name = @Name, Description = @Description, " +
                        "UnitPrice = @UnitPrice, QuantityInStock = @Quantity, IsActive = @IsActive, UpdatedAt = GETDATE() " +
                        "WHERE ProductId = @ProductId", connection, transaction))
                    {
                        AddProductParameters(command, input);
                        command.Parameters.Add("@ProductId", SqlDbType.Int).Value = productId;
                        if (command.ExecuteNonQuery() == 0) throw new InvalidOperationException("Product was not found.");
                    }

                    transaction.Commit();
                }
            }
        }

        public static void SetActive(int productId, bool isActive)
        {
            using (var connection = new SqlConnection(ConnectionString))
            using (var command = new SqlCommand(
                "UPDATE dbo.Products SET IsActive = @IsActive, UpdatedAt = GETDATE() WHERE ProductId = @ProductId",
                connection))
            {
                command.Parameters.Add("@IsActive", SqlDbType.Bit).Value = isActive;
                command.Parameters.Add("@ProductId", SqlDbType.Int).Value = productId;
                connection.Open();
                if (command.ExecuteNonQuery() == 0) throw new InvalidOperationException("Product was not found.");
            }
        }

        private static DataTable ReadTable(string sql, Action<SqlCommand> addParameters)
        {
            using (var connection = new SqlConnection(ConnectionString))
            using (var command = new SqlCommand(sql, connection))
            {
                if (addParameters != null) addParameters(command);
                return ReadTable(command);
            }
        }

        private static DataTable ReadTable(SqlCommand command)
        {
            var table = new DataTable();
            using (var adapter = new SqlDataAdapter(command)) adapter.Fill(table);
            return table;
        }

        // These tables may use manually assigned keys; the transaction lock keeps concurrent allocations distinct.
        private static int NextId(SqlConnection connection, SqlTransaction transaction, string table, string column)
        {
            using (var command = new SqlCommand(
                "SELECT ISNULL(MAX(" + column + "), 0) + 1 FROM " + table + " WITH (UPDLOCK, HOLDLOCK)",
                connection, transaction))
            {
                return Convert.ToInt32(command.ExecuteScalar());
            }
        }

        private static void EnsureSkuAvailable(SqlConnection connection, SqlTransaction transaction, string sku, int? productId)
        {
            using (var command = new SqlCommand(
                "SELECT COUNT(*) FROM dbo.Products WITH (TABLOCKX, HOLDLOCK) " +
                "WHERE SKU = @SKU AND (@ProductId IS NULL OR ProductId <> @ProductId)",
                connection, transaction))
            {
                command.Parameters.Add("@SKU", SqlDbType.VarChar, 50).Value = (sku ?? string.Empty).Trim();
                command.Parameters.Add("@ProductId", SqlDbType.Int).Value = (object)productId ?? DBNull.Value;
                if (Convert.ToInt32(command.ExecuteScalar()) > 0)
                    throw new InvalidOperationException("A product with this SKU already exists.");
            }
        }

        private static void AddProductParameters(SqlCommand command, ProductInput input)
        {
            command.Parameters.Add("@CategoryId", SqlDbType.Int).Value = input.CategoryId;
            command.Parameters.Add("@SKU", SqlDbType.VarChar, 50).Value = (input.Sku ?? string.Empty).Trim();
            command.Parameters.Add("@Name", SqlDbType.VarChar, 100).Value = (input.Name ?? string.Empty).Trim();
            command.Parameters.Add("@Description", SqlDbType.VarChar, 500).Value =
                string.IsNullOrWhiteSpace(input.Description) ? (object)DBNull.Value : input.Description.Trim();
            command.Parameters.Add("@UnitPrice", SqlDbType.Decimal).Value = input.UnitPrice;
            command.Parameters["@UnitPrice"].Precision = 10;
            command.Parameters["@UnitPrice"].Scale = 2;
            command.Parameters.Add("@Quantity", SqlDbType.Int).Value = input.QuantityInStock;
            command.Parameters.Add("@IsActive", SqlDbType.Bit).Value = input.IsActive;
        }
    }

    public static class InventoryRepository
    {
        private static string ConnectionString
        {
            get { return ConfigurationManager.ConnectionStrings["POSInventory"].ConnectionString; }
        }

        public static DataTable GetInventory()
        {
            const string sql =
                "SELECT ProductId, Name, UnitPrice, QuantityInStock, " +
                "CASE WHEN QuantityInStock <= 0 THEN 'Out' WHEN QuantityInStock <= 5 THEN 'Low' ELSE 'In Stock' END AS Status " +
                "FROM dbo.Products WHERE IsActive = 1 ORDER BY Name";
            return ReadTable(sql, null);
        }

        public static DataTable GetRecentAdjustments(int productId, int count)
        {
            using (var connection = new SqlConnection(ConnectionString))
            using (var command = new SqlCommand(
                "SELECT TOP (@Count) m.AdjustedAt, m.QuantityChange, m.OldQuantity, m.NewQuantity, m.Reason, u.FullName AS AdjustedBy " +
                "FROM dbo.StockMovements m INNER JOIN dbo.Users u ON u.UserId = m.UserId " +
                "WHERE m.ProductId = @ProductId ORDER BY m.AdjustedAt DESC, m.StockMovementId DESC",
                connection))
            {
                command.Parameters.Add("@Count", SqlDbType.Int).Value = count;
                command.Parameters.Add("@ProductId", SqlDbType.Int).Value = productId;
                return ReadTable(command);
            }
        }

        public static int AdjustStock(int productId, int quantityChange, string reason, int userId)
        {
            if (quantityChange == 0) throw new ArgumentException("Quantity change cannot be zero.");
            if (string.IsNullOrWhiteSpace(reason) || reason.Trim().Length > 250)
                throw new ArgumentException("Enter a reason of 250 characters or fewer.");

            using (var connection = new SqlConnection(ConnectionString))
            {
                connection.Open();
                using (SqlTransaction transaction = connection.BeginTransaction(IsolationLevel.Serializable))
                {
                    // Lock the product while calculating its new quantity, then write the stock change and audit row atomically.
                    int oldQuantity;
                    using (var command = new SqlCommand(
                        "SELECT QuantityInStock FROM dbo.Products WITH (UPDLOCK, HOLDLOCK) WHERE ProductId = @ProductId",
                        connection, transaction))
                    {
                        command.Parameters.Add("@ProductId", SqlDbType.Int).Value = productId;
                        object value = command.ExecuteScalar();
                        if (value == null) throw new InvalidOperationException("Product was not found.");
                        oldQuantity = Convert.ToInt32(value);
                    }

                    long newQuantityLong = (long)oldQuantity + quantityChange;
                    if (newQuantityLong < 0) throw new InvalidOperationException("Stock cannot be reduced below zero.");
                    if (newQuantityLong > int.MaxValue) throw new InvalidOperationException("Stock quantity is too large.");
                    int newQuantity = (int)newQuantityLong;

                    using (var command = new SqlCommand(
                        "UPDATE dbo.Products SET QuantityInStock = @Quantity, UpdatedAt = GETDATE() WHERE ProductId = @ProductId",
                        connection, transaction))
                    {
                        command.Parameters.Add("@Quantity", SqlDbType.Int).Value = newQuantity;
                        command.Parameters.Add("@ProductId", SqlDbType.Int).Value = productId;
                        command.ExecuteNonQuery();
                    }

                    int movementId;
                    using (var command = new SqlCommand(
                        "SELECT ISNULL(MAX(StockMovementId), 0) + 1 FROM dbo.StockMovements WITH (UPDLOCK, HOLDLOCK)",
                        connection, transaction))
                    {
                        movementId = Convert.ToInt32(command.ExecuteScalar());
                    }

                    using (var command = new SqlCommand(
                        "INSERT INTO dbo.StockMovements (StockMovementId, ProductId, UserId, QuantityChange, OldQuantity, NewQuantity, Reason, AdjustedAt) " +
                        "VALUES (@MovementId, @ProductId, @UserId, @Change, @OldQuantity, @NewQuantity, @Reason, GETDATE())",
                        connection, transaction))
                    {
                        command.Parameters.Add("@MovementId", SqlDbType.Int).Value = movementId;
                        command.Parameters.Add("@ProductId", SqlDbType.Int).Value = productId;
                        command.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                        command.Parameters.Add("@Change", SqlDbType.Int).Value = quantityChange;
                        command.Parameters.Add("@OldQuantity", SqlDbType.Int).Value = oldQuantity;
                        command.Parameters.Add("@NewQuantity", SqlDbType.Int).Value = newQuantity;
                        command.Parameters.Add("@Reason", SqlDbType.VarChar, 250).Value = reason.Trim();
                        command.ExecuteNonQuery();
                    }

                    transaction.Commit();
                    return newQuantity;
                }
            }
        }

        private static DataTable ReadTable(string sql, Action<SqlCommand> addParameters)
        {
            using (var connection = new SqlConnection(ConnectionString))
            using (var command = new SqlCommand(sql, connection))
            {
                if (addParameters != null) addParameters(command);
                return ReadTable(command);
            }
        }

        private static DataTable ReadTable(SqlCommand command)
        {
            var table = new DataTable();
            using (var adapter = new SqlDataAdapter(command)) adapter.Fill(table);
            return table;
        }
    }
}
