using System;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Security.Cryptography;
using System.Text;

namespace AuctionMS
{
    public partial class Register : Page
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

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand(
                    "INSERT INTO Users (name, email, password, phone) VALUES (@Name, @Email, @Pass, @Phone)", conn);
                cmd.Parameters.AddWithValue("@Name", txtName.Text.Trim());
                cmd.Parameters.AddWithValue("@Email", txtEmail.Text.Trim());
                cmd.Parameters.AddWithValue("@Pass", HashPassword(txtPass.Text.Trim()));
                cmd.Parameters.AddWithValue("@Phone", txtPhone.Text.Trim());
                conn.Open();
                try
                {
                    cmd.ExecuteNonQuery();
                    Response.Redirect("Login.aspx");
                }
                catch (SqlException ex)
                {
                    // BUG FIX 9: only treat duplicate key errors as "already registered"
                    if (ex.Number == 2627 || ex.Number == 2601)
                        lblMessage.Text = "Email already registered. Try logging in.";
                    else
                        lblMessage.Text = "Registration failed. Please try again.";
                }
            }
        }
    }
}