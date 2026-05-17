<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="AuctionMS.Dashboard" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Dashboard - AuctionMS</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;700;800&family=Playfair+Display:wght@700&display=swap" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" />
    <style>
        :root {
            --accent: #f59e0b;
            --accent-2: #fb7185;
        }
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
            background: linear-gradient(135deg,#f59e0b,#fb7185);
            color: #fff; font-weight: 800;
        }
        .topbar-links { display: flex; align-items: center; gap: 0.75rem; flex-wrap: wrap; }
        .btn-nav {
            border: 0; border-radius: 999px; padding: 0.65rem 1rem;
            font: inherit; font-size: 0.88rem; font-weight: 700;
            cursor: pointer; text-decoration: none;
            display: inline-flex; align-items: center;
        }
        .btn-ghost { background: rgba(255,255,255,0.08); color: #fff; border: 1px solid rgba(255,255,255,0.1); }
        .btn-danger-nav { background: linear-gradient(135deg,#ef4444,#fb7185); color: #fff; }
        .page { width: min(1240px,100%); margin: 0 auto; padding: 1.5rem; }
        .welcome-bar {
            margin-bottom: 1.5rem; padding: 1.25rem 1.5rem; border-radius: 24px;
            background: linear-gradient(135deg, rgba(8,17,32,0.88), rgba(30,58,95,0.85));
            color: #fff; display: flex; align-items: center; justify-content: space-between;
            flex-wrap: wrap; gap: 1rem;
            box-shadow: 0 18px 40px rgba(15,23,42,0.15);
        }
        .welcome-bar h4 { margin: 0; font-family: "Playfair Display",serif; font-size: 1.5rem; }
        .panel {
            background: rgba(255,255,255,0.92);
            border: 1px solid rgba(148,163,184,0.2);
            border-radius: 28px;
            box-shadow: 0 18px 40px rgba(15,23,42,0.08);
            overflow: hidden; margin-bottom: 1.5rem;
        }
        .panel-head {
            padding: 1rem 1.25rem;
            border-bottom: 1px solid rgba(148,163,184,0.18);
            display: flex; justify-content: space-between; align-items: center;
            gap: 1rem; flex-wrap: wrap;
            background: rgba(248,250,252,0.96);
        }
        .panel-head h5 { margin: 0; font-family: "Playfair Display",serif; font-size: 1.1rem; }
        .panel-body { padding: 1.25rem; }
        .filter-row { display: flex; gap: 1rem; flex-wrap: wrap; margin-bottom: 1.25rem; }
        .filter-row select {
            padding: 0.75rem 1rem; border-radius: 999px;
            border: 1px solid rgba(148,163,184,0.3);
            font: inherit; background: #fff; outline: none; cursor: pointer;
        }
        .filter-row select:focus {
            border-color: rgba(245,158,11,0.8);
            box-shadow: 0 0 0 3px rgba(245,158,11,0.14);
        }
        .styled-grid { width: 100%; border-collapse: collapse; }
        .styled-grid th {
            background: #0f172a; color: #fff;
            padding: 0.85rem 1rem; text-align: left;
            font-weight: 700; font-size: 0.88rem;
        }
        .styled-grid th:first-child { border-radius: 12px 0 0 0; }
        .styled-grid th:last-child  { border-radius: 0 12px 0 0; }
        .styled-grid td { padding: 0.85rem 1rem; border-bottom: 1px solid rgba(148,163,184,0.15); font-size: 0.93rem; }
        .styled-grid tr:last-child td { border-bottom: 0; }
        .styled-grid tr:hover td { background: rgba(245,158,11,0.05); }
        .styled-grid a { color: #f59e0b; font-weight: 700; }
        .create-grid { display: grid; grid-template-columns: repeat(2,minmax(0,1fr)); gap: 1rem; }
        .field { display: grid; gap: 0.4rem; }
        .field label { font-weight: 700; font-size: 0.9rem; }
        .field input, .field select, .field textarea {
            width: 100%; padding: 0.85rem 1rem; border-radius: 14px;
            border: 1px solid rgba(148,163,184,0.28);
            font: inherit; background: #fff; outline: none;
        }
        .field input:focus, .field select:focus, .field textarea:focus {
            border-color: rgba(245,158,11,0.8);
            box-shadow: 0 0 0 4px rgba(245,158,11,0.14);
        }
        .btn-primary-custom {
            border: 0; border-radius: 16px; padding: 0.9rem 1.5rem;
            background: linear-gradient(135deg,#f59e0b,#22c55e);
            color: #fff; font: inherit; font-weight: 800;
            cursor: pointer; margin-top: 0.5rem;
        }
        .countdown { font-weight: 700; color: #f59e0b; }
        @media (max-width: 768px) {
            .create-grid { grid-template-columns: 1fr; }
            .topbar { flex-wrap: wrap; }
        }
    </style>
</head>
<body>

<form id="form1" runat="server" enctype="multipart/form-data">

<nav class="topbar">
    <a class="brand" href="Dashboard.aspx">
        <span class="brand-mark">A</span>
        AuctionMS
    </a>
    <div class="topbar-links">
        <a href="MyAuctions.aspx" class="btn-nav btn-ghost">My Auctions</a>
        <a href="MyBids.aspx"     class="btn-nav btn-ghost">My Bids</a>
        <a href="Profile.aspx"    class="btn-nav btn-ghost">Profile</a>
        <asp:LinkButton ID="btnLogout" runat="server"
            OnClick="btnLogout_Click" CssClass="btn-nav btn-danger-nav">Logout</asp:LinkButton>
    </div>
</nav>

<div class="page">

    <div class="welcome-bar">
        <h4>Welcome, <asp:Label ID="lblUserName" runat="server" /></h4>
        <div style="display:flex;gap:0.75rem;align-items:center;flex-wrap:wrap;">
            <asp:Panel ID="pnlRequestAdmin" runat="server" Visible="false">
                <asp:Button ID="btnRequestAdmin" runat="server"
                    Text="Request Admin Role"
                    OnClick="btnRequestAdmin_Click"
                    CssClass="btn-nav btn-ghost"
                    style="border:1px solid rgba(245,158,11,0.5);color:#f59e0b;background:rgba(245,158,11,0.08);"
                    OnClientClick="return confirm('Send a request to become an admin?');" />
                <asp:Label ID="lblReqCount" runat="server"
                    style="font-size:0.8rem;color:rgba(226,232,240,0.6);margin-left:0.4rem;" />
            </asp:Panel>
            <asp:Label ID="lblAdminReqMsg" runat="server"
                style="font-size:0.85rem;color:#fde68a;" />
        </div>
    </div>

    <!-- Filter row -->
    <div class="filter-row">
        <asp:DropDownList ID="ddlCategory" runat="server"
            AutoPostBack="true" OnSelectedIndexChanged="ddlCategory_Changed">
            <asp:ListItem Value="">All Categories</asp:ListItem>
            <asp:ListItem>Electronics</asp:ListItem>
            <asp:ListItem>Clothing</asp:ListItem>
            <asp:ListItem>Books</asp:ListItem>
            <asp:ListItem>Furniture</asp:ListItem>
            <asp:ListItem>Vehicles</asp:ListItem>
            <asp:ListItem>General</asp:ListItem>
        </asp:DropDownList>
        <asp:DropDownList ID="ddlStatus" runat="server"
            AutoPostBack="true" OnSelectedIndexChanged="ddlStatus_Changed">
            <asp:ListItem Value="">All Status</asp:ListItem>
            <asp:ListItem Value="Active">Active Only</asp:ListItem>
            <asp:ListItem Value="Closed">Closed Only</asp:ListItem>
        </asp:DropDownList>
    </div>

    <!-- Auctions table -->
    <div class="panel">
        <div class="panel-head">
            <h5>All Auctions</h5>
        </div>
        <div style="overflow-x:auto;">
            <asp:GridView ID="gvAuctions" runat="server" AutoGenerateColumns="false"
                CssClass="styled-grid" GridLines="None">
                <Columns>
                    <asp:BoundField DataField="title"         HeaderText="Item" />
                    <asp:BoundField DataField="category"      HeaderText="Category" />
                    <asp:BoundField DataField="current_price" HeaderText="Current Price (Rs)" DataFormatString="{0:F2}" />
                    <asp:BoundField DataField="seller_name"   HeaderText="Host" />
                    <asp:BoundField DataField="end_time"      HeaderText="Ends At" DataFormatString="{0:yyyy-MM-dd HH:mm}" />
                    <asp:BoundField DataField="status"        HeaderText="Status" />
                    <asp:HyperLinkField HeaderText="Action" Text="View / Bid"
                        DataNavigateUrlFields="auction_id"
                        DataNavigateUrlFormatString="AuctionWebForm.aspx?id={0}" />
                </Columns>
            </asp:GridView>
        </div>
    </div>

    <!-- Create Auction -->
    <div class="panel">
        <div class="panel-head">
            <h5>Create New Auction</h5>
        </div>
        <div class="panel-body">
            <div class="create-grid">
                <div class="field">
                    <label>Title</label>
                    <asp:TextBox ID="txtTitle" runat="server" placeholder="Item title" />
                </div>
                <div class="field">
                    <label>Category</label>
                    <asp:DropDownList ID="ddlItemCategory" runat="server">
                        <asp:ListItem>Electronics</asp:ListItem>
                        <asp:ListItem>Clothing</asp:ListItem>
                        <asp:ListItem>Books</asp:ListItem>
                        <asp:ListItem>Furniture</asp:ListItem>
                        <asp:ListItem>Vehicles</asp:ListItem>
                        <asp:ListItem>General</asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="field" style="grid-column:1/-1;">
                    <label>Description</label>
                    <asp:TextBox ID="txtDesc" runat="server" TextMode="MultiLine" Rows="2" placeholder="Item description" />
                </div>
                <div class="field">
                    <label>Start Price (Rs)</label>
                    <asp:TextBox ID="txtStartPrice" runat="server" placeholder="e.g. 100.00" />
                </div>
                <div class="field">
                    <label>Min Bid Increment (Rs)</label>
                    <asp:TextBox ID="txtMinIncrement" runat="server" placeholder="e.g. 5.00" />
                </div>
                <div class="field">
                    <label>End Time</label>
                    <asp:TextBox ID="txtEndTime" runat="server" TextMode="DateTimeLocal" />
                </div>
                <div class="field" style="grid-column:1/-1;">
                    <label>Item Image</label>
                    <div style="display:flex;align-items:center;gap:0.75rem;flex-wrap:wrap;">
                        <asp:FileUpload ID="fuImage" runat="server"
                            style="opacity:0;position:absolute;width:1px;height:1px;overflow:hidden;"
                            accept="image/jpeg,image/png,image/gif" />
                        <label for="<%= fuImage.ClientID %>"
                            style="padding:0.75rem 1.25rem;border-radius:14px;
                                   border:1px dashed rgba(148,163,184,0.5);
                                   background:#fff;font-family:inherit;font-size:0.9rem;font-weight:700;
                                   cursor:pointer;color:#0f172a;
                                   display:inline-flex;align-items:center;gap:0.5rem;
                                   user-select:none;line-height:1.5;">
                            📁 Choose Image
                        </label>
                        <span id="fileNameDisplay" style="color:#64748b;font-size:0.9rem;">No file chosen</span>
                    </div>
                    <div id="imgPreview" style="margin-top:0.75rem;display:none;">
                        <img id="imgPreviewEl"
                             style="max-height:160px;max-width:100%;border-radius:14px;
                                    border:1px solid rgba(148,163,184,0.25);object-fit:cover;" />
                    </div>
                    <span style="font-size:0.82rem;color:#94a3b8;margin-top:0.35rem;display:block;">
                        JPG, PNG or GIF. Shown on the main page and auction detail.
                    </span>
                </div>
            </div>
            <asp:Button ID="btnCreate" runat="server" Text="Create Auction"
                OnClick="btnCreate_Click" CssClass="btn-primary-custom" />
            <asp:Label ID="lblMessage" runat="server" CssClass="d-block mt-2" />
        </div>
    </div>

</div>
</form>

<script>
    function updateCountdowns() {
        document.querySelectorAll('.countdown').forEach(function (el) {
            var end = new Date(el.dataset.end);
            var diff = end - new Date();
            if (diff <= 0) { el.innerText = 'CLOSED'; return; }
            var h = Math.floor(diff / 3600000);
            var m = Math.floor((diff % 3600000) / 60000);
            var s = Math.floor((diff % 60000) / 1000);
            el.innerText = h + 'h ' + m + 'm ' + s + 's';
        });
    }
    setInterval(updateCountdowns, 1000);
    updateCountdowns();

    window.addEventListener('load', function () {
        var fu = document.getElementById('<%= fuImage.ClientID %>');
        if (!fu) return;
        fu.addEventListener('change', function () {
            var file = this.files && this.files[0];
            var display = document.getElementById('fileNameDisplay');
            var preview = document.getElementById('imgPreview');
            var previewEl = document.getElementById('imgPreviewEl');
            if (file) {
                display.textContent = file.name;
                display.style.color = '#0f172a';
                var reader = new FileReader();
                reader.onload = function (evt) {
                    previewEl.src = evt.target.result;
                    preview.style.display = 'block';
                };
                reader.readAsDataURL(file);
            } else {
                display.textContent = 'No file chosen';
                display.style.color = '#64748b';
                preview.style.display = 'none';
            }
        });
    });
</script>
</body>
</html>