<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="AuctionMS.Login" %>
<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Login - Auction Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;700;800&family=Playfair+Display:wght@700&display=swap" rel="stylesheet" />
    <style>
        :root {
            --bg: #081120;
            --card: rgba(255,255,255,0.96);
            --muted: #64748b;
            --text: #0f172a;
            --accent: #f59e0b;
            --accent-2: #fb7185;
            --shadow: 0 30px 90px rgba(2,6,23,0.35);
            --radius: 28px;
        }
        * { box-sizing: border-box; }
        html { scroll-behavior: smooth; }
        body {
            margin: 0; min-height: 100vh; padding: 1.25rem;
            display: grid; place-items: center;
            font-family: "Inter","Segoe UI",sans-serif; color: var(--text);
            background: linear-gradient(180deg, rgba(8,17,32,0.82), rgba(8,17,32,0.92)), #0f172a;
        }
        a { color: inherit; text-decoration: none; }
        .shell {
            width: min(1120px,100%);
            display: grid;
            grid-template-columns: 1.05fr 0.95fr;
            gap: 1.25rem;
        }
        .hero, .panel { border-radius: var(--radius); overflow: hidden; box-shadow: var(--shadow); }
        .hero {
            position: relative; min-height: 640px; padding: 2.2rem;
            display: grid; align-content: end; color: #fff;
            background: linear-gradient(180deg, rgba(8,17,32,0.45), rgba(8,17,32,0.88)),
                        linear-gradient(135deg, #0f172a, #1e3a5f);
        }
        .hero::after {
            content: ""; position: absolute; inset: 0;
            background: linear-gradient(120deg, rgba(8,17,32,0.58), rgba(8,17,32,0.18) 58%, rgba(8,17,32,0.52));
        }
        .hero-copy { position: relative; z-index: 1; max-width: 34rem; }
        .eyebrow {
            display: inline-flex; padding: 0.5rem 0.85rem; border-radius: 999px;
            background: rgba(255,255,255,0.14); border: 1px solid rgba(255,255,255,0.16);
            color: #fde68a; text-transform: uppercase; letter-spacing: 0.12em;
            font-size: 0.78rem; font-weight: 800;
        }
        h1 { margin: 0.9rem 0 1rem; font-family: "Playfair Display",serif; font-size: clamp(2.5rem,5vw,5rem); line-height: 0.95; }
        .hero p { margin: 0; max-width: 31rem; line-height: 1.8; color: rgba(226,232,240,0.95); }
        .badges { margin-top: 1.35rem; display: flex; flex-wrap: wrap; gap: 0.6rem; }
        .badge { padding: 0.48rem 0.8rem; border-radius: 999px; background: rgba(255,255,255,0.12); border: 1px solid rgba(255,255,255,0.15); font-size: 0.88rem; }
        .panel { background: var(--card); padding: 2rem; display: grid; align-content: center; }
        .topline { display: flex; justify-content: space-between; gap: 1rem; align-items: center; margin-bottom: 1.2rem; color: var(--muted); }
        .back-link { color: var(--bg); font-weight: 800; }
        .title { margin: 0; font-family: "Playfair Display",serif; font-size: clamp(2rem,3vw,2.4rem); }
        .copy { margin: 0.4rem 0 1.35rem; color: var(--muted); line-height: 1.7; }

        /* Role toggle */
        .role-toggle {
            display: flex;
            background: #f1f5f9;
            border-radius: 14px;
            padding: 4px;
            margin-bottom: 1.25rem;
            gap: 4px;
        }
        .role-toggle button {
            flex: 1; border: 0; border-radius: 10px;
            padding: 0.65rem 1rem; font: inherit; font-weight: 700;
            cursor: pointer; transition: all 180ms ease;
            background: transparent; color: var(--muted);
        }
        .role-toggle button.active-user {
            background: linear-gradient(135deg, #0f172a, #1e3a5f);
            color: #fff;
            box-shadow: 0 4px 12px rgba(15,23,42,0.25);
        }
        .role-toggle button.active-admin {
            background: linear-gradient(135deg, var(--accent), var(--accent-2));
            color: #fff;
            box-shadow: 0 4px 12px rgba(245,158,11,0.3);
        }

        .field { display: grid; gap: 0.45rem; margin-bottom: 1rem; }
        label { font-weight: 700; }
        .field input {
            width: 100%; padding: 0.95rem 1rem; border-radius: 16px;
            border: 1px solid rgba(148,163,184,0.28); outline: none; font: inherit; background: #fff;
        }
        .field input:focus { border-color: rgba(245,158,11,0.8); box-shadow: 0 0 0 4px rgba(245,158,11,0.14); }
        .primary {
            width: 100%; border: 0; border-radius: 16px; padding: 0.95rem 1rem;
            background: linear-gradient(135deg, var(--accent), var(--accent-2));
            color: #fff; font: inherit; font-weight: 800; cursor: pointer;
            box-shadow: 0 18px 28px rgba(245,158,11,0.25);
        }
        .primary.admin-btn {
            background: linear-gradient(135deg, #0f172a, #1e3a5f);
            box-shadow: 0 18px 28px rgba(15,23,42,0.25);
        }
        .err { display: block; min-height: 1.2rem; margin-top: 0.75rem; font-weight: 700; color: #b91c1c; }
        .secondary-links { margin-top: 1rem; display: flex; justify-content: space-between; gap: 1rem; flex-wrap: wrap; color: var(--muted); }
        .secondary-links a { color: var(--bg); font-weight: 800; }
        .admin-note {
            margin-bottom: 1rem; padding: 0.75rem 1rem; border-radius: 14px;
            background: #fff7ed; border: 1px solid rgba(245,158,11,0.2);
            color: #92400e; font-size: 0.9rem; font-weight: 600;
            display: none;
        }
        .admin-note.show { display: block; }
        @media (max-width: 900px) { .shell { grid-template-columns: 1fr; } .hero { min-height: 300px; } }
    </style>
</head>
<body>
<main class="shell">
    <section class="hero" aria-label="Login hero">
        <div class="hero-copy">
            <div class="eyebrow">Secure access</div>
            <h1>Sign in to start bidding.</h1>
            <p>Enter your credentials to access the auction marketplace. Admins have additional controls for auction approval.</p>
            <div class="badges">
                <span class="badge">Live bidding</span>
                <span class="badge">Secure login</span>
                <span class="badge">Role-based access</span>
            </div>
        </div>
    </section>

    <section class="panel" aria-label="Login form">
        <div class="topline">
            <a class="back-link" href="#">Auction Management System</a>
            <span style="font-weight:700;">AuctionMS</span>
        </div>
        <h2 class="title" id="loginTitle">Login</h2>
        <p class="copy" id="loginCopy">Enter your email and password to access your account.</p>

        <!-- Role toggle -->
        <div class="role-toggle">
            <button type="button" id="btnRoleUser"  class="active-user" onclick="setRole('user')">👤 User</button>
            <button type="button" id="btnRoleAdmin" onclick="setRole('admin')">🛡️ Admin</button>
        </div>

        <div class="admin-note" id="adminNote">
            Admin login grants access to auction verification and user management tools.
        </div>

        <form id="form1" runat="server">
            <!-- Hidden field to pass selected role to code-behind -->
            <asp:HiddenField ID="hdnRole" runat="server" Value="user" />

            <div class="field">
                <label for="txtEmail">Email</label>
                <asp:TextBox ID="txtEmail" runat="server" placeholder="you@example.com" />
            </div>
            <div class="field">
                <label for="txtPass">Password</label>
                <asp:TextBox ID="txtPass" runat="server" TextMode="Password" placeholder="••••••••" />
            </div>
            <asp:Button ID="btnLogin" runat="server" Text="Login as User"
                OnClick="btnLogin_Click" CssClass="primary" ClientIDMode="Static" />
            <asp:Label ID="lblMessage" runat="server" CssClass="err" />
        </form>

        <div class="secondary-links">
            <span>Don't have an account?</span>
            <a href="Register.aspx">Sign up</a>
        </div>
    </section>
</main>

<script>
    function setRole(role) {
        var hdnRole = document.getElementById('<%= hdnRole.ClientID %>');
        var btnUser  = document.getElementById('btnRoleUser');
        var btnAdmin = document.getElementById('btnRoleAdmin');
        var loginBtn = document.getElementById('btnLogin');
        var adminNote = document.getElementById('adminNote');
        var title = document.getElementById('loginTitle');
        var copy  = document.getElementById('loginCopy');

        hdnRole.value = role;

        if (role === 'admin') {
            btnAdmin.className = 'active-admin';
            btnUser.className  = '';
            loginBtn.className = 'primary admin-btn';
            loginBtn.value     = 'Login as Admin';
            adminNote.className = 'admin-note show';
            title.textContent = 'Admin Login';
            copy.textContent  = 'Admin credentials required. You will be redirected to the admin dashboard.';
        } else {
            btnUser.className  = 'active-user';
            btnAdmin.className = '';
            loginBtn.className = 'primary';
            loginBtn.value     = 'Login as User';
            adminNote.className = 'admin-note';
            title.textContent = 'Login';
            copy.textContent  = 'Enter your email and password to access your account.';
        }
    }
</script>
</body>
</html>