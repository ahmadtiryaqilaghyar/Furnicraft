e<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%
    String email = (String) session.getAttribute("email");
    if (email == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    int total = 0;
    int totalJumlah = 0;
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Checkout</title>
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            margin: 0;
            padding: 20px;
            background-color: #f4f4f4;
        }
        h2 {
            text-align: center;
        }
        table {
            width: 80%;
            margin: auto;
            border-collapse: collapse;
            background-color: white;
        }
        th, td {
            border: 1px solid #ddd;
            padding: 10px;
            text-align: center;
        }
        th {
            background-color: #2e3338;
            color: white;
        }
        .form-container {
            width: 60%;
            margin: 20px auto;
            background-color: white;
            padding: 20px;
            border-radius: 6px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        input[type="text"], textarea, select {
            width: 100%;
            padding: 8px;
            margin: 10px 0;
            border-radius: 4px;
            border: 1px solid #ccc;
        }
        .btn-checkout {
            background-color: #4CAF50;
            color: white;
            padding: 12px;
            border: none;
            width: 100%;
            border-radius: 4px;
            font-size: 16px;
            cursor: pointer;
        }
        .btn-checkout:hover {
            background-color: #45a049;
        }
    </style>
</head>
<body>

    <h2>Checkout</h2>

    <table>
        <tr>
            <th>Nama Barang</th>
            <th>Jumlah</th>
            <th>Harga</th>
            <th>Subtotal</th>
        </tr>
        <%
            try {
                Class.forName("com.mysql.jdbc.Driver");
                Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dbweb", "root", "");

                String query = "SELECT b.nama_barang, b.harga, k.jumlah FROM keranjang k JOIN barang b ON k.id_barang = b.id WHERE k.email = ?";
                PreparedStatement ps = conn.prepareStatement(query);
                ps.setString(1, email);
                ResultSet rs = ps.executeQuery();

                while (rs.next()) {
                    String nama = rs.getString("nama_barang");
                    int harga = rs.getInt("harga");
                    int jumlah = rs.getInt("jumlah");
                    int subtotal = harga * jumlah;
                    total += subtotal;
                    totalJumlah += jumlah;
        %>
        <tr>
            <td><%= nama %></td>
            <td><%= jumlah %></td>
            <td>Rp <%= harga %></td>
            <td>Rp <%= subtotal %></td>
        </tr>
        <%
                }
                rs.close();
                ps.close();
                conn.close();
            } catch (Exception e) {
                out.println("<tr><td colspan='4'>Error: " + e.getMessage() + "</td></tr>");
            }
        %>
        <tr>
            <th colspan="3">Total</th>
            <th>Rp <%= total %></th>
        </tr>
    </table>

    <div class="form-container">
        <form action="prosescheckout.jsp" method="post">
            <label>Nama Penerima</label>
            <input type="text" name="nama_penerima" required>

            <label>Alamat Pengiriman</label>
            <textarea name="alamat" rows="4" required></textarea>

            <label>Metode Pembayaran</label>
            <select name="metode_pembayaran" required>
                <option value="COD">COD (Bayar di Tempat)</option>
                <option value="Transfer">Transfer Bank</option>
            </select>

            <!-- Data tersembunyi dikirim ke prosescheckout.jsp -->
            <input type="hidden" name="total_harga" value="<%= total %>">
            <input type="hidden" name="jumlah" value="<%= totalJumlah %>">

            <button type="submit" class="btn-checkout">Lanjutkan Pembayaran</button>
        </form>
    </div>

</body>
</html>