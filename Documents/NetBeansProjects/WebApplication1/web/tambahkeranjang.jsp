<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%
    String email = (String) session.getAttribute("email");
    if (email == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    Connection conn = null;
    try {
        int id_barang = Integer.parseInt(request.getParameter("id_barang"));
        int jumlah = Integer.parseInt(request.getParameter("jumlah"));

        String url  = System.getenv("DB_URL");
        String user = System.getenv("DB_USER");
        String pass = System.getenv("DB_PASS");
        if (url == null)  url  = "jdbc:mysql://localhost:3306/dbweb";
        if (user == null) user = "root";
        if (pass == null) pass = "";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, user, pass);

        // Batas stok (dilewati jika kolom stok tidak ada atau kosong)
        int batas = Integer.MAX_VALUE;
        try {
            PreparedStatement cekStok = conn.prepareStatement("SELECT stok FROM produk WHERE id = ?");
            cekStok.setInt(1, id_barang);
            ResultSet rst = cekStok.executeQuery();
            if (rst.next()) {
                int s = rst.getInt("stok");
                if (!rst.wasNull()) batas = Math.max(0, s);
            }
            rst.close();
            cekStok.close();
        } catch (SQLException ex) { }

        PreparedStatement ps = conn.prepareStatement("SELECT jumlah FROM keranjang WHERE email = ? AND id_barang = ?");
        ps.setString(1, email);
        ps.setInt(2, id_barang);
        ResultSet rs = ps.executeQuery();
        boolean ada = rs.next();
        int lama = ada ? rs.getInt("jumlah") : 0;
        rs.close();
        ps.close();

        // Jumlah akhir: tidak boleh minus dan tidak boleh melebihi stok
        int baru = (int) Math.max(0L, Math.min((long) lama + jumlah, (long) batas));

        PreparedStatement simpan;
        if (baru == 0) {
            simpan = conn.prepareStatement("DELETE FROM keranjang WHERE email = ? AND id_barang = ?");
            simpan.setString(1, email);
            simpan.setInt(2, id_barang);
        } else if (ada) {
            simpan = conn.prepareStatement("UPDATE keranjang SET jumlah = ? WHERE email = ? AND id_barang = ?");
            simpan.setInt(1, baru);
            simpan.setString(2, email);
            simpan.setInt(3, id_barang);
        } else {
            simpan = conn.prepareStatement("INSERT INTO keranjang (email, id_barang, jumlah) VALUES (?, ?, ?)");
            simpan.setString(1, email);
            simpan.setInt(2, id_barang);
            simpan.setInt(3, baru);
        }
        simpan.executeUpdate();
        simpan.close();

        // Permintaan dari panel di user.jsp: balas dengan jumlah di keranjang
        if ("1".equals(request.getParameter("ajax"))) {
            out.clear();
            out.print(baru);
            return;
        }
        response.sendRedirect("keranjang.jsp");

    } catch (Exception e) {
        response.setStatus(500);
        out.println("<p>Error: gagal memperbarui keranjang.</p>");
        application.log("tambahkeranjang", e);
    } finally {
        if (conn != null) try { conn.close(); } catch (SQLException ignore) { }
    }
%>
