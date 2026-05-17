<%@ WebHandler Language="C#" Class="AuctionMS.AuctionImage" %>

using System;
using System.Data.SqlClient;
using System.Configuration;
using System.Web;

namespace AuctionMS
{
    public class AuctionImage : IHttpHandler
    {
        public void ProcessRequest(HttpContext context)
        {
            string idStr = context.Request.QueryString["id"];
            if (string.IsNullOrEmpty(idStr))
            {
                context.Response.StatusCode = 400;
                return;
            }

            string connStr = ConfigurationManager.ConnectionStrings["AuctionDB"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand(
                    "SELECT i.image_data, i.image_type FROM Items i " +
                    "JOIN Auctions a ON i.item_id = a.item_id " +
                    "WHERE a.auction_id = @id", conn);
                cmd.Parameters.AddWithValue("@id", idStr);
                conn.Open();
                SqlDataReader reader = cmd.ExecuteReader();

                if (reader.Read() && !reader.IsDBNull(0))
                {
                    byte[] data = (byte[])reader["image_data"];
                    string mime = reader["image_type"] != DBNull.Value
                        ? reader["image_type"].ToString()
                        : "image/jpeg";
                    context.Response.ContentType = mime;
                    context.Response.BinaryWrite(data);
                }
                else
                {
                    context.Response.StatusCode = 404;
                }
            }
        }

        public bool IsReusable { get { return false; } }
    }
}