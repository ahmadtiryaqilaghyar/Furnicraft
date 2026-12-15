<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String id = request.getParameter("id");

    if (id != null && !id.isEmpty()) {
        Connection conn = null;
        PreparedStatement pst = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(
    System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));

            pst = conn.prepareStatement("DELETE FROM barang WHERE id = ?");
            pst.setInt(1, Integer.parseInt(id));
            int rows = pst.executeUpdate();

            if (rows > 0) {
                response.sendRedirect("masterbarang.jsp?success=3");
            } else {
                out.println("<p style='color:red;'>Gagal menghapus data.</p>");
            }

            conn.close();
        } catch (Exception e) {
            out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
        }
    } else {
        out.println("<p style='color:red;'>ID tidak ditemukan.</p>");
    }
%>