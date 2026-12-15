<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.*" %>
<%
    String url = "jdbc:mysql://localhost:3306/database"; // Ganti sesuai nama database Anda
    String user = "root";
    String password = "";

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    int userId = 0;
    String nama = "", email = "", message = "";

    try {
        if (request.getParameter("id") != null) {
            userId = Integer.parseInt(request.getParameter("id"));
        } else {
            message = "ID tidak ditemukan.";
        }

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, user, password);

        // Jika form dikirim via POST
        if ("POST".equalsIgnoreCase(request.getMethod())) {
            if (request.getParameter("update") != null) {
                String newPassword = request.getParameter("newPassword");
                String newNama = request.getParameter("newNama");
                String newEmail = request.getParameter("newEmail");

                pstmt = conn.prepareStatement("UPDATE users SET nama=?, email=?, password=? WHERE id=?");
                pstmt.setString(1, newNama);
                pstmt.setString(2, newEmail);
                pstmt.setString(3, newPassword);
                pstmt.setInt(4, userId);
                pstmt.executeUpdate();
                message = "✅ Data berhasil diperbarui.";
                nama = newNama;
                email = newEmail;
            } else if (request.getParameter("delete") != null) {
                pstmt = conn.prepareStatement("DELETE FROM user WHERE id=?");
                pstmt.setInt(1, userId);
                pstmt.executeUpdate();
                response.sendRedirect("dashboard.jsp?currentPage=data-register");
                return;
            }
        }

        pstmt = conn.prepareStatement("SELECT * FROM user WHERE id=?");
        pstmt.setInt(1, userId);
        rs = pstmt.executeQuery();

        if (rs.next()) {
            nama = rs.getString("nama");
            email = rs.getString("email");
        } else {
            message = "⚠ User tidak ditemukan.";
        }

    } catch (Exception e) {
        message = "❌ Error: " + e.getMessage();
    } finally {
        if (rs != null) rs.close();
        if (pstmt != null) pstmt.close();
        if (conn != null) conn.close();
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Edit User</title>
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            background-color: #f9fafb;
            padding: 40px;
        }

        .form-container {
            background-color: white;
            padding: 30px;
            border-radius: 12px;
            width: 100%;
            max-width: 500px;
            margin: auto;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }

        h2 {
            text-align: center;
            color: #333;
            margin-bottom: 25px;
        }

        label {
            font-weight: bold;
            display: block;
            margin-top: 15px;
        }

        input[type="text"], input[type="email"], input[type="password"] {
            width: 100%;
            padding: 10px;
            margin-top: 8px;
            border: 1px solid #ccc;
            border-radius: 8px;
            font-size: 14px;
        }

        button {
            padding: 10px 16px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            margin-top: 20px;
            font-size: 15px;
        }

        .btn-update {
            background-color: #10b981;
            color: white;
            margin-right: 10px;
        }

        .btn-delete {
            background-color: #ef4444;
            color: white;
        }

        .message {
            margin: 15px 0;
            font-weight: bold;
            color: #059669;
        }

        .error {
            color: #dc2626;
        }

        a {
            display: block;
            margin-top: 20px;
            color: #3b82f6;
            text-decoration: none;
            text-align: center;
        }

        a:hover {
            text-decoration: underline;
        }
    </style>
</head>
<body>
    <div class="form-container">
        <h2>Edit Data User</h2>

        <% if (!message.isEmpty()) { %>
            <p class="<%= message.contains("Error") || message.contains("tidak") ? "error" : "message" %>"><%= message %></p>
        <% } %>

        <form method="post">
            <label for="newNama">Nama:</label>
            <input type="text" name="newNama" id="newNama" value="<%= nama %>" required>

            <label for="newEmail">Email:</label>
            <input type="email" name="newEmail" id="newEmail" value="<%= email %>" required>

            <label for="newPassword">Password Baru:</label>
            <input type="password" name="newPassword" id="newPassword" placeholder="Masukkan password baru" required>

            <div>
                <button type="submit" name="update" class="btn-update">Update Data</button>
                <button type="submit" name="delete" class="btn-delete" onclick="return confirm('Yakin ingin menghapus user ini?')">Hapus user</button>
            </div>
        </form>

        <a href="dashboard.jsp?currentPage=data-register">← Kembali ke Data Register</a>
    </div>
</body>
</html>