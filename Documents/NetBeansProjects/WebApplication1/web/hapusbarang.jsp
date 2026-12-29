<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page session="true" %>
<%
    // Hanya admin yang boleh menghapus barang
    if (!"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }

    String id = request.getParameter("id");
    if (id == null || id.isEmpty()) {
        out.println("ID tidak ditemukan.");
        return;
    }

    try {
        String url  = System.getenv("DB_URL");
        String user = System.getenv("DB_USER");
        String pass = System.getenv("DB_PASS");
        if (url == null)  url  = "jdbc:mysql://localhost:3306/dbweb";
        if (user == null) user = "root";
        if (pass == null) pass = "";

        Class.forName("com.mysql.cj.jdbc.Driver");
        try (Connection conn = DriverManager.getConnection(url, user, pass);
             PreparedStatement pst = conn.prepareStatement("DELETE FROM produk WHERE id = ?")) {
            pst.setInt(1, Integer.parseInt(id));

            if (pst.executeUpdate() > 0) {
                response.sendRedirect("masterbarang.jsp?success=3");
            } else {
                out.println("Gagal menghapus data.");
            }
        }
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    }
%>
