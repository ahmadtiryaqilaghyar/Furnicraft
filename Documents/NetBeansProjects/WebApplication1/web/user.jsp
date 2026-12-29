<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.io.File" %>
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
%>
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

    // ===== Foto slideshow header =====
    // Path relatif terhadap root webapp. Tambah/ubah sesuai foto yang kamu punya.
    // Foto yang tidak ditemukan di server otomatis dilewati.
    private static final String[] HERO_FOTO = {
        "images/hero1.jpg", "images/hero2.jpg", "images/hero3.jpg"
    };

    private static boolean adalahGambar(String nm) {
        nm = nm.toLowerCase();
        return nm.endsWith(".jpg") || nm.endsWith(".jpeg") || nm.endsWith(".png")
            || nm.endsWith(".webp") || nm.endsWith(".jfif");
    }

    // Cari foto slideshow secara otomatis:
    //  - folder images/hero/ dan images/slider/ : SEMUA gambar di dalamnya dipakai
    //  - folder images/ : gambar yang namanya diawali hero / slide / banner
    //  - jika tidak ada, pakai daftar HERO_FOTO di atas
    private List<String> cariHero(ServletContext ctx) {
        List<String> hasil = new ArrayList<String>();
        String[] folder = { "images/hero/", "images/slider/", "images/" };
        for (String f : folder) {
            try {
                String real = ctx.getRealPath("/" + f);
                if (real == null) continue;
                File[] daftar = new File(real).listFiles();
                if (daftar == null) continue;
                Arrays.sort(daftar);
                boolean semua = !f.equals("images/");
                for (File x : daftar) {
                    if (!x.isFile() || !adalahGambar(x.getName())) continue;
                    String nm = x.getName().toLowerCase();
                    if (semua || nm.startsWith("hero") || nm.startsWith("slide") || nm.startsWith("banner")) {
                        hasil.add(f + x.getName());
                    }
                }
            } catch (Exception e) { /* abaikan */ }
            if (!hasil.isEmpty()) return hasil;
        }
        for (String h : HERO_FOTO) {
            if (fileAda(ctx, h)) hasil.add(h);
        }
        // Server tidak bisa memeriksa file (WAR belum di-extract): pakai daftar apa adanya
        if (hasil.isEmpty() && ctx.getRealPath("/") == null) {
            hasil.addAll(Arrays.asList(HERO_FOTO));
        }
        return hasil;
    }

    // ===== Pencarian foto produk =====
    // Folder tempat foto dicari (relatif terhadap root webapp), urut prioritas
    private static final String[] FOLDER_FOTO = { "images/", "images/produk/" };
    private static final String[] EKSTENSI = { ".jpg", ".jpeg", ".png", ".webp", ".jfif" };

    // Kata kunci dari nama produk -> nama dasar file (tanpa ekstensi)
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

    // "Sofa L Minimalis" -> "sofa-l-minimalis"
    private String slug(String nama) {
        if (nama == null) return "";
        return nama.toLowerCase().replaceAll("[^a-z0-9]+", "-").replaceAll("^-|-$", "");
    }

    // Cek apakah file ada di server (path relatif root webapp)
    private boolean fileAda(ServletContext ctx, String relPath) {
        try {
            String real = ctx.getRealPath("/" + relPath);
            return real != null && new File(real).isFile();
        } catch (Exception e) {
            return false;
        }
    }

    // Cari foto produk. Mengembalikan path yang bisa dipakai di <img src>, atau null.
    private String cariGambar(ServletContext ctx, String dbVal, String namaProduk) {
        String v = (dbVal == null) ? "" : dbVal.trim();

        // URL penuh dari database
        if (v.startsWith("http://") || v.startsWith("https://")) return v;
        if (v.contains("..")) v = "";

        // Daftar nama file kandidat (urut prioritas)
        List<String> kandidat = new ArrayList<String>();
        if (!v.isEmpty()) {
            kandidat.add(v); // persis seperti di database (bisa sudah ada ekstensi)
            if (!v.contains(".")) {
                for (String e : EKSTENSI) kandidat.add(v + e);
            }
        }
        String[] dasar = { slug(namaProduk), kataKunciFoto(namaProduk) };
        for (String b : dasar) {
            if (b == null || b.isEmpty()) continue;
            for (String e : EKSTENSI) kandidat.add(b + e);
        }

        for (String nm : kandidat) {
            if (nm.contains("/")) {
                // path relatif sudah lengkap, misal "images/sofa.jpg"
                if (fileAda(ctx, nm)) return nm;
            } else {
                for (String f : FOLDER_FOTO) {
                    if (fileAda(ctx, f + nm)) return f + nm;
                }
            }
        }

        // Jika server tidak bisa memeriksa file (WAR belum di-extract), coba tebak saja
        try {
            if (ctx.getRealPath("/") == null && !kandidat.isEmpty()) {
                String nm = kandidat.get(0);
                return nm.contains("/") ? nm : FOLDER_FOTO[0] + nm;
            }
        } catch (Exception e) { /* abaikan */ }

        return null;
    }

    // ===== Warna ilustrasi produk =====
    private static final String W1 = "#7a5a3c";  // kayu gelap
    private static final String W2 = "#b08a5e";  // kayu sedang
    private static final String W3 = "#d9bf94";  // kayu terang
    private static final String DK = "#3b2a20";  // walnut tua
    private static final String SG = "#5f7a61";  // sage
    private static final String CR = "#f3eee6";  // krem
    private static final String LED = "#f5d28a"; // cahaya hangat

    // ===== Helper bentuk SVG =====
    private String r(int x, int y, int w, int h, String f) {
        return "<rect x='" + x + "' y='" + y + "' width='" + w + "' height='" + h + "' fill='" + f + "'/>";
    }
    private String rr(int x, int y, int w, int h, int rx, String f) {
        return "<rect x='" + x + "' y='" + y + "' width='" + w + "' height='" + h + "' rx='" + rx + "' fill='" + f + "'/>";
    }
    private String c(int cx, int cy, int rad, String f) {
        return "<circle cx='" + cx + "' cy='" + cy + "' r='" + rad + "' fill='" + f + "'/>";
    }
    private String ln(String d, String stroke, int w) {
        return "<path d='" + d + "' stroke='" + stroke + "' stroke-width='" + w + "' fill='none' stroke-linecap='round'/>";
    }
    private String poly(String pts, String f) {
        return "<polygon points='" + pts + "' fill='" + f + "'/>";
    }
    private String ellipseVase(int cx, int cy) {
        return "<ellipse cx='" + cx + "' cy='" + cy + "' rx='7' ry='8' fill='" + SG + "'/>";
    }

    // Pilih ilustrasi furnitur berdasarkan kata kunci pada nama produk
    private String ilustrasi(String nama) {
        String n = nama == null ? "" : nama.toLowerCase();
        StringBuilder s = new StringBuilder();
        boolean lantai = true;

        if (n.contains("plafon") || n.contains("ceiling")) {
            lantai = false;
            s.append(poly("12,22 188,22 172,112 28,112", W2));
            s.append("<polygon points='40,40 160,40 150,96 50,96' fill='" + CR + "' stroke='" + LED + "' stroke-width='3'/>");
            s.append(ln("M100 40V62", DK, 2));
            s.append(poly("86,76 114,76 108,62 92,62", DK));
            s.append(c(100, 79, 4, LED));

        } else if (n.matches(".*\\btv\\b.*")) {
            s.append(rr(46, 28, 108, 62, 3, DK));
            s.append(r(51, 33, 98, 52, "#46585f"));
            s.append("<path d='M51 33h50l-24 52H51z' fill='#fff' opacity='.08'/>");
            s.append(r(92, 90, 16, 6, DK));
            s.append(rr(18, 96, 164, 34, 2, W2));
            s.append(ln("M72 96v34M128 96v34", W1, 2));
            s.append(c(66, 113, 2, DK)).append(c(100, 113, 2, DK)).append(c(134, 113, 2, DK));
            s.append(r(28, 130, 6, 8, W1)).append(r(166, 130, 6, 8, W1));

        } else if (n.contains("console") || n.contains("counter")) {
            s.append("<rect x='78' y='22' width='56' height='38' fill='" + CR + "' stroke='" + W1 + "' stroke-width='3'/>");
            s.append("<path d='M84 54l14-14 10 10 8-8 12 12z' fill='" + SG + "' opacity='.6'/>");
            s.append(poly("38,50 58,50 54,34 42,34", W3));
            s.append(r(47, 50, 3, 14, DK)).append(r(42, 64, 13, 4, DK));
            s.append(ellipseVase(150, 60));
            s.append(rr(28, 68, 144, 8, 2, W2));
            s.append("<rect x='60' y='76' width='80' height='18' fill='" + W2 + "' stroke='" + W1 + "' stroke-width='1.5'/>");
            s.append(c(80, 85, 2, DK)).append(c(120, 85, 2, DK));
            s.append(r(34, 76, 6, 60, W1)).append(r(160, 76, 6, 60, W1));

        } else if (n.contains("coffee") || n.contains("meja kopi")) {
            s.append(r(58, 80, 30, 8, SG)).append(r(62, 74, 22, 6, W3));
            s.append(ln("M136 66q-10-14-16-16M136 66q2-16 8-22M136 66q10-10 18-10", SG, 3));
            s.append(r(134, 66, 4, 8, DK)).append("<ellipse cx='136' cy='80' rx='8' ry='8' fill='" + DK + "'/>");
            s.append(rr(36, 88, 128, 9, 4, W2));
            s.append(r(46, 97, 6, 39, W1)).append(r(148, 97, 6, 39, W1));
            s.append(r(52, 118, 96, 5, W1));

        } else if (n.contains("kulkas") || n.contains("fridge")) {
            s.append("<rect x='16' y='24' width='62' height='112' rx='5' fill='#dde5e3' stroke='#b5c0bd' stroke-width='2'/>");
            s.append(ln("M16 64h62", "#b5c0bd", 2));
            s.append(r(68, 34, 3, 20, "#8a9694")).append(r(68, 72, 3, 30, "#8a9694"));
            s.append("<rect x='86' y='14' width='98' height='122' fill='" + W2 + "' stroke='" + W1 + "' stroke-width='2'/>");
            s.append(ln("M135 14v122M86 56h98", W1, 2));
            s.append(r(128, 28, 3, 16, DK)).append(r(139, 28, 3, 16, DK));
            s.append(r(128, 84, 3, 24, DK)).append(r(139, 84, 3, 24, DK));

        } else if (n.contains("kitchen") || n.contains("dapur")) {
            s.append("<rect x='14' y='20' width='172' height='44' fill='" + W3 + "' stroke='" + W1 + "' stroke-width='1.5'/>");
            s.append(ln("M57 20v44M100 20v44M143 20v44", W1, 2));
            s.append(c(52, 56, 2, DK)).append(c(62, 56, 2, DK)).append(c(138, 56, 2, DK)).append(c(148, 56, 2, DK));
            s.append(r(14, 64, 172, 20, CR));
            s.append(r(116, 80, 34, 4, "#222222")).append(r(122, 70, 22, 10, "#9aa5a8"));
            s.append(ln("M60 84v-12q0-6 8-6", "#9aa5a8", 3));
            s.append(r(10, 84, 180, 7, DK));
            s.append("<rect x='14' y='91' width='172' height='42' fill='" + W2 + "' stroke='" + W1 + "' stroke-width='1.5'/>");
            s.append(ln("M57 91v42M100 91v42M143 91v42", W1, 2));
            s.append(c(52, 102, 2, DK)).append(c(62, 102, 2, DK)).append(c(138, 102, 2, DK)).append(c(148, 102, 2, DK));
            s.append(r(14, 133, 172, 4, DK));

        } else if (n.contains("cabinet") || n.contains("lemari") || n.contains("wardrobe") || n.contains("kabinet")) {
            s.append(r(58, 16, 84, 6, W1));
            s.append("<rect x='62' y='22' width='76' height='114' fill='" + W2 + "' stroke='" + W1 + "' stroke-width='2'/>");
            s.append(ln("M100 22v114M62 78h76", W1, 2));
            s.append(r(93, 46, 3, 18, DK)).append(r(104, 46, 3, 18, DK));
            s.append(r(93, 94, 3, 18, DK)).append(r(104, 94, 3, 18, DK));

        } else if (n.contains("panel")) {
            lantai = false;
            s.append(r(18, 16, 164, 118, W2));
            for (int x = 26; x <= 174; x += 12) {
                s.append(ln("M" + x + " 16V134", W1, 3));
            }
            s.append(rr(46, 44, 6, 22, 3, LED)).append(rr(148, 44, 6, 22, 3, LED));
            s.append(r(40, 100, 120, 5, DK));
            s.append(r(18, 128, 164, 6, LED));

        } else if (n.contains("dining") || n.contains("meja") || n.contains("table")) {
            s.append(r(10, 70, 5, 30, SG)).append(r(10, 98, 22, 5, SG));
            s.append(r(10, 103, 4, 33, W1)).append(r(28, 103, 4, 33, W1));
            s.append(r(185, 70, 5, 30, SG)).append(r(168, 98, 22, 5, SG));
            s.append(r(170, 103, 4, 33, W1)).append(r(186, 103, 4, 33, W1));
            s.append(rr(34, 66, 132, 9, 2, W2));
            s.append(r(42, 75, 116, 7, W1));
            s.append(r(42, 75, 7, 61, W1)).append(r(151, 75, 7, 61, W1));
            s.append("<ellipse cx='78' cy='64' rx='13' ry='2.5' fill='" + CR + "' stroke='" + W3 + "'/>");
            s.append("<ellipse cx='122' cy='64' rx='13' ry='2.5' fill='" + CR + "' stroke='" + W3 + "'/>");

        } else if (n.contains("sofa") || n.contains("bench")) {
            s.append(rr(30, 52, 140, 38, 10, "#4a6350"));
            s.append(rr(14, 70, 26, 50, 10, "#4a6350")).append(rr(160, 70, 26, 50, 10, "#4a6350"));
            s.append(rr(24, 84, 152, 34, 8, SG));
            s.append("<rect x='42' y='84' width='56' height='26' rx='6' fill='" + SG + "' stroke='#4a6350' stroke-width='2'/>");
            s.append("<rect x='102' y='84' width='56' height='26' rx='6' fill='" + SG + "' stroke='#4a6350' stroke-width='2'/>");
            s.append(r(26, 118, 6, 18, W1)).append(r(168, 118, 6, 18, W1));

        } else if (n.contains("bed") || n.contains("kasur") || n.contains("tempat tidur") || n.contains("headboard")) {
            s.append(rr(24, 36, 152, 56, 4, W1));
            s.append(rr(20, 84, 160, 34, 5, CR));
            s.append(rr(36, 72, 44, 18, 6, "#ffffff")).append(rr(120, 72, 44, 18, 6, "#ffffff"));
            s.append(rr(20, 100, 160, 18, 4, SG));
            s.append(r(16, 118, 168, 10, W2));
            s.append(r(22, 128, 8, 8, W1)).append(r(170, 128, 8, 8, W1));

        } else if (n.contains("cermin")) {
            s.append("<ellipse cx='100' cy='72' rx='46' ry='60' fill='" + W2 + "'/>");
            s.append("<ellipse cx='100' cy='72' rx='38' ry='52' fill='#dfe9ee'/>");
            s.append("<path d='M82 52l22-20' stroke='#fff' stroke-width='5' opacity='.7' stroke-linecap='round'/>");
            s.append(ln("M100 132L84 146M100 132L116 146", W1, 4));

        } else if (n.contains("rak") || n.contains("buku")) {
            s.append("<rect x='46' y='14' width='108' height='122' fill='" + W2 + "' stroke='" + W1 + "' stroke-width='2'/>");
            s.append(ln("M46 54H154M46 94H154", W1, 3));
            s.append(r(54, 26, 10, 28, SG)).append(r(68, 30, 8, 24, W3)).append(r(80, 24, 12, 30, DK));
            s.append(r(100, 64, 14, 30, W3)).append(r(118, 68, 10, 26, SG));
            s.append(r(58, 104, 30, 32, CR)).append(r(100, 108, 40, 28, SG));

        } else {
            s.append(rr(64, 26, 72, 58, 6, SG));
            s.append(r(60, 26, 6, 110, W1)).append(r(134, 26, 6, 110, W1));
            s.append(rr(56, 82, 88, 12, 4, W2));
            s.append(r(64, 94, 7, 42, W1)).append(r(129, 94, 7, 42, W1));
        }

        return "<svg class='art' xmlns='http://www.w3.org/2000/svg' viewBox='0 0 200 160' "
             + "preserveAspectRatio='xMidYMax meet' aria-hidden='true'>"
             + (lantai ? "<ellipse cx='100' cy='138' rx='84' ry='6' fill='" + DK + "' opacity='.12'/>" : "")
             + s + "</svg>";
    }

    // Jumlah produk yang dimuat setiap kali tombol "Tampilkan lebih banyak" ditekan
    private static final int PER_HALAMAN = 20;

    // Stok <= angka ini diberi label "Stok terbatas"
    private static final int BATAS_STOK = 5;

    // Baca kolom "stok". Hasil null jika kolom tidak ada atau nilainya kosong.
    private Integer bacaStok(ResultSet rs) {
        try {
            int n = rs.getInt("stok");
            return rs.wasNull() ? null : Integer.valueOf(Math.max(0, n));
        } catch (SQLException ex) {
            return null;
        }
    }

    // HTML satu kartu produk (dipakai halaman utama dan permintaan AJAX "lebih banyak")
    private String renderKartu(ServletContext ctx, int id, String namaProduk, long harga,
                               String ket, String gambar, Integer stok, boolean debug) {
        String src = cariGambar(ctx, gambar, namaProduk);
        StringBuilder b = new StringBuilder();
        b.append("<article class='produk-card'><div class='photo'>");
        b.append(ilustrasi(namaProduk));
        if (src != null) {
            b.append("<img class='foto' src='").append(esc(src)).append("' alt='").append(esc(namaProduk))
             .append("' loading='lazy' onerror=\"this.style.display='none'\">");
        }
        b.append("</div><h3>").append(esc(namaProduk)).append("</h3>");
        if (debug) {
            b.append("<p class='dbg'>db: ").append(esc(gambar)).append("<br>foto: ").append(esc(src)).append("</p>");
        }
        if (ket != null && !ket.trim().isEmpty()) {
            b.append("<p class='spec'>").append(esc(ket)).append("</p>");
        } else {
            b.append("<p class='spec'>&nbsp;</p>");
        }
        b.append("<p class='price'><span class='rp'>Rp</span>").append(rupiah(harga)).append(" <small>/ unit</small></p>");
        boolean habis = stok != null && stok == 0;
        int maks = stok == null ? 99 : Math.min(stok, 99);
        String mati = habis ? " disabled" : "";
        if (stok != null) {
            if (habis) {
                b.append("<p class='stok habis'>Stok habis</p>");
            } else if (stok <= BATAS_STOK) {
                b.append("<p class='stok terbatas'>Stok terbatas: sisa ").append(stok).append("</p>");
            } else {
                b.append("<p class='stok'>Stok: ").append(stok).append("</p>");
            }
        }
        b.append("<form method='post' action='tambahkeranjang.jsp'>")
         .append("<input type='hidden' name='id_barang' value='").append(id).append("'>")
         .append("<input type='number' name='jumlah' value='").append(habis ? 0 : 1)
         .append("' min='1' max='").append(maks).append("' aria-label='Jumlah'").append(mati).append(">")
         .append("<button type='submit' class='add-btn' aria-label='Tambah ").append(esc(namaProduk))
         .append(" ke keranjang' title='Tambah ke keranjang'").append(mati).append(">")
         .append("<svg class='ic' viewBox='0 0 24 24' aria-hidden='true'><path d='M3 10h18l-2 10H5z'/><path d='M8 10l3-6M16 10l-3-6'/><path d='M12 13v4M10 15h4'/></svg>")
         .append("</button></form></article>");
        return b.toString();
    }
%>
<%
    request.setCharacterEncoding("UTF-8");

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

    // Mode debug: buka user.jsp?debug=1 untuk melihat path foto tiap produk
    boolean debug = "1".equals(request.getParameter("debug"));

    // Kata kunci pencarian produk
    String q = request.getParameter("q");
    q = (q == null) ? "" : q.trim();
    boolean cari = !q.isEmpty();

    // Syarat pencarian untuk query produk (dipakai halaman utama dan AJAX)
    String syarat = cari ? " WHERE nama_barang LIKE ? OR keterangan_barang LIKE ?" : "";
    String pola = "%" + q + "%";

    // Jumlah produk yang ditampilkan (fallback tanpa JavaScript: ?n=40, ?n=60, ...)
    int tampilN = PER_HALAMAN;
    try { tampilN = Integer.parseInt(request.getParameter("n")); } catch (Exception ex) { }
    tampilN = Math.max(PER_HALAMAN, Math.min(tampilN, 1000));

    // ===== Permintaan AJAX: kirim kartu produk berikutnya saja =====
    if ("1".equals(request.getParameter("ajax"))) {
        int mulai = 0;
        try { mulai = Math.max(0, Integer.parseInt(request.getParameter("mulai"))); } catch (Exception ex) { }
        out.clear();
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection c2 = DriverManager.getConnection(
    System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));
            PreparedStatement p2 = c2.prepareStatement("SELECT * FROM produk" + syarat + " ORDER BY id LIMIT ? OFFSET ?");
            int k2 = 1;
            if (cari) { p2.setString(k2++, pola); p2.setString(k2++, pola); }
            p2.setInt(k2++, PER_HALAMAN);
            p2.setInt(k2, mulai);
            ResultSet r2 = p2.executeQuery();
            while (r2.next()) {
                String g2 = null;
                try { g2 = r2.getString("gambar"); } catch (SQLException ex) { g2 = null; }
                out.print(renderKartu(application, r2.getInt("id"), r2.getString("nama_barang"),
                        r2.getLong("harga_satuan"), r2.getString("keterangan_barang"), g2, bacaStok(r2), debug));
            }
            r2.close();
            p2.close();
            c2.close();
        } catch (Exception e) {
            response.setStatus(500);
        }
        return;
    }

    String nama = "";
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection(
    System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));
        PreparedStatement ps = conn.prepareStatement("SELECT nama FROM users WHERE email = ?");
        ps.setString(1, email);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            nama = rs.getString("nama");
        }
        rs.close();
        ps.close();
        conn.close();
    } catch (Exception e) {
        out.println("Error: " + esc(e.getMessage()));
    }
    String namaTampil = (nama == null || nama.trim().isEmpty()) ? "Pelanggan" : nama.trim();

    // Foto slideshow header: hanya yang benar-benar ada di server
    List<String> heroList = cariHero(application);
    boolean adaHero = !heroList.isEmpty();
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>FurniCraft - Beranda</title>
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
            --font: 'Plus Jakarta Sans', 'Segoe UI', Arial, sans-serif;
            --gutter: clamp(20px, 4vw, 64px); /* jarak kiri-kanan halaman */
        }
        * { box-sizing: border-box; }
        html { scroll-behavior: smooth; }

        body {
            margin: 0;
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

        /* ===== Slideshow header ===== */
        .hero-slides { position: absolute; inset: 0; z-index: 0; }
        .hero-slide {
            position: absolute; inset: 0;
            background-size: cover;
            background-position: center;
            opacity: 0;
            transform: scale(1.06);
            transition: opacity 1.2s ease, transform 8s ease;
        }
        .hero-slide.aktif { opacity: 1; transform: scale(1); }
        /* lapisan gelap agar teks tetap terbaca */
        .hero-slides::after {
            content: "";
            position: absolute; inset: 0;
            background: linear-gradient(90deg, rgba(17,26,36,.88) 0%, rgba(17,26,36,.55) 55%, rgba(17,26,36,.25) 100%);
        }
        /* saat ada foto, sembunyikan dekorasi lama */
        .hero.ada-foto .hero-pattern,
        .hero.ada-foto .pendants,
        .hero.ada-foto .hero-scene { display: none; }
        .hero.ada-foto .hero-body { grid-template-columns: 1fr; min-height: 520px; }

        .hero-dots {
            position: absolute; z-index: 5;
            bottom: 22px; left: var(--gutter);
            display: flex; gap: 8px;
        }
        .hero-dots button {
            width: 10px; height: 10px; padding: 0;
            border: 0; border-radius: 999px;
            background: rgba(255,255,255,.4);
            cursor: pointer;
            transition: width .3s, background .3s;
        }
        .hero-dots button.aktif { width: 28px; background: var(--oak); }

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

        /* Isi hero */
        .hero-body {
            position: relative;
            z-index: 2;
            width: 100%;
            padding: 24px var(--gutter) 0;
            display: grid;
            grid-template-columns: minmax(0, 5fr) minmax(0, 6fr);
            gap: 24px;
            align-items: end;
            min-height: 470px;
        }
        .hero-text { align-self: center; padding-bottom: 56px; }
        .hero-text h1 {
            margin: 0 0 14px;
            font-size: clamp(2rem, 4.4vw, 3.4rem);
            font-weight: 800;
            letter-spacing: -.02em;
            line-height: 1.08;
        }
        .hero-text p { margin: 0 0 26px; max-width: 420px; color: var(--ink-text); font-size: 15px; line-height: 1.65; }
        .hero-text p b { color: #fff; font-weight: 600; }
        .hero.ada-foto .hero-text p { color: #dbe3ea; }

        .btn-row { display: flex; gap: 12px; flex-wrap: wrap; }
        .btn {
            display: inline-flex; align-items: center; justify-content: center;
            padding: 13px 28px;
            border-radius: 999px;
            font-family: inherit; font-size: 14px; font-weight: 700;
            text-decoration: none;
            cursor: pointer;
            transition: background .15s, border-color .15s, color .15s;
        }
        .btn.primary { background: var(--oak); border: 1px solid var(--oak); color: var(--ink); }
        .btn.primary:hover { background: #c8944e; border-color: #c8944e; }
        .btn.ghost { background: transparent; border: 1px solid rgba(255,255,255,.35); color: #fff; }
        .btn.ghost:hover { border-color: var(--oak); color: var(--oak); }

        .hero-scene { align-self: end; }
        .hero-scene svg { width: 100%; height: auto; display: block; overflow: visible; }

        /* ===== Pencarian ===== */
        .cari-bar {
            background: var(--card);
            border-bottom: 1px solid var(--line);
            padding: 18px var(--gutter);
        }
        .cari-inner { display: flex; align-items: center; gap: 18px; }
        .cari-form {
            flex: 1;
            display: flex;
            align-items: center;
            gap: 6px;
            min-width: 0;
            padding: 6px 6px 6px 22px;
            background: #f4f4f4;
            border: 2px solid transparent;
            border-radius: 999px;
            transition: border-color .15s, background .15s;
        }
        .cari-form:focus-within { background: #fff; border-color: var(--ink-2); }
        .cari-form .ic { color: var(--text); flex: none; width: 22px; height: 22px; stroke-width: 2.4; }
        .cari-form input[type="search"] {
            flex: 1;
            min-width: 0;
            height: 44px;
            border: 0;
            background: transparent;
            font-family: inherit; font-size: 16px; color: var(--text);
            outline: none;
        }
        .cari-form input[type="search"]::placeholder { color: var(--muted); }
        .cari-form input[type="search"]::-webkit-search-cancel-button { cursor: pointer; }
        .cari-btn {
            flex: none;
            height: 44px;
            padding: 0 28px;
            border: 0; border-radius: 999px;
            background: var(--ink-2); color: #fff;
            font-family: inherit; font-size: 14px; font-weight: 700;
            cursor: pointer;
            transition: background .15s;
        }
        .cari-btn:hover { background: var(--oak-deep); }
        .cari-aksi { display: flex; gap: 6px; flex: none; }
        .cari-aksi a {
            width: 44px; height: 44px;
            display: flex; align-items: center; justify-content: center;
            border-radius: 999px;
            color: var(--text);
            transition: background .15s;
        }
        .cari-aksi a:hover { background: var(--tint); }
        .cari-aksi .ic { width: 24px; height: 24px; }

        /* ===== Produk ===== */
        .produk {
            width: 100%;
            padding: 48px var(--gutter) 72px;
            display: grid;
            grid-template-columns: minmax(0, 1fr);
            gap: 28px;
        }
        .about { max-width: 720px; }
        .about h2 { margin: 0 0 14px; font-size: 22px; font-weight: 800; color: var(--muted); letter-spacing: -.01em; }
        .about p { margin: 0; font-size: 13px; line-height: 1.75; color: var(--muted); }

        .hasil-info {
            display: flex; align-items: center; gap: 12px; flex-wrap: wrap;
            margin: 0 0 16px;
            font-size: 14px; color: var(--muted);
        }
        .hasil-info b { color: var(--text); }
        .hasil-info a { color: var(--oak-deep); font-weight: 700; text-decoration: none; }
        .hasil-info a:hover { text-decoration: underline; }

        /* Daftar produk: grid besar tanpa jarak, garis tipis antar kartu */
        .track {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 0;
            background: var(--card);
            border-top: 1px solid var(--line);
            border-left: 1px solid var(--line);
        }

        .produk-card {
            display: flex;
            flex-direction: column;
            padding: 10px 12px 16px;
            background: var(--card);
            border-right: 1px solid var(--line);
            border-bottom: 1px solid var(--line);
            position: relative;
        }

        /* Area foto besar (persegi) hampir memenuhi lebar kartu */
        .photo {
            position: relative;
            width: 100%;
            aspect-ratio: 1 / 1;
            margin-bottom: 12px;
            overflow: hidden;
            background: #fff;
        }
        .photo .art {
            position: absolute; inset: 0;
            width: 100%; height: 100%;
            padding: 18px 14px;
            display: block;
        }

        /* Foto asli menutupi ilustrasi SVG, tampil utuh (tidak terpotong) */
        .photo .foto {
            position: absolute; inset: 0;
            width: 100%; height: 100%;
            object-fit: contain;
            padding: 2px;
            display: block;
            background: #fff;
        }

        .produk-card h3 {
            margin: 0 0 4px;
            font-size: 16px;
            font-weight: 800;
            line-height: 1.3;
            color: var(--text);
            text-transform: uppercase;
            text-align: left;
        }
        .spec {
            margin: 0 0 10px;
            text-align: left;
            font-size: 13px;
            line-height: 1.5;
            color: var(--muted);
            min-height: 39px;
        }
        .price {
            margin: 0 0 16px;
            text-align: left;
            font-size: 24px;
            font-weight: 800;
            color: var(--ink-2);
            letter-spacing: -.01em;
        }
        .price .rp { font-size: 11px; font-weight: 700; vertical-align: super; margin-right: 1px; }
        .price small { font-size: 12px; font-weight: 500; color: var(--muted); }

        .stok { margin: -8px 0 12px; font-size: 12px; font-weight: 600; color: var(--muted); }
        .stok.terbatas { color: #b45309; }
        .stok.habis { color: #c0392b; }
        .add-btn:disabled, .add-btn:disabled:hover { background: #b9c1c8; cursor: not-allowed; }

        .dbg { margin: 0 0 6px; font-size: 10px; color: #c0392b; word-break: break-all; }

        .produk-card form {
            display: flex; align-items: center; justify-content: space-between; gap: 8px;
            margin-top: auto;
        }
        .produk-card input[type="number"] {
            width: 62px;
            padding: 10px 4px;
            border: 1px solid var(--line);
            border-radius: 10px;
            background: #fff;
            text-align: center;
            font-family: inherit; font-size: 14px; color: var(--text);
        }
        /* Tombol keranjang bulat di pojok kanan bawah */
        .add-btn {
            width: 50px; height: 50px;
            padding: 0;
            display: flex; align-items: center; justify-content: center;
            border: none; border-radius: 50%;
            background: var(--ink-2); color: #fff;
            cursor: pointer;
            transition: background .15s;
        }
        .add-btn .ic { width: 24px; height: 24px; }
        .add-btn:hover { background: var(--oak-deep); }

        .kosong { grid-column: 1 / -1; padding: 48px 20px; text-align: center; color: var(--muted); font-size: 14px; }

        .footer { padding: 22px var(--gutter) 30px; text-align: center; font-size: 12px; color: var(--muted); border-top: 1px solid var(--line); }

        /* ===== Tombol "Tampilkan lebih banyak" ===== */
        .lebih { display: flex; flex-direction: column; align-items: center; gap: 14px; padding: 40px 0 8px; }
        .lebih-btn {
            display: inline-flex; align-items: center; justify-content: center;
            padding: 16px 44px;
            background: #fff; color: var(--text);
            border: 2px solid var(--text); border-radius: 8px;
            font-family: inherit; font-size: 16px; font-weight: 800;
            text-decoration: none;
            cursor: pointer;
            transition: background .15s, color .15s;
        }
        .lebih-btn:hover { background: var(--text); color: #fff; }
        .lebih-btn[aria-busy="true"] { opacity: .6; cursor: progress; pointer-events: none; }
        .lebih-info { margin: 0; font-size: 14px; color: var(--muted); }

        /* Tombol kembali ke atas */
        .ke-atas {
            position: fixed; left: 16px; bottom: 24px; z-index: 40;
            width: 50px; height: 50px;
            display: flex; align-items: center; justify-content: center;
            border: 0; border-radius: 50%;
            background: #f0f1f1; color: var(--text);
            box-shadow: 0 2px 10px rgba(17, 26, 36, .15);
            cursor: pointer;
            opacity: 0; pointer-events: none; transform: translateY(8px);
            transition: opacity .2s, transform .2s, background .15s;
        }
        .ke-atas.tampil { opacity: 1; pointer-events: auto; transform: none; }
        .ke-atas:hover { background: var(--tint); }
        .ke-atas .ic { width: 24px; height: 24px; stroke-width: 2.4; }
        @media (max-width: 560px) {
            .lebih-btn { width: 100%; padding: 15px 20px; }
            .ke-atas { left: 12px; bottom: 16px; width: 44px; height: 44px; }
        }

        /* ===== Responsif ===== */
        @media (max-width: 960px) {
            .hero-body { grid-template-columns: 1fr; min-height: 0; padding-top: 8px; }
            .hero.ada-foto .hero-body { min-height: 400px; }
            .hero-text { padding-bottom: 8px; }
            .hero.ada-foto .hero-text { padding-bottom: 56px; }
            .hero-scene { max-width: 560px; margin: 0 auto; width: 100%; }
            .pendants { width: 90%; right: 0; opacity: .6; }
            .produk { grid-template-columns: 1fr; gap: 24px; padding-top: 40px; }
            .about { position: static; }
            .about p { max-width: 520px; }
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
            .cari-aksi { display: none; }
        }
        @media (max-width: 560px) {
            .hero-body { padding: 8px 20px 0; }
            .hero-dots { left: 20px; }
            .btn-row { flex-direction: column; }
            .btn { width: 100%; padding: 15px 20px; font-size: 15px; }
            .cari-bar { padding: 14px 20px; }
            .cari-form { padding-left: 16px; }
            .cari-btn { padding: 0 18px; }
            .produk { padding: 28px 20px 56px; }
            .track { grid-template-columns: repeat(2, minmax(0, 1fr)); }
            .produk-card { padding: 8px 10px 14px; }
            .produk-card h3 { font-size: 13px; }
            .spec { font-size: 12px; min-height: 36px; }
            .price { font-size: 18px; }
            .produk-card input[type="number"] { width: 48px; padding: 8px 2px; }
            .add-btn { width: 42px; height: 42px; }
            .add-btn .ic { width: 20px; height: 20px; }
        }
        @media (prefers-reduced-motion: reduce) {
            html { scroll-behavior: auto; }
            * { transition: none !important; }
            .hero-slide { transform: none; }
        }
    </style>
</head>
<body>

<header class="hero<%= adaHero ? " ada-foto" : "" %>" id="beranda">

    <% if (debug) { %>
    <div style="position:relative;z-index:9;background:#fff;color:#c0392b;font:12px monospace;padding:8px 12px;word-break:break-all;">
        HERO debug &mdash; folder images/ di server: <%= esc(String.valueOf(application.getRealPath("/images/"))) %><br>
        foto ditemukan: <%= heroList.size() %> <%= esc(heroList.toString()) %>
    </div>
    <% } %>

    <% if (adaHero) { %>
    <!-- Slideshow foto header -->
    <div class="hero-slides" aria-hidden="true">
        <% for (int i = 0; i < heroList.size(); i++) { %>
        <div class="hero-slide<%= i == 0 ? " aktif" : "" %>"
             style="background-image:url('<%= esc(heroList.get(i)) %>')"></div>
        <% } %>
    </div>
    <div class="hero-dots">
        <% for (int i = 0; i < heroList.size(); i++) { %>
        <button type="button" class="<%= i == 0 ? "aktif" : "" %>" aria-label="Foto <%= i + 1 %>"></button>
        <% } %>
    </div>
    <% } %>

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
            <a href="user.jsp" class="aktif" aria-current="page">Beranda</a>
            <a href="#tentang">Tentang Kami</a>
            <a href="#produk">Produk</a>
            <a href="keranjang.jsp">Keranjang</a>
            <a href="riwayatuser.jsp">Riwayat</a>
            <a href="profil.jsp">Profil</a>
            <a href="user.jsp?logout=true" class="keluar">Keluar</a>
        </div>
    </nav>

    <div class="hero-body">
        <div class="hero-text">
            <h1>Furnitur custom untuk setiap ruangan</h1>
            <p>Halo, <b><%= esc(namaTampil) %></b>. Pilih produk, tentukan jumlahnya, lalu masukkan ke keranjang.</p>
            <div class="btn-row">
                <a href="#produk" class="btn primary">Lihat Produk</a>
                <a href="keranjang.jsp" class="btn ghost">Buka Keranjang</a>
            </div>
        </div>

        <!-- Ilustrasi ruang tamu: sofa, meja samping, tanaman -->
        <div class="hero-scene" aria-hidden="true">
            <svg viewBox="0 0 640 340" xmlns="http://www.w3.org/2000/svg" preserveAspectRatio="xMidYMax meet">
                <!-- lantai -->
                <rect x="-3000" y="300" width="6640" height="40" fill="#16222f"/>
                <line x1="-3000" y1="300" x2="3640" y2="300" stroke="#243445" stroke-width="2"/>
                <!-- karpet -->
                <path d="M150 326L190 300H480L530 326Z" fill="#e8eef2" opacity=".92"/>

                <!-- meja samping + bunga -->
                <rect x="18" y="214" width="76" height="40" rx="4" fill="#f3ecdf"/>
                <line x1="18" y1="234" x2="94" y2="234" stroke="#d9cdb8" stroke-width="2"/>
                <rect x="50" y="222" width="12" height="3" rx="1.5" fill="#cbbfa8"/>
                <path d="M26 254L22 300M86 254L90 300" stroke="#d9bf94" stroke-width="5" stroke-linecap="round"/>
                <path d="M44 214V190H66V214Z" fill="#cfd8dc"/>
                <g stroke="#3f8a5a" stroke-width="2.5" stroke-linecap="round" fill="none">
                    <path d="M55 190C54 170 50 160 44 150M55 190C57 168 62 158 70 148M55 190V150"/>
                </g>
                <circle cx="44" cy="148" r="8" fill="#f4f1ea"/><circle cx="70" cy="146" r="8" fill="#f4f1ea"/><circle cx="55" cy="146" r="9" fill="#fff"/>

                <!-- sofa -->
                <rect x="124" y="172" width="372" height="84" rx="16" fill="#4a6a8c"/>
                <rect x="100" y="212" width="46" height="88" rx="16" fill="#3d5a78"/>
                <rect x="474" y="212" width="46" height="88" rx="16" fill="#3d5a78"/>
                <rect x="124" y="238" width="372" height="48" rx="10" fill="#587aa0"/>
                <path d="M248 244V280M372 244V280" stroke="#3d5a78" stroke-width="2" opacity=".6"/>
                <path d="M122 286L116 300M498 286L504 300" stroke="#9aa5ad" stroke-width="3" stroke-linecap="round"/>
                <!-- bantal -->
                <rect x="150" y="194" width="74" height="56" rx="9" fill="#d4a05a" transform="rotate(-14 187 222)"/>
                <rect x="244" y="180" width="70" height="66" rx="9" fill="#7fc4bf"/>
                <rect x="318" y="182" width="62" height="64" rx="9" fill="#c4782f" transform="rotate(6 349 214)"/>
                <rect x="402" y="190" width="58" height="56" rx="9" fill="#d4a05a" transform="rotate(10 431 218)"/>

                <!-- pouf -->
                <rect x="330" y="264" width="104" height="40" rx="16" fill="#587aa0"/>
                <path d="M350 304L346 326M414 304L418 326" stroke="#e6d7b8" stroke-width="7" stroke-linecap="round"/>

                <!-- tanaman besar -->
                <path d="M548 258H592L586 304H554Z" fill="#cfd6d6"/>
                <g fill="#3f8a5a">
                    <ellipse cx="570" cy="214" rx="14" ry="42" transform="rotate(-8 570 214)"/>
                    <ellipse cx="548" cy="226" rx="11" ry="34" transform="rotate(-38 548 226)" fill="#4aa066"/>
                    <ellipse cx="594" cy="224" rx="11" ry="34" transform="rotate(36 594 224)" fill="#4aa066"/>
                    <ellipse cx="534" cy="248" rx="9" ry="24" transform="rotate(-62 534 248)"/>
                    <ellipse cx="608" cy="246" rx="9" ry="24" transform="rotate(60 608 246)"/>
                </g>
            </svg>
        </div>
    </div>
</header>

<!-- ===== Kolom pencarian produk ===== -->
<div class="cari-bar">
    <div class="cari-inner">
        <form class="cari-form" method="get" action="user.jsp#produk" role="search">
            <svg class="ic" viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/></svg>
            <input type="search" name="q" value="<%= esc(q) %>" placeholder="Cari produk, mis. sofa, lemari, kitchen set..." aria-label="Cari produk" autocomplete="off">
            <button type="submit" class="cari-btn">Cari</button>
        </form>
        <div class="cari-aksi">
            <a href="profil.jsp" aria-label="Profil">
                <svg class="ic" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4.4 3.6-8 8-8s8 3.6 8 8"/></svg>
            </a>
            <a href="keranjang.jsp" aria-label="Keranjang">
                <svg class="ic" viewBox="0 0 24 24"><path d="M3 10h18l-2 10H5z"/><path d="M8 10l3-6M16 10l-3-6"/></svg>
            </a>
        </div>
    </div>
</div>

<main>
    <section class="produk" id="produk" aria-labelledby="judulProduk">
        <div class="about" id="tentang">
            <h2 id="judulProduk">Tentang kami</h2>
            <p>FurniCraft merancang dan membuat furnitur custom untuk rumah, kafe, dan toko: lemari, kitchen set, meja, sofa, sampai panel dinding. Setiap pesanan dikerjakan sesuai ukuran ruangan Anda.</p>
        </div>

        <div>
        <% if (cari) { %>
            <p class="hasil-info" id="hasilInfo">
                <span>Hasil pencarian untuk <b>&ldquo;<%= esc(q) %>&rdquo;</b></span>
                <a href="user.jsp#produk">Hapus pencarian</a>
            </p>
        <% } %>

        <div class="track" id="track">
        <%
            boolean adaProduk = false;
            int total = 0;
            int jumlahTampil = 0;
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection conn = DriverManager.getConnection(
    System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));

                // Total produk (untuk teks "Menampilkan X dari N produk")
                PreparedStatement hitung = conn.prepareStatement("SELECT COUNT(*) FROM produk" + syarat);
                if (cari) { hitung.setString(1, pola); hitung.setString(2, pola); }
                ResultSet rh = hitung.executeQuery();
                if (rh.next()) { total = rh.getInt(1); }
                rh.close();
                hitung.close();

                // Data produk diambil dari tabel PRODUK (id, nama_barang, harga_satuan, keterangan_barang, gambar)
                PreparedStatement stmt = conn.prepareStatement("SELECT * FROM produk" + syarat + " ORDER BY id LIMIT ?");
                int k = 1;
                if (cari) { stmt.setString(k++, pola); stmt.setString(k++, pola); }
                stmt.setInt(k, tampilN);
                ResultSet rs = stmt.executeQuery();

                while (rs.next()) {
                    adaProduk = true;
                    jumlahTampil++;

                    // Kolom "gambar" (opsional): nama file atau URL. Jika kosong, nama file ditebak dari nama produk.
                    String gambar = null;
                    try { gambar = rs.getString("gambar"); } catch (SQLException ex) { gambar = null; }

                    out.print(renderKartu(application, rs.getInt("id"), rs.getString("nama_barang"),
                            rs.getLong("harga_satuan"), rs.getString("keterangan_barang"), gambar, bacaStok(rs), debug));
                }
                rs.close();
                stmt.close();
                conn.close();
            } catch (Exception e) {
                out.println("<p class='kosong'>Error: " + esc(e.getMessage()) + "</p>");
            }
            if (!adaProduk) {
        %>
            <p class="kosong">
                <% if (cari) { %>
                    Tidak ada produk yang cocok dengan &ldquo;<%= esc(q) %>&rdquo;. Coba kata kunci lain.
                <% } else { %>
                    Belum ada produk yang tersedia.
                <% } %>
            </p>
        <%
            }
        %>
        </div>

        <% if (adaProduk) { %>
        <div class="lebih" id="lebih" data-total="<%= total %>" data-q="<%= esc(q) %>">
            <% if (jumlahTampil < total) { %>
            <a class="lebih-btn" id="lebihBanyak"
               href="user.jsp?<%= cari ? "q=" + java.net.URLEncoder.encode(q, "UTF-8") + "&amp;" : "" %>n=<%= jumlahTampil + PER_HALAMAN %>#produk">Tampilkan lebih banyak</a>
            <% } %>
            <p class="lebih-info" id="lebihInfo" aria-live="polite">Menampilkan <%= jumlahTampil %> dari <%= total %> produk</p>
        </div>
        <% } %>
        </div>
    </section>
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

        // Slideshow header
        var slides = document.querySelectorAll('.hero-slide');
        var dots = document.querySelectorAll('.hero-dots button');
        if (slides.length > 1) {
            var idx = 0, timer = null;
            var reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

            var tampil = function (n) {
                slides[idx].classList.remove('aktif');
                dots[idx].classList.remove('aktif');
                idx = (n + slides.length) % slides.length;
                slides[idx].classList.add('aktif');
                dots[idx].classList.add('aktif');
            };
            var berhenti = function () {
                if (timer) { clearInterval(timer); timer = null; }
            };
            var mulai = function () {
                if (reduce) return;
                berhenti();
                timer = setInterval(function () { tampil(idx + 1); }, 5000); // 5000 = 5 detik
            };

            for (var i = 0; i < dots.length; i++) {
                (function (n) {
                    dots[n].addEventListener('click', function () { tampil(n); mulai(); });
                })(i);
            }
            var hero = document.getElementById('beranda');
            hero.addEventListener('mouseenter', berhenti);
            hero.addEventListener('mouseleave', mulai);
            mulai();
        }
    })();
</script>

<button type="button" class="ke-atas" id="keAtas" aria-label="Kembali ke atas">
    <svg class="ic" viewBox="0 0 24 24" aria-hidden="true"><path d="M6 15l6-6 6 6"/></svg>
</button>

<script>
    (function () {
        // ===== Tampilkan lebih banyak (tanpa reload halaman) =====
        var wrap = document.getElementById('lebih');
        var track = document.getElementById('track');
        var btn = document.getElementById('lebihBanyak');
        var info = document.getElementById('lebihInfo');
        var PER = <%= PER_HALAMAN %>;

        if (wrap && btn && track) {
            var total = parseInt(wrap.getAttribute('data-total'), 10) || 0;
            var q = wrap.getAttribute('data-q') || '';
            var label = btn.textContent;

            btn.addEventListener('click', function (e) {
                e.preventDefault();
                if (btn.getAttribute('aria-busy') === 'true') { return; }
                btn.setAttribute('aria-busy', 'true');
                btn.textContent = 'Memuat...';

                var sudah = track.querySelectorAll('.produk-card').length;
                var url = 'user.jsp?ajax=1&mulai=' + sudah + (q ? '&q=' + encodeURIComponent(q) : '');

                fetch(url, { credentials: 'same-origin' })
                    .then(function (res) {
                        if (res.redirected || !res.ok) { throw new Error('gagal'); }
                        return res.text();
                    })
                    .then(function (html) {
                        if (html.indexOf('produk-card') === -1) { throw new Error('kosong'); }
                        track.insertAdjacentHTML('beforeend', html);
                        var n = track.querySelectorAll('.produk-card').length;
                        info.textContent = 'Menampilkan ' + n + ' dari ' + total + ' produk';
                        if (n >= total) {
                            btn.parentNode.removeChild(btn);
                        } else {
                            btn.href = 'user.jsp?' + (q ? 'q=' + encodeURIComponent(q) + '&' : '') + 'n=' + (n + PER) + '#produk';
                            btn.textContent = label;
                            btn.removeAttribute('aria-busy');
                        }
                    })
                    .catch(function () {
                        // Jika AJAX gagal (mis. sesi habis), buka halaman biasa
                        window.location.href = btn.href;
                    });
            });
        }

        // ===== Tombol kembali ke atas =====
        var atas = document.getElementById('keAtas');
        if (atas) {
            var cek = function () { atas.classList.toggle('tampil', window.scrollY > 600); };
            window.addEventListener('scroll', cek, { passive: true });
            atas.addEventListener('click', function () { window.scrollTo({ top: 0, behavior: 'smooth' }); });
            cek();
        }
    })();
</script>
 <%@ include file="modal_produk.jspf" %>

<style>
    :root { --kp-warna: var(--ink-2); } /* ganti ke #0058a3 untuk header biru ala IKEA */

    .kp-overlay {
        position: fixed; inset: 0; z-index: 110;
        background: rgba(17, 26, 36, .55);
        opacity: 0; pointer-events: none;
        transition: opacity .25s;
    }
    .kp-overlay.buka { opacity: 1; pointer-events: auto; }

    .kp-drawer {
        position: fixed; top: 0; right: 0; bottom: 0; z-index: 120;
        width: min(760px, 100vw);
        display: flex; flex-direction: column;
        background: #fff;
        transform: translateX(100%); visibility: hidden;
        transition: transform .3s ease, visibility 0s .3s;
    }
    .kp-drawer.buka { transform: none; visibility: visible; transition: transform .3s ease, visibility 0s; }

    .kp-head {
        display: flex; align-items: center; gap: 14px;
        padding: 28px 32px;
        background: var(--kp-warna); color: #fff;
    }
    .kp-head p { margin: 0; flex: 1; font-size: 16px; line-height: 1.4; }
    .kp-head .ic { width: 22px; height: 22px; flex: none; stroke-width: 2.4; }
    .kp-x {
        flex: none; width: 48px; height: 48px;
        display: flex; align-items: center; justify-content: center;
        border: 0; border-radius: 50%;
        background: #fff; color: var(--text); cursor: pointer;
    }
    .kp-x .ic { stroke-width: 2.6; }

    .kp-body { flex: 1; overflow-y: auto; padding: 24px 32px 40px; }

    .kp-kolom, .kp-item {
        display: grid;
        grid-template-columns: 96px minmax(0, 1fr) 132px 120px;
        gap: 16px; align-items: center;
    }
    .kp-kolom { padding-bottom: 10px; border-bottom: 1px solid var(--line); font-size: 13px; color: var(--muted); }
    .kp-kolom span:nth-child(1) { grid-column: 3; text-align: center; }
    .kp-kolom span:nth-child(2) { text-align: right; }
    .kp-item { padding: 16px 0; border-bottom: 1px solid var(--line); }

    .kp-foto { width: 96px; margin: 0; aspect-ratio: 1 / 1; }
    .kp-info { min-width: 0; }
    .kp-info h3 { margin: 0 0 2px; font-size: 16px; font-weight: 800; text-transform: uppercase; }
    .kp-info p { margin: 0 0 2px; font-size: 13px; color: var(--muted); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
    .kp-info .kp-harga { font-weight: 700; color: var(--text); font-size: 14px; }

    .kp-step {
        display: flex; align-items: center; justify-content: space-between;
        border: 1px solid var(--line); border-radius: 999px; padding: 4px;
    }
    .kp-step button {
        width: 40px; height: 40px; border: 0; border-radius: 50%;
        background: transparent; font-size: 22px; cursor: pointer; color: var(--text);
    }
    .kp-step button:hover:not(:disabled) { background: var(--tint); }
    .kp-step button:disabled { color: #b9c1c8; cursor: default; }
    .kp-step span { font-weight: 700; min-width: 20px; text-align: center; }
    .kp-total { text-align: right; font-size: 22px; font-weight: 800; color: var(--ink-2); }

    .kp-aksi { display: flex; gap: 16px; margin: 28px 0 36px; }
    .kp-lanjut, .kp-ke {
        display: inline-flex; align-items: center; justify-content: center; gap: 10px;
        padding: 15px 28px; border-radius: 999px;
        font-family: inherit; font-size: 15px; font-weight: 700; text-decoration: none; cursor: pointer;
    }
    .kp-lanjut { background: #fff; color: var(--text); border: 1px solid var(--line); }
    .kp-lanjut:hover { background: var(--tint); }
    .kp-ke { flex: 1; background: var(--kp-warna); color: #fff; border: 1px solid var(--kp-warna); }
    .kp-ke:hover { opacity: .9; }
    .kp-aksi .ic { width: 20px; height: 20px; stroke-width: 2.4; }

    .kp-rek-judul { margin: 0 0 18px; font-size: 16px; font-weight: 800; color: var(--muted); }
    .kp-rek { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 16px; }
    .kp-r { display: flex; flex-direction: column; min-width: 0; }
    .kp-r .photo { margin-bottom: 8px; }
    .kp-r h4 { margin: 0 0 2px; font-size: 14px; font-weight: 800; text-transform: uppercase; }
    .kp-r-spec {
        margin: 0 0 6px; font-size: 12px; line-height: 1.4; color: var(--muted);
        display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;
    }
    .kp-r-bawah { margin-top: auto; display: flex; align-items: center; justify-content: space-between; gap: 6px; }
    .kp-r-bawah strong { font-size: 15px; }
    .kp-r-add {
        flex: none; width: 36px; height: 36px; padding: 0;
        display: flex; align-items: center; justify-content: center;
        border: 0; border-radius: 50%; background: var(--ink-2); color: #fff; cursor: pointer;
    }
    .kp-r-add:hover { background: var(--oak-deep); }
    .kp-r-add:disabled { opacity: .5; cursor: progress; }
    .kp-r-add .ic { width: 18px; height: 18px; }

    .kp-drawer.gagal .kp-kolom, .kp-drawer.gagal .kp-item { display: none; }

    @media (max-width: 640px) {
        .kp-head, .kp-body { padding-left: 20px; padding-right: 20px; }
        .kp-kolom { display: none; }
        .kp-item { grid-template-columns: 72px minmax(0, 1fr) auto; }
        .kp-foto { width: 72px; }
        .kp-info { grid-column: 2 / 4; }
        .kp-step { grid-column: 1 / 3; width: 132px; }
        .kp-total { grid-column: 3; font-size: 18px; }
        .kp-aksi { flex-direction: column; }
        .kp-rek { grid-template-columns: repeat(2, minmax(0, 1fr)); }
    }
</style>

<div class="kp-overlay" id="kpOverlay"></div>
<aside class="kp-drawer" id="kpDrawer" role="dialog" aria-modal="true" aria-labelledby="kpJudul" aria-hidden="true">
    <div class="kp-head">
        <svg class="ic" viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12l5 5L20 7"/></svg>
        <p id="kpJudul"></p>
        <button type="button" class="kp-x" id="kpX" aria-label="Tutup">
            <svg class="ic" viewBox="0 0 24 24" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"/></svg>
        </button>
    </div>
    <div class="kp-body">
        <div class="kp-kolom"><span>Jumlah</span><span>Total</span></div>
        <div class="kp-item">
            <div class="photo kp-foto" id="kpFoto"></div>
            <div class="kp-info">
                <h3 id="kpNama"></h3>
                <p id="kpSpec"></p>
                <p class="kp-harga" id="kpHarga"></p>
            </div>
            <div class="kp-step">
                <button type="button" id="kpMin" aria-label="Kurangi">&minus;</button>
                <span id="kpQty">1</span>
                <button type="button" id="kpPlus" aria-label="Tambah">+</button>
            </div>
            <div class="kp-total" id="kpTotal"></div>
        </div>
        <div class="kp-aksi">
            <button type="button" class="kp-lanjut" id="kpLanjut">
                <svg class="ic" viewBox="0 0 24 24" aria-hidden="true"><path d="M19 12H5M11 6l-6 6 6 6"/></svg>Lanjut Belanja
            </button>
            <a href="keranjang.jsp" class="kp-ke">Lanjut ke keranjang belanja
                <svg class="ic" viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
            </a>
        </div>
        <div id="kpRekWrap">
            <h3 class="kp-rek-judul">Pelanggan yang membeli produk ini juga membeli</h3>
            <div class="kp-rek" id="kpRek"></div>
        </div>
    </div>
</aside>

<script>
    (function () {
        var overlay = document.getElementById('kpOverlay');
        var drawer = document.getElementById('kpDrawer');
        var judul = document.getElementById('kpJudul');
        var rek = document.getElementById('kpRek');
        var rekWrap = document.getElementById('kpRekWrap');
        var btnMin = document.getElementById('kpMin');
        var state = { d: null, qty: 1, sibuk: false };
        var IKON_ADD = '<svg class="ic" viewBox="0 0 24 24" aria-hidden="true"><path d="M3 10h18l-2 10H5z"/><path d="M8 10l3-6M16 10l-3-6"/><path d="M12 13v4M10 15h4"/></svg>';

        function rp(n) { return 'Rp' + Number(n).toLocaleString('id-ID'); }

        // Ambil data produk dari kartu di halaman
        function ambil(kartu) {
            var angka = kartu.querySelector('.price').textContent.replace(/\/\s*unit/i, '').replace(/\D/g, '');
            return {
                id: kartu.querySelector('input[name="id_barang"]').value,
                nama: kartu.querySelector('h3').textContent,
                spec: kartu.querySelector('.spec').textContent.replace(/\u00a0/g, ' ').trim(),
                harga: parseInt(angka, 10) || 0,
                maks: parseInt(kartu.querySelector('input[name="jumlah"]').max, 10),
                foto: kartu.querySelector('.photo').innerHTML
            };
        }

        // Kirim ke tambahkeranjang.jsp (jumlah negatif = mengurangi)
        function kirim(id, jml) {
            return fetch('tambahkeranjang.jsp', {
                method: 'POST',
                credentials: 'same-origin',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: 'ajax=1&id_barang=' + encodeURIComponent(id) + '&jumlah=' + encodeURIComponent(jml)
            }).then(function (res) {
                if (/\/login\.jsp/.test(res.url)) { window.location.href = 'login.jsp'; return false; }
                if (!res.ok) { return false; }
                return res.text().then(function (t) { return parseInt(t.trim(), 10) || 0; });
            }).catch(function () { return false; });
        }

        function isi() {
            var d = state.d;
            judul.innerHTML = 'Di keranjang Anda sekarang ada <b>' + state.qty + '</b> unit produk ini';
            document.getElementById('kpFoto').innerHTML = d.foto;
            document.getElementById('kpNama').textContent = d.nama;
            document.getElementById('kpSpec').textContent = d.spec;
            document.getElementById('kpHarga').textContent = rp(d.harga);
            document.getElementById('kpQty').textContent = state.qty;
            document.getElementById('kpTotal').textContent = rp(d.harga * state.qty);
            btnMin.disabled = state.qty <= 1;
            document.getElementById('kpPlus').disabled = state.qty >= d.maks;
        }

        function rekomendasi(idSekarang) {
            var semua = Array.prototype.slice.call(document.querySelectorAll('#track .produk-card')).filter(function (k) {
                var i = k.querySelector('input[name="id_barang"]');
                return i && i.value !== String(idSekarang);
            });
            for (var i = semua.length - 1; i > 0; i--) {
                var j = Math.floor(Math.random() * (i + 1));
                var t = semua[i]; semua[i] = semua[j]; semua[j] = t;
            }
            rek.innerHTML = '';
            semua.slice(0, 4).forEach(function (k) {
                var d = ambil(k);
                var el = document.createElement('div'); el.className = 'kp-r';
                var f = document.createElement('div'); f.className = 'photo'; f.innerHTML = d.foto;
                var h = document.createElement('h4'); h.textContent = d.nama;
                var p = document.createElement('p'); p.className = 'kp-r-spec'; p.textContent = d.spec;
                var b = document.createElement('div'); b.className = 'kp-r-bawah';
                var hg = document.createElement('strong'); hg.textContent = rp(d.harga);
                var btn = document.createElement('button');
                btn.type = 'button'; btn.className = 'kp-r-add';
                btn.setAttribute('aria-label', 'Tambah ' + d.nama + ' ke keranjang');
                btn.innerHTML = IKON_ADD;
                btn.disabled = d.maks === 0;
                btn.addEventListener('click', function () { btn.disabled = true; tambahLalu(d, 1, btn); });
                b.appendChild(hg); b.appendChild(btn);
                el.appendChild(f); el.appendChild(h); el.appendChild(p); el.appendChild(b);
                rek.appendChild(el);
            });
            rekWrap.style.display = semua.length ? '' : 'none';
        }

        function tampil() {
            drawer.classList.add('buka');
            overlay.classList.add('buka');
            drawer.setAttribute('aria-hidden', 'false');
            document.body.style.overflow = 'hidden';
            document.getElementById('kpX').focus();
        }
        function tutup() {
            drawer.classList.remove('buka');
            overlay.classList.remove('buka');
            drawer.setAttribute('aria-hidden', 'true');
            document.body.style.overflow = '';
        }

        function buka(d, qty) {
            state.d = d; state.qty = qty;
            drawer.classList.remove('gagal');
            isi();
            rekomendasi(d.id);
            tampil();
        }
        function gagal() {
            drawer.classList.add('gagal');
            judul.textContent = 'Produk gagal ditambahkan ke keranjang. Silakan coba lagi.';
            tampil();
        }

        function tambahLalu(d, jml, tombol) {
            kirim(d.id, jml).then(function (jumlahKeranjang) {
                if (tombol) { tombol.disabled = false; }
                if (jumlahKeranjang) { buka(d, jumlahKeranjang); } else { gagal(); }
            });
        }

        // Klik tombol keranjang di kartu produk
        document.addEventListener('submit', function (e) {
            var form = e.target;
            var kartu = form.closest ? form.closest('.produk-card') : null;
            if (!kartu || !/tambahkeranjang\.jsp/.test(form.getAttribute('action') || '')) return;
            e.preventDefault();
            var jml = parseInt(form.querySelector('[name="jumlah"]').value, 10) || 1;
            var tombol = form.querySelector('button[type="submit"]');
            if (tombol) { tombol.disabled = true; }
            var d = ambil(kartu);
            tambahLalu(d, Math.max(1, Math.min(jml, d.maks)), tombol);
        });

        // Tombol + dan - di panel
        function ubah(delta) {
            if (state.sibuk) return;
            state.sibuk = true;
            kirim(state.d.id, delta).then(function (jumlahKeranjang) {
                state.sibuk = false;
                if (jumlahKeranjang) { state.qty = jumlahKeranjang; isi(); }
                else { judul.textContent = 'Jumlah gagal diperbarui. Silakan coba lagi.'; }
            });
        }
        document.getElementById('kpPlus').addEventListener('click', function () { if (state.qty < state.d.maks) ubah(1); });
        btnMin.addEventListener('click', function () { if (state.qty > 1) ubah(-1); });

        document.getElementById('kpX').addEventListener('click', tutup);
        document.getElementById('kpLanjut').addEventListener('click', tutup);
        overlay.addEventListener('click', tutup);
        document.addEventListener('keydown', function (e) { if (e.key === 'Escape') tutup(); });
    })();
</script>

</body>
</html>