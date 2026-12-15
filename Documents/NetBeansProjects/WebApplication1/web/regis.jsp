<%@page contentType="text/html" pageEncoding="UTF-8"%> 
<!DOCTYPE html> 
<html> 
<head> 
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"> 
    <title>Registration Result</title> 
</head> 
<%@ page import="java.sql.*, java.security.MessageDigest, java.security.NoSuchAlgorithmException" %> 
<body> 
    <%
        String nama = request.getParameter("nama");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        Connection conn = null;
        PreparedStatement ps = null;

        // Hash the password
        String hashedPassword = null;
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            md.update(password.getBytes());
            byte[] byteData = md.digest();
            StringBuilder sb = new StringBuilder();
            for (byte b : byteData) {
                sb.append(String.format("%02x", b));
            }
            hashedPassword = sb.toString();
        } catch (NoSuchAlgorithmException e) {
            out.println("Error hashing password: " + e.getMessage());
            return;
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            String url = "jdbc:mysql://localhost:3306/enterprise"; // Update DB name as necessary
            String user = "root"; // Update MySQL user
            String pass = ""; // Leave empty if no MySQL password
            conn = DriverManager.getConnection(url, user, pass);
            String query = "INSERT INTO user (nama, email, password) VALUES (?, ?, ?)";
            ps = conn.prepareStatement(query);
            ps.setString(1, nama);
            ps.setString(2, email);
            ps.setString(3, hashedPassword);
            int rows = ps.executeUpdate();
            
            if (rows > 0) {
                // Redirect to home.jsp upon successful registration
                response.sendRedirect("login.html");
            } else {
                out.println("Registration failed!");
            }
        } catch (SQLException e) {
            out.println("Database error: " + e.getMessage());
        } catch (Exception e) {
            out.println("Error: " + e.getMessage());
        } finally {
            if (ps != null) {
                ps.close();
            }
            if (conn != null) {
                conn.close();
            }
        }
    %>
</body> 
</html>