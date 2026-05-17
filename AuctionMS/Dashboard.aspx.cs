using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;

namespace AuctionMS
{
    public partial class Dashboard : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null)
            {
                Response.Redirect("Login.aspx");
                return;
            }

            lblUserName.Text = Session["UserName"] != null ? Session["UserName"].ToString() : "";

            if (Session["UserRole"] != null && Session["UserRole"].ToString() == "user")
            {
                pnlRequestAdmin.Visible = true;
                CheckAdminRequestStatus();
            }

            if (!IsPostBack)
            {
                LoadAuctions();
            }
        }

        void CheckAdminRequestStatus()
        {
            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand(
                    "SELECT TOP 1 status, request_count FROM AdminRequests " +
                    "WHERE user_id = @uid ORDER BY updated_at DESC", conn);
                cmd.Parameters.AddWithValue("@uid", Session["UserID"]);
                conn.Open();
                SqlDataReader reader = cmd.ExecuteReader();
                if (reader.Read())
                {
                    string status = reader["status"].ToString();
                    int count = Convert.ToInt32(reader["request_count"]);
                    int remaining = 3 - count;

                    if (status == "pending")
                    {
                        btnRequestAdmin.Text = "Admin Request Pending... (" + remaining + " requests left)";
                        btnRequestAdmin.Enabled = (remaining > 0);
                        lblAdminReqMsg.Text = "⏳ Your request is under review.";
                    }
                    else if (status == "approved")
                    {
                        pnlRequestAdmin.Visible = false;
                        lblAdminReqMsg.Text = "✅ Admin role approved! Please log out and back in.";
                    }
                    else if (status == "rejected")
                    {
                        lblAdminReqMsg.Text = remaining > 0
                            ? "❌ Previous request rejected. You can request again (" + remaining + " left)."
                            : "❌ Request rejected. You have used all 3 requests.";
                        btnRequestAdmin.Enabled = (remaining > 0);
                    }
                }
            }
        }

        protected void btnRequestAdmin_Click(object sender, EventArgs e)
        {
            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("sp_RequestAdminRole", conn);
                cmd.CommandType = System.Data.CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@user_id", Session["UserID"]);
                conn.Open();
                try
                {
                    cmd.ExecuteNonQuery();
                    lblAdminReqMsg.Text = "✅ Request sent and moved to top of admin queue.";
                    btnRequestAdmin.Text = "Re-send Request";
                }
                catch (SqlException ex)
                {
                    lblAdminReqMsg.Text = "⚠ " + ex.Message;
                }
            }
            CheckAdminRequestStatus();
        }
        void LoadAuctions()
        {
            string cat = ddlCategory.SelectedValue;
            string status = ddlStatus.SelectedValue;
            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("sp_GetDashboard", conn);
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@category", string.IsNullOrEmpty(cat) ? (object)DBNull.Value : cat);
                cmd.Parameters.AddWithValue("@status", string.IsNullOrEmpty(status) ? (object)DBNull.Value : status);
                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);
                gvAuctions.DataSource = dt;
                gvAuctions.DataBind();
            }
        }

        protected void ddlCategory_Changed(object sender, EventArgs e) { LoadAuctions(); }
        protected void ddlStatus_Changed(object sender, EventArgs e) { LoadAuctions(); }

        protected void btnCreate_Click(object sender, EventArgs e)
        {

            decimal startPrice, minIncrement;
            DateTime endTime;

            if (string.IsNullOrWhiteSpace(txtTitle.Text))
            {
                lblMessage.Text = "Please enter a title.";
                return;
            }

            if (!decimal.TryParse(txtStartPrice.Text.Trim(), out startPrice))
            {
                lblMessage.Text = "Starting price must be a valid number (e.g. 100.00).";
                return;
            }

            if (!decimal.TryParse(txtMinIncrement.Text.Trim(), out minIncrement))
            {
                lblMessage.Text = "Min bid increment must be a valid number (e.g. 5.00).";
                return;
            }

            if (!DateTime.TryParse(txtEndTime.Text.Trim(), out endTime))
            {
                lblMessage.Text = "Please select a valid end date and time.";
                return;
            }

            if (endTime <= DateTime.Now)
            {
                lblMessage.Text = "End time must be in the future.";
                return;
            }

            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("sp_CreateAuction", conn);
                cmd.CommandType = System.Data.CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@title", txtTitle.Text.Trim());
                cmd.Parameters.AddWithValue("@description", txtDesc.Text.Trim());
                cmd.Parameters.AddWithValue("@starting_price", startPrice);
                cmd.Parameters.AddWithValue("@seller_id", Session["UserID"]);
                cmd.Parameters.AddWithValue("@category", ddlItemCategory.SelectedValue);
                cmd.Parameters.AddWithValue("@end_time", endTime);
                cmd.Parameters.AddWithValue("@min_increment", minIncrement);

                if (fuImage.HasFile)
                {
                    cmd.Parameters.Add("@image_data", SqlDbType.VarBinary).Value = fuImage.FileBytes;
                    cmd.Parameters.Add("@image_type", SqlDbType.VarChar, 50).Value = fuImage.PostedFile.ContentType;
                }
                else
                {
                    cmd.Parameters.Add("@image_data", SqlDbType.VarBinary).Value = DBNull.Value;
                    cmd.Parameters.Add("@image_type", SqlDbType.VarChar, 50).Value = DBNull.Value;
                }

                conn.Open();
                try
                {
                    cmd.ExecuteNonQuery();
                    lblMessage.Text = "Auction submitted for admin approval.";
                    lblMessage.ForeColor = System.Drawing.Color.Green;
                    txtTitle.Text = "";
                    txtDesc.Text = "";
                    txtStartPrice.Text = "";
                    txtMinIncrement.Text = "";
                    txtEndTime.Text = "";
                }
                catch (SqlException ex)
                {
                    lblMessage.Text = ex.Message;
                    lblMessage.ForeColor = System.Drawing.Color.Red;
                }
            }
        }
        void ShowMsg(string msg, bool success)
        {
            lblMessage.Text = msg;
            lblMessage.ForeColor = success ? System.Drawing.Color.Green : System.Drawing.Color.Red;
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Response.Redirect("Login.aspx");
        }
    }
}