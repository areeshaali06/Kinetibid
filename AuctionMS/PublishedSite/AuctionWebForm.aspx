<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="AuctionWebForm.aspx.cs" Inherits="AuctionMS.AuctionWebForm" %>
<!DOCTYPE html>
<html>
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Auction Detail - AuctionMS</title>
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
        .nav-link {
            color: #fff; text-decoration: none; font-weight: 700;
            padding: 0.55rem 1rem; border-radius: 999px;
            background: rgba(255,255,255,0.08);
            border: 1px solid rgba(255,255,255,0.1);
            font-size: 0.88rem;
        }
        .page { width: min(900px,100%); margin: 0 auto; padding: 1.5rem; }
        .layout { display: grid; grid-template-columns: 1.1fr 0.9fr; gap: 1.25rem; }
        .panel {
            background: rgba(255,255,255,0.95);
            border: 1px solid rgba(148,163,184,0.2);
            border-radius: 24px;
            box-shadow: 0 18px 40px rgba(15,23,42,0.08);
            overflow: hidden;
        }
        .panel-body { padding: 1.5rem; }
        .auction-img {
            width: 100%; max-height: 260px; object-fit: cover;
            display: block; border-bottom: 1px solid rgba(148,163,184,0.15);
        }
        .auction-title {
            margin: 0 0 1rem;
            font-family: "Playfair Display",serif;
            font-size: clamp(1.5rem,3vw,2.2rem);
            line-height: 1.1;
        }
        .meta-row { margin: 0.4rem 0; color: #475569; font-size: 0.93rem; }
        .meta-row strong { color: #0f172a; }
        .price-big {
            font-size: 2rem; font-weight: 800;
            color: #f59e0b; margin: 1rem 0 0.25rem;
        }
        .timer {
            font-size: 1.1rem; font-weight: 800; color: #fb7185;
            padding: 0.6rem 1rem; border-radius: 12px;
            background: #fff1f2; border: 1px solid rgba(251,113,133,0.2);
            display: inline-block; margin-bottom: 1rem;
        }
        .kpi-row { display: grid; grid-template-columns: repeat(2,1fr); gap: 0.75rem; margin-top: 1rem; }
        .kpi {
            padding: 0.85rem; border-radius: 16px;
            background: #fff7ed; border: 1px solid rgba(245,158,11,0.15);
        }
        .kpi span { display: block; color: #94a3b8; font-size: 0.82rem; }
        .kpi strong { display: block; margin-top: 0.2rem; font-size: 1rem; }
        .winner-box {
            padding: 1.25rem; border-radius: 18px;
            background: #dcfce7; border: 1px solid rgba(16,185,129,0.3);
            margin-bottom: 1rem;
        }
        .winner-box h3 { margin: 0 0 0.5rem; font-family: "Playfair Display",serif; }
        .bid-box { display: grid; gap: 0.9rem; }
        .bid-box h3 { margin: 0 0 0.25rem; font-family: "Playfair Display",serif; }
        .field { display: grid; gap: 0.4rem; }
        label { font-weight: 700; font-size: 0.9rem; }
        .field input {
            width: 100%; padding: 0.9rem 1rem; border-radius: 14px;
            border: 1px solid rgba(148,163,184,0.28);
            font: inherit; background: #fff; outline: none;
        }
        .field input:focus {
            border-color: rgba(245,158,11,0.8);
            box-shadow: 0 0 0 4px rgba(245,158,11,0.14);
        }
        .btn-bid {
            border: 0; border-radius: 16px; padding: 0.95rem 1rem;
            background: linear-gradient(135deg,#f59e0b,#fb7185);
            color: #fff; font: inherit; font-weight: 800; cursor: pointer;
            box-shadow: 0 16px 28px rgba(245,158,11,0.25);
        }
        .bid-msg { font-weight: 700; min-height: 1.2rem; font-size: 0.93rem; }
        .history-head {
            font-family: "Playfair Display",serif;
            font-size: 1.15rem; margin: 1.5rem 0 0.75rem;
        }
        .styled-grid { width: 100%; border-collapse: collapse; }
        .styled-grid th {
            background: #0f172a; color: #fff;
            padding: 0.75rem 1rem; text-align: left;
            font-weight: 700; font-size: 0.85rem;
        }
        .styled-grid td { padding: 0.75rem 1rem; border-bottom: 1px solid rgba(148,163,184,0.15); font-size: 0.9rem; }
        .styled-grid tr:last-child td { border-bottom: 0; }
        .styled-grid tr:hover td { background: rgba(245,158,11,0.05); }
        @media (max-width: 700px) { .layout { grid-template-columns: 1fr; } }
    </style>
</head>
<body>
<nav class="topbar">
    <a class="brand" href="Dashboard.aspx">
        <span class="brand-mark">A</span>
        AuctionMS
    </a>
    <div style="display:flex;gap:0.75rem;">
        <a href="Dashboard.aspx" class="nav-link">← Dashboard</a>
        <a href="MyBids.aspx"    class="nav-link">My Bids</a>
    </div>
</nav>

<div class="page">
<form id="form1" runat="server">

    <div class="layout">
        <div class="panel">
            <asp:Panel ID="pnlImage" runat="server" Visible="false">
                <asp:Image ID="imgAuction" runat="server" CssClass="auction-img" AlternateText="Auction Image" />
            </asp:Panel>

            <div class="panel-body">
                <h2 class="auction-title"><asp:Label ID="lblTitle" runat="server" /></h2>
                <div class="meta-row"><strong>Description:</strong> <asp:Label ID="lblDesc" runat="server" /></div>
                <div class="meta-row"><strong>Category:</strong> <asp:Label ID="lblCategory" runat="server" /></div>
                <div class="meta-row"><strong>Hosted by:</strong> <asp:Label ID="lblSeller" runat="server" /></div>
                <div class="meta-row"><strong>Status:</strong> <asp:Label ID="lblStatus" runat="server" /></div>
                <div class="meta-row"><strong>Ends at:</strong> <asp:Label ID="lblEndTime" runat="server" /></div>
                <asp:HiddenField ID="hidEndTime" runat="server" />

                <div class="price-big">Rs <asp:Label ID="lblCurrentPrice" runat="server" /></div>
                <div class="meta-row"><strong>Current Price</strong></div>

                <div class="kpi-row">
                    <div class="kpi">
                        <span>Min Next Bid</span>
                        <strong>Rs <asp:Label ID="lblMinBid" runat="server" /></strong>
                    </div>
                    <div class="kpi">
                        <span>Countdown</span>
                        <strong class="timer" id="countdown">...</strong>
                    </div>
                </div>
            </div>
        </div>

        <div>
            <asp:Label ID="lblStatusMessage" runat="server" />

            <asp:Panel ID="pnlWinner" runat="server" Visible="false">
                <div class="panel">
                    <div class="panel-body">
                        <div class="winner-box">
                            <h3>🏆 Auction Closed</h3>
                            <p><strong>Winner:</strong> <asp:Label ID="lblWinner" runat="server" /></p>
                            <p><strong>Winning Bid:</strong> Rs <asp:Label ID="lblWinningBid" runat="server" /></p>
                        </div>
                    </div>
                </div>
            </asp:Panel>

            <asp:Panel ID="pnlBid" runat="server">
                <div class="panel">
                    <div class="panel-body">
                        <div class="bid-box">
                            <h3>Place Your Bid</h3>
                            <div class="field">
                                <label>Your Bid Amount (Rs)</label>
                                <asp:TextBox ID="txtBid" runat="server" placeholder="Enter amount" />
                            </div>
                            <asp:Button ID="btnBid" runat="server" Text="Place Bid"
                                OnClick="btnBid_Click" CssClass="btn-bid" />
                            <asp:Label ID="lblMessage" runat="server" CssClass="bid-msg" />
                        </div>
                    </div>
                </div>
            </asp:Panel>
        </div>
    </div>
    <div class="panel" style="margin-top:1.25rem;">
        <div class="panel-body">
            <div class="history-head">Bid History</div>
            <div style="overflow-x:auto;">
                <asp:GridView ID="gvBids" runat="server" AutoGenerateColumns="false"
                    CssClass="styled-grid" GridLines="None">
                    <Columns>
                        <asp:BoundField DataField="bid_rank"   HeaderText="#" />
                        <asp:BoundField DataField="name"       HeaderText="Bidder" />
                        <asp:BoundField DataField="bid_amount" HeaderText="Amount (Rs)" DataFormatString="{0:F2}" />
                        <asp:BoundField DataField="bid_time"   HeaderText="Time" DataFormatString="{0:HH:mm:ss}" />
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>

</form>
</div>

<script>
    function tick() {
        var el = document.getElementById('countdown');
        var hf = document.getElementById('<%= hidEndTime.ClientID %>');
        if (!el || !hf) return;
        var diff = new Date(hf.value) - new Date();
        if (diff <= 0) { el.innerText = 'Auction Ended'; return; }
        var h = Math.floor(diff / 3600000);
        var m = Math.floor((diff % 3600000) / 60000);
        var s = Math.floor((diff % 60000) / 1000);
        el.innerText = h + 'h ' + m + 'm ' + s + 's';
    }
    setInterval(tick, 1000); tick();
    setInterval(function () {
        var bidInput = document.getElementById('<%= txtBid.ClientID %>');
        if (!bidInput || bidInput.value.trim() === '') location.reload();
    }, 10000);
</script>
</body>
</html>