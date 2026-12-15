<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String email = (String) session.getAttribute("email");
    String role = (String) session.getAttribute("role");

    if (email == null || !"admin".equals(role)) {
        out.print("<h3>Akses ditolak</h3>");
        return;
    }

    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Laporan Transaksi</title>
    <style>
        @media print {
            .no-print { display: none; }
        }
        body {
            font-family: Arial, sans-serif;
            margin: 20px;
            font-size: 13px;
        }
        h2 {
            text-align: center;
            margin-bottom: 20px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            font-size: 12px;
        }
        th, td {
            border: 1px solid #444;
            padding: 6px 8px;
            text-align: left;
        }
        th {
            background-color: #eee;
        }
    </style>
</head>
<body>
    <div class="no-print" style="text-align:right; margin-bottom:15px;">
        <button onclick="window.print()">Cetak / Simpan ke PDF</button>
    </div>

    <h2>Laporan Transaksi</h2>
    <table>
        <thead>
            <tr>
                <th>ID</th>
                <th>Nama Penerima</th>
                <th>Nama Barang</th>
                <th>Alamat</th>
                <th>Jumlah</th>
                <th>Total Harga</th>
                <th>Tanggal</th>
                <th>Status</th>
            </tr>
        </thead>
        <tbody>
            <%
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dbweb", "root", "");
                    stmt = conn.createStatement();
                    rs = stmt.executeQuery("SELECT * FROM transaksi ORDER BY id DESC");

                    while (rs.next()) {
            %>
            <tr>
                <td><%= rs.getInt("id") %></td>
                <td><%= rs.getString("nama_penerima") %></td>
                <td><%= rs.getString("nama_barang") %></td>
                <td><%= rs.getString("alamat") %></td>
                <td><%= rs.getInt("jumlah") %></td>
                <td>Rp <%= String.format("%,d", rs.getInt("total_harga")) %></td>
                <td><%= rs.getString("tanggal") %></td>
                <td><%= rs.getString("status") %></td>
            </tr>
            <%
                    }
                } catch (Exception e) {
                    out.println("<tr><td colspan='8'>Terjadi kesalahan: " + e.getMessage() + "</td></tr>");
                } finally {
                    try { if (rs != null) rs.close(); } catch (Exception ignore) {}
                    try { if (stmt != null) stmt.close(); } catch (Exception ignore) {}
                    try { if (conn != null) conn.close(); } catch (Exception ignore) {}
                }
            %>
        </tbody>
    </table>
</body>
</html>
