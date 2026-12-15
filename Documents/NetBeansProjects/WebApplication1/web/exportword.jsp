<%@ page import="java.sql.*" %>
<%@ page contentType="application/vnd.ms-word" pageEncoding="UTF-8" %>
<%
    // Mengatur header agar browser mengunduh file sebagai dokumen Word
    response.setHeader("Content-Disposition", "attachment; filename=\"daftar_barang.doc\"");
    
    // Cek Sesi (PENTING untuk keamanan)
    String email = (String) session.getAttribute("email");
    String role = (String) session.getAttribute("role");
    if (email == null || !"admin".equals(role)) {
        // Jika tidak ada sesi atau bukan admin, hentikan proses
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Daftar Barang</title>
    <meta charset="UTF-8">
    <style>
        /* Style untuk tampilan di Word */
        body { 
            font-family: 'Times New Roman', serif; 
            margin: 20px;
        }
        h2 { 
            text-align: center; 
            color: #333;
            margin-bottom: 20px;
        }
        table { 
            border-collapse: collapse; 
            width: 100%; 
            margin-top: 10px;
        }
        th, td { 
            border: 1px solid #000; 
            padding: 8px; 
            text-align: left; 
            vertical-align: middle;
        }
        th { 
            background-color: #f2f2f2; 
            font-weight: bold;
            text-align: center;
        }
        .no-col { width: 5%; text-align: center; }
        .image-col { width: 15%; text-align: center; }
        .nama-col { width: 35%; }
        .stok-col { width: 15%; text-align: center; }
        .harga-col { width: 20%; text-align: right; }
        .item-image { 
            max-width: 80px; 
            max-height: 80px; 
            width: auto; 
            height: auto;
            border: 1px solid #ddd;
        }
        .no-image {
            color: #999;
            font-style: italic;
            font-size: 12px;
        }
        .price {
            font-weight: bold;
            color: #2e7d4f;
        }
        .stock-low {
            color: #d9534f;
            font-weight: bold;
        }
        .stock-normal {
            color: #5cb85c;
        }
    </style>
</head>
<body>
    <h2>DAFTAR BARANG</h2>
    <p><strong>Tanggal Export:</strong> <%= new java.util.Date() %></p>
    
    <table>
        <tr>
            <th class="no-col">No</th>
            <th class="image-col">Gambar</th>
            <th class="nama-col">Nama Barang</th>
            <th class="stok-col">Stok</th>
            <th class="harga-col">Harga</th>
        </tr>
        <%
            Connection conn = null;
            PreparedStatement pstmt = null;
            ResultSet rs = null;
            
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                conn = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/dbweb?useSSL=false&serverTimezone=UTC", 
                    "root", 
                    ""
                );
                
                String sql = "SELECT id, nama_barang, stok, harga, gambar FROM barang ORDER BY id ASC";
                pstmt = conn.prepareStatement(sql);
                rs = pstmt.executeQuery();
                
                int no = 1;
                int totalBarang = 0;
                long totalNilai = 0;
                
                while (rs.next()) {
                    String namaBarang = rs.getString("nama_barang");
                    int stok = rs.getInt("stok");
                    int harga = rs.getInt("harga");
                    String gambar = rs.getString("gambar");
                    
                    totalBarang++;
                    totalNilai += (stok * harga);
        %>
        <tr>
            <td class="no-col"><%= no++ %></td>
            <td class="image-col">
                <%
                    if (gambar != null && !gambar.trim().isEmpty()) {
                        // Kemungkinan path gambar berdasarkan struktur umum JSP
                        String imagePath = "";
                        
                        // Jika gambar sudah berupa URL lengkap
                        if (gambar.startsWith("http://") || gambar.startsWith("https://")) {
                            imagePath = gambar;
                        }
                        // Jika gambar disimpan di folder uploads/
                        else if (gambar.startsWith("uploads/")) {
                            imagePath = request.getContextPath() + "/" + gambar;
                        }
                        // Jika gambar disimpan di folder images/
                        else if (gambar.startsWith("images/")) {
                            imagePath = request.getContextPath() + "/" + gambar;
                        }
                        // Jika hanya nama file, asumsi di folder uploads/
                        else if (!gambar.contains("/")) {
                            imagePath = request.getContextPath() + "/uploads/" + gambar;
                        }
                        // Path lainnya
                        else {
                            imagePath = request.getContextPath() + "/" + gambar;
                        }
                %>
                    <img src="<%= imagePath %>" alt="<%= namaBarang %>" class="item-image" 
                         onerror="this.style.display='none'; this.nextSibling.style.display='block';">
                    <div class="no-image" style="display:none;">Gambar tidak tersedia</div>
                <%
                    } else {
                %>
                    <div class="no-image">Tidak ada gambar</div>
                <%
                    }
                %>
            </td>
            <td class="nama-col">
                <%= namaBarang != null ? namaBarang : "-" %>
            </td>
            <td class="stok-col">
                <span class="<%= stok <= 5 ? "stock-low" : "stock-normal" %>">
                    <%= stok %> pcs
                </span>
            </td>
            <td class="harga-col">
                <span class="price">Rp <%= String.format("%,d", harga) %></span>
            </td>
        </tr>
        <%
                }
        %>
        <tr style="background-color: #e9ecef; font-weight: bold;">
            <td colspan="3" style="text-align: right; padding-right: 20px;">
                <strong>TOTAL (<%= totalBarang %> item):</strong>
            </td>
            <td class="stok-col">-</td>
            <td class="harga-col">
                <span class="price">Rp <%= String.format("%,d", totalNilai) %></span>
            </td>
        </tr>
        <%
            } catch (SQLException e) {
        %>
        <tr>
            <td colspan="5" style="text-align: center; color: red;">
                <strong>Error Database:</strong> <%= e.getMessage() %>
            </td>
        </tr>
        <%
            } catch (ClassNotFoundException e) {
        %>
        <tr>
            <td colspan="5" style="text-align: center; color: red;">
                <strong>Error:</strong> MySQL JDBC Driver tidak ditemukan
            </td>
        </tr>
        <%
            } catch (Exception e) {
        %>
        <tr>
            <td colspan="5" style="text-align: center; color: red;">
                <strong>Error:</strong> <%= e.getMessage() %>
            </td>
        </tr>
        <%
            } finally {
                // Tutup koneksi dengan benar
                if (rs != null) {
                    try { rs.close(); } catch (SQLException ignore) {}
                }
                if (pstmt != null) {
                    try { pstmt.close(); } catch (SQLException ignore) {}
                }
                if (conn != null) {
                    try { conn.close(); } catch (SQLException ignore) {}
                }
            }
        %>
    </table>
    
    <div style="margin-top: 20px; font-size: 12px; color: #666;">
        <p><strong>Keterangan:</strong></p>
        <ul>
            <li>Stok berwarna merah: Stok rendah (≤ 5 pcs)</li>
            <li>Stok berwarna hijau: Stok normal (> 5 pcs)</li>
            <li>Total nilai dihitung berdasarkan: Stok × Harga</li>
        </ul>
    </div>
    
    <div style="margin-top: 30px; text-align: right;">
        <p>Diekspor oleh: <strong><%= email %></strong></p>
        <p>Tanggal: <%= new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm:ss").format(new java.util.Date()) %></p>
    </div>
</body>
</html>