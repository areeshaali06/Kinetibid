using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace AuctionMS
{
    public partial class MyAuctions : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null)
            {
                Response.Redirect("Login.aspx");
                return;
            }
            if (!IsPostBack)
                LoadMyAuctions();
        }

        void LoadMyAuctions()
        {
            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("sp_GetMyAuctions", conn);
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@seller_id", Session["UserID"]);
                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);
                gvMyAuctions.DataSource = dt;
                gvMyAuctions.DataBind();
            }
        }

        protected void gvMyAuctions_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "DeleteAuction")
            {
                string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    SqlCommand cmd = new SqlCommand("sp_DeleteAuction", conn);
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@auction_id", e.CommandArgument);
                    cmd.Parameters.AddWithValue("@user_id", Session["UserID"]);
                    conn.Open();
                    try
                    {
                        cmd.ExecuteNonQuery();
                        lblMsg.Text = "Auction deleted.";
                    }
                    catch (SqlException ex)
                    {
                        lblMsg.Text = ex.Message;
                    }
                }
                LoadMyAuctions();
            }
        }

        protected void gvMyAuctions_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow)
            {
                DataRowView row = (DataRowView)e.Row.DataItem;
                string status = row["status"].ToString();
                Label lblStatus = (Label)e.Row.FindControl("lblStatus");
                if (lblStatus != null)
                {
                    switch (status)
                    {
                        case "Pending Approval":
                            lblStatus.Text = "<span class='badge-pending'>⏳ Pending Approval</span>";
                            e.Row.Attributes["data-pending"] = "true";
                            break;
                        case "Active":
                            lblStatus.Text = "<span class='badge-active'>Active</span>";
                            break;
                        case "Closed":
                            lblStatus.Text = "<span class='badge-closed'>Closed</span>";
                            break;
                        default:
                            lblStatus.Text = "<span class='badge-closed'>" + status + "</span>";
                            break;
                    }
                }
            }
        }
    }
}