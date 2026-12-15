<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Home - Guest</title>
    <style>
        body {
            margin: 0; font-family: 'Segoe UI', sans-serif;
            display: flex; flex-direction: column;
            min-height: 100vh;
        }
        .header {
            background-color: #2e3338;
            color: white;
            padding: 20px;
            text-align: center;
        }
        .container {
            flex: 1;
            padding: 30px;
        }
        .barang-list {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
        }
        .barang-item {
            border: 1px solid #ccc;
            border-radius: 6px;
            padding: 10px;
            text-align: center;
            background-color: #f9f9f9;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        .barang-item img {
            width: 100%;
            height: 100px;
            object-fit: contain;
            margin-bottom: 10px;
            border-radius: 4px;
            background-color: white;
        }
        .barang-item h4 {
            margin: 10px 0 5px;
            font-size: 16px;
        }
        .barang-item p {
            margin: 0 0 10px;
            font-size: 14px;
        }
        .add-btn {
            padding: 6px 10px;
            background-color: #007bff;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
        }
        .add-btn:hover {
            background-color: #0056b3;
        }
        .footer-menu {
            display: flex;
            justify-content: space-around;
            background-color: #2e3338;
            color: white;
            padding: 15px 0;
            position: sticky;
            bottom: 0;
        }
        .footer-menu a {
            color: #ccc;
            text-decoration: none;
            font-size: 16px;
        }
        .footer-menu a:hover {
            color: white;
            font-weight: bold;
        }
    </style>
</head>
<body>

<div class="header">
    <h2>Selamat Datang di Halaman Guest</h2>
    <p>Silakan login untuk melakukan pembelian</p>
</div>

<div class="container">
    <div class="barang-list">
    <%
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dbweb", "root", "");
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery("SELECT * FROM barang");

            while (rs.next()) {
    %>
        <div class="barang-item">
            <img src="uploads/<%= rs.getString("gambar") %>" alt="Gambar Barang">
            <h4><%= rs.getString("nama_barang") %></h4>
            <p>Rp <%= rs.getInt("harga") %></p>
            <form method="get" action="login.jsp">
                <input type="hidden" name="redirect" value="guest">
                <button type="submit" class="add-btn">Login untuk Beli</button>
            </form>
        </div>
    <%
            }
            rs.close();
            stmt.close();
            conn.close();
        } catch (Exception e) {
            out.println("<p>Error: " + e.getMessage() + "</p>");
        }
    %>
    </div>
</div>

<div class="footer-menu">
    <a href="guest.jsp">Home</a>
    <a href="login.jsp">Login</a>
    <a href="register.jsp">Daftar</a>
    <a href="about.jsp">Tentang</a>
</div>

</body>
</html>
