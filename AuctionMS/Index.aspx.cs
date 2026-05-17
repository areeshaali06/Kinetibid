using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;

namespace AuctionMS
{
    public partial class Index : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
                LoadAuctions();
        }

        void LoadAuctions()
        {
            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand(
                    "SELECT auction_id, title, category, seller_name, current_price, end_time, image_data " +
                    "FROM vw_AuctionDetails " +
                    "WHERE is_deleted = 0 AND is_approved = 1 AND end_time > GETDATE() " +
                    "ORDER BY end_time ASC", conn);
                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                lblActiveCount.Text = dt.Rows.Count.ToString();
                rptAuctions.DataSource = dt;
                rptAuctions.DataBind();
                pnlEmpty.Visible = (dt.Rows.Count == 0);
            }
        }
    }
}