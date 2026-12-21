using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace POSInventorySystem
{
    public partial class AdminSetup : Page
    {
        private string ConnectionString
        {
            get { return ConfigurationManager.ConnectionStrings["POSInventory"].ConnectionString; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Request.IsLocal)
            {
                pnlSetup.Visible = false;
                lblMessage.Text = "Initial administrator setup is available only from this computer.";
                return;
            }

            if (!IsUserTableEmpty())
            {
                Response.Redirect("~/Login.aspx");
            }
        }

        protected void btnCreateAdmin_Click(object sender, EventArgs e)
        {
            if (!Request.IsLocal)
            {
                pnlSetup.Visible = false;
                lblMessage.Text = "Initial administrator setup is available only from this computer.";
                return;
            }

            Page.Validate("Setup");
            if (!Page.IsValid)
            {
                return;
            }

            string username = txtUsername.Text.Trim();
            string password = txtPassword.Text;

            if (username.Length == 0 || username.Length > 50)
            {
                lblMessage.Text = "Enter a username of up to 50 characters.";
                return;
            }

            if (string.IsNullOrWhiteSpace(password) || password.Length < 8 || password.Length > 128)
            {
                lblMessage.Text = "Use a password between 8 and 128 characters.";
                return;
            }

            string fullName = username;
            string email = username + "@local.invalid";
            string passwordHash = PasswordHasher.HashPassword(password);

            using (var connection = new SqlConnection(ConnectionString))
            {
                connection.Open();
                using (SqlTransaction transaction = connection.BeginTransaction(IsolationLevel.Serializable))
                {
                    // Serialize the empty-table check and insert so concurrent setup requests cannot create multiple first admins.
                    using (var command = new SqlCommand(
                        "SELECT COUNT_BIG(*) FROM dbo.Users WITH (TABLOCKX, HOLDLOCK)", connection, transaction))
                    {
                        if (Convert.ToInt64(command.ExecuteScalar()) != 0)
                        {
                            transaction.Rollback();
                            Response.Redirect("~/Login.aspx");
                            return;
                        }
                    }

                    int userId;
                    using (var command = new SqlCommand(
                        "SELECT ISNULL(MAX(UserId), 0) + 1 FROM dbo.Users", connection, transaction))
                    {
                        userId = Convert.ToInt32(command.ExecuteScalar());
                    }

                    using (var command = new SqlCommand(
                        "INSERT INTO dbo.Users (UserId, FullName, Username, Email, Password, Role, IsActive, CreatedAt) " +
                        "VALUES (@UserId, @FullName, @Username, @Email, @Password, 'Admin', 1, GETDATE())",
                        connection, transaction))
                    {
                        command.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                        command.Parameters.Add("@FullName", SqlDbType.VarChar, 100).Value = fullName;
                        command.Parameters.Add("@Username", SqlDbType.VarChar, 50).Value = username;
                        command.Parameters.Add("@Email", SqlDbType.VarChar, 100).Value = email;
                        command.Parameters.Add("@Password", SqlDbType.VarChar, 256).Value = passwordHash;
                        command.ExecuteNonQuery();
                    }

                    transaction.Commit();
                }
            }

            Response.Redirect("~/Login.aspx?setup=complete");
        }

        private bool IsUserTableEmpty()
        {
            using (var connection = new SqlConnection(ConnectionString))
            using (var command = new SqlCommand("SELECT TOP (1) UserId FROM dbo.Users", connection))
            {
                connection.Open();
                return command.ExecuteScalar() == null;
            }
        }
    }
}
