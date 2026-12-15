<%@ page import="java.sql.*" %>
<%
    String id = request.getParameter("id");
    String aksi = request.getParameter("aksi");

    if (id == null || aksi == null) {
        out.println("ID atau aksi tidak boleh kosong.");
        return;
    }

    Connection conn = null;
    PreparedStatement pst = null;

    try {
        Class.forName("com.mysql.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dbweb", "root", "");

        String status = "pending";
        if ("approve".equalsIgnoreCase(aksi)) {
            status = "disetujui";
        } else if ("decline".equalsIgnoreCase(aksi)) {
            status = "ditolak";
        }

        String sql = "UPDATE transaksi SET status = ? WHERE id = ?";
        pst = conn.prepareStatement(sql);
        pst.setString(1, status);
        pst.setInt(2, Integer.parseInt(id));
        pst.executeUpdate();

        response.sendRedirect("transaksi.jsp");
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    } finally {
        try {
            if (pst != null) pst.close();
            if (conn != null) conn.close();
        } catch (SQLException e) {
            out.println("Gagal menutup koneksi: " + e.getMessage());
        }
    }
%>