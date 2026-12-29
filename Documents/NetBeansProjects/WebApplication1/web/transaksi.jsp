<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page session="true" %>
<%!
    // Escape HTML supaya data dari database aman ditampilkan
    static String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
%>

<%
    if ("POST".equalsIgnoreCase(request.getMethod()) && request.getRequestURI().contains("transaksi.jsp")) {
        if (request.getParameter("logout") != null) {
            session.invalidate();
            response.sendRedirect("login.jsp");
            return;
        }
    }
%>

<%
    String aksi = request.getParameter("aksi");
    if ("POST".equalsIgnoreCase(request.getMethod())
            && ("approve".equals(aksi) || "decline".equals(aksi))) {
        Connection c = null;
        String msg = "gagal";
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            Class.forName("com.mysql.cj.jdbc.Driver");
            String url = System.getenv("DB_URL"), u = System.getenv("DB_USER"), pw = System.getenv("DB_PASS");
            if (url == null) url = "jdbc:mysql://localhost:3306/dbweb";
            if (u == null) u = "root";
            if (pw == null) pw = "";
            c = DriverManager.getConnection(url, u, pw);
            c.setAutoCommit(false);

            // Hanya transaksi 'menunggu' yang bisa diproses (mencegah stok terpotong dua kali)
            PreparedStatement ps = c.prepareStatement(
                "UPDATE transaksi SET status = ? WHERE id = ? AND status = 'menunggu'");
            ps.setString(1, "approve".equals(aksi) ? "Approved" : "Declined");
            ps.setInt(2, id);
            boolean ok = ps.executeUpdate() == 1;

            if (ok && "approve".equals(aksi)) {
                PreparedStatement item = c.prepareStatement(
                    "SELECT produk_id, jumlah_beli FROM detail_transaksi WHERE transaksi_id = ?");
                item.setInt(1, id);
                ResultSet r = item.executeQuery();
                PreparedStatement stok = c.prepareStatement(
                    "UPDATE produk SET stok = stok - ? WHERE id = ? AND stok >= ?");
                boolean adaItem = false;
                while (ok && r.next()) {
                    adaItem = true;
                    stok.setInt(1, r.getInt("jumlah_beli"));
                    stok.setInt(2, r.getInt("produk_id"));
                    stok.setInt(3, r.getInt("jumlah_beli"));
                    ok = stok.executeUpdate() == 1;
                }
                ok = ok && adaItem;
            }

            if (ok) { c.commit(); msg = "sukses"; }
            else { c.rollback(); }
        } catch (Exception e) {
            if (c != null) c.rollback();
            application.log("Gagal memproses transaksi", e);
        } finally {
            if (c != null) c.close();
        }
        response.sendRedirect("transaksi.jsp?msg=" + msg);
        return;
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
        String url  = System.getenv("DB_URL");
String user = System.getenv("DB_USER");
String pass = System.getenv("DB_PASS");
if (url == null)  url  = "jdbc:mysql://localhost:3306/dbweb";
if (user == null) user = "root";
if (pass == null) pass = "";

Connection conn = DriverManager.getConnection(url, user, pass);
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
    <title>Transaksi</title>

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
        .nav a:focus-visible, .logout-btn:focus-visible, .menu-btn:focus-visible, .btn:focus-visible {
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
        .head-actions { display: flex; gap: 8px; flex-wrap: wrap; }

        /* ===== Tombol ===== */
        .btn {
            display: inline-flex; align-items: center; gap: 6px;
            border: 1px solid var(--line); background: #fff; color: var(--text);
            padding: 8px 14px; border-radius: 10px;
            font-size: 12px; font-weight: 600; font-family: inherit; cursor: pointer;
            text-decoration: none; white-space: nowrap;
            transition: background .15s, border-color .15s, color .15s;
        }
        .btn .ic { width: 14px; height: 14px; }
        .btn:hover { background: #f4f4f0; border-color: #cfd3cb; }
        .btn.excel .ic { color: var(--sage); }
        .btn.pdf .ic { color: var(--danger); }

        /* ===== Tabel ===== */
        .table-wrap { overflow-x: auto; }
        table { width: 100%; border-collapse: collapse; font-size: 14px; }
        th, td { padding: 14px 14px; text-align: left; border-bottom: 1px solid var(--line); white-space: nowrap; }
        th { font-size: 12px; font-weight: 600; color: var(--muted); background: #f1f2ee; }
        th:first-child { border-radius: 10px 0 0 10px; }
        th:last-child { border-radius: 0 10px 10px 0; }
        tbody tr:last-child td { border-bottom: none; }
        tbody tr[data-row]:hover td { background: #f6f6f2; }
        td.num { color: var(--muted); font-variant-numeric: tabular-nums; }
        td.nama { font-weight: 600; }
        td.rp { font-weight: 600; text-align: right; font-variant-numeric: tabular-nums; }
        th.rp { text-align: right; }
        td.empty { text-align: center; color: var(--muted); padding: 32px; white-space: normal; }
        td.error { text-align: center; color: var(--danger); padding: 32px; white-space: normal; }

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
            .sidebar, .nav a, .logout-btn, .btn { transition: none; }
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
        <a href="dataregister.jsp">
            <svg class="ic" viewBox="0 0 24 24"><circle cx="9" cy="8" r="3.5"/><path d="M2.5 20c0-3.6 2.9-6 6.5-6s6.5 2.4 6.5 6"/><path d="M16 4.5a3.5 3.5 0 0 1 0 7M18 14.3c2 .7 3.5 2.5 3.5 5.7"/></svg>
            Data Register
        </a>
        <a href="masterbarang.jsp">
            <svg class="ic" viewBox="0 0 24 24"><path d="M21 8 12 3 3 8v8l9 5 9-5z"/><path d="m3 8 9 5 9-5M12 13v8"/></svg>
            Master Barang
        </a>
        <a href="transaksi.jsp" class="active" aria-current="page">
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
            <h1>Transaksi</h1>
            <p>Riwayat transaksi penjualan toko Anda, diurutkan dari yang terbaru. Data bisa diekspor ke Excel atau PDF.</p>
            <span class="count-pill"><span class="dot"></span><span id="countText">0 transaksi tercatat</span></span>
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

    <div class="card">
        <div class="card-head">
            <div>
                <h3>Data Transaksi</h3>
                <p class="sub">Semua data di tabel transaksi.</p>
            </div>
            <div class="head-actions">
                <a href="export_transaksi_excel.jsp" class="btn excel" target="_blank" rel="noopener">
                    <svg class="ic" viewBox="0 0 24 24"><path d="M12 15V4M7 9l5-5 5 5M4 15v4a1 1 0 0 0 1 1h14a1 1 0 0 0 1-1v-4"/></svg>
                    Export Excel
                </a>
                <a href="export_transaksi_pdf.jsp" class="btn pdf" target="_blank" rel="noopener">
                    <svg class="ic" viewBox="0 0 24 24"><path d="M12 15V4M7 9l5-5 5 5M4 15v4a1 1 0 0 0 1 1h14a1 1 0 0 0 1-1v-4"/></svg>
                    Export PDF
                </a>
            </div>
        </div>
<% if ("sukses".equals(request.getParameter("msg"))) { %>
    <p style="color:#5f7d69">Transaksi berhasil diproses.</p>
<% } else if ("gagal".equals(request.getParameter("msg"))) { %>
    <p style="color:#b8402f">Gagal: stok kurang, rincian barang tidak ada, atau status sudah berubah.</p>
<% } %>
        <div class="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>No Ref</th>
                        <th>Nama Penerima</th>
                        <th>Alamat</th>
                        <th>Area</th>
                        <th>Nama Barang</th>
                        <th>Dimensi</th>
                        <th>Jumlah</th>
                        <th class="rp">Harga Satuan</th>
                        <th class="rp">Total Harga</th>
                        <th>Tanggal</th>
                        <th>Status</th>
<th>Aksi</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        String url  = System.getenv("DB_URL");
String user = System.getenv("DB_USER");
String pass = System.getenv("DB_PASS");
if (url == null)  url  = "jdbc:mysql://localhost:3306/dbweb";
if (user == null) user = "root";
if (pass == null) pass = "";

Connection conn = DriverManager.getConnection(url, user, pass);
                        Statement stmt = conn.createStatement();
                        // Mengambil seluruh kolom dari tabel transaksi
                        ResultSet rs = stmt.executeQuery(
                            "SELECT id, no_ref, nama_penerima, alamat, category_area, harga, total_harga, tanggal, jumlah, nama_barang, dimension, status FROM transaksi ORDER BY id DESC"
                        );

                        boolean hasData = false;
                        while (rs.next()) {
                            hasData = true;
                            String rawTanggal = rs.getString("tanggal");
                            // Jika tanggal kosong atau bernilai default 0000-00-00, tampilkan strip '-'
                            String tanggalDisplay = (rawTanggal == null || rawTanggal.startsWith("0000")) ? "-" : rawTanggal;
                %>
                    <tr data-row>
                        <td class="num"><%= rs.getInt("id") %></td>
                        <td><%= rs.getInt("no_ref") %></td>
                        <td class="nama"><%= esc(rs.getString("nama_penerima")) %></td>
                        <td><%= esc(rs.getString("alamat")) %></td>
                        <td><%= esc(rs.getString("category_area")) %></td>
                        <td><%= esc(rs.getString("nama_barang")) %></td>
                        <td><%= esc(rs.getString("dimension")) %></td>
                        <td><%= rs.getInt("jumlah") %></td>
                        <td class="rp">Rp <%= String.format("%,d", rs.getInt("harga")) %></td>
                        <td class="rp">Rp <%= String.format("%,d", rs.getInt("total_harga")) %></td>
                        <td><%= esc(tanggalDisplay) %></td>
                        <td><%= esc(rs.getString("status")) %></td>
<td>
    <% if ("menunggu".equalsIgnoreCase(rs.getString("status"))) { %>
        <form method="post" action="transaksi.jsp" style="display:flex;gap:6px">
            <input type="hidden" name="id" value="<%= rs.getInt("id") %>">
            <button class="btn" type="submit" name="aksi" value="approve">Approve</button>
            <button class="btn" type="submit" name="aksi" value="decline"
                    onclick="return confirm('Tolak transaksi ini?')">Decline</button>
        </form>
    <% } else { %>-<% } %>
</td>
                    </tr>
                <%
                        }
                        if (!hasData) {
                %>
                    <tr><td class="empty" colspan="11">Belum ada data transaksi.</td></tr>
                <%
                        }
                        rs.close();
                        stmt.close();
                        conn.close();
                    } catch (Exception e) {
                %>
                    <tr><td class="error" colspan="11">Gagal menampilkan data: <%= esc(e.getMessage()) %></td></tr>
                <%
                    }
                %>
                </tbody>
            </table>
        </div>
    </div>
</main>

<script>
    // Sidebar mobile
    (function () {
        var body = document.body;
        document.getElementById('menuBtn').addEventListener('click', function () { body.classList.add('nav-open'); });
        document.getElementById('scrim').addEventListener('click', function () { body.classList.remove('nav-open'); });
        document.addEventListener('keydown', function (e) { if (e.key === 'Escape') { body.classList.remove('nav-open'); } });
    })();

    // Hitung jumlah transaksi
    document.getElementById('countText').textContent =
        document.querySelectorAll('tr[data-row]').length + ' transaksi tercatat';
</script>

</body>
</html>
