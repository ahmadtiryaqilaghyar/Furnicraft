<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page session="true" %>
<%!
    // Escape HTML supaya nama/email dari database aman ditampilkan
    static String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }
%>

<%
    if ("POST".equalsIgnoreCase(request.getMethod()) && request.getRequestURI().contains("admin.jsp")) {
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
%>

<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Admin Dashboard</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,500;9..144,600;9..144,700&family=Manrope:wght@400;500;600;700&display=swap" rel="stylesheet">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/Chart.js/4.4.1/chart.umd.min.js"></script>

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
            --slate: #55677a;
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
        .nav a:focus-visible, .logout-btn:focus-visible, .menu-btn:focus-visible, .export-btn:focus-visible {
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

        /* Banner halaman */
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

        .grid { display: grid; grid-template-columns: repeat(12, 1fr); gap: 18px; }
        .span-7 { grid-column: span 7; }
        .span-5 { grid-column: span 5; }
        .span-4 { grid-column: span 4; }
        .span-3 { grid-column: span 3; }

        .card {
            background: var(--card);
            border: 1px solid var(--line);
            border-radius: var(--radius);
            padding: 22px 24px;
            min-width: 0;
        }
        .card h3 { margin: 0 0 14px; font-family: 'Fraunces', Georgia, serif; font-size: 18px; font-weight: 600; }
        .chart-box { position: relative; height: 260px; }

        /* ===== Sales Summary ===== */
        .card-head { display: flex; justify-content: space-between; align-items: flex-start; gap: 12px; }
        .card-head h3 { margin-bottom: 2px; }
        .card-head .sub { margin: 0; font-size: 13px; color: var(--muted); }
        .export-btn {
            display: inline-flex; align-items: center; gap: 6px;
            border: 1px solid var(--line); background: #fff; color: var(--text);
            padding: 8px 14px; border-radius: 10px;
            font-size: 12px; font-weight: 600; font-family: inherit; cursor: pointer;
            transition: background .15s, border-color .15s, color .15s;
        }
        .export-btn:hover { background: var(--brass-soft); border-color: var(--brass); color: var(--brass-deep); }
        .export-btn .ic { width: 14px; height: 14px; }

        .stats { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; margin-top: 18px; }
        .stat { border-radius: 12px; padding: 16px; background: #f1f2ee; }
        .stat .icon {
            width: 34px; height: 34px; border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
            margin-bottom: 14px; color: #fff;
        }
        .stat .icon .ic { width: 18px; height: 18px; }
        .stat .num { font-size: 20px; font-weight: 700; line-height: 1.2; word-break: break-word; letter-spacing: -.01em; }
        .stat .lbl { font-size: 12px; color: var(--muted); margin-top: 4px; font-weight: 600; }
        .stat .note { font-size: 11px; color: var(--muted); margin-top: 6px; }
        .stat.pink .icon   { background: var(--danger); }
        .stat.orange .icon { background: var(--brass); color: var(--walnut); }
        .stat.green .icon  { background: var(--sage); }
        .stat.purple .icon { background: var(--slate); }

        .legend { display: flex; justify-content: center; gap: 20px; margin-top: 12px; font-size: 12px; color: var(--muted); flex-wrap: wrap; }
        .legend span { display: inline-flex; align-items: center; gap: 6px; }
        .legend i { width: 10px; height: 10px; border-radius: 50%; display: inline-block; }

        /* ===== Pendapatan per Tahun ===== */
        .tvr-chart { position: relative; height: 190px; }
        .tvr-row { display: flex; align-items: center; gap: 10px; margin-top: 14px; padding-top: 14px; border-top: 1px solid var(--line); }
        .tvr-icon {
            width: 34px; height: 34px; border-radius: 10px; flex-shrink: 0;
            display: flex; align-items: center; justify-content: center;
        }
        .tvr-icon .ic { width: 17px; height: 17px; }
        .tvr-icon.g { background: var(--sage-soft); color: var(--sage); }
        .tvr-icon.y { background: var(--brass-soft); color: var(--brass-deep); }
        .tvr-text { flex: 1; min-width: 0; font-size: 13px; font-weight: 600; line-height: 1.2; }
        .tvr-text small { display: block; font-weight: 400; color: var(--muted); font-size: 11px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
        .tvr-val { font-size: 13px; font-weight: 700; white-space: nowrap; }
        .tvr-val.g { color: var(--sage); }
        .tvr-val.y { color: var(--brass-deep); }

        /* ===== Forecast ===== */
        .seg { display: inline-flex; border: 1px solid var(--line); border-radius: 10px; overflow: hidden; background: #fff; }
        .seg button {
            border: none; background: transparent; color: var(--muted);
            padding: 7px 12px; font-size: 12px; font-weight: 600; font-family: inherit; cursor: pointer;
            transition: background .15s, color .15s;
        }
        .seg button + button { border-left: 1px solid var(--line); }
        .seg button:hover { color: var(--text); }
        .seg button.on { background: var(--brass-soft); color: var(--brass-deep); }
        .seg button:focus-visible { outline: 2px solid var(--brass); outline-offset: -2px; }
        .fc-stats { display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px; margin: 16px 0 6px; }
        .fc-stat { border-radius: 12px; padding: 12px 14px; background: #f1f2ee; }
        .fc-stat .num { font-size: 17px; font-weight: 700; letter-spacing: -.01em; }
        .fc-stat .lbl { font-size: 11px; color: var(--muted); margin-top: 3px; font-weight: 600; }
        .fc-stat .num.up { color: var(--sage); }
        .fc-stat .num.down { color: var(--danger); }
        .fc-note { margin: 10px 0 0; font-size: 11px; color: var(--muted); line-height: 1.55; }
        .fc-table-wrap { margin-top: 14px; max-height: 240px; overflow: auto; border: 1px solid var(--line); border-radius: 12px; background: #fff; }
        .fc-table { width: 100%; border-collapse: collapse; font-size: 12px; font-variant-numeric: tabular-nums; }
        .fc-table th, .fc-table td { padding: 8px 12px; text-align: right; white-space: nowrap; }
        .fc-table th:first-child, .fc-table td:first-child { text-align: left; }
        .fc-table thead th { position: sticky; top: 0; background: #f1f2ee; color: var(--muted); font-weight: 600; font-size: 11px; }
        .fc-table tbody tr + tr td { border-top: 1px solid var(--line); }
        .fc-table tfoot td { position: sticky; bottom: 0; background: var(--brass-soft); font-weight: 700; border-top: 1px solid var(--line); }
        @media (max-width: 600px) { .fc-stats { grid-template-columns: 1fr; } }

        @media (max-width: 1100px) {
            .span-7, .span-5, .span-4, .span-3 { grid-column: span 12; }
            .stats { grid-template-columns: repeat(2, 1fr); }
        }
        @media (max-width: 900px) {
            .sidebar { transform: translateX(-100%); }
            body.nav-open .sidebar { transform: none; box-shadow: 0 0 40px rgba(0,0,0,.4); }
            body.nav-open .scrim { display: block; }
            .topbar { display: flex; align-items: center; gap: 12px; margin-bottom: 18px; font-family: 'Fraunces', Georgia, serif; font-weight: 600; font-size: 17px; }
            .content { margin-left: 0; width: 100%; padding: 20px; }
            .hero { padding: 24px 22px; }
            .hero h1 { font-size: 26px; }
            .hero-art { display: none; }
        }
        @media (prefers-reduced-motion: reduce) {
            .sidebar, .nav a, .logout-btn, .export-btn { transition: none; }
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
        <a href="admin.jsp" class="active" aria-current="page">
            <svg class="ic" viewBox="0 0 24 24"><path d="M3 10.5 12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z"/></svg>
            Home
        </a>
        <a href="dataregister.jsp">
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
            <h1>Halo, <%= esc(tampilNama) %></h1>
            <p>Selamat datang di panel admin. Berikut ringkasan data penjualan furniture.</p>
            <span class="count-pill"><span class="dot"></span><span id="heroPill">0 item pesanan</span></span>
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

    <div class="grid">

        <!-- Sales Summary -->
        <div class="card span-7">
            <div class="card-head">
                <div>
                    <h3>Sales</h3>
                    <p class="sub" id="periode">Sales Summary</p>
                </div>
                <button type="button" class="export-btn" onclick="exportSummary()">
                    <svg class="ic" viewBox="0 0 24 24"><path d="M12 15V4M7 9l5-5 5 5M4 15v4a1 1 0 0 0 1 1h14a1 1 0 0 0 1-1v-4"/></svg>
                    Export
                </button>
            </div>
            <div class="stats">
                <div class="stat pink">
                    <div class="icon"><svg class="ic" viewBox="0 0 24 24"><path d="M3 17l6-6 4 4 8-8M15 7h6v6"/></svg></div>
                    <div class="num" id="valPendapatan">-</div>
                    <div class="lbl">Total Pendapatan</div>
                    <div class="note" id="notePendapatan"></div>
                </div>
                <div class="stat orange">
                    <div class="icon"><svg class="ic" viewBox="0 0 24 24"><path d="M6 3h12v18l-3-2-3 2-3-2-3 2zM9 8h6M9 12h6"/></svg></div>
                    <div class="num" id="valOrder">-</div>
                    <div class="lbl">Total Order</div>
                    <div class="note">item pesanan</div>
                </div>
                <div class="stat green">
                    <div class="icon"><svg class="ic" viewBox="0 0 24 24"><path d="M3 12V4h8l10 10-8 8z"/><circle cx="7.5" cy="8.5" r="1"/></svg></div>
                    <div class="num" id="valProduk">-</div>
                    <div class="lbl">Product Sold</div>
                    <div class="note">total qty</div>
                </div>
                <div class="stat purple">
                    <div class="icon"><svg class="ic" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 3.6-6 8-6s8 2 8 6"/></svg></div>
                    <div class="num" id="valCustomer">-</div>
                    <div class="lbl">Total Customer</div>
                    <div class="note">proyek / klien</div>
                </div>
            </div>
        </div>

        <!-- Tren pendapatan bulanan (line chart) -->
        <div class="card span-5">
            <h3>Tren Pendapatan Bulanan</h3>
            <div class="chart-box" style="height:200px;">
                <canvas id="trendChart"></canvas>
            </div>
            <div class="legend" id="trendLegend"></div>
        </div>

        <!-- Pendapatan per Proyek -->
        <div class="card span-5">
            <h3>Total Revenue per Proyek</h3>
            <div class="chart-box" style="height:300px;">
                <canvas id="projectChart"></canvas>
            </div>
        </div>

        <!-- Pendapatan per Tahun -->
        <div class="card span-3">
            <h3>Pendapatan per Tahun</h3>
            <div class="tvr-chart">
                <canvas id="yearChart"></canvas>
            </div>
            <div class="tvr-row">
                <div class="tvr-icon g"><svg class="ic" viewBox="0 0 24 24"><path d="M7 4h10v5a5 5 0 0 1-10 0zM7 6H4v1a3 3 0 0 0 3 3M17 6h3v1a3 3 0 0 1-3 3M12 14v4M8 21h8"/></svg></div>
                <div class="tvr-text">Proyek Terbesar<small id="topProyekNama">-</small></div>
                <div class="tvr-val g" id="topProyekNilai">-</div>
            </div>
            <div class="tvr-row">
                <div class="tvr-icon y"><svg class="ic" viewBox="0 0 24 24"><path d="M4 20V10M10 20V4M16 20v-7M22 20H2"/></svg></div>
                <div class="tvr-text">Rata-rata per Proyek<small>Semua proyek</small></div>
                <div class="tvr-val y" id="rataProyek">-</div>
            </div>
        </div>

        <!-- Pendapatan per Lokasi -->
        <div class="card span-4">
            <h3>Sales Mapping by Location</h3>
            <div class="chart-box" style="height:300px;">
                <canvas id="locationChart"></canvas>
            </div>
        </div>

        <!-- Top Products -->
        <div class="card span-5">
            <h3>Top Products</h3>
            <div class="chart-box" style="height:320px;">
                <canvas id="topProductsChart"></canvas>
            </div>
        </div>


        <!-- Forecast Pendapatan -->
        <div class="card span-7">
            <div class="card-head">
                <div>
                    <h3>Forecast Pendapatan</h3>
                    <p class="sub" id="fcPeriode">Prakiraan</p>
                </div>
                <div class="seg" id="fcSeg" role="group" aria-label="Horizon prakiraan">
                    <button type="button" data-h="3">3 bln</button>
                    <button type="button" data-h="6">6 bln</button>
                    <button type="button" data-h="12" class="on">12 bln</button>
                </div>
            </div>
            <div class="fc-stats">
                <div class="fc-stat"><div class="num" id="fcTotal">-</div><div class="lbl" id="fcTotalLbl">Total prakiraan</div></div>
                <div class="fc-stat"><div class="num" id="fcAvg">-</div><div class="lbl">Rata-rata per bulan</div></div>
                <div class="fc-stat"><div class="num" id="fcDelta">-</div><div class="lbl">vs rata-rata 6 bln terakhir</div></div>
            </div>
            <div class="chart-box" style="height:260px;">
                <canvas id="forecastChart"></canvas>
            </div>
            <div class="fc-table-wrap">
                <table class="fc-table" id="fcTable"></table>
            </div>
            <p class="fc-note" id="fcNote"></p>
        </div>

    </div>
</main>

<script>
    // =====================================================================
    //  DATA dari Data_Penjualan_Furniture.xlsx (235 baris)
    //  Format tiap baris: [tanggal, proyek, lokasi, item, qty, total harga (IDR)]
    //  Untuk memperbarui dashboard, ganti isi array ini.
    // =====================================================================
    var DATA = [["2025-02-12","Martin & Mey Residence","Jakarta Timur","Panel Plafon void",1,7800000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","TV Cabinet living",1,22410000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Coffee Table Living",1,2500000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Panel Dining room",1,3500000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Dining Table",1,5000000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Console Dining Area",1,5460000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Cabinet kulkas",1,13500000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Kitchen set",1,11000000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Island kitchen",1,4750000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Pintu bawah tangga",1,2860000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Panel headboard",1,8600000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Dressing Table & cermin",1,6700000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Nakas",2,2800000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Cabinet TV",1,24000000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Wardrobe",1,36000000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Pintu masuk kamar baru (soundproof)",1,5800000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Panel Plafon",1,6000000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Meja kerja",1,3500000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Cabinet + Sofa",1,22000000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Frame kongliong",1,1800000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Wall panel",1,5000000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Headboard",1,2200000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Nakas",2,2000000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Wadrobe",1,16000000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Panel dinding kerja",1,7000000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Meja kerja",1,5100000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Pintu masuk kamar baru (soundproof)",1,5800000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Custom Bed",1,7000000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Headboard Panel",1,6500000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Wadrobe + pintu WC",1,16000000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Console Cabinet",1,4000000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Wall Panel (belakang console)",1,6000000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Pintu masuk kamar baru (soundproof)",1,5800000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Cermin & cabinet dinding",1,5500000],["2025-02-12","Martin & Mey Residence","Jakarta Timur","Meja wastafel",1,2000000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Cabinet wastafel",2,5000000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Cabinet wastafel",1,2500000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Panel dinding",6.5,3250000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Frame kongliong",1,1800000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Kabinet Console",1,3600000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Kabinet sepatu",1,18300000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Panel plafon",6,4800000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Kabinet Display piala",1,6900000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Headboard",1,3600000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Wardrobe",1,14200000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Meja rias + frame gawang",1,3200000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Kitchen cabinet hijau",1,37120000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Kabinet island",1,5500000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Kitchen cabinet kayu",1,33200000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Meja makan",1,4000000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Kabinet TV",1,7000000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Coffee table",1,2800000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Panel dinding & pintu kamuflase",1,17600000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Kabinet laundry",1,16000000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Console Cabinet",1,8800000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Headboard",1,2500000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Nakas",2,1000000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Kabinet TV",1,7000000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Panel dinding",12,6000000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Kabinet & Meja rias",1,9700000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Wardrobe cermin",1,25100000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Kabinet & sofa",1,16200000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Panel plafon",11,5500000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Meja kerja",1,5800000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Kabinet rak",1,23000000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Wardrobe besar",1,23200000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Wardrobe cermin",1,16700000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Kabinet island",1,3700000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Kabinet rak",1,7000000],["2025-03-11","Mikael & Yessy Residence","The Icon BSD","Panel dinding",12,6000000],["2025-02-11","Wonderbook","Bali","Cabinet Rak 4 pax",4,28500000],["2025-02-11","Wonderbook","Bali","Cabinet Rak 3 pax",3,19250000],["2025-02-11","Wonderbook","Bali","Cabinet Rak 4 pax U shape",4,37800000],["2025-02-11","Wonderbook","Bali","Rak Hijau tengah",1,1800000],["2025-02-11","Wonderbook","Bali","Panel hijau L di cashier",2,13500000],["2025-02-11","Wonderbook","Bali","Cashier counter",1,7000000],["2025-02-11","Wonderbook","Bali","Rak console tengah (2muka)",1,13800000],["2025-02-11","Wonderbook","Bali","Pintu kamuflase",1,3500000],["2025-02-11","Wonderbook","Bali","Meja Bulat",1,4000000],["2025-02-11","Wonderbook","Bali","Dudukan bench cover kayu",1,1000000],["2025-02-11","Wonderbook","Bali","Ambalan Coffee Bar counter",2,900000],["2025-02-11","Wonderbook","Bali","Coffee Bar counter",1,13800000],["2025-02-11","Wonderbook","Bali","Meja Dining",2,1100000],["2025-02-11","Wonderbook","Bali","Panel papan nama",4,1600000],["2025-02-11","Wonderbook","Bali","Panel Cork",16.5,1000000],["2026-01-29","Wonderbook","PIM 5","Jendela & pintu",1,2500000],["2026-01-29","Wonderbook","PIM 5","Panel & pintu storage",4.5,5800000],["2026-01-29","Wonderbook","PIM 5","Cashier counter",1,6500000],["2026-01-29","Wonderbook","PIM 5","Rak buku hijau & panel di atas kabinet",4,21800000],["2026-01-29","Wonderbook","PIM 5","Rak L gantungan produk",1,9000000],["2026-01-29","Wonderbook","PIM 5","Rak buku sisi samping",4,27000000],["2026-01-29","Wonderbook","PIM 5","Rak tinggi ditengah",3,24900000],["2026-01-29","Wonderbook","PIM 5","Rak model island",1,17000000],["2026-01-29","Wonderbook","PIM 5","Braket besi adjustable",7,2000000],["2025-10-22","Silisapa","Bogor","Ornamen balokan kayu",13,8000000],["2025-10-22","Silisapa","Bogor","Plafon fin veneer",17,5100000],["2025-10-22","Silisapa","Bogor","List kayu profil",158,7350000],["2025-10-22","Silisapa","Bogor","List dinding kayu + ambalan",38,9700000],["2025-10-22","Silisapa","Bogor","Reception counter",1,4500000],["2025-10-22","Silisapa","Bogor","Pedestal",1,1000000],["2025-10-22","Silisapa","Bogor","Frame kongliong",1,1900000],["2025-10-22","Silisapa","Bogor","Bar depan",1,10000000],["2025-10-22","Silisapa","Bogor","Bar belakang",1,7900000],["2025-10-22","Silisapa","Bogor","Cabinet kulkas showcase",1,4200000],["2025-10-22","Silisapa","Bogor","Cabinet sudut",1,2800000],["2025-10-22","Silisapa","Bogor","Refenish Cabinet sudut (eksisting)",1,1800000],["2025-10-22","Silisapa","Bogor","Partisi kaca",1,6000000],["2025-10-22","Silisapa","Bogor","Pedestal",2,2000000],["2025-10-22","Silisapa","Bogor","Frame kongliong sampai ke bar & meja hexagon",4,4000000],["2025-10-22","Silisapa","Bogor","Sofa Bench L",2,12500000],["2025-10-22","Silisapa","Bogor","Sofa bench U panjang",1,15400000],["2025-10-22","Silisapa","Bogor","Refinish Cabinet display (eksisting)",1,2200000],["2025-10-22","Silisapa","Bogor","Sofa bench",1,9200000],["2025-10-22","Silisapa","Bogor","Refinish Console cabinet (eksisting)",1,1600000],["2025-10-22","Silisapa","Bogor","Cabinet kitchen window",1,7500000],["2025-10-22","Silisapa","Bogor","Cover tiang",7,5600000],["2025-07-14","Masterpiece","Gading Serpong","Finish kayu di reception",25,22500000],["2025-07-14","Masterpiece","Gading Serpong","Pintu + WPC di reception",1,3200000],["2025-07-14","Masterpiece","Gading Serpong","Padded wall di R.karoke",175,94500000],["2025-07-14","Masterpiece","Gading Serpong","Meja hanging",9,8100000],["2025-07-14","Masterpiece","Gading Serpong","Reception counter",1,10440000],["2025-07-14","Masterpiece","Gading Serpong","Dining Table reception",6,3000000],["2025-07-14","Masterpiece","Gading Serpong","Sofa bench",1,8700000],["2025-07-14","Masterpiece","Gading Serpong","Bar Table U shape (cabinet bawah)",1,15700000],["2025-07-14","Masterpiece","Gading Serpong","Rack cabinet + rack kulkas bar",1,8000000],["2025-07-14","Masterpiece","Gading Serpong","Cabinet POS",1,11660000],["2025-07-14","Masterpiece","Gading Serpong","Pintu ruangan custom",8,26400000],["2025-07-14","Masterpiece","Gading Serpong","Dining Table VVIP",2,12000000],["2025-07-14","Masterpiece","Gading Serpong","Box CPU",2,2000000],["2025-07-14","Masterpiece","Gading Serpong","Coffee Table R.karoke",5,9000000],["2025-07-14","Masterpiece","Gading Serpong","DJ Booth",1,3300000],["2025-07-14","Masterpiece","Gading Serpong","Cabinet POS",1,10120000],["2025-07-14","Masterpiece","Gading Serpong","Pintu ruangan custom",22,72600000],["2025-07-14","Masterpiece","Gading Serpong","Coffee Table R.karoke",9,13500000],["2025-07-14","Masterpiece","Gading Serpong","Meja ambalan R. karoke (small)",2,4000000],["2025-07-14","Masterpiece","Gading Serpong","Box CPU",6,6000000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Plafon veneer area bar",22,17600000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","List keliling plafon veneer",90,8100000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Panel veneer",29,23200000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","List dinding veneer",54,4860000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Kusen jendela ke exterior",1,10000000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Ambalan WC",6.5,2800000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Kabinet wastafel",2,2500000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Meja bar depan",1,14500000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Meja bar belakang",1,3125000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Kabinet rak",1,4900000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Finish ulang cabinet putih eksisting",1,7450000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Sofa bench",1,9200000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Kabinet hijau",1,6000000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Kabinet display besar",1,36816000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Meja kasir",1,6000000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Cermin dinding",1,2400000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Kabinet Rak Hijau",1,12100000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Jendela mati VIP Room",7,20300000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Pintu 1.5 daun VIP room",3,15300000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Pintu Folding",6,17400000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Pintu kitchen",1,3500000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Meja panjang 180",2,3400000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Meja panjang 320",1,5800000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Meja panjang 400",1,7500000],["2026-07-22","Bakusayang","Pesanggrahan Lt.1","Meja panjang 320 (VIP besar)",2,11600000],["2026-04-29","Inca Residence","Jl Erlangga","Plint",52,5200000],["2026-04-29","Inca Residence","Jl Erlangga","Cabinet wastafel",3,2400000],["2026-04-29","Inca Residence","Jl Erlangga","Cermin master",1,2200000],["2026-04-29","Inca Residence","Jl Erlangga","Cermin Luar",1,1500000],["2026-04-29","Inca Residence","Jl Erlangga","Cermin Kid's",1,2100000],["2026-04-29","Inca Residence","Jl Erlangga","Ambalan belakang kloset",2,1500000],["2026-04-29","Inca Residence","Jl Erlangga","Pintu masuk utama",1,1800000],["2026-04-29","Inca Residence","Jl Erlangga","Kabinet kulkas & dispenser",1,13932000],["2026-04-29","Inca Residence","Jl Erlangga","Kabinet kitchen atas",1,12600000],["2026-04-29","Inca Residence","Jl Erlangga","Kabinet kitchen bawah",1,6300000],["2026-04-29","Inca Residence","Jl Erlangga","Kabinet island",1,7000000],["2026-04-29","Inca Residence","Jl Erlangga","Ambalan dinding",2,2000000],["2026-04-29","Inca Residence","Jl Erlangga","Kabinet storage",1,7590000],["2026-04-29","Inca Residence","Jl Erlangga","List dinding atas mosaic",1,600000],["2026-04-29","Inca Residence","Jl Erlangga","Panel Dining area",1,3420000],["2026-04-29","Inca Residence","Jl Erlangga","Kabinet TV",1,5400000],["2026-04-29","Inca Residence","Jl Erlangga","Bench sofa",2,6400000],["2026-04-29","Inca Residence","Jl Erlangga","Kabinet buku",1,27000000],["2026-04-29","Inca Residence","Jl Erlangga","Headboard",1,3000000],["2026-04-29","Inca Residence","Jl Erlangga","Side table",2,4000000],["2026-04-29","Inca Residence","Jl Erlangga","Meja",1,4000000],["2026-04-29","Inca Residence","Jl Erlangga","Kabinet gantung",1,9200000],["2026-04-29","Inca Residence","Jl Erlangga","Cermin Dinding",1,2700000],["2026-04-29","Inca Residence","Jl Erlangga","Wardrobe kids",1,18816000],["2026-04-29","Inca Residence","Jl Erlangga","Panel dinding",1,7920000],["2026-04-29","Inca Residence","Jl Erlangga","Headboard",1,3400000],["2026-04-29","Inca Residence","Jl Erlangga","Side table",2,3000000],["2026-04-29","Inca Residence","Jl Erlangga","Wardrobe",1,13400000],["2026-04-29","Inca Residence","Jl Erlangga","Meja kerja / rias",1,5000000],["2026-04-29","Inca Residence","Jl Erlangga","Kabinet gantung",1,7700000],["2026-04-29","Inca Residence","Jl Erlangga","Cermin Dinding",1,2700000],["2026-04-29","Inca Residence","Jl Erlangga","Shelf ambalan master",1,1500000],["2026-04-29","Inca Residence","Jl Erlangga","Wardrobe master",1,26810000],["2026-04-29","Inca Residence","Jl Erlangga","Pintu ruangan",6,18000000],["2025-05-27","Apartemen Park","Pik","lemari",1,4500000],["2025-05-27","Apartemen Park","Pik","Lemari Dapur",1,2500000],["2025-05-27","Apartemen Park","Pik","lemari Gantung",1,2000000],["2025-05-27","Apartemen Park","Pik","Lis Tambalan",1,800000],["2025-05-27","Apartemen Park","Pik","Panel Ranjang",1,2000000],["2025-05-27","Apartemen Park","Pik","lemari",1,4500000],["2025-05-27","Apartemen Park","Pik","Granit",1,600000],["2025-05-27","Apartemen Park","Pik","Panel Granit",1,1000000],["2025-05-27","Apartemen Park","Pik","Meja Gantung",1,2600000],["2025-01-13","Aarti Menteng","Menteng","Lemari Locker",1,4830000],["2025-01-13","Aarti Menteng","Menteng","Box AC",1,800000],["2025-01-13","Aarti Menteng","Menteng","Box Juster",1,600000],["2025-01-13","Aarti Menteng","Menteng","Box Cermin",1,1600000],["2025-01-13","Aarti Menteng","Menteng","Lemari Locker",1,7500000],["2025-01-13","Aarti Menteng","Menteng","Box Ac",1,1200000],["2025-01-13","Aarti Menteng","Menteng","Kja Rias Gantung",1,1500000],["2025-01-13","Aarti Menteng","Menteng","Panel Box Cermin",1,1800000],["2025-01-13","Aarti Menteng","Menteng","A. Lemari Locker",1,4830000],["2025-01-13","Aarti Menteng","Menteng","Box Juster",1,600000],["2025-01-13","Aarti Menteng","Menteng","Box Cermin",1,1600000],["2025-01-13","Aarti Menteng","Menteng","B.Lemari Locker",1,7000000],["2025-01-13","Aarti Menteng","Menteng","Meja Rias Gantung",1,1500000],["2025-01-13","Aarti Menteng","Menteng","Panel Box Cermin",1,1800000],["2025-01-13","Aarti Menteng","Menteng","Meja Lengkung",1,12500000],["2025-01-13","Aarti Menteng","Menteng","pintu Palsu Mentah",1,2000000],["2025-01-13","Aarti Menteng","Menteng","Panel Cermin",1,3500000],["2025-01-13","Aarti Menteng","Menteng","Ambalan Hpl Tiang",1,5700000],["2024-01-20","Ombe","Senayan","Meja",4,12500000],["2024-01-20","Ombe","Senayan","Meja Bulat Kaki Besi",1,1800000],["2024-01-20","Ombe","Senayan","Meja Box Segitiga",1,2800000],["2024-01-20","Ombe","Senayan","Meja Box",1,2000000],["2024-01-20","Ombe","Senayan","Kotak Sampah",1,2700000],["2024-10-03","Onisai Bintaro","Bintaro","Bench",1,7000000],["2024-10-03","Onisai Bintaro","Bintaro","Bingkai Kayu",1,4800000],["2024-05-19","Hai sakai","Meruya","Meja Laci",1,3000000],["2024-05-19","Hai sakai","Meruya","Meja Kasir",1,3000000],["2024-05-19","Hai sakai","Meruya","Panel Custom Wastafel",1,2000000],["2024-07-15","Proyek Meruya","Meruya","Sofa",1,17600000],["2024-07-15","Proyek Meruya","Meruya","Panel HPL",2,2200000],["2024-07-15","Proyek Meruya","Meruya","Meja",1,3000000]];

    // =====================================================================
    //  Sidebar mobile
    // =====================================================================
    (function () {
        var body = document.body;
        document.getElementById('menuBtn').addEventListener('click', function () { body.classList.add('nav-open'); });
        document.getElementById('scrim').addEventListener('click', function () { body.classList.remove('nav-open'); });
        document.addEventListener('keydown', function (e) { if (e.key === 'Escape') { body.classList.remove('nav-open'); } });
    })();

    // =====================================================================
    //  Helper
    // =====================================================================
    var NAMA_BULAN = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];
    var tickStyle = { color: '#8a857e', font: { size: 10 } };
    var WARNA_TAHUN = ['#c28f3e', '#5f7d69', '#b8402f', '#55677a', '#6b4a34'];
    var GRID = '#e6e8e2';

    Chart.defaults.font.family = "'Manrope', 'Segoe UI', sans-serif";
    Chart.defaults.color = '#75706a';

    function angka(n, d) { return Number(n).toLocaleString('id-ID', { maximumFractionDigits: d || 0 }); }
    function rupiah(n) { return 'Rp ' + angka(n); }
    function ringkas(n) {
        if (n >= 1e9) { return 'Rp ' + angka(n / 1e9, 2) + ' M'; }
        if (n >= 1e6) { return 'Rp ' + angka(n / 1e6, 1) + ' jt'; }
        return rupiah(n);
    }
    function potong(s, n) { return s.length > n ? s.substring(0, n - 1) + '…' : s; }
    function urutDesc(obj) {
        return Object.keys(obj).map(function (k) { return [k, obj[k]]; })
                     .sort(function (a, b) { return b[1] - a[1]; });
    }

    // =====================================================================
    //  Agregasi data
    // =====================================================================
    var totalPendapatan = 0, totalQty = 0;
    var perProyek = {}, perLokasi = {}, perTahun = {}, perItem = {}, perTahunBulan = {};
    var tglMin = null, tglMax = null;

    DATA.forEach(function (r) {
        var tgl = r[0], proyek = r[1], lokasi = r[2], item = r[3], qty = r[4], total = r[5];
        var th = tgl.substring(0, 4), bln = parseInt(tgl.substring(5, 7), 10) - 1;

        totalPendapatan += total;
        totalQty += qty;
        perProyek[proyek] = (perProyek[proyek] || 0) + total;
        perLokasi[lokasi] = (perLokasi[lokasi] || 0) + total;
        perTahun[th] = (perTahun[th] || 0) + total;

        if (!perTahunBulan[th]) { perTahunBulan[th] = new Array(12).fill(0); }
        perTahunBulan[th][bln] += total;

        var kunci = item.trim().toLowerCase();
        if (!perItem[kunci]) { perItem[kunci] = { nama: item.trim(), qty: 0 }; }
        perItem[kunci].qty += qty;

        if (tglMin === null || tgl < tglMin) { tglMin = tgl; }
        if (tglMax === null || tgl > tglMax) { tglMax = tgl; }
    });

    var daftarProyek = urutDesc(perProyek);
    var jumlahProyek = daftarProyek.length;
    var tahunList = Object.keys(perTahun).sort();

    // =====================================================================
    //  Kartu Sales Summary
    // =====================================================================
    document.getElementById('heroPill').textContent = angka(DATA.length) + ' item pesanan';
    document.getElementById('valPendapatan').textContent = ringkas(totalPendapatan);
    document.getElementById('valPendapatan').title = rupiah(totalPendapatan);
    document.getElementById('notePendapatan').textContent = rupiah(totalPendapatan);
    document.getElementById('valOrder').textContent = angka(DATA.length);
    document.getElementById('valProduk').textContent = angka(totalQty, 1);
    document.getElementById('valCustomer').textContent = angka(jumlahProyek);
    if (tglMin) {
        document.getElementById('periode').textContent =
            NAMA_BULAN[parseInt(tglMin.substring(5, 7), 10) - 1] + ' ' + tglMin.substring(0, 4) + ' - ' +
            NAMA_BULAN[parseInt(tglMax.substring(5, 7), 10) - 1] + ' ' + tglMax.substring(0, 4);
    }

    document.getElementById('topProyekNama').textContent = daftarProyek[0][0];
    document.getElementById('topProyekNilai').textContent = ringkas(daftarProyek[0][1]);
    document.getElementById('rataProyek').textContent = ringkas(totalPendapatan / jumlahProyek);

    // =====================================================================
    //  1. LINE CHART - Tren Pendapatan Bulanan (satu garis per tahun)
    // =====================================================================
    var juta = function (n) { return Math.round(n / 1e5) / 10; };   // IDR -> juta (1 desimal)

    var garisData = tahunList.map(function (th, i) {
        return {
            label: th,
            data: perTahunBulan[th].map(juta),
            borderColor: WARNA_TAHUN[i % WARNA_TAHUN.length],
            backgroundColor: WARNA_TAHUN[i % WARNA_TAHUN.length],
            tension: 0.35, borderWidth: 3,
            pointRadius: 0, pointHoverRadius: 0
        };
    });

    // Cari titik tertinggi untuk diberi penanda (garis putus-putus + titik)
    var puncak = { ds: 0, idx: 0, val: -1 };
    garisData.forEach(function (ds, di) {
        ds.data.forEach(function (v, mi) {
            if (v > puncak.val) { puncak = { ds: di, idx: mi, val: v }; }
        });
    });

    var highlightPlugin = {
        id: 'highlightPlugin',
        afterDatasetsDraw: function (chart) {
            var ctx = chart.ctx, area = chart.chartArea, sc = chart.scales;
            var active = chart.getActiveElements();
            var idx = active.length ? active[0].index : puncak.idx;
            var warna = garisData[puncak.ds].borderColor;
            var x = sc.x.getPixelForValue(idx);
            var y = sc.y.getPixelForValue(garisData[puncak.ds].data[idx]);
            ctx.save();
            ctx.setLineDash([3, 3]);
            ctx.strokeStyle = warna;
            ctx.lineWidth = 1;
            ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x, area.bottom); ctx.stroke();
            ctx.setLineDash([]);
            ctx.fillStyle = warna;
            ctx.beginPath(); ctx.arc(x, y, 5, 0, Math.PI * 2); ctx.fill();
            ctx.restore();
        }
    };

    new Chart(document.getElementById('trendChart'), {
        type: 'line',
        data: { labels: NAMA_BULAN, datasets: garisData },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            interaction: { mode: 'index', intersect: false },
            plugins: {
                legend: { display: false },
                tooltip: {
                    callbacks: {
                        label: function (c) { return ' ' + c.dataset.label + ': Rp ' + angka(c.parsed.y, 1) + ' jt'; }
                    }
                }
            },
            scales: {
                x: { grid: { display: false }, border: { display: false }, ticks: tickStyle },
                y: {
                    min: 0, border: { display: false }, grid: { color: GRID },
                    ticks: { color: '#8a857e', font: { size: 10 }, callback: function (v) { return angka(v); } },
                    title: { display: true, text: 'juta Rp', font: { size: 10 }, color: '#8a857e' }
                }
            }
        },
        plugins: [highlightPlugin]
    });

    document.getElementById('trendLegend').innerHTML = tahunList.map(function (th, i) {
        return '<span><i style="background:' + WARNA_TAHUN[i % WARNA_TAHUN.length] + '"></i>' + th + '</span>';
    }).join('');

    // =====================================================================
    //  2. BAR CHART - Total Revenue per Proyek
    // =====================================================================
    new Chart(document.getElementById('projectChart'), {
        type: 'bar',
        data: {
            labels: daftarProyek.map(function (p) { return potong(p[0], 16); }),
            datasets: [{
                label: 'Pendapatan (juta Rp)',
                data: daftarProyek.map(function (p) { return juta(p[1]); }),
                backgroundColor: '#5f7d69',
                borderRadius: 5, barPercentage: 0.7, categoryPercentage: 0.8
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: {
                    position: 'bottom',
                    labels: { usePointStyle: true, pointStyle: 'circle', boxWidth: 8, font: { size: 11 } }
                },
                tooltip: {
                    callbacks: {
                        title: function (c) { return daftarProyek[c[0].dataIndex][0]; },
                        label: function (c) { return ' ' + rupiah(daftarProyek[c.dataIndex][1]); }
                    }
                }
            },
            scales: {
                x: { grid: { display: false }, border: { display: false }, ticks: { color: '#8a857e', font: { size: 9 }, maxRotation: 60, minRotation: 45 } },
                y: {
                    beginAtZero: true, border: { display: false }, grid: { color: GRID },
                    ticks: { color: '#8a857e', font: { size: 10 }, callback: function (v) { return angka(v); } }
                }
            }
        }
    });

    // =====================================================================
    //  3. BAR CHART - Pendapatan per Tahun
    // =====================================================================
    var labelNilaiPlugin = {
        id: 'labelNilai',
        afterDatasetsDraw: function (chart) {
            var ctx = chart.ctx;
            chart.getDatasetMeta(0).data.forEach(function (bar, i) {
                ctx.save();
                ctx.fillStyle = '#221a14';
                ctx.font = '600 10px "Manrope", sans-serif';
                ctx.textAlign = 'center';
                ctx.fillText(ringkas(perTahun[tahunList[i]]), bar.x, bar.y - 6);
                ctx.restore();
            });
        }
    };

    new Chart(document.getElementById('yearChart'), {
        type: 'bar',
        data: {
            labels: tahunList,
            datasets: [{
                label: 'Pendapatan',
                data: tahunList.map(function (t) { return perTahun[t]; }),
                backgroundColor: tahunList.map(function (t, i) { return WARNA_TAHUN[i % WARNA_TAHUN.length]; }),
                borderRadius: 6, barPercentage: 0.7, categoryPercentage: 0.8
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            layout: { padding: { top: 18 } },
            plugins: {
                legend: { display: false },
                tooltip: { callbacks: { label: function (c) { return ' ' + rupiah(c.parsed.y); } } }
            },
            scales: {
                x: { grid: { display: false }, border: { display: false }, ticks: tickStyle },
                y: { display: false, beginAtZero: true }
            }
        },
        plugins: [labelNilaiPlugin]
    });

    // =====================================================================
    //  4. DOUGHNUT - Sales Mapping by Location (6 lokasi teratas + lainnya)
    // =====================================================================
    var daftarLokasi = urutDesc(perLokasi);
    var lokasiLabel = [], lokasiNilai = [], sisa = 0;
    daftarLokasi.forEach(function (l, i) {
        if (i < 6) { lokasiLabel.push(l[0]); lokasiNilai.push(l[1]); } else { sisa += l[1]; }
    });
    if (sisa > 0) { lokasiLabel.push('Lainnya'); lokasiNilai.push(sisa); }

    new Chart(document.getElementById('locationChart'), {
        type: 'doughnut',
        data: {
            labels: lokasiLabel,
            datasets: [{
                data: lokasiNilai,
                backgroundColor: ['#c28f3e', '#5f7d69', '#b8402f', '#55677a', '#6b4a34', '#96691f', '#cfd1c9'],
                borderWidth: 2, borderColor: '#fbfbf9'
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            cutout: '62%',
            plugins: {
                legend: {
                    position: 'bottom',
                    labels: { usePointStyle: true, pointStyle: 'circle', boxWidth: 8, font: { size: 11 } }
                },
                tooltip: {
                    callbacks: {
                        label: function (c) {
                            var persen = c.parsed / totalPendapatan * 100;
                            return ' ' + c.label + ': ' + ringkas(c.parsed) + ' (' + angka(persen, 1) + '%)';
                        }
                    }
                }
            }
        }
    });

    // =====================================================================
    //  5. HORIZONTAL BAR - Top Products (10 item dengan total qty tertinggi)
    // =====================================================================
    var topItem = Object.keys(perItem).map(function (k) { return perItem[k]; })
        .sort(function (a, b) { return b.qty - a.qty; }).slice(0, 10);

    new Chart(document.getElementById('topProductsChart'), {
        type: 'bar',
        data: {
            labels: topItem.map(function (p) { return potong(p.nama, 34); }),
            datasets: [{
                label: 'Total Qty',
                data: topItem.map(function (p) { return p.qty; }),
                backgroundColor: '#c28f3e',
                borderRadius: 5,
                barPercentage: 0.6
            }]
        },
        options: {
            indexAxis: 'y',
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { display: false },
                tooltip: { callbacks: { title: function (c) { return topItem[c[0].dataIndex].nama; } } }
            },
            scales: {
                x: {
                    beginAtZero: true, grid: { color: GRID }, border: { display: false },
                    title: { display: true, text: 'Total Qty', font: { size: 10 } }, ticks: tickStyle
                },
                y: { grid: { display: false }, border: { display: false }, ticks: { color: '#221a14', font: { size: 10 } } }
            }
        }
    });

    // =====================================================================
    //  Tombol Export (CSV ringkasan penjualan)
    // =====================================================================
    function exportSummary() {
        var baris = [
            ['Keterangan', 'Nilai'],
            ['Total Pendapatan (IDR)', totalPendapatan],
            ['Total Order (item)', DATA.length],
            ['Product Sold (qty)', totalQty],
            ['Total Customer (proyek)', jumlahProyek]
        ];
        daftarProyek.forEach(function (p) { baris.push(['Pendapatan - ' + p[0], p[1]]); });
        var csv = baris.map(function (r) { return '"' + r.join('","') + '"'; }).join('\n');
        var blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
        var a = document.createElement('a');
        a.href = URL.createObjectURL(blob);
        a.download = 'sales-summary.csv';
        a.click();
    }

    // =====================================================================
    //  FORECAST - Linear Regression (sama dengan notebook "Data Furniture.ipynb")
    //  Alur: pendapatan bulanan (bulan kosong = 0) -> Time_Index 1..n
    //        -> split 80% train / 20% test -> fit OLS di data train
    //        -> evaluasi MAE / RMSE / R2 di data test -> prakiraan h bulan ke depan
    // =====================================================================
    (function () {
        var pad = function (m) { return m < 10 ? '0' + m : '' + m; };
        var y0 = parseInt(tglMin.substring(0, 4), 10), m0 = parseInt(tglMin.substring(5, 7), 10);
        var y1 = parseInt(tglMax.substring(0, 4), 10), m1 = parseInt(tglMax.substring(5, 7), 10);

        // 1) Seri bulanan kontinu (setara resample('MS').sum() -> bulan tanpa transaksi = 0)
        var perBulan = {};
        DATA.forEach(function (r) {
            var k = r[0].substring(0, 7);
            perBulan[k] = (perBulan[k] || 0) + r[5];
        });
        var seri = [], labelHist = [];
        var yy = y0, mm = m0;
        while (yy < y1 || (yy === y1 && mm <= m1)) {
            seri.push(perBulan[yy + '-' + pad(mm)] || 0);
            labelHist.push(NAMA_BULAN[mm - 1] + ' ' + String(yy).substring(2));
            mm++; if (mm > 12) { mm = 1; yy++; }
        }
        var n = seri.length;

        // 2) Split train/test 80:20 (urut waktu, tanpa diacak) seperti di notebook
        var split = Math.floor(n * 0.8);
        var nTest = n - split;

        // 3) Fit Linear Regression (OLS): y = a + b * Time_Index, hanya pada data train
        var xs = [], ys = [], i;
        for (i = 0; i < split; i++) { xs.push(i + 1); ys.push(seri[i]); }
        var m = xs.length, sx = 0, sy = 0;
        for (i = 0; i < m; i++) { sx += xs[i]; sy += ys[i]; }
        var mx = sx / m, my = sy / m, sxx = 0, sxy = 0;
        for (i = 0; i < m; i++) { sxx += Math.pow(xs[i] - mx, 2); sxy += (xs[i] - mx) * (ys[i] - my); }
        var slope = sxy / sxx, intercept = my - slope * mx;
        var sse = 0;
        for (i = 0; i < m; i++) { sse += Math.pow(ys[i] - (intercept + slope * xs[i]), 2); }
        var sResid = Math.sqrt(sse / Math.max(m - 2, 1));      // standard error regresi

        function pred(x) { return intercept + slope * x; }

        // 4) Evaluasi pada data test: MAE, RMSE, R2
        var absSum = 0, sqSum = 0, yMeanTest = 0, ssTot = 0;
        for (i = split; i < n; i++) { yMeanTest += seri[i]; }
        yMeanTest = nTest > 0 ? yMeanTest / nTest : 0;
        for (i = split; i < n; i++) {
            var e = seri[i] - pred(i + 1);
            absSum += Math.abs(e); sqSum += e * e;
            ssTot += Math.pow(seri[i] - yMeanTest, 2);
        }
        var mae = nTest > 0 ? absSum / nTest : 0;
        var rmse = nTest > 0 ? Math.sqrt(sqSum / nTest) : 0;
        var r2 = ssTot > 0 ? 1 - sqSum / ssTot : null;
        // MAPE pada data uji (bulan dengan aktual = 0 dilewati agar tidak terjadi pembagian nol)
var apeSum = 0, nApe = 0;
for (i = split; i < n; i++) {
    if (seri[i] !== 0) {
        apeSum += Math.abs((seri[i] - pred(i + 1)) / seri[i]);
        nApe++;
    }
}
var mape = nApe > 0 ? (apeSum / nApe) * 100 : null;

function interpMape(v) {
    if (v === null) { return '-'; }
    if (v < 10) { return 'Sangat akurat'; }
    if (v <= 20) { return 'Baik'; }
    if (v <= 50) { return 'Cukup'; }
    return 'Buruk';
}

        // 5) Prakiraan h bulan ke depan: Time_Index n+1 ... n+h, rentang 80%
        function hitung(h) {
            var out = [];
            for (var k = 1; k <= h; k++) {
                var x = n + k;
                var f = Math.max(0, pred(x));
                var sd = sResid * Math.sqrt(1 + 1 / m + Math.pow(x - mx, 2) / sxx);
                out.push({ f: f, lo: Math.max(0, f - 1.28 * sd), hi: f + 1.28 * sd });
            }
            return out;
        }
        function labelBulanDepan(k) {
            var ym = (y1 * 12 + (m1 - 1)) + k;
            return NAMA_BULAN[ym % 12] + ' ' + String(Math.floor(ym / 12)).substring(2);
        }

        var chart = null, hasil = [];
        function gambar(h) {
            hasil = hitung(h);
            // Tampilkan 12 bulan terakhir data aktual supaya area prakiraan tidak terhimpit
            var nShow = Math.min(n, 12), off = n - nShow;
            var labels = labelHist.slice(off), j;
            for (j = 1; j <= h; j++) { labels.push(labelBulanDepan(j)); }

            var kosong = function (len) { return new Array(len).fill(null); };
            var aktual = seri.slice(off).map(juta).concat(kosong(h));
            var tail = juta(seri[n - 1]);                       // titik sambung garis
            var fc = kosong(nShow - 1).concat([tail], hasil.map(function (x) { return juta(x.f); }));
            var lo = kosong(nShow - 1).concat([tail], hasil.map(function (x) { return juta(x.lo); }));
            var hi = kosong(nShow - 1).concat([tail], hasil.map(function (x) { return juta(x.hi); }));

            if (chart) { chart.destroy(); }
            chart = new Chart(document.getElementById('forecastChart'), {
                type: 'line',
                data: {
                    labels: labels,
                    datasets: [
                        { label: 'Aktual', data: aktual, borderColor: '#5f7d69', backgroundColor: '#5f7d69', borderWidth: 2.5, tension: 0.25, pointRadius: 0, pointHoverRadius: 4 },
                        { label: 'Prediksi (Linear Regression)', data: fc, borderColor: '#c28f3e', backgroundColor: '#c28f3e', borderWidth: 2.5, borderDash: [6, 4], tension: 0, pointRadius: 3, pointHoverRadius: 5 },
                        { label: 'lo', data: lo, borderColor: 'transparent', backgroundColor: 'transparent', pointRadius: 0, pointHoverRadius: 0, tension: 0 },
                        { label: 'Rentang 80%', data: hi, borderColor: 'transparent', backgroundColor: 'rgba(194,143,62,.18)', fill: '-1', pointRadius: 0, pointHoverRadius: 0, tension: 0 }
                    ]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    interaction: { mode: 'index', intersect: false },
                    plugins: {
                        legend: {
                            position: 'bottom',
                            labels: { usePointStyle: true, pointStyle: 'circle', boxWidth: 8, font: { size: 11 },
                                      filter: function (item) { return item.text !== 'lo'; } }
                        },
                        tooltip: {
                            filter: function (c) { return c.datasetIndex < 2 && c.raw !== null; },
                            callbacks: {
                                label: function (c) {
                                    var s = ' ' + c.dataset.label + ': Rp ' + angka(c.parsed.y, 1) + ' jt';
                                    var k = c.dataIndex - nShow;
                                    if (c.datasetIndex === 1 && k >= 0 && hasil[k]) {
                                        s += ' (' + angka(hasil[k].lo / 1e6, 1) + ' - ' + angka(hasil[k].hi / 1e6, 1) + ')';
                                    }
                                    return s;
                                }
                            }
                        }
                    },
                    scales: {
                        x: { grid: { display: false }, border: { display: false },
                             ticks: { color: '#8a857e', font: { size: 9 }, maxRotation: 60, minRotation: 45, autoSkip: false } },
                        y: { min: 0, border: { display: false }, grid: { color: GRID },
                             ticks: { color: '#8a857e', font: { size: 10 }, callback: function (v) { return angka(v); } },
                             title: { display: true, text: 'juta Rp', font: { size: 10 }, color: '#8a857e' } }
                    }
                }
            });

            // Ringkasan
            var total = hasil.reduce(function (s, x) { return s + x.f; }, 0);
            var rata = total / h;
            var basis = seri.slice(-6).reduce(function (s, v) { return s + v; }, 0) / Math.min(6, n);
            var elDelta = document.getElementById('fcDelta');
            if (basis > 0) {
                var d = (rata - basis) / basis * 100;
                elDelta.textContent = (d >= 0 ? '+' : '') + angka(d, 1) + '%';
                elDelta.className = 'num ' + (d >= 0 ? 'up' : 'down');
            } else { elDelta.textContent = '-'; elDelta.className = 'num'; }

            document.getElementById('fcTotal').textContent = ringkas(total);
            document.getElementById('fcTotalLbl').textContent = 'Total prakiraan ' + h + ' bulan';
            document.getElementById('fcAvg').textContent = ringkas(rata);
            document.getElementById('fcPeriode').textContent = labelBulanDepan(1) + ' - ' + labelBulanDepan(h);

            // Tabel prakiraan per bulan + kumulatif + keterangan Naik/Turun/Tetap (seperti notebook)
            var jt = function (v) { return angka(v / 1e6, 1); };
            var kum = 0, sumVar = 0, prev = null;
            var rows = hasil.map(function (x, idx) {
                kum += x.f; sumVar += Math.pow((x.hi - x.f) / 1.28, 2);
                var ket = 'Tetap';
                if (prev !== null) { ket = x.f > prev ? 'Naik' : (x.f < prev ? 'Turun' : 'Tetap'); }
                prev = x.f;
                return '<tr><td>' + labelBulanDepan(idx + 1) + '</td><td>' + jt(x.f) + '</td><td>' +
                       jt(x.lo) + ' - ' + jt(x.hi) + '</td><td>' + jt(kum) + '</td><td>' + ket + '</td></tr>';
            }).join('');
            document.getElementById('fcTable').innerHTML =
                '<thead><tr><th>Bulan</th><th>Prediksi (jt)</th><th>Rentang 80% (jt)</th><th>Kumulatif (jt)</th><th>Keterangan</th></tr></thead>' +
                '<tbody>' + rows + '</tbody>' +
                '<tfoot><tr><td>Total ' + h + ' bln</td><td>' + jt(total) + '</td><td>' +
                jt(Math.max(0, total - 1.28 * Math.sqrt(sumVar))) + ' - ' + jt(total + 1.28 * Math.sqrt(sumVar)) +
                '</td><td>' + jt(kum) + '</td><td></td></tr></tfoot>';

            document.getElementById('fcNote').textContent =
            'Evaluasi data uji: MAE Rp ' + angka(mae / 1e6, 1) + ' jt, RMSE Rp ' + angka(rmse / 1e6, 1) + ' jt, MAPE ' +
            (mape === null ? '-' : angka(mape, 1) + '% (' + interpMape(mape) + ')') + ', R2 ' +
            (r2 === null ? '-' : angka(r2, 3)) + '. ' +
                (nApe < nTest ? 'MAPE dihitung dari ' + nApe + ' bulan uji yang punya transaksi (bulan dengan aktual Rp 0 dilewati). ' : '') +
                (r2 !== null && r2 <= 0 ? 'R2 <= 0 berarti model belum lebih baik dari sekadar memakai rata-rata, jadi baca prediksi ini sebagai garis tren kasar, bukan angka pasti. ' : '') +
                'Area berwarna = rentang kepercayaan 80%.';
        }

        document.getElementById('fcSeg').addEventListener('click', function (e) {
            var b = e.target.closest('button[data-h]');
            if (!b) { return; }
            Array.prototype.forEach.call(this.querySelectorAll('button'), function (x) { x.classList.remove('on'); });
            b.classList.add('on');
            gambar(parseInt(b.getAttribute('data-h'), 10));
        });

        gambar(12);   // default 12 bulan, sama dengan notebook
    })();
</script>

</body>
</html>
