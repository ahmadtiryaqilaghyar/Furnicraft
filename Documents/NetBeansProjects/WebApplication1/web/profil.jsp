<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page session="true" %>
<%!
    // Escape teks dari database agar aman ditampilkan di HTML
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
<%
    String email = (String) session.getAttribute("email");
    String role = (String) session.getAttribute("role");

    // Proses logout jika tombol logout ditekan
    if ("logout".equals(request.getParameter("aksi"))) {
        session.invalidate();
        response.sendRedirect("login.jsp");
        return;
    }

    // Cek login user
    if (email == null || !"user".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }

    request.setCharacterEncoding("UTF-8");

    String nama = "", password = "";

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection(
    System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));
        PreparedStatement pst = conn.prepareStatement("SELECT nama, password FROM users WHERE email = ?");
        pst.setString(1, email);
        ResultSet rs = pst.executeQuery();
        if (rs.next()) {
            nama = rs.getString("nama");
            password = rs.getString("password");
        }
        rs.close();
        pst.close();
        conn.close();
    } catch (Exception e) {
        out.println("Error: " + esc(e.getMessage()));
    }

    // Handle update profile
    if ("POST".equalsIgnoreCase(request.getMethod()) && request.getParameter("update") != null) {
        String newNama = request.getParameter("nama");
        String newPass = request.getParameter("password");

        try {
            Connection conn = DriverManager.getConnection(
    System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));
            PreparedStatement updatePst = conn.prepareStatement("UPDATE users SET nama = ?, password = ? WHERE email = ?");
            updatePst.setString(1, newNama);
            updatePst.setString(2, newPass);
            updatePst.setString(3, email); // email dari session, bukan dari form
            updatePst.executeUpdate();
            updatePst.close();
            conn.close();

            // update data yang ditampilkan
            nama = newNama;
            password = newPass;

            request.setAttribute("updateSuccess", true);
        } catch (Exception e) {
            out.println("Gagal update: " + esc(e.getMessage()));
        }
    }

    String inisial = (nama == null || nama.trim().isEmpty()) ? "?" : nama.trim().substring(0, 1).toUpperCase();
%>

<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>FurniCraft - Profil</title>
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

        a:focus-visible, button:focus-visible, input:focus-visible {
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
            grid-template-columns: 320px minmax(0, 1fr);
            gap: 28px;
            align-items: start;
        }

        .panel {
            background: var(--card);
            border: 1px solid var(--line);
            border-radius: 14px;
            padding: 22px;
        }

        /* Kartu ringkasan akun */
        .akun { text-align: center; position: sticky; top: 24px; }
        .avatar {
            width: 84px; height: 84px;
            margin: 6px auto 14px;
            border-radius: 50%;
            background: var(--oak); color: var(--ink);
            display: flex; align-items: center; justify-content: center;
            font-size: 34px; font-weight: 800;
        }
        .akun h2 { margin: 0 0 4px; font-size: 20px; font-weight: 800; color: var(--ink-2); word-break: break-word; }
        .akun p { margin: 0; font-size: 13px; color: var(--muted); word-break: break-all; }

        /* Form */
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

        .success-message {
            margin-bottom: 20px;
            padding: 12px 14px;
            border-radius: 10px;
            background: #dcefe2;
            color: #26573a;
            font-size: 14px;
            font-weight: 700;
        }

        .form-group { margin-bottom: 18px; }
        .form-group label {
            display: block;
            margin-bottom: 6px;
            font-size: 13px;
            font-weight: 700;
            color: var(--ink-2);
        }
        .form-group input[type="text"],
        .form-group input[type="email"],
        .form-group input[type="password"] {
            width: 100%;
            padding: 11px 12px;
            border: 1px solid var(--line);
            border-radius: 10px;
            background: #fff;
            font-family: inherit;
            font-size: 14px;
            color: var(--text);
        }
        .form-group input:disabled,
        .form-group input[readonly] {
            background: var(--paper);
            color: var(--muted);
            cursor: not-allowed;
        }
        .form-group input:focus:not(:disabled):not([readonly]) { border-color: var(--oak); }

        .btn-group { margin-top: 24px; }
        .btn-action {
            padding: 12px 28px;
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
        .btn-action:hover { background: #c8944e; }

        .footer { padding: 22px var(--gutter) 30px; text-align: center; font-size: 12px; color: var(--muted); border-top: 1px solid var(--line); }

        /* ===== Responsif ===== */
        @media (max-width: 960px) {
            .pendants { width: 90%; right: 0; opacity: .6; }
            .layout { grid-template-columns: 1fr; }
            .akun { position: static; }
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
            .panel { padding: 16px; }
            .btn-action { width: 100%; }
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
            <a href="keranjang.jsp">Keranjang</a>
            <a href="riwayatuser.jsp">Riwayat</a>
            <a href="profil.jsp" class="aktif" aria-current="page">Profil</a>
            <a href="profil.jsp?aksi=logout" class="keluar">Keluar</a>
        </div>
    </nav>

    <div class="hero-body">
        <h1>Profil Saya</h1>
        <p>Kelola informasi akun Anda.</p>
    </div>
</header>

<main>
    <div class="layout">

        <!-- Ringkasan akun -->
        <aside class="panel akun" aria-label="Ringkasan akun">
            <div class="avatar" aria-hidden="true"><%= esc(inisial) %></div>
            <h2>Halo, <%= esc(nama) %></h2>
            <p><%= esc(email) %></p>
        </aside>

        <!-- Form profil -->
        <section aria-labelledby="judulProfil">
            <div class="section-title">
                <h2 id="judulProfil">Informasi Profil</h2>
                <span>Email tidak dapat diubah</span>
            </div>

            <div class="panel">
                <% if (request.getAttribute("updateSuccess") != null) { %>
                    <div class="success-message" role="status">Profil berhasil diperbarui!</div>
                <% } %>

                <form method="post" id="profileForm">
                    <input type="hidden" name="update" value="true">

                    <div class="form-group">
                        <label for="namaField">Nama</label>
                        <input type="text" name="nama" value="<%= esc(nama) %>" disabled id="namaField" required>
                    </div>

                    <div class="form-group">
                        <label for="emailField">Email</label>
                        <input type="email" name="email" value="<%= esc(email) %>" readonly id="emailField">
                    </div>

                    <div class="form-group">
                        <label for="passField">Password</label>
                        <input type="password" name="password" value="<%= esc(password) %>" disabled id="passField" required>
                    </div>

                    <div class="btn-group">
                        <button type="button" class="btn-action" onclick="enableEdit()" id="editBtn">Edit Profil</button>
                        <button type="submit" class="btn-action" style="display:none;" id="saveBtn">Simpan Perubahan</button>
                    </div>
                </form>
            </div>
        </section>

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

    function enableEdit() {
        document.getElementById("namaField").disabled = false;
        document.getElementById("passField").disabled = false;
        document.getElementById("editBtn").style.display = "none";
        document.getElementById("saveBtn").style.display = "inline-block";
    }
</script>

</body>
</html>
