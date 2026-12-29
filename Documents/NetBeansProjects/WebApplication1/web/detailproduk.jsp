<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
    private String rupiah(long n) {
        return String.format("%,d", n).replace(',', '.');
    }
%>
<%
    request.setCharacterEncoding("UTF-8");

    String email = (String) session.getAttribute("email");
    String role = (String) session.getAttribute("role");
    if (email == null || !"user".equals(role)) {
        response.sendError(401);
        return;
    }

    int id = 0;
    try { id = Integer.parseInt(request.getParameter("id")); } catch (Exception ex) { }
    if (id <= 0) {
        response.sendError(400);
        return;
    }

    String url  = System.getenv("DB_URL");
    String user = System.getenv("DB_USER");
    String pass = System.getenv("DB_PASS");
    if (url == null)  url  = "jdbc:mysql://localhost:3306/dbweb";
    if (user == null) user = "root";
    if (pass == null) pass = "";

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, user, pass);
        ps = conn.prepareStatement("SELECT * FROM produk WHERE id = ?");
        ps.setInt(1, id);
        rs = ps.executeQuery();

        if (rs.next()) {
            String nama = rs.getString("nama_barang");
            long harga = rs.getLong("harga_satuan");
            String ket = rs.getString("keterangan_barang");

            int stok = -1;
            try { stok = rs.getInt("stok"); } catch (SQLException ex) { stok = -1; }
%>
<h2 id="detailNama"><%= esc(nama) %></h2>
<p class="detail-harga"><span>Rp</span><%= rupiah(harga) %> <small>/ unit</small></p>
<% if (stok >= 0) { %>
<p class="detail-stok">Stok tersedia: <b><%= stok %></b></p>
<% } %>
<p class="detail-ket"><%= (ket == null || ket.trim().isEmpty()) ? "Belum ada deskripsi untuk produk ini." : esc(ket) %></p>
<form method="post" action="tambahkeranjang.jsp" class="detail-form">
    <input type="hidden" name="id_barang" value="<%= id %>">
    <input type="number" name="jumlah" value="1" min="1" max="99" aria-label="Jumlah">
    <button type="submit" class="detail-btn">Tambah ke Keranjang</button>
</form>
<%
        } else {
            response.sendError(404);
        }
    } catch (Exception e) {
        response.sendError(500);
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException ignore) {}
        if (ps != null) try { ps.close(); } catch (SQLException ignore) {}
        if (conn != null) try { conn.close(); } catch (SQLException ignore) {}
    }
%>