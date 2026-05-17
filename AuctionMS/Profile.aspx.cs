using System;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Security.Cryptography;
using System.Text;

namespace AuctionMS
{
    public partial class Profile : Page
    {
        string Hash(string s)
        {
            using (SHA256 sha = SHA256.Create())
            {
                byte[] b = sha.ComputeHash(Encoding.UTF8.GetBytes(s));
                StringBuilder sb = new StringBuilder();
                foreach (byte x in b) sb.Append(x.ToString("x2"));
                return sb.ToString();
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null) Response.Redirect("Login.aspx");
            if (!IsPostBack) LoadProfile();
        }

        void LoadProfile()
        {
            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand(
                    "SELECT name, email, phone FROM Users WHERE user_id=@ID", conn);
                cmd.Parameters.AddWithValue("@ID", Session["UserID"]);
                conn.Open();
                SqlDataReader r = cmd.ExecuteReader();
                if (r.Read())
                {
                    txtName.Text = r["name"].ToString();
                    txtEmail.Text = r["email"].ToString();
                    txtPhone.Text = r["phone"].ToString();
                }
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                conn.Open();
                string newPass = null;
                if (!string.IsNullOrEmpty(txtCurrentPass.Text))
                {
                    // BUG FIX 10: also require new password to not be blank
                    if (string.IsNullOrEmpty(txtNewPass.Text))
                    { lblMessage.Text = "New password cannot be empty."; lblMessage.ForeColor = System.Drawing.Color.Red; return; }

                    SqlCommand chk = new SqlCommand(
                        "SELECT COUNT(*) FROM Users WHERE user_id=@ID AND password=@P", conn);
                    chk.Parameters.AddWithValue("@ID", Session["UserID"]);
                    chk.Parameters.AddWithValue("@P", Hash(txtCurrentPass.Text));
                    if ((int)chk.ExecuteScalar() == 0)
                    { lblMessage.Text = "Current password incorrect."; lblMessage.ForeColor = System.Drawing.Color.Red; return; }
                    newPass = Hash(txtNewPass.Text);
                }

                SqlCommand cmd = new SqlCommand("sp_UpdateProfile", conn);
                cmd.CommandType = System.Data.CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@user_id", Session["UserID"]);
                cmd.Parameters.AddWithValue("@name", txtName.Text.Trim());
                cmd.Parameters.AddWithValue("@email", txtEmail.Text.Trim());
                cmd.Parameters.AddWithValue("@phone", txtPhone.Text.Trim());
                cmd.Parameters.AddWithValue("@newpassword", (object)newPass ?? DBNull.Value);
                cmd.ExecuteNonQuery();
                Session["UserName"] = txtName.Text.Trim();
                lblMessage.Text = "Profile updated!";
                lblMessage.ForeColor = System.Drawing.Color.Green;
            }
        }

        protected void btnDelete_Click(object sender, EventArgs e)
        {
            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("sp_DeleteUser", conn);
                cmd.CommandType = System.Data.CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@user_id", Session["UserID"]);
                conn.Open();
                try
                {
                    cmd.ExecuteNonQuery();
                    Session.Clear();
                    Response.Redirect("Login.aspx");
                }
                catch (SqlException ex)
                {
                    lblMessage.Text = ex.Message;
                    lblMessage.ForeColor = System.Drawing.Color.Red;
                }
            }
        }
    }
}