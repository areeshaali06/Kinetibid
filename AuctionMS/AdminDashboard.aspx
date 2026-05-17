<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="AdminDashboard.aspx.cs" Inherits="AuctionMS.AdminDashboard" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Admin Dashboard - AuctionMS</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;700;800&family=Playfair+Display:wght@700&display=swap" rel="stylesheet" />
    <style>
        * { box-sizing: border-box; }
        body {
            margin: 0; font-family: "Inter","Segoe UI",sans-serif; color: #0f172a;
            background: radial-gradient(circle at top left, rgba(245,158,11,0.18), transparent 24%),
                        linear-gradient(180deg, #eef2ff 0%, #f8fafc 100%);
            min-height: 100vh;
        }
        .topbar {
            position: sticky; top: 0; z-index: 100;
            display: flex; align-items: center; justify-content: space-between;
            gap: 1rem; padding: 1rem 1.4rem;
            background: rgba(8,17,32,0.96); color: #fff;
            backdrop-filter: blur(18px); box-shadow: 0 12px 30px rgba(2,6,23,0.2);
        }
        .brand {
            display: flex; align-items: center; gap: 0.75rem;
            font-family: "Playfair Display",serif; font-size: 1.2rem; font-weight: 700; color: #fff; text-decoration: none;
        }
        .brand-mark {
            width: 40px; height: 40px; border-radius: 14px; display: grid; place-items: center;
            background: linear-gradient(135deg,#f59e0b,#fb7185); color: #fff; font-weight: 800;
        }
        .admin-badge {
            padding: 0.35rem 0.85rem; border-radius: 999px;
            background: linear-gradient(135deg,#f59e0b,#fb7185);
            color: #fff; font-weight: 800; font-size: 0.8rem;
        }
        .btn-nav {
            border: 0; border-radius: 999px; padding: 0.65rem 1rem;
            font: inherit; font-size: 0.88rem; font-weight: 700;
            cursor: pointer; text-decoration: none; display: inline-flex; align-items: center;
        }
        .btn-ghost { background: rgba(255,255,255,0.08); color: #fff; border: 1px solid rgba(255,255,255,0.1); }
        .btn-danger-nav { background: linear-gradient(135deg,#ef4444,#fb7185); color: #fff; }
        .page { width: min(1240px,100%); margin: 0 auto; padding: 1.5rem; }
        .welcome-bar {
            margin-bottom: 1.5rem; padding: 1.25rem 1.5rem; border-radius: 24px;
            background: linear-gradient(135deg, rgba(8,17,32,0.88), rgba(30,58,95,0.85));
            color: #fff; display: flex; align-items: center; justify-content: space-between;
            flex-wrap: wrap; gap: 1rem; box-shadow: 0 18px 40px rgba(15,23,42,0.15);
        }
        .welcome-bar h4 { margin: 0; font-family: "Playfair Display",serif; font-size: 1.5rem; }
        .welcome-bar span { font-size: 0.9rem; color: rgba(226,232,240,0.8); }
        .panel {
            background: rgba(255,255,255,0.95); border: 1px solid rgba(148,163,184,0.2);
            border-radius: 28px; box-shadow: 0 18px 40px rgba(15,23,42,0.08);
            overflow: hidden; margin-bottom: 1.5rem;
        }
        .panel-head {
            padding: 1rem 1.25rem; border-bottom: 1px solid rgba(148,163,184,0.18);
            display: flex; justify-content: space-between; align-items: center;
            gap: 1rem; flex-wrap: wrap; background: rgba(248,250,252,0.96);
        }
        .panel-head h5 { margin: 0; font-family: "Playfair Display",serif; font-size: 1.1rem; }
        .refresh-hint { font-size: 0.85rem; color: #94a3b8; }
        .panel-body { padding: 1.25rem; }
        /* Pending cards */
        .pending-grid { display: grid; gap: 1rem; }
        .pending-card {
            display: grid; grid-template-columns: 1fr auto;
            gap: 1rem; align-items: start;
            padding: 1.25rem; border-radius: 20px;
            background: #fff; border: 1px solid rgba(245,158,11,0.2);
            box-shadow: 0 8px 24px rgba(15,23,42,0.06);
        }
        .pending-card .info h6 { margin: 0 0 0.4rem; font-size: 1rem; font-weight: 800; }
        .pending-card .info p  { margin: 0.2rem 0; color: #64748b; font-size: 0.88rem; }
        .pending-card .info .tag {
            display: inline-block; margin-top: 0.5rem;
            padding: 0.3rem 0.75rem; border-radius: 999px;
            background: #fff7ed; color: #c2410c; font-size: 0.8rem; font-weight: 700;
        }
        .action-btns { display: flex; gap: 0.6rem; flex-wrap: wrap; justify-content: flex-end; }
        .btn-approve {
            border: 0; border-radius: 12px; padding: 0.65rem 1.1rem;
            background: linear-gradient(135deg,#22c55e,#16a34a);
            color: #fff; font: inherit; font-weight: 800; cursor: pointer; font-size: 0.88rem;
        }
        .btn-reject {
            border: 0; border-radius: 12px; padding: 0.65rem 1.1rem;
            background: linear-gradient(135deg,#ef4444,#b91c1c);
            color: #fff; font: inherit; font-weight: 800; cursor: pointer; font-size: 0.88rem;
        }
        .empty-state {
            text-align: center; padding: 3rem 1rem; color: #94a3b8;
        }
        .empty-state .icon { font-size: 2.5rem; margin-bottom: 0.75rem; }
        .empty-state p { margin: 0; font-weight: 700; }
        /* Status msg */
        .msg { display: block; font-weight: 700; margin-bottom: 1rem; padding: 0.75rem 1rem; border-radius: 12px; }
        .msg.ok  { background: #dcfce7; color: #166534; border: 1px solid rgba(16,185,129,0.2); }
        .msg.err { background: #fee2e2; color: #991b1b; border: 1px solid rgba(239,68,68,0.2); }
        /* All auctions table */
        .styled-grid { width: 100%; border-collapse: collapse; }
        .styled-grid th { background: #0f172a; color: #fff; padding: 0.85rem 1rem; text-align: left; font-weight: 700; font-size: 0.88rem; }
        .styled-grid td { padding: 0.85rem 1rem; border-bottom: 1px solid rgba(148,163,184,0.15); font-size: 0.93rem; }
        .styled-grid tr:last-child td { border-bottom: 0; }
        .styled-grid tr:hover td { background: rgba(245,158,11,0.04); }
        .styled-grid a { color: #f59e0b; font-weight: 700; }
        .badge-pending  { padding:0.3rem 0.7rem; border-radius:999px; background:#fff7ed; color:#c2410c; font-size:0.8rem; font-weight:700; }
        .badge-active   { padding:0.3rem 0.7rem; border-radius:999px; background:#dcfce7; color:#166534; font-size:0.8rem; font-weight:700; }
        .badge-closed   { padding:0.3rem 0.7rem; border-radius:999px; background:#f1f5f9; color:#64748b; font-size:0.8rem; font-weight:700; }
        @media (max-width: 700px) { .pending-card { grid-template-columns: 1fr; } }
    </style>
</head>
<body>
<form id="form1" runat="server">
<nav class="topbar">
    <a class="brand" href="AdminDashboard.aspx">
        <span class="brand-mark">A</span>
        AuctionMS
        <span class="admin-badge">Admin</span>
    </a>
    <div style="display:flex;gap:0.75rem;align-items:center;">
        <asp:LinkButton ID="btnLogout" runat="server"
            OnClick="btnLogout_Click" CssClass="btn-nav btn-danger-nav">Logout</asp:LinkButton>
    </div>
</nav>

<div class="page">
    <div class="welcome-bar">
        <div>
            <h4>Admin Panel</h4>
            <span>Logged in as <asp:Label ID="lblAdminName" runat="server" /></span>
        </div>
        <span id="autoRefreshMsg" style="font-size:0.85rem;color:rgba(226,232,240,0.7);">Auto-refreshing every 15s</span>
    </div>
    <!-- Admin Role Requests -->
<div class="panel">
    <div class="panel-head">
        <h5>🛡️ Pending Admin Role Requests</h5>
        <span class="refresh-hint">
            Requests: <strong><asp:Label ID="lblAdminReqCount" runat="server">0</asp:Label></strong>
        </span>
    </div>
    <div class="panel-body">
        <asp:Label ID="lblAdminReqMsg" runat="server" Visible="false" />

        <asp:Repeater ID="rptAdminRequests" runat="server"
    OnItemCommand="rptAdminRequests_ItemCommand">
    <ItemTemplate>
        <div class="pending-card">
            <div class="info">
                <h6><%# Eval("name") %></h6>
                <p><strong>Email:</strong> <%# Eval("email") %></p>
                <p><strong>Phone:</strong> <%# Eval("phone") %> &nbsp;|&nbsp;
                   <strong>Member since:</strong> <%# string.Format("{0:yyyy-MM-dd}", Eval("member_since")) %></p>
                <p><strong>First requested:</strong> <%# string.Format("{0:yyyy-MM-dd HH:mm}", Eval("requested_at")) %></p>
                <p><strong>Last bumped:</strong> <%# string.Format("{0:yyyy-MM-dd HH:mm}", Eval("updated_at")) %> &nbsp;|&nbsp;
                   <strong>Requests sent:</strong> <%# Eval("request_count") %> / 3</p>
                <span class="tag">⏳ Wants Admin Access</span>
            </div>
            <div class="action-btns">
                <asp:Button runat="server" Text="✔ Grant Admin"
                    CommandName="ApproveAdmin"
                    CommandArgument='<%# Eval("request_id") %>'
                    CssClass="btn-approve" />
                <asp:Button runat="server" Text="✖ Reject"
                    CommandName="RejectAdmin"
                    CommandArgument='<%# Eval("request_id") %>'
                    CssClass="btn-reject"
                    OnClientClick="return confirm('Reject this admin request?');" />
            </div>
        </div>
    </ItemTemplate>
</asp:Repeater>
<asp:Panel ID="Panel2" runat="server" Visible="false">
    <div class="empty-state">
        <div class="icon">✅</div>
        <p>No pending admin requests.</p>
    </div>
</asp:Panel>

        <asp:Panel ID="pnlNoAdminReqs" runat="server" Visible="false">
            <div class="empty-state">
                <div class="icon">✅</div>
                <p>No pending admin requests.</p>
            </div>
        </asp:Panel>
    </div>
</div>
    <!-- Pending Approvals -->
    <div class="panel">
        <div class="panel-head">
            <h5>⏳ Pending Auction Approvals</h5>
            <span class="refresh-hint">
                Pending: <strong><asp:Label ID="lblPendingCount" runat="server">0</asp:Label></strong>
            </span>
        </div>
        <div class="panel-body">
            <asp:Label ID="lblMsg" runat="server" Visible="false" />

            <asp:Repeater ID="rptPending" runat="server"
    OnItemCommand="rptPending_ItemCommand">
    <ItemTemplate>
        <div class="pending-card">
            <div class="info">
                <h6><%# Eval("title") %></h6>
                <p><strong>Seller:</strong> <%# Eval("seller_name") %> (<%# Eval("seller_email") %>)</p>
                <p><strong>Category:</strong> <%# Eval("category") %> &nbsp;|&nbsp;
                   <strong>Starting Price:</strong> Rs <%# string.Format("{0:F2}", Eval("starting_price")) %></p>
                <p><strong>Min Increment:</strong> Rs <%# string.Format("{0:F2}", Eval("min_increment")) %> &nbsp;|&nbsp;
                   <strong>Ends:</strong> <%# string.Format("{0:yyyy-MM-dd HH:mm}", Eval("end_time")) %></p>
                <p><strong>Description:</strong> <%# Eval("description") %></p>
                <p><strong>Submitted:</strong> <%# string.Format("{0:yyyy-MM-dd HH:mm}", Eval("created_at")) %></p>
                <span class="tag">⏳ Awaiting Approval</span>
            </div>
            <div class="action-btns">
                <asp:Button runat="server" Text="✔ Approve"
                    CommandName="Approve"
                    CommandArgument='<%# Eval("auction_id") %>'
                    CssClass="btn-approve" />
                <asp:Button runat="server" Text="✖ Reject"
                    CommandName="Reject"
                    CommandArgument='<%# Eval("auction_id") %>'
                    CssClass="btn-reject"
                    OnClientClick="return confirm('Reject and delete this auction?');" />
            </div>
        </div>
    </ItemTemplate>
</asp:Repeater>

<asp:Panel ID="Panel1" runat="server" Visible="false">
    <div class="empty-state">
        <div class="icon">✅</div>
        <p>No pending auctions. All caught up!</p>
    </div>
</asp:Panel>
            <asp:Panel ID="pnlEmpty" runat="server" Visible="false">
                <div class="empty-state">
                    <div class="icon">✅</div>
                    <p>No pending auctions. All caught up!</p>
                </div>
            </asp:Panel>
        </div>
    </div>

    <!-- All Auctions Overview -->
    <div class="panel">
        <div class="panel-head">
            <h5>📋 All Auctions Overview</h5>
        </div>
        <div style="overflow-x:auto;">
            <asp:GridView ID="gvAllAuctions" runat="server" AutoGenerateColumns="false"
                CssClass="styled-grid" GridLines="None">
                <Columns>
                    <asp:BoundField DataField="title"        HeaderText="Item" />
                    <asp:BoundField DataField="category"     HeaderText="Category" />
                    <asp:BoundField DataField="seller_name"  HeaderText="Seller" />
                    <asp:BoundField DataField="current_price" HeaderText="Price (Rs)" DataFormatString="{0:F2}" />
                    <asp:BoundField DataField="end_time"     HeaderText="Ends At" DataFormatString="{0:yyyy-MM-dd HH:mm}" />
                    <asp:TemplateField HeaderText="Status">
                        <ItemTemplate>
                            <%# GetStatusBadge(Eval("status").ToString(), Eval("is_approved").ToString()) %>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:HyperLinkField HeaderText="View" Text="Open"
                        DataNavigateUrlFields="auction_id"
                        DataNavigateUrlFormatString="AuctionWebForm.aspx?id={0}" />
                </Columns>
            </asp:GridView>
        </div>
    </div>
</div>
</form>

<script>
    // Auto-refresh every 15 seconds to pick up new pending auctions
    setTimeout(function () { location.reload(); }, 15000);
</script>
</body>
</html>