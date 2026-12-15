<%-- 
    Document   : koneksitest
    Created on : 16 Apr 2025, 14.08.33
    Author     : Lenovo
--%>

<%@ page import="java.sql.*" %>
<%
    String url = "jdbc:mysql://localhost:3306/database";
    String user = "root";
    String pass = "";

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection(url, user, pass);
        out.println("Koneksi Berhasil ke Database!");
        conn.close();
    } catch (Exception e) {
        out.println("Koneksi Gagal: " + e.getMessage());
    }
%>