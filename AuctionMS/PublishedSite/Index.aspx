<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Index.aspx.cs" Inherits="AuctionMS.Index" %>
<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Auction Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;700;800&family=Playfair+Display:wght@700&display=swap" rel="stylesheet" />
    <style>
        :root {
            --surface: #ffffff;
            --line: rgba(148,163,184,0.2);
            --muted: #94a3b8;
            --accent: #f59e0b;
            --shadow: 0 24px 80px rgba(2,6,23,0.35);
            --radius: 24px;
        }
        * { box-sizing: border-box; }
        html { scroll-behavior: smooth; }
        body {
            margin: 0;
            font-family: "Inter","Segoe UI",sans-serif;
            color: #0f172a;
            background:
                radial-gradient(circle at top left, rgba(245,158,11,0.18), transparent 24%),
                radial-gradient(circle at right center, rgba(34,197,94,0.14), transparent 20%);
        }
        a { color: inherit; text-decoration: none; }
        .topbar {
            position: fixed; top: 0; left: 0; right: 0; z-index: 1000;
            display: flex; align-items: center; justify-content: space-between;
            gap: 1rem; padding: 1rem 1.5rem;
            background: rgba(8,15,34,0.9);
            backdrop-filter: blur(18px);
            border-bottom: 1px solid rgba(255,255,255,0.08);
            color: #e2e8f0;
        }
        .brand {
            display: flex; align-items: center; gap: 0.8rem;
            font-family: "Playfair Display",serif;
            font-size: 1.3rem; font-weight: 700; white-space: nowrap;
        }
        .brand-mark {
            width: 42px; height: 42px; border-radius: 14px;
            display: grid; place-items: center;
            background: linear-gradient(135deg,#f59e0b,#f97316);
            color: #fff; box-shadow: 0 12px 30px rgba(249,115,22,0.35);
            font-weight: 800;
        }
        .topbar-actions {
            display: flex; align-items: center; gap: 0.8rem;
            flex-wrap: wrap; justify-content: flex-end;
        }
        .searchbar {
            display: flex; align-items: stretch; overflow: hidden;
            border: 1px solid rgba(255,255,255,0.12); border-radius: 999px;
            background: rgba(255,255,255,0.06);
        }
        .searchbar input {
            width: min(32vw,280px); min-width: 180px;
            border: 0; outline: none; padding: 0.78rem 1rem;
            background: transparent; color: #fff;
        }
        .searchbar input::placeholder { color: rgba(226,232,240,0.7); }
        .searchbar button {
            padding: 0.78rem 1rem;
            background: rgba(255,255,255,0.1); color: #fff;
            border: 0; cursor: pointer;
        }
        .nav-link, .btn {
            display: inline-flex; align-items: center; justify-content: center;
            gap: 0.45rem; border-radius: 999px; font-weight: 700;
            padding: 0.8rem 1.15rem; text-decoration: none;
            border: 0; cursor: pointer;
            transition: transform 180ms ease;
            font-family: inherit; font-size: inherit;
        }
        .nav-link:hover, .btn:hover { transform: translateY(-1px); }
        .btn-ghost { background: rgba(255,255,255,0.08); color: #f8fafc; border: 1px solid rgba(255,255,255,0.08); }
        .btn-accent { background: linear-gradient(135deg,#f59e0b,#fb7185); color: #fff; box-shadow: 0 16px 30px rgba(245,158,11,0.26); }
        .hero {
            min-height: 100vh; padding: 112px 1.5rem 3rem;
            display: grid; place-items: center;
            position: relative; overflow: hidden; color: #fff;
            background: linear-gradient(180deg,rgba(8,15,34,0.6),rgba(8,15,34,0.88)),
                        linear-gradient(135deg,#0f172a,#1e3a5f);
        }
        .hero::after {
            content: ""; position: absolute; inset: 0;
            background: radial-gradient(circle at center,rgba(245,158,11,0.18),transparent 48%);
            pointer-events: none;
        }
        .hero-inner {
            position: relative; z-index: 1;
            width: min(100%,980px); text-align: center; padding: 3rem 1rem;
        }
        .eyebrow {
            display: inline-flex; align-items: center; gap: 0.5rem;
            padding: 0.55rem 1rem; border-radius: 999px;
            background: rgba(255,255,255,0.12); border: 1px solid rgba(255,255,255,0.15);
            color: #f8fafc; font-weight: 700; text-transform: uppercase; font-size: 0.78rem;
        }
        .hero h1 {
            margin: 1.25rem 0 1rem;
            font-family: "Playfair Display",serif;
            font-size: clamp(3rem,7vw,6.5rem);
            line-height: 0.95; letter-spacing: -0.03em;
        }
        .hero p {
            margin: 0 auto; max-width: 760px;
            color: rgba(226,232,240,0.94);
            font-size: clamp(1.05rem,2vw,1.25rem); line-height: 1.8;
        }
        .hero-actions {
            margin-top: 2rem; display: flex;
            justify-content: center; gap: 0.9rem; flex-wrap: wrap;
        }
        .hero-stats {
            margin-top: 2.5rem;
            display: grid; grid-template-columns: repeat(3,minmax(0,1fr)); gap: 1rem;
        }
        .stat {
            padding: 1rem 1.1rem; border-radius: var(--radius);
            background: rgba(15,23,42,0.45); border: 1px solid rgba(255,255,255,0.1);
            backdrop-filter: blur(10px); text-align: left;
        }
        .stat strong { display: block; font-size: 1.45rem; margin-bottom: 0.25rem; }
        .section { padding: 5rem 1.5rem; }
        .section-shell { width: min(1200px,100%); margin: 0 auto; }
        .section-title {
            display: flex; align-items: end;
            justify-content: space-between; gap: 1rem; margin-bottom: 1.5rem;
        }
        .section-title h2 {
            margin: 0; font-family: "Playfair Display",serif;
            font-size: clamp(2rem,4vw,3rem);
        }
        .section-title p { margin: 0; color: #475569; max-width: 650px; }
        .section-card {
            background: rgba(255,255,255,0.72);
            border: 1px solid rgba(148,163,184,0.2);
            border-radius: 28px; box-shadow: var(--shadow);
            backdrop-filter: blur(16px); overflow: hidden;
        }
        .toolbar {
            display: flex; justify-content: space-between; align-items: center;
            gap: 1rem; padding: 1rem 1.25rem;
            border-bottom: 1px solid var(--line);
            background: rgba(248,250,252,0.95);
        }
        .toolbar .hint { color: #64748b; font-size: 0.95rem; }
        .auction-grid {
            display: grid;
            grid-template-columns: repeat(3,minmax(0,1fr));
            gap: 1.2rem; padding: 1.25rem;
        }
        .auction-card {
            position: relative; overflow: hidden; border-radius: 22px;
            background: var(--surface); border: 1px solid rgba(148,163,184,0.18);
            box-shadow: 0 14px 35px rgba(15,23,42,0.08);
            cursor: pointer;
            transition: transform 180ms ease, box-shadow 180ms ease, border-color 180ms ease;
        }
        .auction-card:hover {
            transform: translateY(-6px);
            box-shadow: 0 24px 50px rgba(15,23,42,0.15);
            border-color: rgba(245,158,11,0.35);
        }
        .auction-image {
            aspect-ratio: 4/3; width: 100%; object-fit: cover; display: block;
        }
        .auction-image-placeholder {
            aspect-ratio: 4/3; width: 100%;
            display: flex; align-items: center; justify-content: center;
            background: linear-gradient(135deg,#f1f5f9,#e2e8f0);
            color: #94a3b8; font-size: 2.5rem;
        }
        .auction-body { padding: 1rem 1rem 1.15rem; }
        .auction-title { margin: 0 0 0.45rem; font-size: 1.1rem; line-height: 1.35; font-weight: 700; }
        .auction-meta { display: grid; gap: 0.35rem; color: #475569; font-size: 0.92rem; margin-bottom: 1rem; }
        .auction-meta strong { color: #0f172a; }
        .auction-actions { display: flex; align-items: center; justify-content: space-between; gap: 0.75rem; }
        .bid-chip {
            display: inline-flex; align-items: center;
            border-radius: 999px; padding: 0.48rem 0.8rem;
            background: #fff7ed; color: #c2410c; font-weight: 700; font-size: 0.85rem;
        }
        .btn-small {
            padding: 0.72rem 1rem; border-radius: 999px;
            background: #0f172a; color: #fff; font-family: inherit;
            font-weight: 700; font-size: 0.88rem;
        }
        .timer { font-weight: 700; color: #f59e0b; }
        .empty-auctions {
            text-align: center; padding: 4rem 1rem;
            color: #94a3b8; font-size: 1.1rem;
        }
        .hidden { display: none !important; }
        .contact-grid { display: grid; grid-template-columns: 1fr 1.15fr; gap: 1.3rem; }
        .contact-card, .form-card {
            border-radius: 24px; background: rgba(255,255,255,0.85);
            border: 1px solid rgba(148,163,184,0.2);
            box-shadow: var(--shadow); overflow: hidden;
        }
        .contact-card { padding: 1.4rem; }
        .contact-item { padding: 0.95rem 0; border-bottom: 1px solid rgba(148,163,184,0.15); }
        .contact-item:last-child { border-bottom: 0; }
        .contact-item span { display: block; color: #64748b; font-size: 0.88rem; margin-bottom: 0.25rem; }
        .contact-form { padding: 1.4rem; display: grid; gap: 1rem; }
        .field { display: grid; gap: 0.45rem; }
        .field label { font-weight: 700; color: #0f172a; }
        .field input, .field textarea {
            width: 100%; padding: 0.9rem 1rem; border-radius: 16px;
            border: 1px solid rgba(148,163,184,0.28); background: #fff;
            font: inherit; outline: none;
            transition: border-color 180ms ease, box-shadow 180ms ease;
        }
        .field input:focus, .field textarea:focus {
            border-color: rgba(245,158,11,0.8);
            box-shadow: 0 0 0 4px rgba(245,158,11,0.14);
        }
        .field textarea { min-height: 150px; resize: vertical; }
        .status { min-height: 1.25rem; color: #166534; font-weight: 700; }
        .footer {
            padding: 1.4rem 1.5rem;
            border-top: 1px solid rgba(148,163,184,0.18);
            background: rgba(15,23,42,0.96);
            color: rgba(226,232,240,0.92);
        }
        .footer-shell {
            width: min(1200px,100%); margin: 0 auto;
            display: flex; align-items: center;
            justify-content: space-between; gap: 1rem; flex-wrap: wrap;
        }
        .footer-links { display: flex; gap: 1rem; flex-wrap: wrap; }
        .footer-links a { color: #e2e8f0; }
        .section-anchor { scroll-margin-top: 110px; }
        @media (max-width: 1024px) {
            .auction-grid { grid-template-columns: repeat(2,minmax(0,1fr)); }
            .contact-grid { grid-template-columns: 1fr; }
        }
        @media (max-width: 768px) {
            .topbar { padding: 1rem; align-items: flex-start; flex-direction: column; }
            .topbar-actions { width: 100%; }
            .searchbar, .searchbar input { width: 100%; min-width: 0; }
            .hero { padding-top: 150px; }
            .hero-stats { grid-template-columns: 1fr; }
            .auction-grid { grid-template-columns: 1fr; }
            .contact-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
<form id="form1" runat="server">

<header class="topbar">
    <a href="#home" class="brand">
        <span class="brand-mark">A</span>
        <span>Auction Management System</span>
    </a>
    <div class="topbar-actions">
        <div class="searchbar" role="search">
            <input id="searchInput" type="search" placeholder="Search auctions, brands, categories" />
            <button type="button" id="searchButton">Search</button>
        </div>
        <a href="#contact" class="nav-link btn-ghost">Contact Us</a>
        <a href="Register.aspx" class="nav-link btn-ghost">Sign Up</a>
        <a href="Login.aspx" class="nav-link btn-accent">Login</a>
    </div>
</header>

<main id="home">
    <section class="hero section-anchor" aria-label="Hero section">
        <div class="hero-inner">
            <span class="eyebrow">Live online bidding marketplace</span>
            <h1>Bid Smart. Win Big.</h1>
            <p>Participate in online auctions and win products at the best prices.</p>
            <div class="hero-actions">
                <a href="#auctions" class="btn btn-accent">Browse Auctions</a>
                <a href="#contact" class="btn btn-ghost">Contact Support</a>
            </div>
            <div class="hero-stats">
                <div class="stat">
                    <strong><asp:Label ID="lblActiveCount" runat="server">0</asp:Label></strong>
                    Active auction listings
                </div>
                <div class="stat">
                    <strong>24/7</strong>
                    Live bidding updates
                </div>
                <div class="stat">
                    <strong>Best</strong>
                    Deals from trusted sellers
                </div>
            </div>
        </div>
    </section>

    <section id="auctions" class="section section-anchor">
        <div class="section-shell">
            <div class="section-title">
                <div>
                    <h2>Featured Auctions</h2>
                    <p>Browse trending products and jump into the bidding room with one click.</p>
                </div>
            </div>
            <div class="section-card">
                <div class="toolbar">
                    <div>
                        <strong>Marketplace</strong>
                        <div class="hint">Click any product or Place Bid to continue.</div>
                    </div>
                    <div id="resultsCount" class="hint"></div>
                </div>
                <div class="auction-grid" id="auctionGrid">
                    <asp:Repeater ID="rptAuctions" runat="server">
                        <ItemTemplate>
                            <article class="auction-card"
                                data-auction-id='<%# Eval("auction_id") %>'
                                data-title='<%# Eval("title") %>'
                                data-tags='<%# Eval("category") %>'
                                tabindex="0"
                                onclick="goToAuction(<%# Eval("auction_id") %>)"
                                onkeydown="if(event.key==='Enter'||event.key===' '){goToAuction(<%# Eval("auction_id") %>);}">

                                <%# (Eval("image_data") == DBNull.Value || Eval("image_data") == null)
                                    ? "<div class=\"auction-image-placeholder\">🖼️</div>"
                                    : "<img class=\"auction-image\" src=\"AuctionImage.ashx?id=" + Eval("auction_id") + "\" alt=\"" + Eval("title") + "\" />" %>

                                <div class="auction-body">
                                    <h3 class="auction-title"><%# Eval("title") %></h3>
                                    <div class="auction-meta">
                                        <div><strong>Current Price:</strong> Rs <%# string.Format("{0:F2}", Eval("current_price")) %></div>
                                        <div><strong>Category:</strong> <%# Eval("category") %></div>
                                        <div><strong>Hosted by:</strong> <%# Eval("seller_name") %></div>
                                        <div class="timer"
                                             data-end='<%# string.Format("{0:yyyy-MM-ddTHH:mm:ss}", Eval("end_time")) %>'>
                                            Loading...
                                        </div>
                                    </div>
                                    <div class="auction-actions">
                                        <span class="bid-chip"><%# Eval("category") %></span>
                                        <button type="button" class="btn btn-small"
                                            onclick="event.stopPropagation();goToAuction(<%# Eval("auction_id") %>);">
                                            Place Bid
                                        </button>
                                    </div>
                                </div>
                            </article>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
                <asp:Panel ID="pnlEmpty" runat="server" Visible="false">
                    <div class="empty-auctions">No active auctions right now. Check back soon!</div>
                </asp:Panel>
            </div>
        </div>
    </section>

    <section id="contact" class="section section-anchor">
        <div class="section-shell">
            <div class="section-title">
                <div>
                    <h2>Contact Us</h2>
                    <p>Reach out for support, seller onboarding, or partnership inquiries.</p>
                </div>
            </div>
            <div class="contact-grid">
                <div class="contact-card">
                    <div class="contact-item"><span>Email</span>support@auctionms.com</div>
                    <div class="contact-item"><span>Phone</span>+92 333 3930747 </div>
                    <div class="contact-item"><span>Address</span>Bahria University Software Department, Karachi, Pakistan</div>
                </div>
                <div class="form-card contact-form">
                    <div class="field">
                        <label>Name</label>
                        <input type="text" placeholder="Your name" id="cName" />
                    </div>
                    <div class="field">
                        <label>Email</label>
                        <input type="email" placeholder="you@example.com" id="cEmail" />
                    </div>
                    <div class="field">
                        <label>Message</label>
                        <textarea placeholder="Write your message here" id="cMsg"></textarea>
                    </div>
                    <button type="button" class="btn btn-accent"
                        style="border-radius:16px;" onclick="submitContact()">Send Message</button>
                    <div id="formStatus" class="status"></div>
                </div>
            </div>
        </div>
    </section>
</main>

<footer class="footer">
    <div class="footer-shell">
        <div>Copyright 2026 Auction Management System. All rights reserved.</div>
        <div class="footer-links">
            <a href="#home">Home</a>
            <a href="#auctions">Auctions</a>
            <a href="#contact">Contact</a>
        </div>
    </div>
</footer>

</form>

<script>
    function goToAuction(id) {
        window.location.href = 'AuctionWebForm.aspx?id=' + id;
    }

    // Countdown timers
    function updateTimers() {
        document.querySelectorAll('.timer[data-end]').forEach(function (el) {
            var end = new Date(el.dataset.end);
            var diff = end - new Date();
            if (diff <= 0) { el.innerText = 'Ended'; el.style.color = '#94a3b8'; return; }
            var h = Math.floor(diff / 3600000);
            var m = Math.floor((diff % 3600000) / 60000);
            var s = Math.floor((diff % 60000) / 1000);
            el.innerText = h + 'h ' + m + 'm ' + s + 's remaining';
        });
    }
    setInterval(updateTimers, 1000);
    updateTimers();
    var cards = Array.from(document.querySelectorAll('.auction-card'));
    var searchInput = document.getElementById('searchInput');
    var resultsCount = document.getElementById('resultsCount');

    function updateCount() {
        var visible = cards.filter(function (c) { return !c.classList.contains('hidden'); }).length;
        resultsCount.textContent = visible + ' auction' + (visible === 1 ? '' : 's') + ' available';
    }

    function filterCards() {
        var q = (searchInput.value || '').toLowerCase().trim();
        cards.forEach(function (card) {
            var title = (card.dataset.title || '').toLowerCase();
            var tags = (card.dataset.tags || '').toLowerCase();
            card.classList.toggle('hidden', q.length > 0 && !title.includes(q) && !tags.includes(q));
        });
        updateCount();
    }

    document.getElementById('searchButton').addEventListener('click', filterCards);
    searchInput.addEventListener('input', filterCards);
    searchInput.addEventListener('keydown', function (e) {
        if (e.key === 'Enter') { e.preventDefault(); filterCards(); }
    });

    updateCount();

    function submitContact() {
        document.getElementById('formStatus').textContent = 'Thanks for reaching out. We will respond shortly.';
    }
</script>
</body>
</html>