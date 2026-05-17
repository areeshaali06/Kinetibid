<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="MyAuctions.aspx.cs" Inherits="AuctionMS.MyAuctions" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>My Auctions - AuctionMS</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;700;800&family=Playfair+Display:wght@700&display=swap" rel="stylesheet" />
    <style>
        * { box-sizing: border-box; }
        body {
            margin: 0;
            font-family: "Inter","Segoe UI",sans-serif;
            color: #0f172a;
            background:
                radial-gradient(circle at top left, rgba(245,158,11,0.18), transparent 24%),
                linear-gradient(180deg, #eef2ff 0%, #f8fafc 100%);
            min-height: 100vh;
        }
        .topbar {
            position: sticky; top: 0; z-index: 100;
            display: flex; align-items: center; justify-content: space-between;
            gap: 1rem; padding: 1rem 1.4rem;
            background: rgba(8,17,32,0.94); color: #fff;
            backdrop-filter: blur(18px);
            box-shadow: 0 12px 30px rgba(2,6,23,0.2);
        }
        .brand {
            display: flex; align-items: center; gap: 0.75rem;
            font-family: "Playfair Display",serif; font-size: 1.2rem; font-weight: 700;
            color: #fff; text-decoration: none;
        }
        .brand-mark {
            width: 40px; height: 40px; border-radius: 14px;
            display: grid; place-items: center;
            background: linear-gradient(135deg,#f59e0b,#fb7185); color: #fff; font-weight: 800;
        }
        .page { width: min(1240px,100%); margin: 0 auto; padding: 1.5rem; }
        .page-header {
            display: flex; justify-content: space-between; align-items: center;
            margin-bottom: 1.5rem; flex-wrap: wrap; gap: 1rem;
        }
        .page-header h4 { margin: 0; font-family: "Playfair Display",serif; font-size: 1.8rem; }
        .btn-back {
            display: inline-flex; align-items: center;
            padding: 0.65rem 1.1rem; border-radius: 999px;
            background: rgba(15,23,42,0.08); color: #0f172a;
            font-weight: 700; text-decoration: none; font-size: 0.9rem;
            border: 1px solid rgba(148,163,184,0.25);
        }
        .panel {
            background: rgba(255,255,255,0.95);
            border: 1px solid rgba(148,163,184,0.2);
            border-radius: 28px;
            box-shadow: 0 18px 40px rgba(15,23,42,0.08);
            overflow: hidden;
        }
        .styled-grid { width: 100%; border-collapse: collapse; }
        .styled-grid th {
            background: #0f172a; color: #fff;
            padding: 0.85rem 1rem; text-align: left;
            font-weight: 700; font-size: 0.88rem;
        }
        .styled-grid td { padding: 0.85rem 1rem; border-bottom: 1px solid rgba(148,163,184,0.15); font-size: 0.93rem; }
        .styled-grid tr:last-child td { border-bottom: 0; }
        .styled-grid tr:hover td { background: rgba(245,158,11,0.05); }
        .styled-grid a { color: #f59e0b; font-weight: 700; }
        .badge-pending { padding:0.3rem 0.7rem; border-radius:999px; background:#fff7ed; color:#c2410c; font-size:0.8rem; font-weight:700; display:inline-block; }
.badge-active  { padding:0.3rem 0.7rem; border-radius:999px; background:#dcfce7; color:#166534; font-size:0.8rem; font-weight:700; display:inline-block; }
.badge-closed  { padding:0.3rem 0.7rem; border-radius:999px; background:#f1f5f9; color:#64748b; font-size:0.8rem; font-weight:700; display:inline-block; }
.pending-notice {
    padding: 0.85rem 1.1rem; border-radius: 16px; margin-bottom: 1.25rem;
    background: #fff7ed; border: 1px solid rgba(245,158,11,0.25);
    color: #92400e; font-weight: 600; font-size: 0.92rem; display: none;
}
.pending-notice.show { display: block; }
        .btn-del {
            border: 0; border-radius: 999px;
            padding: 0.45rem 0.85rem;
            background: linear-gradient(135deg,#ef4444,#b91c1c);
            color: #fff; font: inherit; font-size: 0.82rem; font-weight: 700; cursor: pointer;
        }
        .msg { display: block; font-weight: 700; margin-bottom: 1rem; }
    </style>
</head>
<body>
<nav class="topbar">
    <a class="brand" href="Dashboard.aspx">
        <span class="brand-mark">A</span>
        AuctionMS
    </a>
</nav>

<div class="page">
    <div class="page-header">
        <h4>My Auctions</h4>
        <a href="Dashboard.aspx" class="btn-back">← Back to Dashboard</a>
    </div>

    <div class="pending-notice" id="pendingNotice">
        ⏳ You have auctions awaiting admin approval. This page auto-refreshes every 10 seconds.
    </div>

    <form id="form1" runat="server">
        <asp:Label ID="lblMsg" runat="server" CssClass="msg" />
        <div class="panel">
            <div style="overflow-x:auto;">
                <asp:GridView ID="gvMyAuctions" runat="server"
                    AutoGenerateColumns="false"
                    CssClass="styled-grid"
                    GridLines="None"
                    OnRowCommand="gvMyAuctions_RowCommand"
                    OnRowDataBound="gvMyAuctions_RowDataBound">
                    <Columns>
                        <asp:BoundField DataField="title"        HeaderText="Item" />
                        <asp:BoundField DataField="category"     HeaderText="Category" />
                        <asp:BoundField DataField="current_price" HeaderText="Price (Rs)" DataFormatString="{0:F2}" />
                        <asp:BoundField DataField="total_bids"   HeaderText="Bids" />
                        <asp:TemplateField HeaderText="Status">
                            <ItemTemplate>
                                <asp:Label ID="lblStatus" runat="server" ></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:BoundField DataField="winner_name"  HeaderText="Current Winner" NullDisplayText="No bids yet" />
                        <asp:BoundField DataField="end_time"     HeaderText="Ends At" DataFormatString="{0:yyyy-MM-dd HH:mm}" />
                        <asp:HyperLinkField HeaderText="View" Text="Open"
                            DataNavigateUrlFields="auction_id"
                            DataNavigateUrlFormatString="AuctionWebForm.aspx?id={0}" />
                        <asp:TemplateField HeaderText="Delete">
                            <ItemTemplate>
                                <asp:Button runat="server" Text="Delete"
                                    CommandName="DeleteAuction"
                                    CommandArgument='<%# Eval("auction_id") %>'
                                    CssClass="btn-del"
                                    OnClientClick="return confirm('Delete this auction?');" />
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </form>
</div>

<script>
    var hasPending = document.querySelector('[data-pending="true"]') !== null;
    if (hasPending) {
        document.getElementById('pendingNotice').className = 'pending-notice show';
        setTimeout(function () { location.reload(); }, 10000);
    }
</script>
</body>
</html>