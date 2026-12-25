<%@ page import="java.sql.*" %>
<%
    String id = request.getParameter("id");

    try {
        Class.forName("com.mysql.jdbc.Driver");
        Connection conn = DriverManager.getConnection(
        System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));
        PreparedStatement ps = conn.prepareStatement("DELETE FROM keranjang WHERE id = ?");
        ps.setString(1, id);
        ps.executeUpdate();

        ps.close();
        conn.close();
        response.sendRedirect("keranjang.jsp");
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    }
%>