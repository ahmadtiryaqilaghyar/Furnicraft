<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page session="true" %>
<%!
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

    // Batalkan transaksi jika ada permintaan (GET request)
    String batalkanId = request.getParameter("batalkanId");
    if (batalkanId != null) {
        Connection conn = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(
    System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));
            conn.setAutoCommit(false); // Mulai transaksi

            PreparedStatement ps = conn.prepareStatement("UPDATE transaksi SET status = 'dibatalkan' WHERE id = ? AND email = ? AND status = 'menunggu'");
            ps.setInt(1, Integer.parseInt(batalkanId));
            ps.setString(2, email);
            int rowsAffected = ps.executeUpdate();
            ps.close();

            if (rowsAffected > 0) {
                conn.commit(); // Commit transaksi jika berhasil
                response.sendRedirect("update_success.jsp?pesan=Transaksi_berhasil_dibatalkan");
            } else {
                conn.rollback(); // Rollback jika tidak ada baris yang terpengaruh
                response.sendRedirect("update_success.jsp?pesan=Gagal_membatalkan_transaksi._Mungkin_status_sudah_berubah_atau_tidak_valid.");
            }
            return;
        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback(); // Rollback jika ada error
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            response.sendRedirect("update_success.jsp?pesan=Error_saat_membatalkan_transaksi:_"+e.getMessage().replace(" ", "_"));
            return;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true); // Kembalikan auto-commit ke true
                    conn.close();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
        }
    }

    // Tandai transaksi sebagai Completed jika ada permintaan (POST request)
    String completeId = request.getParameter("completeId");
    if (completeId != null) {
        Connection conn = null; // Deklarasikan conn di luar try untuk finally block
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(
    System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));
            conn.setAutoCommit(false); // Mulai transaksi

            // 1. Update status transaksi menjadi 'Completed'
            PreparedStatement psUpdateTransaksi = conn.prepareStatement("UPDATE transaksi SET status = 'Completed' WHERE id = ? AND email = ? AND status = 'Approved'");
            psUpdateTransaksi.setInt(1, Integer.parseInt(completeId));
            psUpdateTransaksi.setString(2, email);
            int rowsAffected = psUpdateTransaksi.executeUpdate();
            psUpdateTransaksi.close();

            if (rowsAffected > 0) {
                // 2. Jika transaksi berhasil di-update, ambil detail item dari detail_transaksi
                PreparedStatement psGetItems = conn.prepareStatement("SELECT produk_id, jumlah_beli FROM detail_transaksi WHERE transaksi_id = ?");
                psGetItems.setInt(1, Integer.parseInt(completeId));
                ResultSet rsItems = psGetItems.executeQuery();

                // 3. Iterasi setiap item dan kurangi stok produk
                PreparedStatement psUpdateStok = conn.prepareStatement("UPDATE produk SET stok = stok - ? WHERE id = ?");
                boolean allStokUpdated = true;

                while (rsItems.next()) {
                    int produkId = rsItems.getInt("produk_id");
                    int jumlahBeli = rsItems.getInt("jumlah_beli");

                    psUpdateStok.setInt(1, jumlahBeli);
                    psUpdateStok.setInt(2, produkId);
                    int stokRowsAffected = psUpdateStok.executeUpdate();

                    if (stokRowsAffected == 0) {
                        allStokUpdated = false; // Gagal update stok untuk salah satu produk
                        break; // Hentikan proses jika ada kegagalan
                    }
                }
                rsItems.close();
                psGetItems.close();
                psUpdateStok.close();

                if (allStokUpdated) {
                    conn.commit(); // Commit transaksi jika semua berhasil
                    response.sendRedirect("update_success.jsp?pesan=Transaksi_berhasil_diselesaikan_dan_stok_produk_diperbarui.");
                } else {
                    conn.rollback(); // Rollback jika ada masalah update stok
                    response.sendRedirect("update_success.jsp?pesan=Gagal_memperbarui_stok_produk_untuk_transaksi_ini._Hubungi_admin.");
                }

            } else {
                conn.rollback(); // Rollback jika status transaksi tidak 'Approved' atau ID tidak cocok
                response.sendRedirect("update_success.jsp?pesan=Gagal_menyelesaikan_transaksi._Status_tidak_Approved_atau_transaksi_tidak_ditemukan.");
            }
            return;
        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback(); // Rollback jika ada error
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            response.sendRedirect("update_success.jsp?pesan=Error_saat_menyelesaikan_transaksi:_"+e.getMessage().replace(" ", "_"));
            return;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true); // Kembalikan auto-commit ke true
                    conn.close();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>FurniCraft - Riwayat</title>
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

        a:focus-visible, button:focus-visible {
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

        /* ===== Tabel riwayat ===== */
        .table-wrap { overflow-x: auto; }

        .riwayat-table { width: 100%; border-collapse: collapse; }

        .riwayat-table th,
        .riwayat-table td {
            padding: 14px 12px;
            border-bottom: 1px solid var(--line);
            text-align: center;
            vertical-align: middle;
            font-size: 14px;
        }
        .riwayat-table tr:last-child td { border-bottom: none; }

        .riwayat-table th {
            background: var(--tint);
            color: var(--ink-2);
            font-weight: 700;
            font-size: 13px;
            white-space: nowrap;
        }
        .riwayat-table th:first-child { border-radius: 10px 0 0 10px; }
        .riwayat-table th:last-child { border-radius: 0 10px 10px 0; }

        .riwayat-table td.nama { text-align: left; font-weight: 700; color: var(--ink-2); }
        .riwayat-table td.alamat { text-align: left; max-width: 260px; color: var(--muted); }
        .riwayat-table td.angka { white-space: nowrap; font-weight: 800; color: var(--oak-deep); }
        .riwayat-table td.tanggal { white-space: nowrap; color: var(--muted); font-size: 13px; }
        .riwayat-table .kosong { padding: 36px 12px; color: var(--muted); }

        /* ===== Badge status ===== */
        .status {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 700;
            background: var(--tint);
            color: var(--ink-2);
            white-space: nowrap;
        }
        .status-menunggu   { background: #f7e9cf; color: #7a5410; }
        .status-approved   { background: #dfe8f1; color: #2c4a68; }
        .status-completed  { background: #dcefe2; color: #26573a; }
        .status-dibatalkan { background: #f5dcd6; color: #8a2f1f; }

        /* ===== Tombol aksi ===== */
        .aksi-form { margin: 0; }

        .btn-action {
            padding: 7px 16px;
            border-radius: 999px;
            font-family: inherit;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            transition: background .15s, color .15s, border-color .15s;
        }

        .btn-batal { background: transparent; color: var(--danger); border: 1px solid var(--danger); }
        .btn-batal:hover { background: var(--danger); color: #fff; }

        .btn-complete { background: var(--oak); color: var(--ink); border: 1px solid var(--oak); }
        .btn-complete:hover { background: #c8944e; border-color: #c8944e; }

        .aksi-kosong { color: var(--muted); }

        .error-msg { color: var(--danger); font-size: 14px; text-align: center; }

        .footer { padding: 22px var(--gutter) 30px; text-align: center; font-size: 12px; color: var(--muted); border-top: 1px solid var(--line); }

        /* ===== Responsif ===== */
        @media (max-width: 960px) {
            .pendants { width: 90%; right: 0; opacity: .6; }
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
            .riwayat-table th, .riwayat-table td { padding: 10px 8px; font-size: 13px; }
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
            <a href="riwayatuser.jsp" class="aktif" aria-current="page">Riwayat</a>
            <a href="profil.jsp">Profil</a>
            <a href="riwayatuser.jsp?aksi=logout" class="keluar">Keluar</a>
        </div>
    </nav>

    <div class="hero-body">
        <h1>Riwayat Transaksi</h1>
        <p>Pantau status pesanan Anda di sini.</p>
    </div>
</header>

<main>
    <div class="section-title">
        <h2>Daftar Riwayat Transaksi Anda</h2>
        <span>Diurutkan dari yang terbaru</span>
    </div>

    <div class="panel">
    <%
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        SimpleDateFormat fmtTanggal = new SimpleDateFormat("dd-MM-yyyy HH:mm");
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(
    System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));
            ps = conn.prepareStatement("SELECT * FROM transaksi WHERE email = ? ORDER BY tanggal DESC, id DESC");
            ps.setString(1, email);
            rs = ps.executeQuery();
    %>
        <div class="table-wrap">
        <table class="riwayat-table">
            <tr>
                <th>No</th>
                <th>Nama Penerima</th>
                <th>Barang</th>
                <th>Alamat</th>
                <th>Total Harga</th>
                <th>Metode</th>
                <th>Status</th>
                <th>Tanggal</th>
                <th>Aksi</th>
            </tr>
    <%
            int no = 1;
            while (rs.next()) {
                String currentStatus = rs.getString("status");
                int transaksiId = rs.getInt("id");
                Timestamp tgl = rs.getTimestamp("tanggal");
                String statusClass = "";

                if ("menunggu".equalsIgnoreCase(currentStatus)) {
                    statusClass = "status-menunggu";
                } else if ("Approved".equalsIgnoreCase(currentStatus)) {
                    statusClass = "status-approved";
                } else if ("Completed".equalsIgnoreCase(currentStatus)) {
                    statusClass = "status-completed";
                } else if ("dibatalkan".equalsIgnoreCase(currentStatus) || "Declined".equalsIgnoreCase(currentStatus)) {
                    statusClass = "status-dibatalkan";
                }
    %>
            <tr>
                <td><%= no++ %></td>
                <td class="nama"><%= esc(rs.getString("nama_penerima")) %></td>
                <td style="text-align:left">
                <%
                    PreparedStatement psItem = conn.prepareStatement(
                        "SELECT p.nama_barang, d.jumlah_beli FROM detail_transaksi d " +
                        "JOIN produk p ON d.produk_id = p.id WHERE d.transaksi_id = ?");
                    psItem.setInt(1, transaksiId);
                    ResultSet rsItem = psItem.executeQuery();
                    boolean adaItem = false;
                    while (rsItem.next()) {
                        adaItem = true;
                %>
                    <div><%= esc(rsItem.getString("nama_barang")) %> &times; <%= rsItem.getInt("jumlah_beli") %></div>
                <%
                    }
                    rsItem.close();
                    psItem.close();
                    if (!adaItem) { out.print("-"); }
                %>
                </td>
                <td class="alamat"><%= esc(rs.getString("alamat")) %></td>
                <td class="angka">Rp <%= rupiah(rs.getLong("total_harga")) %></td>
                <td><%= esc(rs.getString("metode_pembayaran")) %></td>
                <td><span class="status <%= statusClass %>"><%= esc(currentStatus) %></span></td>
                <td class="tanggal"><%= tgl == null ? "-" : fmtTanggal.format(tgl) %></td>
                <td>
                    <% if ("menunggu".equalsIgnoreCase(currentStatus)) { %>
                        <form method="get" action="riwayatuser.jsp" class="aksi-form" onsubmit="return confirm('Yakin ingin membatalkan transaksi ini? Aksi ini tidak dapat dibatalkan.');">
                            <input type="hidden" name="batalkanId" value="<%= transaksiId %>">
                            <button class="btn-action btn-batal" type="submit">Batalkan</button>
                        </form>
                    <% } else if ("Approved".equalsIgnoreCase(currentStatus)) { %>
                        <form method="post" action="riwayatuser.jsp" class="aksi-form" onsubmit="return confirm('Apakah Anda yakin sudah menerima barang dan ingin menyelesaikan transaksi ini? Stok produk akan diperbarui.');">
                            <input type="hidden" name="completeId" value="<%= transaksiId %>">
                            <button class="btn-action btn-complete" type="submit">Selesaikan</button>
                        </form>
                    <% } else { %>
                        <span class="aksi-kosong">-</span>
                    <% } %>
                </td>
            </tr>
    <%
            }
            if (no == 1) {
    %>
            <tr>
                <td colspan="9" class="kosong">Belum ada transaksi.</td>
            </tr>
    <%
            }
    %>
        </table>
        </div>
    <%
        } catch (Exception e) {
            out.println("<p class='error-msg'>Error: " + esc(e.getMessage()) + "</p>");
        } finally {
            // Pastikan semua resource ditutup
            if (rs != null) try { rs.close(); } catch (SQLException ignore) {}
            if (ps != null) try { ps.close(); } catch (SQLException ignore) {}
            if (conn != null) try { conn.close(); } catch (SQLException ignore) {}
        }
    %>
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
