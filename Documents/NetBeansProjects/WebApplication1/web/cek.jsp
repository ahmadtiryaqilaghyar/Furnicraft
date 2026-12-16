<%@ page import="java.sql.*" %>
<%
    out.println("<pre>");
    String url = System.getenv("DB_URL");
    out.println("DB_URL: " + (url == null ? "KOSONG" : url));
    out.println("DB_USER: " + (System.getenv("DB_USER") == null ? "KOSONG" : "ada"));
    out.println("DB_PASS: " + (System.getenv("DB_PASS") == null ? "KOSONG" : "ada"));
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection c = DriverManager.getConnection(url, System.getenv("DB_USER"), System.getenv("DB_PASS"));
        out.println("KONEKSI: BERHASIL");
        c.close();
    } catch (Throwable t) {
        out.println("KONEKSI: GAGAL -> " + t);
    }
    out.println("</pre>");
%>