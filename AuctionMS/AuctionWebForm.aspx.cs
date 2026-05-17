using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;

namespace AuctionMS
{
    public partial class AuctionWebForm : Page
    {
        int auctionID;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null) Response.Redirect("Login.aspx");
            if (!int.TryParse(Request.QueryString["id"], out auctionID))
                Response.Redirect("Dashboard.aspx");
            LoadAuction();
            LoadBids();
        }

        void LoadAuction()
        {
            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("sp_GetAuctionDetail", conn);
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@auction_id", auctionID);
                conn.Open();
                SqlDataReader r = cmd.ExecuteReader();
                if (r.Read())
                {
                    lblTitle.Text = r["title"].ToString();
                    lblDesc.Text = r["description"].ToString();
                    lblCategory.Text = r["category"].ToString();
                    lblSeller.Text = r["seller_name"].ToString();
                    lblCurrentPrice.Text = r["current_price"].ToString();
                    lblStatus.Text = r["status"].ToString();
                    lblEndTime.Text = Convert.ToDateTime(r["end_time"]).ToString("yyyy-MM-dd HH:mm:ss");
                    hidEndTime.Value = Convert.ToDateTime(r["end_time"]).ToString("o");

                    decimal minNext = Convert.ToDecimal(r["current_price"]) + Convert.ToDecimal(r["min_increment"]);
                    lblMinBid.Text = minNext.ToString("F2");

                    if (r["image_data"] != DBNull.Value && r["image_data"] != null)
                    {
                        byte[] imgBytes = (byte[])r["image_data"];
                        if (imgBytes.Length > 0)
                        {
                            imgAuction.ImageUrl = "AuctionImage.ashx?id=" + auctionID;
                            pnlImage.Visible = true;
                        }
                    }

                    bool isActive = r["status"].ToString() == "Active";
                    int sellerID = Convert.ToInt32(r["seller_id"]);
                    int uid = Convert.ToInt32(Session["UserID"]);
                    bool isOwner = sellerID == uid;

                    string winnerName = r["winner_name"] != DBNull.Value ? r["winner_name"].ToString() : "No bids placed";
                    string winningBid = r["winning_bid"] != DBNull.Value ? r["winning_bid"].ToString() : "0";

                    r.Close();

                    if (!isActive)
                    {
                        pnlWinner.Visible = true;
                        pnlBid.Visible = false;
                        lblWinner.Text = winnerName;
                        lblWinningBid.Text = winningBid;
                    }
                    else if (isOwner)
                    {
                        pnlBid.Visible = false;
                        pnlWinner.Visible = true;
                        lblWinner.Text = "You are the host of this auction.";
                        lblWinningBid.Text = "—";
                    }
                }
            }
        }

        void LoadBids()
        {
            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("sp_GetBidHistory", conn);
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@auction_id", auctionID);
                conn.Open();
                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);
                gvBids.DataSource = dt;
                gvBids.DataBind();
            }
        }

        protected void btnBid_Click(object sender, EventArgs e)
        {
            if (!int.TryParse(Request.QueryString["id"], out auctionID)) return;
            decimal bidAmount;
            if (!decimal.TryParse(txtBid.Text, out bidAmount))
            { lblMessage.Text = "Enter a valid number."; return; }

            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("PlaceBid", conn);
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@auction_id", auctionID);
                cmd.Parameters.AddWithValue("@user_id", Session["UserID"]);
                cmd.Parameters.AddWithValue("@bid_amount", bidAmount);
                conn.Open();
                try
                {
                    cmd.ExecuteNonQuery();
                    lblMessage.Text = "Bid placed successfully!";
                    lblMessage.ForeColor = System.Drawing.Color.Green;
                    LoadAuction();
                    LoadBids();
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