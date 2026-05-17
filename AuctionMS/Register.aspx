<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="AuctionMS.Register" %>
<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Register - Auction Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;700;800&family=Playfair+Display:wght@700&display=swap" rel="stylesheet" />
    <style>
        :root {
            --bg: #0f172a;
            --muted: #94a3b8;
            --accent: #f59e0b;
            --accent-2: #22c55e;
            --shadow: 0 24px 80px rgba(2,6,23,0.35);
            --radius: 24px;
        }
        * { box-sizing: border-box; }
        html { scroll-behavior: smooth; }
        body {
            margin: 0;
            min-height: 100vh;
            padding: 1.25rem;
            display: grid;
            place-items: center;
            font-family: "Inter","Segoe UI",sans-serif;
            color: #0f172a;
            background:
                radial-gradient(circle at top left, rgba(245,158,11,0.18), transparent 24%),
                radial-gradient(circle at right center, rgba(34,197,94,0.14), transparent 20%),
                #f8fafc;
        }
        a { color: inherit; text-decoration: none; }
        .shell {
            width: min(1120px,100%);
            display: grid;
            grid-template-columns: 1.05fr 0.95fr;
            gap: 1.25rem;
        }
        .hero {
            border-radius: var(--radius);
            overflow: hidden;
            box-shadow: var(--shadow);
            position: relative;
            min-height: 580px;
            padding: 2.2rem;
            display: grid;
            align-content: end;
            color: #fff;
            background: linear-gradient(180deg, rgba(8,17,32,0.45), rgba(8,17,32,0.88)),
                        linear-gradient(135deg, #0f172a, #1a3a5c);
        }
        .hero::after {
            content: "";
            position: absolute;
            inset: 0;
            background: radial-gradient(circle at center, rgba(245,158,11,0.18), transparent 48%);
            pointer-events: none;
        }
        .hero-copy { position: relative; z-index: 1; }
        .eyebrow {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            padding: 0.55rem 1rem;
            border-radius: 999px;
            background: rgba(255,255,255,0.12);
            border: 1px solid rgba(255,255,255,0.15);
            color: #fde68a;
            font-weight: 700;
            text-transform: uppercase;
            font-size: 0.78rem;
        }
        .hero-copy h1 {
            margin: 1rem 0 0.75rem;
            font-family: "Playfair Display",serif;
            font-size: clamp(2.2rem,4vw,3.8rem);
            line-height: 1;
        }
        .hero-copy p { line-height: 1.8; color: rgba(226,232,240,0.95); }
        .bullets { margin-top: 1.2rem; display: grid; gap: 0.5rem; }
        .bullet {
            padding: 0.55rem 0.9rem;
            border-radius: 999px;
            background: rgba(255,255,255,0.1);
            border: 1px solid rgba(255,255,255,0.14);
            font-size: 0.9rem;
        }
        .panel {
            border-radius: var(--radius);
            background: rgba(255,255,255,0.96);
            border: 1px solid rgba(148,163,184,0.2);
            box-shadow: var(--shadow);
            padding: 2rem;
            display: grid;
            align-content: center;
        }
        .topline {
            display: flex;
            justify-content: space-between;
            gap: 1rem;
            align-items: center;
            margin-bottom: 1.15rem;
            color: var(--muted);
        }
        .back-link { color: var(--bg); font-weight: 800; }
        .title { margin: 0; font-family: "Playfair Display",serif; font-size: clamp(2rem,3vw,2.4rem); }
        .copy { margin: 0.4rem 0 1.4rem; color: var(--muted); line-height: 1.7; }
        .grid { display: grid; grid-template-columns: repeat(2,minmax(0,1fr)); gap: 1rem; }
        .field { display: grid; gap: 0.45rem; }
        label { font-weight: 700; }
        .field input {
            width: 100%;
            padding: 0.95rem 1rem;
            border-radius: 16px;
            border: 1px solid rgba(148,163,184,0.28);
            outline: none;
            font: inherit;
            background: #fff;
        }
        .field input:focus {
            border-color: rgba(245,158,11,0.8);
            box-shadow: 0 0 0 4px rgba(245,158,11,0.14);
        }
        .primary {
            width: 100%;
            border: 0;
            border-radius: 16px;
            padding: 0.98rem 1rem;
            background: linear-gradient(135deg, var(--accent), var(--accent-2));
            color: #fff;
            font: inherit;
            font-weight: 800;
            cursor: pointer;
            box-shadow: 0 18px 28px rgba(245,158,11,0.25);
            margin-top: 0.5rem;
        }
        .err {
            display: block;
            min-height: 1.2rem;
            margin-top: 0.75rem;
            font-weight: 700;
            color: #b91c1c;
        }
        .secondary-links {
            margin-top: 1rem;
            display: flex;
            justify-content: space-between;
            gap: 1rem;
            flex-wrap: wrap;
            color: var(--muted);
        }
        .secondary-links a { color: var(--bg); font-weight: 800; }
        @media (max-width: 900px) {
            .shell { grid-template-columns: 1fr; }
            .hero { min-height: 300px; }
            .grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
<main class="shell">
    <section class="hero" aria-label="Register hero">
        <div class="hero-copy">
            <div class="eyebrow">Create account</div>
            <h1>Join the auction marketplace.</h1>
            <p>Create your account to browse auctions, place bids, and participate in live product listings.</p>
            <div class="bullets">
                <div class="bullet">Browse live auction listings</div>
                <div class="bullet">Place bids in real time</div>
                <div class="bullet">Host your own auctions</div>
            </div>
        </div>
    </section>

    <section class="panel" aria-label="Register form">
        <div class="topline">
            <a class="back-link" href="Login.aspx">Back to login</a>
            <span style="font-weight:700;">Auction Management System</span>
        </div>
        <h2 class="title">Sign up</h2>
        <p class="copy">Create a new account to continue.</p>

        <form id="form1" runat="server">
            <div class="grid">
                <div class="field">
                    <label>Full Name</label>
                    <asp:TextBox ID="txtName" runat="server" placeholder="Full name" />
                </div>
                <div class="field">
                    <label>Email</label>
                    <asp:TextBox ID="txtEmail" runat="server" placeholder="you@example.com" />
                </div>
            </div>
            <div class="grid" style="margin-top:1rem;">
                <div class="field">
                    <label>Phone (optional)</label>
                    <asp:TextBox ID="txtPhone" runat="server" placeholder="+92 000 0000000" />
                </div>
                <div class="field">
                    <label>Password</label>
                    <asp:TextBox ID="txtPass" runat="server" TextMode="Password" placeholder="Create password" />
                </div>
            </div>
            <asp:Button ID="btnRegister" runat="server" Text="Sign Up" OnClick="btnRegister_Click" CssClass="primary" />
            <asp:Label ID="lblMessage" runat="server" CssClass="err" />
        </form>

        <div class="secondary-links">
            <span>Already have an account?</span>
            <a href="Login.aspx">Login</a>
        </div>
    </section>
</main>
</body>
</html>