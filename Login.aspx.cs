using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace POSInventorySystem
{
    public partial class Login : Page
    {
        private string ConnectionString
        {
            get { return ConfigurationManager.ConnectionStrings["POSInventory"].ConnectionString; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                lnkInitialSetup.Visible = IsUserTableEmpty();
                if (Request.QueryString["setup"] == "complete")
                {
                    lblMessage.ForeColor = System.Drawing.Color.ForestGreen;
                    lblMessage.Text = "Administrator created. Sign in with the account you just set up.";
                }
            }
        }

        // Authenticate active users against their stored password hash, then establish their session identity and role.
        protected void btnLogin_Click(object sender, EventArgs e)
        {
            Page.Validate();
            if (!Page.IsValid)
            {
                return;
            }

            string username = txtUsername.Text.Trim();
            if (username.Length == 0 || string.IsNullOrEmpty(txtPassword.Text))
            {
                lblMessage.Text = "Enter your username and password.";
                return;
            }

            int userId = 0;
            string role = null;
            bool authenticated = false;

            using (var connection = new SqlConnection(ConnectionString))
            using (var command = new SqlCommand(
                "SELECT UserId, Role, Password FROM dbo.Users WHERE Username = @Username AND IsActive = 1",
                connection))
            {
                command.Parameters.Add("@Username", SqlDbType.VarChar, 50).Value = username;
                connection.Open();

                using (SqlDataReader reader = command.ExecuteReader())
                {
                    if (reader.Read() && PasswordHasher.VerifyPassword(txtPassword.Text, Convert.ToString(reader["Password"])))
                    {
                        userId = reader.GetInt32(reader.GetOrdinal("UserId"));
                        role = reader.GetString(reader.GetOrdinal("Role"));
                        authenticated = true;
                    }
                }
            }

            if (!authenticated)
            {
                lblMessage.Text = "Username or password is incorrect.";
                return;
            }

            Session.Clear();
            Session["UserId"] = userId;
            Session["Role"] = role;
            Response.Redirect("~/Dashboard.aspx");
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
