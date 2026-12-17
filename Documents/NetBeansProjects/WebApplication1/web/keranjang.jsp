<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%!
    // Pengganti DriverManager: pakai nilai default jika environment variable kosong
    private static class DriverManager {
        static Connection getConnection(String url, String user, String pass) throws SQLException {
            if (url == null)  url  = "jdbc:mysql://localhost:3306/dbweb";
            if (user == null) user = "root";
            if (pass == null) pass = "";
            return java.sql.DriverManager.getConnection(url, user, pass);
        }
    }

    // Escape teks dari database agar aman ditampilkan di HTML
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }

    // Format harga: 7800000 -> 7.800.000
    private String rupiah(long n) {
        return String.format("%,d", n).replace(',', '.');
    }
%>
<%
    if ("true".equals(request.getParameter("logout"))) {
        session.invalidate();
        response.sendRedirect("login.jsp");
        return;
    }

    String email = (String) session.getAttribute("email");
    String role = (String) session.getAttribute("role");

    if (email == null || !"user".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>FurniCraft - Keranjang</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --ink: #111a24;
            --ink-2: #1a2633;
            --ink-3: #243445;
            --ink-text: #9fb0c2;
            --oak: #d4a05a;
            --oak-deep: #a8742c;
            --paper: #f3f5f4;
            --card: #ffffff;
            --tint: #e6ebf1;
            --line: #e0e5e3;
            --text: #16212c;
            --muted: #6b7885;
            --danger: #b5432f;
            --font: 'Plus Jakarta Sans', 'Segoe UI', Arial, sans-serif;
            --gutter: clamp(20px, 4vw, 64px); /* jarak kiri-kanan halaman */
        }
        * { box-sizing: border-box; }
        html { scroll-behavior: smooth; }

        body {
            margin: 0;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            font-family: var(--font);
            color: var(--text);
            background: var(--paper);
        }

        a:focus-visible, button:focus-visible, input:focus-visible, textarea:focus-visible {
            outline: 2px solid var(--oak);
            outline-offset: 2px;
        }

        /* ===== Hero ===== */
        .hero {
            position: relative;
            overflow: hidden;
            color: #fff;
            background:
                radial-gradient(ellipse 55% 60% at 68% 55%, rgba(212, 160, 90, .16) 0%, transparent 70%),
                linear-gradient(180deg, var(--ink-2) 0%, var(--ink) 100%);
        }
        .hero-pattern {
            position: absolute; inset: 0;
            width: 100%; height: 100%;
            opacity: .07;
            pointer-events: none;
        }
        .pendants {
            position: absolute; top: 0; right: 4%;
            width: 52%; max-width: 640px; height: auto;
            pointer-events: none;
        }

        /* Navigasi atas */
        .nav {
            position: relative;
            z-index: 5;
            width: 100%;
            padding: 22px var(--gutter);
            display: flex;
            align-items: center;
            gap: 32px;
        }
        .brand { display: flex; align-items: center; gap: 12px; color: #fff; text-decoration: none; }
        .brand-mark {
            width: 38px; height: 38px; border-radius: 11px;
            background: var(--oak); color: var(--ink);
            display: flex; align-items: center; justify-content: center;
            font-weight: 800; font-size: 18px;
        }
        .brand-name { font-weight: 700; font-size: 18px; line-height: 1.15; }
        .brand-name small { display: block; font-weight: 400; font-size: 11px; color: var(--ink-text); }

        .nav-links {
            margin-left: auto;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        .nav-links a {
            color: #dbe3ea;
            text-decoration: none;
            font-size: 14px;
            font-weight: 500;
            padding: 8px 14px;
            border-radius: 999px;
            transition: background .15s, color .15s;
        }
        .nav-links a:hover { background: rgba(255,255,255,.08); color: #fff; }
        .nav-links a.aktif { color: var(--oak); }
        .nav-links a.keluar {
            margin-left: 8px;
            border: 1px solid var(--oak);
            color: var(--oak);
            padding: 8px 20px;
        }
        .nav-links a.keluar:hover { background: var(--oak); color: var(--ink); }

        .menu-btn {
            display: none;
            margin-left: auto;
            width: 42px; height: 42px;
            border-radius: 10px;
            border: 1px solid rgba(255,255,255,.18);
            background: transparent;
            color: #fff;
            cursor: pointer;
            align-items: center; justify-content: center;
        }
        .ic { width: 20px; height: 20px; fill: none; stroke: currentColor; stroke-width: 1.9; stroke-linecap: round; stroke-linejoin: round; }

        /* Judul halaman (hero ringkas) */
        .hero-body {
            position: relative;
            z-index: 2;
            width: 100%;
            padding: 28px var(--gutter) 56px;
        }
        .hero-body h1 {
            margin: 0 0 12px;
            font-size: clamp(1.8rem, 3.6vw, 2.8rem);
            font-weight: 800;
            letter-spacing: -.02em;
            line-height: 1.1;
        }
        .hero-body p { margin: 0; max-width: 520px; color: var(--ink-text); font-size: 15px; line-height: 1.65; }

        /* ===== Konten ===== */
        main {
            flex: 1;
            width: 100%;
            padding: 44px var(--gutter) 72px;
        }

        .layout {
            display: grid;
            grid-template-columns: minmax(0, 1fr) 380px;
            gap: 28px;
            align-items: start;
        }

        .section-title {
            display: flex;
            align-items: baseline;
            justify-content: space-between;
            gap: 12px;
            margin: 0 0 18px;
        }
        .section-title h2 {
            margin: 0;
            font-size: 22px;
            font-weight: 800;
            letter-spacing: -.01em;
            color: var(--ink-2);
        }
        .section-title span { font-size: 13px; color: var(--muted); }

        .panel {
            background: var(--card);
            border: 1px solid var(--line);
            border-radius: 14px;
            padding: 22px;
        }

        /* ===== Tabel keranjang ===== */
        .table-wrap { overflow-x: auto; }

        .cart-table { width: 100%; border-collapse: collapse; }

        .cart-table th,
        .cart-table td {
            padding: 14px 12px;
            border-bottom: 1px solid var(--line);
            text-align: center;
            font-size: 14px;
        }

        .cart-table th {
            background: var(--tint);
            color: var(--ink-2);
            font-weight: 700;
            font-size: 13px;
        }
        .cart-table th:first-child { border-radius: 10px 0 0 10px; }
        .cart-table th:last-child { border-radius: 0 10px 10px 0; }

        .cart-table td.nama { text-align: left; font-weight: 700; color: var(--ink-2); }
        .cart-table td.angka { white-space: nowrap; }
        .cart-table .price-unit { font-size: 12px; color: var(--muted); }
        .cart-table .kosong { padding: 36px 12px; color: var(--muted); }

        .total-row td {
            font-weight: 800;
            font-size: 15px;
            color: var(--ink-2);
            border-bottom: none;
            padding-top: 18px;
        }
        .total-row td.total-nilai { color: var(--oak-deep); font-size: 18px; }

        .btn-delete {
            background: transparent;
            color: var(--danger);
            padding: 7px 16px;
            border: 1px solid var(--danger);
            border-radius: 999px;
            font-family: inherit;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            transition: background .15s, color .15s;
        }
        .btn-delete:hover { background: var(--danger); color: #fff; }

        /* ===== Form checkout ===== */
        .checkout-form { position: sticky; top: 24px; }
        .checkout-form h2 { margin: 0 0 4px; font-size: 20px; font-weight: 800; color: var(--ink-2); }
        .checkout-form .sub { margin: 0 0 6px; font-size: 13px; color: var(--muted); }

        .checkout-form label.lbl {
            display: block;
            margin: 16px 0 6px;
            font-size: 13px;
            font-weight: 700;
            color: var(--ink-2);
        }

        .checkout-form input[type="text"],
        .checkout-form textarea {
            width: 100%;
            padding: 11px 12px;
            border: 1px solid var(--line);
            border-radius: 10px;
            background: #fff;
            font-family: inherit;
            font-size: 14px;
            color: var(--text);
        }
        .checkout-form textarea { resize: vertical; }

        .radio-group { display: flex; gap: 12px; flex-wrap: wrap; }
        .radio-group label {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 10px 16px;
            border: 1px solid var(--line);
            border-radius: 10px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
        }
        .radio-group input { accent-color: var(--oak-deep); }

        .checkout-form input[type="submit"] {
            width: 100%;
            margin-top: 22px;
            padding: 13px 20px;
            border: none;
            border-radius: 999px;
            background: var(--oak);
            color: var(--ink);
            font-family: inherit;
            font-size: 14px;
            font-weight: 700;
            cursor: pointer;
            transition: background .15s;
        }
        .checkout-form input[type="submit"]:hover { background: #c8944e; }

        .error-msg { color: var(--danger); font-size: 14px; }

        .footer { padding: 22px var(--gutter) 30px; text-align: center; font-size: 12px; color: var(--muted); border-top: 1px solid var(--line); }

        /* ===== Responsif ===== */
        @media (max-width: 960px) {
            .pendants { width: 90%; right: 0; opacity: .6; }
            .layout { grid-template-columns: 1fr; }
            .checkout-form { position: static; }
        }
        @media (max-width: 820px) {
            .menu-btn { display: flex; }
            .nav { flex-wrap: wrap; padding: 18px 20px; }
            .nav-links {
                display: none;
                width: 100%;
                margin: 8px 0 0;
                flex-direction: column;
                align-items: stretch;
                gap: 2px;
                padding: 10px;
                border-radius: 14px;
                background: rgba(255,255,255,.06);
            }
            .nav.buka .nav-links { display: flex; }
            .nav-links a { padding: 12px 14px; border-radius: 10px; }
            .nav-links a.keluar { margin: 6px 0 0; text-align: center; }
        }
        @media (max-width: 560px) {
            .hero-body { padding: 8px 20px 40px; }
            main { padding: 32px 20px 56px; }
            .panel { padding: 14px; }
            .cart-table th, .cart-table td { padding: 10px 8px; font-size: 13px; }
            .section-title { flex-direction: column; gap: 4px; }
        }
        @media (prefers-reduced-motion: reduce) {
            html { scroll-behavior: auto; }
            * { transition: none !important; }
        }
    </style>
</head>
<body>

<header class="hero">
    <!-- Pola ikon furnitur tipis di latar -->
    <svg class="hero-pattern" aria-hidden="true" xmlns="http://www.w3.org/2000/svg">
        <defs>
            <pattern id="furnPattern" width="400" height="300" patternUnits="userSpaceOnUse">
                <g fill="none" stroke="#d4a05a" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <g transform="translate(24 26) rotate(-8)"><path d="M8 0V30M8 30H38M8 30V56M38 30V56M8 6H22M8 16H22"/></g>
                    <g transform="translate(150 20) rotate(6)"><path d="M10 0H34L40 22H4ZM22 22V50M12 52H32"/></g>
                    <g transform="translate(262 28) rotate(-4)"><rect width="46" height="36" rx="2"/><rect x="6" y="6" width="34" height="24"/><path d="M8 26L18 16L26 22L32 14L38 26"/></g>
                    <g transform="translate(36 128) rotate(4)"><rect width="44" height="58"/><path d="M0 19H44M0 38H44M8 6V19M14 9V19M20 6V19"/></g>
                    <g transform="translate(150 146) rotate(-3)"><path d="M2 20Q2 8 14 8H50Q62 8 62 20V40H2ZM2 28H62M10 40V48M54 40V48"/></g>
                    <g transform="translate(300 160) rotate(5)"><path d="M12 34L16 54H32L36 34ZM24 34C16 20 8 16 4 6C16 8 24 18 24 34ZM24 34C30 18 38 12 46 6C40 20 32 28 24 34Z"/></g>
                </g>
            </pattern>
        </defs>
        <rect width="100%" height="100%" fill="url(#furnPattern)"/>
    </svg>

    <!-- Lampu gantung -->
    <svg class="pendants" aria-hidden="true" viewBox="0 0 640 170" xmlns="http://www.w3.org/2000/svg" fill="none" stroke-linecap="round" stroke-linejoin="round">
        <g stroke="#d4a05a" stroke-width="2.5">
            <line x1="150" y1="0" x2="150" y2="58"/>
            <path d="M118 98Q118 60 150 60Q182 60 182 98Z" fill="rgba(212,160,90,.22)"/>
            <circle cx="150" cy="106" r="5" fill="#d4a05a"/>
            <circle cx="150" cy="106" r="26" fill="rgba(212,160,90,.1)" stroke="none"/>
            <line x1="400" y1="0" x2="400" y2="84"/>
            <path d="M362 128Q362 86 400 86Q438 86 438 128Z" fill="rgba(212,160,90,.22)"/>
            <circle cx="400" cy="136" r="5" fill="#d4a05a"/>
            <circle cx="400" cy="136" r="30" fill="rgba(212,160,90,.1)" stroke="none"/>
            <line x1="570" y1="0" x2="570" y2="48"/>
            <path d="M542 84Q542 50 570 50Q598 50 598 84Z" fill="rgba(212,160,90,.22)"/>
            <circle cx="570" cy="92" r="5" fill="#d4a05a"/>
        </g>
    </svg>

    <nav class="nav" id="nav" aria-label="Navigasi utama">
        <a href="user.jsp" class="brand">
            <span class="brand-mark">A</span>
            <span class="brand-name">FurniCraft<small>Furniture &amp; Interior</small></span>
        </a>
        <button type="button" class="menu-btn" id="menuBtn" aria-label="Buka menu" aria-expanded="false" aria-controls="navLinks">
            <svg class="ic" viewBox="0 0 24 24"><path d="M4 7h16M4 12h16M4 17h16"/></svg>
        </button>
        <div class="nav-links" id="navLinks">
            <a href="user.jsp">Beranda</a>
            <a href="user.jsp#tentang">Tentang Kami</a>
            <a href="user.jsp#produk">Produk</a>
            <a href="keranjang.jsp" class="aktif" aria-current="page">Keranjang</a>
            <a href="riwayatuser.jsp">Riwayat</a>
            <a href="profil.jsp">Profil</a>
            <a href="keranjang.jsp?logout=true" class="keluar">Keluar</a>
        </div>
    </nav>

    <div class="hero-body">
        <h1>Keranjang Belanja Anda</h1>
        <p>Periksa kembali pesanan sebelum checkout.</p>
    </div>
</header>

<main>
    <div class="layout">

        <!-- Isi keranjang -->
        <section aria-labelledby="judulKeranjang">
            <div class="section-title">
                <h2 id="judulKeranjang">Isi Keranjang</h2>
                <span>Harga per 1 unit, subtotal dihitung otomatis</span>
            </div>

            <div class="panel">
            <%
                long total = 0;
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    Connection conn = DriverManager.getConnection(
    System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));

                    // Data produk diambil dari tabel PRODUK (sama dengan user.jsp)
                    PreparedStatement ps = conn.prepareStatement(
                        "SELECT k.id, p.nama_barang, p.harga_satuan AS harga, k.jumlah, " +
                        "(p.harga_satuan * k.jumlah) AS subtotal " +
                        "FROM keranjang k JOIN produk p ON k.id_barang = p.id " +
                        "WHERE k.email = ? ORDER BY k.id");
                    ps.setString(1, email);
                    ResultSet rs = ps.executeQuery();
            %>
                <div class="table-wrap">
                <table class="cart-table">
                    <tr>
                        <th>No</th>
                        <th>Nama Barang</th>
                        <th>Harga</th>
                        <th>Jumlah</th>
                        <th>Subtotal</th>
                        <th>Aksi</th>
                    </tr>
                    <%
                        int no = 1;
                        while (rs.next()) {
                            total += rs.getLong("subtotal");
                    %>
                    <tr>
                        <td><%= no++ %></td>
                        <td class="nama"><%= esc(rs.getString("nama_barang")) %></td>
                        <td class="angka">Rp <%= rupiah(rs.getLong("harga")) %> <span class="price-unit">/ unit</span></td>
                        <td><%= rs.getInt("jumlah") %></td>
                        <td class="angka">Rp <%= rupiah(rs.getLong("subtotal")) %></td>
                        <td>
                            <form action="hapuskeranjang.jsp" method="post">
                                <input type="hidden" name="id" value="<%= rs.getInt("id") %>">
                                <button type="submit" class="btn-delete">Hapus</button>
                            </form>
                        </td>
                    </tr>
                    <%
                        }
                        if (no == 1) {
                    %>
                    <tr>
                        <td colspan="6" class="kosong">Keranjang Anda masih kosong.</td>
                    </tr>
                    <%
                        }
                        rs.close();
                        ps.close();
                        conn.close();
                    %>
                    <tr class="total-row">
                        <td colspan="4">Total</td>
                        <td colspan="2" class="total-nilai">Rp <%= rupiah(total) %></td>
                    </tr>
                </table>
                </div>
            <%
                } catch (Exception e) {
                    out.println("<p class='error-msg'>Error: " + esc(e.getMessage()) + "</p>");
                }
            %>
            </div>
        </section>

        <!-- Form checkout -->
        <aside class="panel checkout-form" aria-labelledby="judulCheckout">
            <h2 id="judulCheckout">Form Checkout</h2>
            <p class="sub">Lengkapi data pengiriman Anda.</p>
            <form method="post" action="prosescheckout.jsp">
                <label class="lbl" for="nama_penerima">Nama Penerima</label>
                <input type="text" id="nama_penerima" name="nama_penerima" required>

                <label class="lbl" for="alamat">Alamat Pengiriman</label>
                <textarea id="alamat" name="alamat" rows="3" required></textarea>

                <label class="lbl" id="lblBayar">Metode Pembayaran</label>
                <div class="radio-group" role="radiogroup" aria-labelledby="lblBayar">
                    <label><input type="radio" name="metode_pembayaran" value="COD" checked> COD</label>
                    <label><input type="radio" name="metode_pembayaran" value="Transfer"> Transfer</label>
                </div>

                <%-- Nilai mentah (tanpa titik) agar bisa diproses di prosescheckout.jsp --%>
                <input type="hidden" name="total_harga" value="<%= total %>">
                <input type="submit" value="Proses Checkout" <%= total == 0 ? "disabled" : "" %>>
            </form>
        </aside>

    </div>
</main>

<footer class="footer">&copy; FurniCraft - Furniture &amp; Interior</footer>

<script>
    (function () {
        // Menu mobile
        var nav = document.getElementById('nav');
        var btn = document.getElementById('menuBtn');
        btn.addEventListener('click', function () {
            var buka = nav.classList.toggle('buka');
            btn.setAttribute('aria-expanded', buka ? 'true' : 'false');
        });
    })();
</script>

</body>
</html>
