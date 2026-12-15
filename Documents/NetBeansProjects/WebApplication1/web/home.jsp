<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page session="true" %>

<%
    if ("POST".equalsIgnoreCase(request.getMethod()) && request.getRequestURI().contains("transaksi.jsp")) {
        if (request.getParameter("logout") != null) {
            session.invalidate();
            response.sendRedirect("login.jsp");
            return;
        }
    }
%>

<%
    String email = (String) session.getAttribute("email");
    String role = (String) session.getAttribute("role");

    if (email == null || !"admin".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }

    String nama = "";
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dbweb", "root", "");
        PreparedStatement pst = conn.prepareStatement("SELECT nama FROM users WHERE email = ?");
        pst.setString(1, email);
        ResultSet rs = pst.executeQuery();
        if (rs.next()) {
            nama = rs.getString("nama");
        }
        conn.close();
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    }

    // Handle transaction approval/decline
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String transaksiId = request.getParameter("transaksiId");
        String aksi = request.getParameter("aksi");

        if (transaksiId != null && aksi != null) {
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dbweb", "root", "");
                String newStatus = "approve".equals(aksi) ? "Approved" : "Declined";
                PreparedStatement pst = conn.prepareStatement("UPDATE transaksi SET status = ? WHERE id = ?");
                pst.setString(1, newStatus);
                pst.setInt(2, Integer.parseInt(transaksiId));
                pst.executeUpdate();
                conn.close();
                response.sendRedirect("transaksi.jsp?success=" + aksi);
                return;
            } catch (Exception e) {
                out.println("Update Error: " + e.getMessage());
            }
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Transaksi</title>
    <style>
        body {
            margin: 0;
            font-family: 'Segoe UI', sans-serif;
            display: flex;
        }
        .sidebar {
            width: 200px;
            background: #343a40;
            height: 100vh;
            color: white;
            padding: 20px;
        }
        .sidebar a {
            color: white;
            text-decoration: none;
            display: block;
            margin: 10px 0;
        }
        .main {
            flex: 1;
            padding: 20px;
        }
        .logout {
            background: #dc3545;
            color: white;
            padding: 8px 12px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            width: 100%;
        }
        .logout:hover {
            background: #b52a35;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
        }
        th, td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #ddd;
        }
        th {
            background-color: #343a40;
            color: white;
        }
        tr:hover {
            background-color: #f8f9fa;
        }
        .approve-btn, .decline-btn {
            padding: 6px 12px;
            border: none;
            border-radius: 4px;
            color: white;
            cursor: pointer;
            font-size: 13px;
        }
        .approve-btn {
            background-color: #28a745;
        }
        .decline-btn {
            background-color: #dc3545;
            margin-left: 5px;
        }
        .approve-btn:hover {
            background-color: #218838;
        }
        .decline-btn:hover {
            background-color: #c82333;
        }
        .aksi-btn {
            display: flex;
            gap: 5px;
        }
        .success-message {
            background-color: #d4edda;
            color: #155724;
            padding: 10px;
            margin-bottom: 20px;
            border-left: 5px solid #155724;
            border-radius: 4px;
        }
        .status-pending {
            color: #ffc107;
            font-weight: bold;
        }
        .status-approved {
            color: #28a745;
            font-weight: bold;
        }
        .status-declined {
            color: #dc3545;
            font-weight: bold;
        }
    </style>
</head>
<body>
    <div class="sidebar">
    <h2>Admin Panel</h2>
    <a href="admin.jsp">🏠 Home</a>
    <a href="dataregister.jsp">👥 Data Register</a>
    <a href="masterbarang.jsp">📦 Master Barang</a>
    <a href="transaksi.jsp">💳 Transaksi</a>
    <form method="post">
        <input type="hidden" name="logout" value="true">
        <button type="submit" class="logout-btn">Logout</button>
    </form>
</div>

<div class="content">
    <h1>Halo, <%= nama %> 👋</h1>
    <h2>Daftar Transaksi</h2>

    <%
        String success = request.getParameter("success");
        if ("approve".equals(success)) {
    %>
    <div class="success-message">
        Transaksi berhasil disetujui.
    </div>
    <% } else if ("decline".equals(success)) { %>
    <div class="success-message">
        Transaksi berhasil ditolak.
    </div>
    <% } %>

    <table>
        <tr>
            <th>No</th>
            <th>ID</th>
            <th>Penerima</th>
            <th>Barang</th>
            <th>Alamat</th>
            <th>Jumlah</th>
            <th>Total</th>
            <th>Tanggal</th>
            <th>Status</th>
            <th>Aksi</th>
        </tr>
        <%
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dbweb", "root", "");
                Statement stmt = conn.createStatement();
                ResultSet rs = stmt.executeQuery("SELECT * FROM transaksi ORDER BY id DESC");
                int no = 1;
                while (rs.next()) {
                    int transaksiId = rs.getInt("id");
                    String namaPenerima = rs.getString("nama_penerima");
                    String namaBarang = rs.getString("nama_barang");
                    String alamat = rs.getString("alamat");
                    int jumlah = rs.getInt("jumlah");
                    int totalHarga = rs.getInt("total_harga");
                    String tanggal = rs.getString("tanggal");
                    String status = rs.getString("status");
                    
                    String statusClass = "";
                    if ("Pending".equalsIgnoreCase(status)) {
                        statusClass = "status-pending";
                    } else if ("Approved".equalsIgnoreCase(status)) {
                        statusClass = "status-approved";
                    } else if ("Declined".equalsIgnoreCase(status)) {
                        statusClass = "status-declined";
                    }
        %>
        <tr>
            <td><%= no++ %></td>
            <td><%= transaksiId %></td>
            <td><%= namaPenerima %></td>
            <td><%= namaBarang %></td>
            <td><%= alamat %></td>
            <td><%= jumlah %></td>
            <td>Rp <%= String.format("%,d", totalHarga) %></td>
            <td><%= tanggal %></td>
            <td><span class="<%= statusClass %>"><%= status %></span></td>
            <td>
                <% if ("Pending".equalsIgnoreCase(status)) { %>
                <div class="aksi-btn">
                    <form method="post" style="display: inline;">
                        <input type="hidden" name="transaksiId" value="<%= transaksiId %>">
                        <button type="submit" name="aksi" value="approve" class="approve-btn" 
                                onclick="return confirm('Yakin ingin menyetujui transaksi ini?')">Approve</button>
                    </form>
                    <form method="post" style="display: inline;">
                        <input type="hidden" name="transaksiId" value="<%= transaksiId %>">
                        <button type="submit" name="aksi" value="decline" class="decline-btn" 
                                onclick="return confirm('Yakin ingin menolak transaksi ini?')">Tolak</button>
                    </form>
                </div>
                <% } else { %>
                <span style="color: #999; font-style: italic;">-</span>
                <% } %>
            </td>
        </tr>
        <%
                }
                conn.close();
            } catch (Exception e) {
                out.println("<tr><td colspan='10'>Gagal menampilkan data: " + e.getMessage() + "</td></tr>");
            }
        %>
    </table>
</div>

</body>
</html>