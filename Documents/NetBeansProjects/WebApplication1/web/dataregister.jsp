<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page session="true" %>
<%!
    // Escape HTML supaya nama/email/password dari database aman ditampilkan
    static String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }
%>

<%
    if ("POST".equalsIgnoreCase(request.getMethod()) && request.getRequestURI().contains("dataregister.jsp")) {
        if (request.getParameter("logout") != null) {
            session.invalidate();
            response.sendRedirect("login.jsp");
            return;
        }
    }
%>

<%
    String email = (String) session.getAttribute("email");
    String role = (String) session.getAttribute("role");

    if (email == null || !"admin".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }

    String nama = "";
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection(
    System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));
        PreparedStatement pst = conn.prepareStatement("SELECT nama FROM users WHERE email = ?");
        pst.setString(1, email);
        ResultSet rs = pst.executeQuery();
        if (rs.next()) {
            nama = rs.getString("nama");
        }
        conn.close();
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    }

    String tampilNama = (nama == null || nama.trim().isEmpty()) ? "Admin" : nama.trim();
    String inisial = tampilNama.substring(0, 1).toUpperCase();

    // DELETE handler (dikirim lewat POST)
    String deleteEmail = request.getParameter("delete");
    if (deleteEmail != null && "POST".equalsIgnoreCase(request.getMethod())) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(
    System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));
            PreparedStatement pst = conn.prepareStatement("DELETE FROM users WHERE email = ?");
            pst.setString(1, deleteEmail);
            pst.executeUpdate();
            conn.close();
            response.sendRedirect("dataregister.jsp?success=delete");
            return;
        } catch (Exception e) {
            out.println("Delete Error: " + e.getMessage());
        }
    }

    // UPDATE handler
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String oldEmail = request.getParameter("oldEmail");
        String updateNama = request.getParameter("updateNama");
        String updateEmail = request.getParameter("updateEmail");
        String updatePass = request.getParameter("updatePass");

        if (oldEmail != null && updateNama != null && updateEmail != null && updatePass != null) {
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection conn = DriverManager.getConnection(
    System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));
                PreparedStatement pst = conn.prepareStatement("UPDATE users SET nama=?, email=?, password=? WHERE email=?");
                pst.setString(1, updateNama);
                pst.setString(2, updateEmail);
                pst.setString(3, updatePass);
                pst.setString(4, oldEmail);
                pst.executeUpdate();
                conn.close();
                response.sendRedirect("dataregister.jsp?success=update");
                return;
            } catch (Exception e) {
                out.println("Update Error: " + e.getMessage());
            }
        }
    }
%>

<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Data Register</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,500;9..144,600;9..144,700&family=Manrope:wght@400;500;600;700&display=swap" rel="stylesheet">

    <style>
        :root {
            /* Material palette: walnut, brass, sage, stone */
            --walnut: #2a1d16;
            --walnut-2: #3a2a20;
            --walnut-3: #4d392b;
            --walnut-text: #c9b8a6;
            --brass: #c28f3e;
            --brass-deep: #96691f;
            --brass-soft: rgba(194, 143, 62, .16);
            --sage: #5f7d69;
            --sage-soft: #e3ece5;
            --stone: #eceee9;
            --card: #fbfbf9;
            --line: #dfe2dc;
            --text: #221a14;
            --muted: #75706a;
            --danger: #b8402f;
            --radius: 16px;
            --sidebar-w: 256px;
        }
        * { box-sizing: border-box; }

        body {
            margin: 0;
            font-family: 'Manrope', 'Segoe UI', sans-serif;
            background: var(--stone);
            color: var(--text);
            display: flex;
        }
        .ic { width: 20px; height: 20px; fill: none; stroke: currentColor; stroke-width: 1.7; stroke-linecap: round; stroke-linejoin: round; flex-shrink: 0; }

        /* ===== Sidebar (walnut dengan serat kayu) ===== */
        .sidebar {
            width: var(--sidebar-w);
            height: 100vh;
            position: fixed;
            inset: 0 auto 0 0;
            z-index: 30;
            display: flex;
            flex-direction: column;
            padding: 24px 14px 16px;
            color: var(--walnut-text);
            background:
                repeating-linear-gradient(92deg, rgba(255,255,255,.022) 0 2px, transparent 2px 9px),
                repeating-linear-gradient(88deg, rgba(0,0,0,.10) 0 1px, transparent 1px 23px),
                linear-gradient(180deg, var(--walnut-2) 0%, var(--walnut) 100%);
            transition: transform .25s ease;
        }
        .brand { display: flex; align-items: center; gap: 12px; padding: 2px 10px 28px; }
        .brand-mark {
            width: 42px; height: 42px; border-radius: 12px;
            background: var(--brass); color: var(--walnut);
            display: flex; align-items: center; justify-content: center;
        }
        .brand-mark .ic { width: 24px; height: 24px; stroke-width: 1.8; }
        .brand-name { color: #fff; font-family: 'Fraunces', Georgia, serif; font-weight: 600; font-size: 18px; line-height: 1.15; }
        .brand-name small { display: block; font-family: 'Manrope', sans-serif; font-weight: 500; font-size: 12px; color: var(--walnut-text); margin-top: 2px; }

        .nav { display: flex; flex-direction: column; gap: 4px; }
        .nav a {
            position: relative;
            display: flex; align-items: center; gap: 12px;
            padding: 11px 12px;
            border-radius: 10px;
            color: var(--walnut-text);
            text-decoration: none;
            font-size: 14px; font-weight: 500;
            transition: background .15s, color .15s;
        }
        .nav a:hover { background: var(--walnut-3); color: #fff; }
        .nav a.active { background: var(--brass-soft); color: #e6b865; font-weight: 600; }
        .nav a.active::before {
            content: ''; position: absolute; left: -14px; top: 9px; bottom: 9px;
            width: 4px; border-radius: 0 4px 4px 0; background: var(--brass);
        }
        .nav a:focus-visible, .logout-btn:focus-visible, .menu-btn:focus-visible,
        .btn:focus-visible, .close-btn:focus-visible, .reveal:focus-visible, .search input:focus-visible {
            outline: 2px solid var(--brass); outline-offset: 2px;
        }

        .sidebar-foot {
            margin-top: auto;
            display: flex; align-items: center; gap: 10px;
            padding: 12px;
            border-radius: 12px;
            background: rgba(0,0,0,.22);
            border: 1px solid rgba(255,255,255,.06);
        }
        .avatar {
            width: 38px; height: 38px; border-radius: 50%;
            background: var(--brass); color: var(--walnut);
            display: flex; align-items: center; justify-content: center;
            font-weight: 700; flex-shrink: 0;
        }
        .who { min-width: 0; flex: 1; }
        .who b { display: block; color: #fff; font-size: 13px; font-weight: 600; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .who span { display: block; font-size: 11px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .sidebar-foot form { margin: 0; }
        .logout-btn {
            width: 36px; height: 36px; border-radius: 10px;
            border: none; background: transparent; color: var(--walnut-text);
            display: flex; align-items: center; justify-content: center;
            cursor: pointer; transition: background .15s, color .15s;
        }
        .logout-btn:hover { background: var(--danger); color: #fff; }

        .scrim { display: none; position: fixed; inset: 0; background: rgba(20, 12, 8, .55); z-index: 20; }

        /* ===== Topbar mobile ===== */
        .topbar { display: none; }
        .menu-btn {
            width: 40px; height: 40px; border-radius: 10px;
            border: 1px solid var(--line); background: var(--card); color: var(--text);
            display: flex; align-items: center; justify-content: center; cursor: pointer;
        }

        /* ===== Konten ===== */
        .content {
            margin-left: var(--sidebar-w);
            padding: 28px 36px 44px;
            width: calc(100% - var(--sidebar-w));
            min-width: 0;
        }

        /* Banner halaman: satu momen yang paling diingat */
        .hero {
            position: relative;
            overflow: hidden;
            border-radius: 20px;
            padding: 30px 34px;
            margin-bottom: 22px;
            color: #fff;
            background:
                repeating-linear-gradient(95deg, rgba(255,255,255,.03) 0 2px, transparent 2px 11px),
                linear-gradient(120deg, var(--walnut-2) 0%, #4b382b 100%);
            min-height: 150px;
            display: flex; align-items: center;
        }
        .hero-text { position: relative; z-index: 1; max-width: 520px; }
        .hero h1 { margin: 0 0 8px; font-family: 'Fraunces', Georgia, serif; font-size: 32px; font-weight: 600; letter-spacing: -.01em; line-height: 1.1; }
        .hero p { margin: 0 0 16px; color: var(--walnut-text); font-size: 14px; line-height: 1.6; }
        .count-pill {
            display: inline-flex; align-items: center; gap: 8px;
            padding: 7px 14px; border-radius: 999px;
            background: rgba(255,255,255,.1); border: 1px solid rgba(255,255,255,.14);
            font-size: 13px; font-weight: 600; color: #f1e3cf;
        }
        .count-pill .dot { width: 8px; height: 8px; border-radius: 50%; background: var(--brass); }
        .hero-art {
            position: absolute; right: 28px; bottom: -6px;
            width: 270px; height: auto; color: var(--brass); opacity: .95;
        }
        .hero-art .soft { color: #6b543f; }

        .card {
            background: var(--card);
            border: 1px solid var(--line);
            border-radius: var(--radius);
            padding: 22px 24px;
            min-width: 0;
        }
        .card-head { display: flex; align-items: flex-end; justify-content: space-between; gap: 16px; flex-wrap: wrap; margin-bottom: 18px; }
        .card h3 { margin: 0 0 2px; font-family: 'Fraunces', Georgia, serif; font-size: 20px; font-weight: 600; }
        .card .sub { margin: 0; font-size: 13px; color: var(--muted); }

        .search { position: relative; width: 280px; max-width: 100%; }
        .search .ic { position: absolute; left: 12px; top: 50%; transform: translateY(-50%); width: 17px; height: 17px; color: var(--muted); pointer-events: none; }
        .search input {
            width: 100%; padding: 10px 12px 10px 38px;
            border: 1px solid var(--line); border-radius: 10px;
            background: #fff; color: var(--text);
            font-family: inherit; font-size: 13px;
        }
        .search input:focus { outline: none; border-color: var(--brass); box-shadow: 0 0 0 3px var(--brass-soft); }

        /* ===== Alert ===== */
        .alert {
            display: flex; align-items: center; gap: 10px;
            padding: 12px 16px; margin-bottom: 18px;
            border-radius: 12px; font-size: 13px; font-weight: 600;
            background: var(--sage-soft); color: #2f5240; border: 1px solid #c8dacd;
        }
        .alert .ic { width: 18px; height: 18px; }

        /* ===== Tabel ===== */
        .table-wrap { overflow-x: auto; }
        table { width: 100%; border-collapse: collapse; font-size: 14px; }
        th, td { padding: 14px 14px; text-align: left; border-bottom: 1px solid var(--line); white-space: nowrap; }
        th { font-size: 12px; font-weight: 600; color: var(--muted); background: #f1f2ee; }
        th:first-child { border-radius: 10px 0 0 10px; }
        th:last-child { border-radius: 0 10px 10px 0; }
        tbody tr:last-child td { border-bottom: none; }
        tbody tr[data-row]:hover td { background: #f6f6f2; }
        td.num { color: var(--muted); width: 52px; font-variant-numeric: tabular-nums; }
        td.empty { text-align: center; color: var(--muted); padding: 32px; }

        .person { display: flex; align-items: center; gap: 12px; }
        .chip {
            width: 36px; height: 36px; border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
            font-weight: 700; font-size: 14px; color: #fff; flex-shrink: 0;
            background: var(--walnut-3);
        }
        tbody tr:nth-child(4n+1) .chip { background: #6b4a34; }
        tbody tr:nth-child(4n+2) .chip { background: var(--sage); }
        tbody tr:nth-child(4n+3) .chip { background: var(--brass-deep); }
        tbody tr:nth-child(4n+4) .chip { background: #55677a; }
        .person b { font-weight: 600; }

        .pass { display: inline-flex; align-items: center; gap: 8px; }
        .pass code { font-family: inherit; letter-spacing: .08em; min-width: 72px; color: var(--muted); }
        .pass code.shown { letter-spacing: 0; color: var(--text); }
        .reveal {
            width: 30px; height: 30px; border-radius: 8px; border: none;
            background: transparent; color: var(--muted); cursor: pointer;
            display: flex; align-items: center; justify-content: center;
            transition: background .15s, color .15s;
        }
        .reveal:hover { background: #ecece7; color: var(--text); }
        .reveal .ic { width: 17px; height: 17px; }

        .actions { display: flex; gap: 8px; }
        .actions form { margin: 0; }

        /* ===== Tombol ===== */
        .btn {
            display: inline-flex; align-items: center; gap: 6px;
            border: 1px solid var(--line); background: #fff; color: var(--text);
            padding: 8px 14px; border-radius: 10px;
            font-size: 12px; font-weight: 600; font-family: inherit; cursor: pointer;
            transition: background .15s, border-color .15s, color .15s;
        }
        .btn .ic { width: 14px; height: 14px; }
        .btn:hover { background: #f4f4f0; border-color: #cfd3cb; }
        .btn.edit:hover { background: var(--brass-soft); border-color: var(--brass); color: var(--brass-deep); }
        .btn.delete { color: var(--danger); }
        .btn.delete:hover { background: #fbeae6; border-color: #eab5aa; }
        .btn.primary { background: var(--brass); border-color: var(--brass); color: var(--walnut); }
        .btn.primary:hover { background: #b0802f; border-color: #b0802f; color: #fff; }

        /* ===== Modal ===== */
        .modal {
            display: none; position: fixed; inset: 0; z-index: 50;
            background: rgba(20, 12, 8, .55);
            padding: 20px; overflow-y: auto;
        }
        .modal.open { display: block; }
        .modal-content {
            position: relative;
            width: 100%; max-width: 440px;
            margin: 8vh auto 0;
            background: var(--card);
            border: 1px solid var(--line);
            border-top: 5px solid var(--brass);
            border-radius: var(--radius);
            padding: 26px 26px 24px;
            box-shadow: 0 24px 60px rgba(20, 12, 8, .35);
        }
        .modal-content h3 { margin: 0 0 4px; font-family: 'Fraunces', Georgia, serif; font-size: 21px; font-weight: 600; }
        .modal-content .sub { margin: 0 0 18px; font-size: 13px; color: var(--muted); }
        .close-btn {
            position: absolute; top: 14px; right: 14px;
            width: 34px; height: 34px; border-radius: 9px;
            border: none; background: transparent; color: var(--muted);
            display: flex; align-items: center; justify-content: center; cursor: pointer;
            transition: background .15s, color .15s;
        }
        .close-btn:hover { background: #ecece7; color: var(--text); }

        .field { margin-bottom: 14px; }
        .field label { display: block; margin-bottom: 6px; font-size: 12px; font-weight: 600; color: var(--muted); }
        .field input {
            width: 100%; padding: 11px 12px;
            border: 1px solid var(--line); border-radius: 10px;
            background: #fff; color: var(--text);
            font-family: inherit; font-size: 14px;
            transition: border-color .15s, box-shadow .15s;
        }
        .field input:focus { outline: none; border-color: var(--brass); box-shadow: 0 0 0 3px var(--brass-soft); }
        .modal-content .btn.primary { width: 100%; justify-content: center; padding: 12px 14px; font-size: 14px; margin-top: 6px; }

        @media (max-width: 900px) {
            .sidebar { transform: translateX(-100%); }
            body.nav-open .sidebar { transform: none; box-shadow: 0 0 40px rgba(0,0,0,.4); }
            body.nav-open .scrim { display: block; }
            .topbar { display: flex; align-items: center; gap: 12px; margin-bottom: 18px; font-family: 'Fraunces', Georgia, serif; font-weight: 600; font-size: 17px; }
            .content { margin-left: 0; width: 100%; padding: 20px; }
            .hero { padding: 24px 22px; }
            .hero h1 { font-size: 26px; }
            .hero-art { display: none; }
            .search { width: 100%; }
        }
        @media (prefers-reduced-motion: reduce) {
            .sidebar, .nav a, .logout-btn, .btn, .close-btn, .reveal, .field input { transition: none; }
        }
    </style>
</head>
<body>

<aside class="sidebar" id="sidebar">
    <div class="brand">
        <div class="brand-mark">
            <!-- ikon kursi -->
            <svg class="ic" viewBox="0 0 24 24"><path d="M6 11V7a3 3 0 0 1 3-3h6a3 3 0 0 1 3 3v4"/><path d="M4 12a2 2 0 0 1 2 2v2h12v-2a2 2 0 1 1 4 0v4H2v-4a2 2 0 0 1 2-2z"/><path d="M5 20v2M19 20v2"/></svg>
        </div>
        <div class="brand-name">Admin Panel<small>Furniture &amp; Interior</small></div>
    </div>

    <nav class="nav">
        <a href="admin.jsp">
            <svg class="ic" viewBox="0 0 24 24"><path d="M3 10.5 12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z"/></svg>
            Home
        </a>
        <a href="dataregister.jsp" class="active" aria-current="page">
            <svg class="ic" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5"/><path d="M2.5 20c0-3.6 2.9-6 6.5-6s6.5 2.4 6.5 6"/><path d="M16 4.5a3.5 3.5 0 0 1 0 7M18 14.3c2 .7 3.5 2.5 3.5 5.7"/></svg>
            Data Register
        </a>
        <a href="masterbarang.jsp">
            <svg class="ic" viewBox="0 0 24 24"><path d="M21 8 12 3 3 8v8l9 5 9-5z"/><path d="m3 8 9 5 9-5M12 13v8"/></svg>
            Master Barang
        </a>
        <a href="transaksi.jsp">
            <svg class="ic" viewBox="0 0 24 24"><rect x="2.5" y="5" width="19" height="14" rx="2.5"/><path d="M2.5 10h19M6.5 15h4"/></svg>
            Transaksi
        </a>
    </nav>

    <div class="sidebar-foot">
        <div class="avatar"><%= esc(inisial) %></div>
        <div class="who">
            <b><%= esc(tampilNama) %></b>
            <span><%= esc(email) %></span>
        </div>
        <form method="post">
            <input type="hidden" name="logout" value="true">
            <button type="submit" class="logout-btn" title="Logout" aria-label="Logout">
                <svg class="ic" viewBox="0 0 24 24"><path d="M9 4H5a1 1 0 0 0-1 1v14a1 1 0 0 0 1 1h4M16 8l4 4-4 4M20 12H9"/></svg>
            </button>
        </form>
    </div>
</aside>
<div class="scrim" id="scrim"></div>

<main class="content">
    <div class="topbar">
        <button type="button" class="menu-btn" id="menuBtn" aria-label="Buka menu">
            <svg class="ic" viewBox="0 0 24 24"><path d="M4 7h16M4 12h16M4 17h16"/></svg>
        </button>
        Admin Panel
    </div>

    <section class="hero">
        <div class="hero-text">
            <h1>Data Register</h1>
            <p>Kelola akun pengguna yang sudah terdaftar di toko Anda: ubah data, atur ulang password, atau hapus akun.</p>
            <span class="count-pill"><span class="dot"></span><span id="countText">0 akun terdaftar</span></span>
        </div>

        <!-- ilustrasi garis: kursi lengan + lampu lantai -->
        <svg class="hero-art" viewBox="0 0 300 170" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <g class="soft" stroke="currentColor">
                <path d="M10 160h280"/>
            </g>
            <!-- lampu lantai -->
            <path d="M246 160V62"/>
            <path d="M232 160h28"/>
            <path d="M226 62l8-28h24l8 28z"/>
            <!-- kursi lengan -->
            <path d="M62 82c0-16 10-26 26-26h60c16 0 26 10 26 26v34"/>
            <path d="M42 108c0-8 6-14 14-14s14 6 14 14v22h108v-22c0-8 6-14 14-14s14 6 14 14v36H42z"/>
            <path d="M58 146v14M182 146v14"/>
            <path d="M92 130v-20c0-6 4-10 10-10h32c6 0 10 4 10 10v20"/>
        </svg>
    </section>

    <%
        String success = request.getParameter("success");
        if ("update".equals(success)) {
    %>
    <div class="alert" role="status">
        <svg class="ic" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="m8 12.5 2.8 2.8L16 10"/></svg>
        Data user berhasil diperbarui.
    </div>
    <% } else if ("delete".equals(success)) { %>
    <div class="alert" role="status">
        <svg class="ic" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="m8 12.5 2.8 2.8L16 10"/></svg>
        Data user berhasil dihapus.
    </div>
    <% } %>

    <div class="card">
        <div class="card-head">
            <div>
                <h3>Daftar User</h3>
                <p class="sub">Semua akun di tabel users.</p>
            </div>
            <label class="search">
                <svg class="ic" viewBox="0 0 24 24"><circle cx="11" cy="11" r="6.5"/><path d="m16 16 4.5 4.5"/></svg>
                <input type="search" id="searchInput" placeholder="Cari nama atau email" aria-label="Cari user">
            </label>
        </div>

        <div class="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>No</th>
                        <th>Pengguna</th>
                        <th>Email</th>
                        <th>Password</th>
                        <th>Aksi</th>
                    </tr>
                </thead>
                <tbody id="userBody">
                <%
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        Connection conn = DriverManager.getConnection(
    System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));
                        Statement stmt = conn.createStatement();
                        ResultSet rs = stmt.executeQuery("SELECT * FROM users");
                        int no = 1;
                        while (rs.next()) {
                            String namaUser = rs.getString("nama");
                            String emailUser = rs.getString("email");
                            String passUser = rs.getString("password");
                            String hurufAwal = (namaUser == null || namaUser.trim().isEmpty()) ? "?" : namaUser.trim().substring(0, 1).toUpperCase();
                %>
                    <tr data-row data-search="<%= esc((namaUser + " " + emailUser).toLowerCase()) %>">
                        <td class="num"><%= no++ %></td>
                        <td>
                            <div class="person">
                                <span class="chip"><%= esc(hurufAwal) %></span>
                                <b><%= esc(namaUser) %></b>
                            </div>
                        </td>
                        <td><%= esc(emailUser) %></td>
                        <td>
                            <span class="pass">
                                <code data-pass="<%= esc(passUser) %>">••••••</code>
                                <button type="button" class="reveal js-reveal" aria-label="Tampilkan password" title="Tampilkan password">
                                    <svg class="ic" viewBox="0 0 24 24"><path d="M2 12s3.6-6.5 10-6.5S22 12 22 12s-3.6 6.5-10 6.5S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></svg>
                                </button>
                            </span>
                        </td>
                        <td>
                            <div class="actions">
                                <button type="button" class="btn edit js-edit"
                                        data-nama="<%= esc(namaUser) %>"
                                        data-email="<%= esc(emailUser) %>"
                                        data-pass="<%= esc(passUser) %>">
                                    <svg class="ic" viewBox="0 0 24 24"><path d="M4 20h4L19 9a2.1 2.1 0 0 0-4-4L4 16z"/><path d="m14 6 4 4"/></svg>
                                    Edit
                                </button>
                                <form method="post" onsubmit="return confirm('Yakin ingin menghapus data ini?');">
                                    <input type="hidden" name="delete" value="<%= esc(emailUser) %>">
                                    <button type="submit" class="btn delete">
                                        <svg class="ic" viewBox="0 0 24 24"><path d="M4 7h16M10 11v6M14 11v6M6 7l1 12a1 1 0 0 0 1 1h8a1 1 0 0 0 1-1l1-12M9 7V4h6v3"/></svg>
                                        Hapus
                                    </button>
                                </form>
                            </div>
                        </td>
                    </tr>
                <%
                        }
                        conn.close();
                        if (no == 1) {
                %>
                    <tr><td class="empty" colspan="5">Belum ada user terdaftar.</td></tr>
                <%
                        }
                    } catch (Exception e) {
                %>
                    <tr><td class="empty" colspan="5">Gagal menampilkan data: <%= esc(e.getMessage()) %></td></tr>
                <%
                    }
                %>
                    <tr id="noResult" style="display:none"><td class="empty" colspan="5">Tidak ada user yang cocok dengan pencarian.</td></tr>
                </tbody>
            </table>
        </div>
    </div>
</main>

<!-- Modal Edit -->
<div class="modal" id="editModal">
    <div class="modal-content" role="dialog" aria-modal="true" aria-labelledby="modalTitle">
        <button type="button" class="close-btn" id="closeModalBtn" aria-label="Tutup">
            <svg class="ic" viewBox="0 0 24 24"><path d="M6 6l12 12M18 6 6 18"/></svg>
        </button>
        <h3 id="modalTitle">Edit Data User</h3>
        <p class="sub">Perbarui nama, email, atau password.</p>
        <form method="post">
            <input type="hidden" name="oldEmail" id="oldEmail">
            <div class="field">
                <label for="namaEdit">Nama</label>
                <input type="text" name="updateNama" id="namaEdit" required placeholder="Nama">
            </div>
            <div class="field">
                <label for="emailEdit">Email</label>
                <input type="email" name="updateEmail" id="emailEdit" required placeholder="Email">
            </div>
            <div class="field">
                <label for="passwordEdit">Password</label>
                <input type="password" name="updatePass" id="passwordEdit" required placeholder="Password">
            </div>
            <button type="submit" class="btn primary">Simpan perubahan</button>
        </form>
    </div>
</div>

<script>
    // Sidebar mobile
    (function () {
        var body = document.body;
        document.getElementById('menuBtn').addEventListener('click', function () { body.classList.add('nav-open'); });
        document.getElementById('scrim').addEventListener('click', function () { body.classList.remove('nav-open'); });
        document.addEventListener('keydown', function (e) { if (e.key === 'Escape') { body.classList.remove('nav-open'); } });
    })();

    // Hitung jumlah akun
    var rows = Array.prototype.slice.call(document.querySelectorAll('tr[data-row]'));
    document.getElementById('countText').textContent = rows.length + ' akun terdaftar';

    // Cari nama / email
    document.getElementById('searchInput').addEventListener('input', function () {
        var q = this.value.trim().toLowerCase();
        var visible = 0;
        rows.forEach(function (tr) {
            var match = tr.dataset.search.indexOf(q) !== -1;
            tr.style.display = match ? '' : 'none';
            if (match) { visible++; }
        });
        document.getElementById('noResult').style.display = (rows.length > 0 && visible === 0) ? '' : 'none';
    });

    // Tampilkan / sembunyikan password
    document.querySelectorAll('.js-reveal').forEach(function (btn) {
        btn.addEventListener('click', function () {
            var code = btn.parentNode.querySelector('code');
            var shown = code.classList.toggle('shown');
            code.textContent = shown ? code.dataset.pass : '••••••';
            btn.setAttribute('aria-label', shown ? 'Sembunyikan password' : 'Tampilkan password');
        });
    });

    // Modal edit
    var modal = document.getElementById('editModal');

    function openEditModal(nama, email, password) {
        modal.classList.add('open');
        document.getElementById('namaEdit').value = nama;
        document.getElementById('emailEdit').value = email;
        document.getElementById('passwordEdit').value = password;
        document.getElementById('oldEmail').value = email;
        document.getElementById('namaEdit').focus();
    }

    function closeModal() {
        modal.classList.remove('open');
    }

    document.querySelectorAll('.js-edit').forEach(function (btn) {
        btn.addEventListener('click', function () {
            openEditModal(btn.dataset.nama, btn.dataset.email, btn.dataset.pass);
        });
    });

    document.getElementById('closeModalBtn').addEventListener('click', closeModal);
    modal.addEventListener('click', function (e) { if (e.target === modal) { closeModal(); } });
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape') { closeModal(); } });
</script>

</body>
</html>
