<%@ page import="java.sql.*" %><%!  
    private Connection bukaKoneksi() throws Exception {
        String url  = System.getenv("DB_URL");
        String user = System.getenv("DB_USER");
        String pass = System.getenv("DB_PASS");
        if (url == null) {   // dijalankan di komputer lokal
            url  = "jdbc:mysql://localhost:3306/dbweb";
            user = "root";
            pass = "";
        }
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(url, user, pass);
    }
%>