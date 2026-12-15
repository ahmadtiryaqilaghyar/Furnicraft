<%@ page import="java.sql.*, java.io.*" %>
<%@ page contentType="application/vnd.ms-excel" %>
<%@ page session="true" %>
<%
    response.setHeader("Content-Disposition", "attachment; filename=laporan_transaksi.xls");

    String email = (String) session.getAttribute("email");
    String role = (String) session.getAttribute("role");
    if (email == null || !"admin".equals(role)) {
        response.getWriter().write("Akses ditolak.");
        return;
    }

    Connection conn = null;
    PreparedStatement pst = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dbweb", "root", "");

        String sql = "SELECT id, nama_penerima, nama_barang, alamat, jumlah, total_harga, tanggal, status FROM transaksi ORDER BY id DESC";
        pst = conn.prepareStatement(sql);
        rs = pst.executeQuery();
%>
<html>
<head>
    <meta charset="UTF-8">
</head>
<body>
    <table border="1">
        <thead>
            <tr style="background-color: #dff0d8;">
                <th>ID</th>
                <th>Nama Penerima</th>
                <th>Nama Barang</th>
                <th>Alamat</th>
                <th>Jumlah</th>
                <th>Total Harga</th>
                <th>Tanggal</th>
                <th>Status</th>
            </tr>
        </thead>
        <tbody>
            <%
                while (rs.next()) {
            %>
            <tr>
                <td><%= rs.getInt("id") %></td>
                <td><%= rs.getString("nama_penerima") %></td>
                <td><%= rs.getString("nama_barang") %></td>
                <td><%= rs.getString("alamat") %></td>
                <td><%= rs.getInt("jumlah") %></td>
                <td>Rp <%= String.format("%,d", rs.getInt("total_harga")) %></td>
                <td><%= rs.getString("tanggal") %></td>
                <td><%= rs.getString("status") %></td>
            </tr>
            <%
                }
            %>
        </tbody>
    </table>
</body>
</html>
<%
    } catch (Exception e) {
        out.println("Terjadi kesalahan: " + e.getMessage());
    } finally {
        if (rs != null) try { rs.close(); } catch (Exception ignore) {}
        if (pst != null) try { pst.close(); } catch (Exception ignore) {}
        if (conn != null) try { conn.close(); } catch (Exception ignore) {}
    }
%>
