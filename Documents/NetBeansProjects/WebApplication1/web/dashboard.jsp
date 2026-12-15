<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%
    String nama = (String) session.getAttribute("nama");
    if (nama == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Dashboard</title>
    <style>
        body {
            margin: 0;
            font-family: 'Segoe UI', sans-serif;
            background-color: #f4f4f4;
        }

        .container {
            display: flex;
            height: 100vh;
        }

        .sidebar {
            width: 220px;
            background-color: #2f3e46;
            color: white;
            padding: 20px;
            box-sizing: border-box;
        }

        .sidebar h2 {
            margin-bottom: 30px;
        }

        .sidebar a {
            display: block;
            color: white;
            padding: 10px;
            text-decoration: none;
        }

        .sidebar a:hover {
            background-color: #3c4a50;
        }

        .logout-btn {
            background-color: #e53935;
            padding: 8px 16px;
            border: none;
            border-radius: 5px;
            color: white;
            text-decoration: none;
            display: inline-block;
            margin-top: 20px;
        }

        .logout-btn:hover {
            background-color: #c62828;
        }

        .content {
            flex: 1;
            padding: 30px;
            box-sizing: border-box;
            background: white;
            overflow-y: auto;
        }

        .content h2 {
            margin-top: 0;
        }

        #data-register, #master-barang, #transaksi {
            margin-top: 30px;
            display: none;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            background-color: #fff;
        }

        th, td {
            padding: 12px;
            border: 1px solid #ddd;
            text-align: center;
        }

        th {
            background-color: #607d8b;
            color: white;
        }

        .edit-btn {
            background-color: orange;
            padding: 6px 10px;
            color: white;
            border: none;
            border-radius: 4px;
            text-decoration: none;
        }

        .edit-btn:hover {
            background-color: #e68a00;
        }

        img.barang-img {
            width: 80px;
            height: 80px;
            object-fit: cover;
            border-radius: 6px;
        }
    </style>
    <script>
        function showRegister() {
            document.getElementById("data-register").style.display = "block";
            document.getElementById("master-barang").style.display = "none";
            document.getElementById("transaksi").style.display = "none";
        }

        function showMasterBarang() {
            document.getElementById("data-register").style.display = "none";
            document.getElementById("master-barang").style.display = "block";
            document.getElementById("transaksi").style.display = "none";
        }

        function showTransaksi() {
            document.getElementById("data-register").style.display = "none";
            document.getElementById("master-barang").style.display = "none";
            document.getElementById("transaksi").style.display = "block";
        }
    </script>
</head>
<body>
    <div class="container">
        <div class="sidebar">
            <h2>Dashboard</h2>
            <a href="#" onclick="document.getElementById('data-register').style.display='none'; document.getElementById('master-barang').style.display='none'; document.getElementById('transaksi').style.display='none';">Home</a>
            <a href="#" onclick="showRegister()">Data Register</a>
            <a href="#" onclick="showMasterBarang()">Master Barang</a>
            <a href="#" onclick="showTransaksi()">Transaksi</a>
            <a href="logout.jsp" class="logout-btn">Logout</a>
        </div>

        <div class="content">
            <h2>Selamat Datang, <%= nama %></h2>

            <!-- Data Register Section -->
            <div id="data-register">
                <h3>Data Register</h3>
                <table>
                    <tr>
                        <th>No</th>
                        <th>Nama</th>
                        <th>Email</th>
                        <th>Aksi</th>
                    </tr>
                    <%
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/database", "root", "");
                            Statement stmt = conn.createStatement();
                            ResultSet rs = stmt.executeQuery("SELECT * FROM user");
                            int no = 1;
                            while (rs.next()) {
                    %>
                    <tr>
                        <td><%= no++ %></td>
                        <td><%= rs.getString("nama") %></td>
                        <td><%= rs.getString("email") %></td>
                        <td><a class="edit-btn" href="edit.jsp?id=<%= rs.getInt("id") %>">Edit</a></td>
                    </tr>
                    <%
                            }
                            rs.close();
                            stmt.close();
                            conn.close();
                        } catch (Exception e) {
                            out.println("<tr><td colspan='4'>Gagal menampilkan data: " + e.getMessage() + "</td></tr>");
                        }
                    %>
                </table>
            </div>

            <!-- Master Barang Section -->
            <div id="master-barang">
                <h3>Master Barang</h3>
                <a href="inputbarang.jsp" class="edit-btn" style="background-color: #4CAF50; margin-bottom: 10px; display: inline-block;">+ Input Barang</a>
                <table>
                    <tr>
                        <th>No</th>
                        <th>Nama Barang</th>
                        <th>Gambar</th>
                        <th>Stok</th>
                        <th>Harga</th>
                        <th>Aksi</th>
                    </tr>
                    <%
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/database", "root", "");
                            Statement stmt = conn.createStatement();
                            ResultSet rs = stmt.executeQuery("SELECT * FROM barang");
                            int no = 1;
                            while (rs.next()) {
                    %>
                    <tr>
                        <td><%= no++ %></td>
                        <td><%= rs.getString("nama_barang") %></td>
                        <td><img src="Gambar/<%= rs.getString("gambar") %>" alt="Gambar" class="barang-img"></td>
                        <td><%= rs.getInt("quantity") %></td>
                        <td><%= rs.getDouble("harga") %></td>
                        <td><a class="edit-btn" href="editBarang.jsp?id=<%= rs.getInt("id") %>">Edit</a></td>
                    </tr>
                    <%
                            }
                            rs.close();
                            stmt.close();
                            conn.close();
                        } catch (Exception e) {
                            out.println("<tr><td colspan='6'>Gagal menampilkan data barang: " + e.getMessage() + "</td></tr>");
                        }
                    %>
                </table>
            </div>

            <!-- Transaksi Section -->
            <div id="transaksi">
                <h3>Data Transaksi</h3>
                <table>
                    <tr>
                        <th>No</th>
                        <th>ID Transaksi</th>
                        <th>Nama Barang</th>
                        <th>Jumlah</th>
                        <th>Total Harga</th>
                        <th>Tanggal</th>
                    </tr>
                    <%
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/database", "root", "");
                            Statement stmt = conn.createStatement();
                            ResultSet rs = stmt.executeQuery("SELECT * FROM transaksi");
                            int no = 1;
                            while (rs.next()) {
                    %>
                    <tr>
                        <td><%= no++ %></td>
                        <td><%= rs.getInt("id") %></td>
                        <td><%= rs.getString("nama_barang") %></td>
                        <td><%= rs.getInt("jumlah") %></td>
                        <td><%= rs.getDouble("total_harga") %></td>
                        <td><%= rs.getString("tanggal") %></td>
                    </tr>
                    <%
                            }
                            rs.close();
                            stmt.close();
                            conn.close();
                        } catch (Exception e) {
                            out.println("<tr><td colspan='6'>Gagal menampilkan data transaksi: " + e.getMessage() + "</td></tr>");
                        }
                    %>
                </table>
            </div>
        </div>
    </div>
</body>
</html>