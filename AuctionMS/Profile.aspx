<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="AuctionMS.Profile" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Profile - AuctionMS</title>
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
        .page { width: min(720px,100%); margin: 2rem auto; padding: 0 1.5rem; }
        .page-header {
            display: flex; justify-content: space-between; align-items: center;
            margin-bottom: 1.5rem; flex-wrap: wrap; gap: 1rem;
        }
        .page-header h4 { margin: 0; font-family: "Playfair Display",serif; font-size: 1.8rem; }
        .btn-back {
            display: inline-flex; align-items: center; gap: 0.4rem;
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
        .panel-body { padding: 2rem; }
        .field { display: grid; gap: 0.45rem; margin-bottom: 1rem; }
        .field label { font-weight: 700; font-size: 0.9rem; }
        .field input {
            width: 100%;
            padding: 0.9rem 1rem;
            border-radius: 14px;
            border: 1px solid rgba(148,163,184,0.28);
            font: inherit;
            background: #fff;
            outline: none;
        }
        .field input:focus {
            border-color: rgba(245,158,11,0.8);
            box-shadow: 0 0 0 4px rgba(245,158,11,0.14);
        }
        .section-label {
            font-weight: 800;
            margin: 1.5rem 0 0.75rem;
            padding-bottom: 0.5rem;
            border-bottom: 1px solid rgba(148,163,184,0.18);
            color: #64748b;
            font-size: 0.85rem;
            text-transform: uppercase;
            letter-spacing: 0.06em;
        }
        .btn-save {
            width: 100%; border: 0; border-radius: 16px;
            padding: 0.95rem 1rem;
            background: linear-gradient(135deg,#f59e0b,#fb7185);
            color: #fff; font: inherit; font-weight: 800; cursor: pointer;
            box-shadow: 0 18px 28px rgba(245,158,11,0.25);
            margin-bottom: 0.75rem;
        }
        .danger-zone {
            margin-top: 1.5rem;
            padding: 1.25rem;
            border-radius: 18px;
            background: #fff1f2;
            border: 1px solid rgba(239,68,68,0.2);
        }
        .danger-zone strong { display: block; color: #b91c1c; margin-bottom: 0.5rem; }
        .danger-zone p { margin: 0 0 1rem; color: #64748b; font-size: 0.9rem; line-height: 1.6; }
        .btn-delete {
            width: 100%; border: 0; border-radius: 16px;
            padding: 0.9rem 1rem;
            background: linear-gradient(135deg,#ef4444,#b91c1c);
            color: #fff; font: inherit; font-weight: 800; cursor: pointer;
        }
        .msg { display: block; min-height: 1.2rem; font-weight: 700; margin-bottom: 0.5rem; }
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
        <h4>My Profile</h4>
        <a href="Dashboard.aspx" class="btn-back">← Back to Dashboard</a>
    </div>

    <div class="panel">
        <div class="panel-body">
            <form id="form1" runat="server">
                <div class="field">
                    <label>Full Name</label>
                    <asp:TextBox ID="txtName" runat="server" placeholder="Your name" />
                </div>
                <div class="field">
                    <label>Email</label>
                    <asp:TextBox ID="txtEmail" runat="server" placeholder="you@example.com" />
                </div>
                <div class="field">
                    <label>Phone</label>
                    <asp:TextBox ID="txtPhone" runat="server" placeholder="+92 000 0000000" />
                </div>

                <div class="section-label">Change Password <span style="font-weight:400;text-transform:none;letter-spacing:0;">(leave blank to keep current)</span></div>

                <div class="field">
                    <label>Current Password</label>
                    <asp:TextBox ID="txtCurrentPass" runat="server" TextMode="Password" placeholder="••••••••" />
                </div>
                <div class="field">
                    <label>New Password</label>
                    <asp:TextBox ID="txtNewPass" runat="server" TextMode="Password" placeholder="New password" />
                </div>

                <asp:Label ID="lblMessage" runat="server" CssClass="msg" />
                <asp:Button ID="btnSave" runat="server" Text="Save Changes"
                    OnClick="btnSave_Click" CssClass="btn-save" />

                <div class="danger-zone">
                    <strong>Danger Zone</strong>
                    <p>Deleting your account is permanent. Not allowed if you have active bids or auctions.</p>
                    <asp:Button ID="btnDelete" runat="server" Text="Delete My Account"
                        OnClick="btnDelete_Click" CssClass="btn-delete"
                        OnClientClick="return confirm('Are you sure? This cannot be undone.');" />
                </div>
            </form>
        </div>
    </div>
</div>
</body>
</html>