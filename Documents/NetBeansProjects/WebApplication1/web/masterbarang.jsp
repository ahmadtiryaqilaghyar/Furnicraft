<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.io.File" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page session="true" %>
<%!
    // Escape karakter khusus HTML agar nama barang (mis. "Cermin & Cabinet") aman ditampilkan
    static String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }

    // Urutan folder pencarian foto
    private static final String[] FOLDER_FOTO = { "uploads/", "images/", "images/produk/" };
    private static final String[] EKSTENSI = { ".jpg", ".jpeg", ".png", ".webp", ".jfif" };

    private String kataKunciFoto(String nama) {
        String n = nama == null ? "" : nama.toLowerCase();
        if (n.contains("plafon") || n.contains("ceiling")) return "plafon";
        if (n.matches(".*\\btv\\b.*"))                      return "tv";
        if (n.contains("console") || n.contains("counter")) return "console";
        if (n.contains("coffee") || n.contains("meja kopi")) return "meja-kopi";
        if (n.contains("kulkas") || n.contains("fridge"))   return "kulkas";
        if (n.contains("kitchen") || n.contains("dapur"))   return "kitchen";
        if (n.contains("cabinet") || n.contains("lemari") || n.contains("wardrobe") || n.contains("kabinet")) return "lemari";
        if (n.contains("panel"))                            return "panel";
        if (n.contains("dining") || n.contains("meja") || n.contains("table")) return "meja-makan";
        if (n.contains("sofa") || n.contains("bench"))      return "sofa";
        if (n.contains("bed") || n.contains("kasur") || n.contains("tempat tidur") || n.contains("headboard")) return "tempat-tidur";
        if (n.contains("cermin"))                           return "cermin";
        if (n.contains("rak") || n.contains("buku"))        return "rak";
        return "default";
    }

    private String slug(String nama) {
        if (nama == null) return "";
        return nama.toLowerCase().replaceAll("[^a-z0-9]+", "-").replaceAll("^-|-$", "");
    }

    private boolean fileAda(ServletContext ctx, String relPath) {
        String real = ctx.getRealPath("/" + relPath);
        return real != null && new File(real).isFile();
    }

    // Prioritas: gambar di tabel barang, gambar di tabel produk, lalu tebakan dari nama
    private String cariGambar(ServletContext ctx, String gambarBarang, String gambarProduk, String nama) {
        List<String> kandidat = new ArrayList<String>();
        for (String v : new String[] { gambarBarang, gambarProduk }) {
            if (v == null || v.trim().isEmpty()) continue;
            v = v.trim();
            if (v.startsWith("http://") || v.startsWith("https://")) return v;
            if (v.contains("..")) continue;
            kandidat.add(v);
            if (!v.contains(".")) {
                for (String e : EKSTENSI) kandidat.add(v + e);
            }
        }
        for (String dasar : new String[] { slug(nama), kataKunciFoto(nama) }) {
            if (dasar.isEmpty()) continue;
            for (String e : EKSTENSI) kandidat.add(dasar + e);
        }

        for (String nm : kandidat) {
            if (nm.contains("/")) {
                if (fileAda(ctx, nm)) return nm;
            } else {
                for (String f : FOLDER_FOTO) {
                    if (fileAda(ctx, f + nm)) return f + nm;
                }
            }
        }

        // WAR belum di-extract: server tidak bisa memeriksa file
        if (ctx.getRealPath("/") == null && !kandidat.isEmpty()) {
            String nm = kandidat.get(0);
            return nm.contains("/") ? nm : "images/" + nm;
        }
        return null;
    }
%>
<%
    if ("POST".equalsIgnoreCase(request.getMethod()) && request.getRequestURI().contains("masterbarang.jsp")) {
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
        if (rs.next()) nama = rs.getString("nama");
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
    <title>Master Barang</title>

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
        .btn:focus-visible, .close-btn:focus-visible, .pagination button:focus-visible, .search input:focus-visible {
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

        /* ===== Toolbar & pencarian ===== */
        .toolbar { display: flex; justify-content: space-between; align-items: center; gap: 12px; margin-bottom: 14px; flex-wrap: wrap; }
        .search { position: relative; width: 280px; max-width: 100%; }
        .search .ic { position: absolute; left: 12px; top: 50%; transform: translateY(-50%); width: 17px; height: 17px; color: var(--muted); pointer-events: none; }
        .search input {
            width: 100%; padding: 10px 12px 10px 38px;
            border: 1px solid var(--line); border-radius: 10px;
            background: #fff; color: var(--text);
            font-family: inherit; font-size: 13px;
        }
        .search input:focus { outline: none; border-color: var(--brass); box-shadow: 0 0 0 3px var(--brass-soft); }
        .info-text { color: var(--muted); font-size: 13px; }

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
        th, td { padding: 14px 14px; text-align: left; border-bottom: 1px solid var(--line); vertical-align: middle; }
        th { font-size: 12px; font-weight: 600; color: var(--muted); background: #f1f2ee; white-space: nowrap; }
        th:first-child { border-radius: 10px 0 0 10px; }
        th:last-child { border-radius: 0 10px 10px 0; }
        tbody tr:last-child td { border-bottom: none; }
        tbody tr[data-search]:hover td { background: #f6f6f2; }
        td.num { color: var(--muted); width: 52px; font-variant-numeric: tabular-nums; }
        td.nama { font-weight: 600; min-width: 160px; }
        td.harga { white-space: nowrap; font-weight: 600; }
        td.empty { text-align: center; color: var(--muted); padding: 32px; }
        .actions { display: flex; gap: 8px; }

        img.thumb {
            width: 80px; height: 80px;
            object-fit: contain;
            border-radius: 12px;
            border: 1px solid var(--line);
            background: #fff;
            display: block;
        }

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
        .btn.edit:hover { background: var(--brass-soft); border-color: var(--brass); color: var(--brass-deep); }
        .btn.delete { color: var(--danger); }
        .btn.delete:hover { background: #fbeae6; border-color: #eab5aa; }
        .btn.primary { background: var(--brass); border-color: var(--brass); color: var(--walnut); }
        .btn.primary:hover { background: #b0802f; border-color: #b0802f; color: #fff; }

        /* ===== Paginasi ===== */
        .pagination { display: flex; justify-content: center; align-items: center; gap: 14px; margin-top: 18px; padding-top: 16px; border-top: 1px solid var(--line); }
        .pagination button {
            border: 1px solid var(--line); background: #fff; color: var(--text);
            padding: 8px 14px; border-radius: 10px;
            font-size: 12px; font-weight: 600; font-family: inherit; cursor: pointer;
            transition: background .15s, border-color .15s;
        }
        .pagination button:hover:not(:disabled) { background: #f4f4f0; border-color: #cfd3cb; }
        .pagination button:disabled { opacity: .4; cursor: not-allowed; }
        .pagination span { color: var(--muted); font-size: 13px; }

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
        .field input[type="file"] { padding: 8px 10px; font-size: 13px; }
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
            .sidebar, .nav a, .logout-btn, .btn, .close-btn, .field input, .pagination button { transition: none; }
        }
    </style>
    <script>
        // Ikon furniture (SVG) otomatis dipakai bila file gambar di folder uploads/ tidak ditemukan
        function kategoriBarang(n) {
            var s = (n || '').toLowerCase();
            function has() { for (var i = 0; i < arguments.length; i++) { if (s.indexOf(arguments[i]) !== -1) return true; } return false; }
            if (has('headboard', 'ranjang', 'custom bed')) return 'bed';
            if (has('nakas', 'side table')) return 'nightstand';
            if (has('wardrobe', 'wadrobe', 'lemari', 'locker')) return 'wardrobe';
            if (has('sofa', 'bench')) return 'sofa';
            if (has('pintu', 'jendela', 'kusen', 'partisi')) return 'door';
            if (has('cermin')) return 'mirror';
            if (has('meja', 'table', 'counter', 'rias', 'dj booth', 'pedestal') || /\bbar\b/.test(s)) return 'table';
            if (has('cabinet', 'kabinet', 'kitchen', 'island', 'console', 'kulkas')) return 'cabinet';
            if (has('rak', 'ambalan', 'shelf', 'rack', 'braket')) return 'shelf';
            if (has('panel', 'wall', 'list', 'plafon', 'plint', 'bingkai', 'ornamen', 'granit', 'cover', 'frame', 'padded', 'finish', 'cork', 'tambalan')) return 'panel';
            return 'box';
        }

        function ikonBarang(nama) {
            var s = (nama || '').toLowerCase(), cat = kategoriBarang(nama);
            var WOOD = [['#d2a679', '#b07d4f', '#7b5231'], ['#c9966b', '#a5714a', '#6f4a2e'], ['#dcb88e', '#bf9467', '#8a6340'], ['#b98a62', '#946444', '#5f3f29']];
            var pal;
            if (s.indexOf('hijau') !== -1) pal = ['#7fbf9a', '#559c76', '#386e52'];
            else if (s.indexOf('putih') !== -1 || s.indexOf('hpl') !== -1) pal = ['#f6f4ef', '#ddd8cd', '#aaa391'];
            else { var h = 0; for (var i = 0; i < s.length; i++) { h = (h * 31 + s.charCodeAt(i)) >>> 0; } pal = WOOD[h % 4]; }
            var l = pal[0], m = pal[1], k = pal[2];
            var BG = { wardrobe: '#f3ece3', cabinet: '#eef1ea', table: '#f4eee6', sofa: '#ece9f1', bed: '#e9eef3', nightstand: '#f3ede6', mirror: '#e8f0f3', door: '#f1ebe3', shelf: '#eef0e8', panel: '#f2ece4', box: '#efede8' };

            function R(x1, y1, x2, y2, f, st, w, rx) {
                return '<rect x="' + x1 + '" y="' + y1 + '" width="' + (x2 - x1) + '" height="' + (y2 - y1) + '" fill="' + f + '"' +
                    (st ? ' stroke="' + st + '" stroke-width="' + (w || 3) + '"' : '') + (rx ? ' rx="' + rx + '"' : '') + '/>';
            }
            function E(x1, y1, x2, y2, f, st, w) {
                return '<ellipse cx="' + ((x1 + x2) / 2) + '" cy="' + ((y1 + y2) / 2) + '" rx="' + ((x2 - x1) / 2) + '" ry="' + ((y2 - y1) / 2) + '" fill="' + f + '"' +
                    (st ? ' stroke="' + st + '" stroke-width="' + (w || 3) + '"' : '') + '/>';
            }
            function L(x1, y1, x2, y2, c, w) {
                return '<line x1="' + x1 + '" y1="' + y1 + '" x2="' + x2 + '" y2="' + y2 + '" stroke="' + c + '" stroke-width="' + w + '" stroke-linecap="round"/>';
            }

            var b = E(50, 282, 310, 312, 'rgba(0,0,0,0.15)');
            if (cat === 'cabinet') {
                b += R(60, 104, 300, 128, l, k, 4, 8) + R(72, 128, 288, 282, m, k, 4) + R(82, 140, 176, 270, l, k, 3) + R(184, 140, 278, 270, l, k, 3) +
                     R(162, 185, 170, 225, k) + R(190, 185, 198, 225, k) + R(70, 282, 290, 296, k);
            } else if (cat === 'wardrobe') {
                b += R(88, 40, 272, 62, l, k, 4, 8) + R(96, 62, 264, 284, m, k, 4) + R(106, 74, 176, 274, l, k, 3) + R(184, 74, 254, 274, l, k, 3) +
                     R(166, 150, 172, 200, k) + R(188, 150, 194, 200, k) + R(90, 284, 270, 298, k);
            } else if (cat === 'table') {
                b += R(52, 128, 308, 160, l, k, 4, 10) + R(76, 160, 92, 288, m, k, 3) + R(272, 160, 288, 288, m, k, 3) + R(92, 160, 272, 176, m, k, 2);
            } else if (cat === 'sofa') {
                b += R(78, 112, 282, 200, m, k, 4, 22) + R(60, 188, 300, 252, l, k, 4, 16) + R(42, 140, 88, 260, m, k, 4, 18) + R(272, 140, 318, 260, m, k, 4, 18) +
                     L(180, 196, 180, 250, k, 3) + R(74, 258, 86, 284, k) + R(276, 258, 288, 284, k);
            } else if (cat === 'bed') {
                b += R(52, 70, 308, 196, m, k, 4, 14) + R(70, 88, 290, 180, l, k, 2) + R(46, 194, 314, 262, '#f4f1ea', k, 4, 14) +
                     R(70, 170, 160, 208, '#fff', '#c9c4b8', 3, 14) + R(200, 170, 290, 208, '#fff', '#c9c4b8', 3, 14) + R(46, 222, 314, 262, '#8fa6bd', '#5f7890', 3, 10) +
                     R(54, 262, 76, 290, k) + R(284, 262, 306, 290, k);
            } else if (cat === 'nightstand') {
                b += R(96, 112, 264, 134, l, k, 4, 8) + R(106, 134, 254, 262, m, k, 4) + R(116, 146, 244, 192, l, k, 3) + R(116, 200, 244, 252, l, k, 3) +
                     E(172, 162, 188, 178, k) + E(172, 220, 188, 236, k) + R(112, 262, 122, 292, k) + R(238, 262, 248, 292, k);
            } else if (cat === 'mirror') {
                b += E(96, 36, 264, 296, m, k, 5) + E(114, 54, 246, 278, '#dcecf3', k, 3) + L(150, 90, 196, 70, 'rgba(255,255,255,0.8)', 8) + L(140, 130, 210, 92, 'rgba(255,255,255,0.6)', 6);
            } else if (cat === 'door') {
                b += R(92, 36, 268, 296, k) + R(104, 48, 256, 296, l, m, 3) + R(120, 64, 240, 150, m, k, 3) + R(120, 166, 240, 276, m, k, 3) + E(222, 172, 238, 188, k);
            } else if (cat === 'shelf') {
                b += R(76, 50, 284, 292, m, k, 4) + R(88, 62, 272, 280, BG.shelf, k, 3) + R(88, 132, 272, 142, l, k, 2) + R(88, 206, 272, 216, l, k, 2) +
                     R(100, 92, 124, 132, '#c0504d', k, 2) + R(128, 98, 148, 132, '#4f81bd', k, 2) + R(152, 88, 180, 132, '#9bbb59', k, 2) + R(200, 104, 250, 132, l, k, 2) +
                     R(100, 166, 160, 206, '#8064a2', k, 2) + R(176, 176, 206, 206, '#f79646', k, 2) + R(220, 160, 258, 206, '#4bacc6', k, 2) +
                     R(104, 238, 154, 280, l, k, 2) + R(190, 244, 250, 280, '#c0504d', k, 2);
            } else if (cat === 'panel') {
                b += R(46, 56, 314, 296, m, k, 4);
                for (var x = 56, i = 0; x < 300; x += 22, i++) { b += R(x, 64, x + 18, 288, i % 2 === 0 ? l : m, k, 1); }
            } else {
                b += '<polygon points="70,130 250,130 290,96 110,96" fill="' + l + '" stroke="' + k + '"/>' + R(70, 130, 250, 280, m, k, 4) +
                     '<polygon points="250,130 290,96 290,246 250,280" fill="' + k + '"/>' + L(90, 175, 230, 175, k, 3);
            }
            var svg = '<svg xmlns="http://www.w3.org/2000/svg" width="160" height="160" viewBox="0 0 360 360"><rect width="360" height="360" fill="' + BG[cat] + '"/>' + b + '</svg>';
            return 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg);
        }

        function gambarFallback(img) {
            img.onerror = null;                       // cegah perulangan
            img.src = ikonBarang(img.dataset.nama);
        }
    </script>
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
        <a href="masterbarang.jsp" class="active" aria-current="page">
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
            <h1>Master Barang</h1>
            <p>Kelola daftar barang di toko Anda: tambah barang baru, ubah harga dan stok, atau hapus barang yang sudah tidak dijual.</p>
            <span class="count-pill"><span class="dot"></span><span id="countText">0 barang terdaftar</span></span>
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
        if ("1".equals(success)) {
    %>
    <div class="alert" role="status">
        <svg class="ic" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="m8 12.5 2.8 2.8L16 10"/></svg>
        Barang berhasil ditambahkan.
    </div>
    <% } %>

    <div class="card">
        <div class="card-head">
            <div>
                <h3>Daftar Barang</h3>
                <p class="sub">Semua barang di tabel barang.</p>
            </div>
            <div class="head-actions">
                <a href="exportword.jsp" class="btn">
                    <svg class="ic" viewBox="0 0 24 24"><path d="M12 15V4M7 9l5-5 5 5M4 15v4a1 1 0 0 0 1 1h14a1 1 0 0 0 1-1v-4"/></svg>
                    Export Word
                </a>
                <a href="exportjson.jsp" class="btn">
                    <svg class="ic" viewBox="0 0 24 24"><path d="M12 15V4M7 9l5-5 5 5M4 15v4a1 1 0 0 0 1 1h14a1 1 0 0 0 1-1v-4"/></svg>
                    Export JSON
                </a>
                <button type="button" class="btn primary" onclick="openAddModal()">
                    <svg class="ic" viewBox="0 0 24 24"><path d="M12 5v14M5 12h14"/></svg>
                    Tambah Barang
                </button>
            </div>
        </div>

        <div class="toolbar">
            <label class="search">
                <svg class="ic" viewBox="0 0 24 24"><circle cx="11" cy="11" r="6.5"/><path d="m16 16 4.5 4.5"/></svg>
                <input type="search" id="searchInput" placeholder="Cari nama barang" aria-label="Cari nama barang" oninput="goFirstPage()">
            </label>
            <span class="info-text" id="infoText"></span>
        </div>

        <div class="table-wrap">
            <table>
                <thead>
                <tr>
                    <th>No</th>
                    <th>Nama Barang</th>
                    <th>Gambar</th>
                    <th>Stok</th>
                    <th>Harga</th>
                    <th>Aksi</th>
                </tr>
                </thead>
                <tbody id="barangBody">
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

                        Map<String, String> fotoProduk = new HashMap<String, String>();
                        try {
                            Statement sp = conn.createStatement();
                            ResultSet rp = sp.executeQuery("SELECT nama_barang, gambar FROM produk");
                            while (rp.next()) {
                                String np = rp.getString("nama_barang");
                                if (np != null) fotoProduk.put(np.trim().toLowerCase(), rp.getString("gambar"));
                            }
                            rp.close();
                            sp.close();
                        } catch (SQLException ex) { /* tabel/kolom gambar tidak ada: lewati */ }
                        Statement stmt = conn.createStatement();
                        ResultSet rs = stmt.executeQuery("SELECT * FROM barang ORDER BY id");
                        int no = 1;
                        while (rs.next()) {
                            int id = rs.getInt("id");
                            String namaBarang = rs.getString("nama_barang");
                            int harga = rs.getInt("harga");
                            int stok = rs.getInt("stok");
                            String gambar = rs.getString("gambar");
                %>
                <tr data-search="<%= esc(namaBarang.toLowerCase()) %>">
                    <td class="num"><%= no++ %></td>
                    <td class="nama"><%= esc(namaBarang) %></td>
                    <td><%
                            String src = cariGambar(application, gambar,
                                    fotoProduk.get(namaBarang.trim().toLowerCase()), namaBarang);
                            if (src != null && !src.startsWith("http")) {
                                src = request.getContextPath() + "/" + src;
                            }
                        %>
                        <img class="thumb" loading="lazy"
                             src="<%= src == null ? "" : esc(src) %>"
                             data-nama="<%= esc(namaBarang) %>"
                             alt="<%= esc(namaBarang) %>"
                             onerror="gambarFallback(this)">
                    </td>
                    <td><%= stok %></td>
                    <td class="harga">Rp <%= String.format("%,d", harga) %></td>
                    <td>
                        <div class="actions">
                            <button type="button" class="btn edit"
                                    data-id="<%= id %>"
                                    data-nama="<%= esc(namaBarang) %>"
                                    data-harga="<%= harga %>"
                                    data-stok="<%= stok %>"
                                    onclick="openEditModal(this)">
                                <svg class="ic" viewBox="0 0 24 24"><path d="M4 20h4L19 9a2.1 2.1 0 0 0-4-4L4 16z"/><path d="m14 6 4 4"/></svg>
                                Edit
                            </button>
                            <a href="hapusbarang.jsp?id=<%= id %>" class="btn delete" onclick="return confirm('Yakin ingin menghapus barang ini?')">
                                <svg class="ic" viewBox="0 0 24 24"><path d="M4 7h16M10 11v6M14 11v6M6 7l1 12a1 1 0 0 0 1 1h8a1 1 0 0 0 1-1l1-12M9 7V4h6v3"/></svg>
                                Hapus
                            </a>
                        </div>
                    </td>
                </tr>
                <%
                        }
                        conn.close();
                        if (no == 1) {
                %>
                <tr><td class="empty" colspan="6">Belum ada barang terdaftar.</td></tr>
                <%
                        }
                    } catch (Exception e) {
                %>
                <tr><td class="empty" colspan="6">Gagal menampilkan data: <%= esc(e.getMessage()) %></td></tr>
                <%
                    }
                %>
                </tbody>
            </table>
        </div>

        <div class="pagination">
            <button type="button" id="prevBtn" onclick="changePage(-1)">&laquo; Sebelumnya</button>
            <span id="pageText"></span>
            <button type="button" id="nextBtn" onclick="changePage(1)">Berikutnya &raquo;</button>
        </div>
    </div>
</main>

<!-- Modal Tambah -->
<div class="modal" id="modal">
    <div class="modal-content" role="dialog" aria-modal="true" aria-labelledby="addTitle">
        <button type="button" class="close-btn" onclick="closeModal('modal')" aria-label="Tutup">
            <svg class="ic" viewBox="0 0 24 24"><path d="M6 6l12 12M18 6 6 18"/></svg>
        </button>
        <h3 id="addTitle">Tambah Barang</h3>
        <p class="sub">Isi data barang baru.</p>
        <form action="inputbarang.jsp" method="post" enctype="multipart/form-data">
            <div class="field">
                <label for="addNama">Nama Barang</label>
                <input type="text" name="nama_barang" id="addNama" required>
            </div>
            <div class="field">
                <label for="addHarga">Harga</label>
                <input type="number" name="harga" id="addHarga" required>
            </div>
            <div class="field">
                <label for="addStok">Stok</label>
                <input type="number" name="stok" id="addStok" required>
            </div>
            <div class="field">
                <label for="addGambar">Gambar</label>
                <input type="file" name="gambar" id="addGambar" accept="image/*" required>
            </div>
            <button type="submit" class="btn primary">Simpan</button>
        </form>
    </div>
</div>

<!-- Modal Edit -->
<div class="modal" id="modalEdit">
    <div class="modal-content" role="dialog" aria-modal="true" aria-labelledby="editTitle">
        <button type="button" class="close-btn" onclick="closeModal('modalEdit')" aria-label="Tutup">
            <svg class="ic" viewBox="0 0 24 24"><path d="M6 6l12 12M18 6 6 18"/></svg>
        </button>
        <h3 id="editTitle">Edit Barang</h3>
        <p class="sub">Perbarui data barang. Kosongkan gambar jika tidak diganti.</p>
        <form action="editbarang.jsp" method="post" enctype="multipart/form-data">
            <input type="hidden" name="id" id="editId">
            <div class="field">
                <label for="editNama">Nama Barang</label>
                <input type="text" name="nama_barang" id="editNama">
            </div>
            <div class="field">
                <label for="editHarga">Harga</label>
                <input type="number" name="harga" id="editHarga">
            </div>
            <div class="field">
                <label for="editStok">Stok</label>
                <input type="number" name="stok" id="editStok">
            </div>
            <div class="field">
                <label for="editGambar">Ganti Gambar</label>
                <input type="file" name="gambar" id="editGambar">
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

    // ===== Modal =====
    function openAddModal() {
        document.getElementById("modal").classList.add("open");
        document.getElementById("addNama").focus();
    }

    function closeModal(id) {
        document.getElementById(id).classList.remove("open");
    }

    // Data diambil dari atribut data-* tombol, jadi nama dengan tanda kutip / & aman
    function openEditModal(btn) {
        document.getElementById("editId").value = btn.dataset.id;
        document.getElementById("editNama").value = btn.dataset.nama;
        document.getElementById("editHarga").value = btn.dataset.harga;
        document.getElementById("editStok").value = btn.dataset.stok;
        document.getElementById("modalEdit").classList.add("open");
        document.getElementById("editNama").focus();
    }

    ["modal", "modalEdit"].forEach(function (id) {
        var el = document.getElementById(id);
        el.addEventListener("click", function (e) { if (e.target === el) { closeModal(id); } });
    });
    document.addEventListener("keydown", function (e) {
        if (e.key === "Escape") { closeModal("modal"); closeModal("modalEdit"); }
    });

    // ===== Pencarian + paginasi (10 barang per halaman) =====
    var PER_PAGE = 10;
    var currentPage = 1;

    function render() {
        var q = document.getElementById("searchInput").value.trim().toLowerCase();
        var body = document.getElementById("barangBody");
        var rows = Array.prototype.filter.call(body.rows, function (r) { return r.dataset.search !== undefined; });
        var matched = rows.filter(function (r) { return r.dataset.search.indexOf(q) !== -1; });

        var totalPages = Math.max(1, Math.ceil(matched.length / PER_PAGE));
        if (currentPage > totalPages) currentPage = totalPages;
        var start = (currentPage - 1) * PER_PAGE;

        rows.forEach(function (r) { r.style.display = "none"; });
        matched.slice(start, start + PER_PAGE).forEach(function (r) { r.style.display = ""; });

        var shown = Math.min(PER_PAGE, matched.length - start);
        document.getElementById("countText").textContent = rows.length + " barang terdaftar";
        document.getElementById("infoText").textContent = matched.length === 0
            ? "Tidak ada barang yang cocok"
            : "Menampilkan " + (start + 1) + "-" + (start + shown) + " dari " + matched.length + " barang";
        document.getElementById("pageText").textContent = "Halaman " + currentPage + " dari " + totalPages;
        document.getElementById("prevBtn").disabled = currentPage <= 1;
        document.getElementById("nextBtn").disabled = currentPage >= totalPages;
    }

    function changePage(delta) { currentPage += delta; render(); }
    function goFirstPage() { currentPage = 1; render(); }

    // Jika ada gambar yang sudah gagal dimuat sebelum script ini aktif, ganti dengan ikon
    document.querySelectorAll('img.thumb').forEach(function (img) {
        if (!img.getAttribute('src') || (img.complete && img.naturalWidth === 0)) { gambarFallback(img); }
    });

    render();
</script>
</body>
</html>
