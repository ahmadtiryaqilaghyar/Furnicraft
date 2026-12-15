<%@ page import="java.sql.*, java.util.*" %>
<%@ page session="true" %>
<%
    String email = request.getParameter("email");
    String name = request.getParameter("name");

    if (email != null && name != null) {
        try {
            Class.forName("com.mysql.jdbc.Driver"); // Gunakan "com.mysql.cj.jdbc.Driver" jika MySQL 8.x
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dbweb", "root", "");

            // Cek apakah user sudah ada
            PreparedStatement checkStmt = conn.prepareStatement("SELECT * FROM users WHERE email = ?");
            checkStmt.setString(1, email);
            ResultSet rs = checkStmt.executeQuery();

            if (!rs.next()) {
                // Insert user baru dengan role 'user'
                PreparedStatement insertStmt = conn.prepareStatement("INSERT INTO users (email, nama, password, role) VALUES (?, ?, ?, ?)");
                insertStmt.setString(1, email);
                insertStmt.setString(2, name);
                insertStmt.setString(3, ""); // password dikosongkan
                insertStmt.setString(4, "user");
                insertStmt.executeUpdate();
            }

            // Simpan session dan arahkan ke halaman user
            session.setAttribute("email", email);
            session.setAttribute("role", "user");
            response.sendRedirect("user.jsp");

        } catch (Exception e) {
            out.println("Error: " + e.getMessage());
        }
    } else {
        out.println("Invalid login data.");
    }
%>