using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace AuctionMS
{
    public partial class AdminDashboard : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null || Session["UserRole"] == null
                || Session["UserRole"].ToString() != "admin")
            {
                Response.Redirect("Login.aspx");
            }

            lblAdminName.Text = Session["UserName"] != null ? Session["UserName"].ToString() : "";

            if (!IsPostBack)
            {
                LoadAdminRequests();
                LoadPending();
                LoadAllAuctions();
            }
        }

        public string GetStatusBadge(string status, string isApproved)
        {
            if (isApproved == "0" || isApproved == "False")
                return "<span class='badge-pending'>Pending</span>";
            if (status == "Active")
                return "<span class='badge-active'>Active</span>";
            if (status == "Closed")
                return "<span class='badge-closed'>Closed</span>";
            return "<span class='badge-closed'>" + status + "</span>";
        }

        void LoadAdminRequests()
        {
            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("sp_GetPendingAdminRequests", conn);
                cmd.CommandType = CommandType.StoredProcedure;
                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                lblAdminReqCount.Text = dt.Rows.Count.ToString();
                rptAdminRequests.DataSource = dt;
                rptAdminRequests.DataBind();
                pnlNoAdminReqs.Visible = (dt.Rows.Count == 0);
            }
        }

        void LoadPending()
        {
            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("sp_GetPendingAuctions", conn);
                cmd.CommandType = CommandType.StoredProcedure;
                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                lblPendingCount.Text = dt.Rows.Count.ToString();
                rptPending.DataSource = dt;
                rptPending.DataBind();
                pnlEmpty.Visible = (dt.Rows.Count == 0);
            }
        }

        void LoadAllAuctions()
        {
            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand(
                    "SELECT auction_id, title, category, seller_name, current_price, end_time, status, is_approved " +
                    "FROM vw_AuctionDetails WHERE is_deleted = 0 ORDER BY end_time DESC", conn);
                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);
                gvAllAuctions.DataSource = dt;
                gvAllAuctions.DataBind();
            }
        }
        protected void rptAdminRequests_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int requestId = Convert.ToInt32(e.CommandArgument);
            bool approve = (e.CommandName == "ApproveAdmin");

            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("sp_ReviewAdminRequest", conn);
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@request_id", requestId);
                cmd.Parameters.AddWithValue("@admin_id", Session["UserID"]);
                cmd.Parameters.AddWithValue("@approve", approve ? 1 : 0);
                conn.Open();
                try
                {
                    cmd.ExecuteNonQuery();
                    ShowAdminReqMsg(approve
                        ? "Admin role granted. User can now log in as admin."
                        : "Request rejected.", approve);
                }
                catch (SqlException ex)
                {
                    ShowAdminReqMsg(ex.Message, false);
                }
            }

            LoadAdminRequests();
        }

        protected void rptPending_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int auctionID = Convert.ToInt32(e.CommandArgument);
            bool approve = (e.CommandName == "Approve");

            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("sp_ReviewAuction", conn);
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@auction_id", auctionID);
                cmd.Parameters.AddWithValue("@admin_id", Session["UserID"]);
                cmd.Parameters.AddWithValue("@approve", approve ? 1 : 0);
                conn.Open();
                try
                {
                    cmd.ExecuteNonQuery();
                    ShowMsg(approve ? "Auction approved and is now live." : "Auction rejected and removed.", approve);
                }
                catch (SqlException ex)
                {
                    ShowMsg(ex.Message, false);
                }
            }

            LoadPending();
            LoadAllAuctions();
        }

        void ShowMsg(string text, bool success)
        {
            lblMsg.Text = text;
            lblMsg.CssClass = "msg " + (success ? "ok" : "err");
            lblMsg.Visible = true;
        }

        void ShowAdminReqMsg(string text, bool success)
        {
            lblAdminReqMsg.Text = text;
            lblAdminReqMsg.CssClass = "msg " + (success ? "ok" : "err");
            lblAdminReqMsg.Visible = true;
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Response.Redirect("Login.aspx");
        }
    }
}