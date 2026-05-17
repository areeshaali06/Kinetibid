using System;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Security.Cryptography;
using System.Text;

namespace AuctionMS
{
    public partial class Login : Page
    {
        protected void Page_Load(object sender, EventArgs e) { }

        string HashPassword(string password)
        {
            using (SHA256 sha = SHA256.Create())
            {
                byte[] bytes = sha.ComputeHash(Encoding.UTF8.GetBytes(password));
                StringBuilder sb = new StringBuilder();
                foreach (byte b in bytes) sb.Append(b.ToString("x2"));
                return sb.ToString();
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            string selectedRole = hdnRole.Value; // "user" or "admin"
            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;

            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand(
                    "SELECT user_id, name, role FROM Users WHERE email=@Email AND password=@Pass AND is_active=1", conn);
                cmd.Parameters.AddWithValue("@Email", txtEmail.Text.Trim());
                cmd.Parameters.AddWithValue("@Pass", HashPassword(txtPass.Text.Trim()));
                conn.Open();
                SqlDataReader reader = cmd.ExecuteReader();

                if (reader.Read())
                {
                    string dbRole = reader["role"].ToString(); // "user" or "admin"

                    // If user picked Admin toggle but account is not admin
                    if (selectedRole == "admin" && dbRole != "admin")
                    {
                        lblMessage.Text = "This account does not have admin privileges.";
                        return;
                    }

                    // If user picked User toggle but account is admin — still allow, send to admin dashboard
                    Session["UserID"] = reader["user_id"].ToString();
                    Session["UserName"] = reader["name"].ToString();
                    Session["UserRole"] = dbRole;

                    if (dbRole == "admin")
                        Response.Redirect("AdminDashboard.aspx");
                    else
                        Response.Redirect("Dashboard.aspx");
                }
                else
                {
                    lblMessage.Text = "Invalid email or password.";
                }
            }
        }
    }
}