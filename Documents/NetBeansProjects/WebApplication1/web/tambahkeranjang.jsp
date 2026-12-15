<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%
    String email = (String) session.getAttribute("email");
    if (email == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    int id_barang = Integer.parseInt(request.getParameter("id_barang"));
    int jumlah = Integer.parseInt(request.getParameter("jumlah"));

    try {
        Class.forName("com.mysql.jdbc.Driver");
        Connection conn = DriverManager.getConnection(
    System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));

        // Cek apakah barang sudah ada di keranjang user
        PreparedStatement ps = conn.prepareStatement("SELECT * FROM keranjang WHERE email = ? AND id_barang = ?");
        ps.setString(1, email);
        ps.setInt(2, id_barang);
        ResultSet rs = ps.executeQuery();

        if (rs.next()) {
            // Jika sudah ada, update jumlah
            int jumlahLama = rs.getInt("jumlah");
            PreparedStatement update = conn.prepareStatement("UPDATE keranjang SET jumlah = ? WHERE email = ? AND id_barang = ?");
            update.setInt(1, jumlahLama + jumlah);
            update.setString(2, email);
            update.setInt(3, id_barang);
            update.executeUpdate();
            update.close();
        } else {
            // Jika belum ada, insert baru
            PreparedStatement insert = conn.prepareStatement("INSERT INTO keranjang (email, id_barang, jumlah) VALUES (?, ?, ?)");
            insert.setString(1, email);
            insert.setInt(2, id_barang);
            insert.setInt(3, jumlah);
            insert.executeUpdate();
            insert.close();
        }

        rs.close();
        ps.close();
        conn.close();

        // Redirect kembali ke halaman user.jsp atau langsung ke keranjang.jsp jika mau
        response.sendRedirect("user.jsp"); // atau ganti dengan: keranjang.jsp

    } catch (Exception e) {
        out.println("<p>Error: " + e.getMessage() + "</p>");
    }
%>