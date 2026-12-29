<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page session="true" %>
<%
    String email = (String) session.getAttribute("email");
    String role = (String) session.getAttribute("role");
    if (email == null || !"user".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Hanya terima data dari form di keranjang.jsp
    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendRedirect("keranjang.jsp");
        return;
    }

    request.setCharacterEncoding("UTF-8");
    String namaPenerima = request.getParameter("nama_penerima");
    String alamat = request.getParameter("alamat");
    String metode = request.getParameter("metode_pembayaran");

    if (namaPenerima == null || namaPenerima.trim().isEmpty()
            || alamat == null || alamat.trim().isEmpty()
            || metode == null || metode.trim().isEmpty()) {
        response.sendRedirect("keranjang.jsp");
        return;
    }

    Connection conn = null;
    String pesanError = null;

    try {
        Class.forName("com.mysql.jdbc.Driver");
        conn = DriverManager.getConnection(
    System.getenv("DB_URL"), System.getenv("DB_USER"), System.getenv("DB_PASS"));
        conn.setAutoCommit(false); // semua langkah berhasil, atau batal semua

        int totalJumlah = 0;
        long total = 0;
        StringBuilder daftarBarang = new StringBuilder();
        List<Integer> idBarangList = new ArrayList<>();
        List<Integer> jumlahList = new ArrayList<>();

                // 1. Ambil isi keranjang; total dihitung ulang dari harga di tabel produk
        PreparedStatement psKeranjang = conn.prepareStatement(
            "SELECT p.id, p.nama_barang, p.harga_satuan, p.stok, k.jumlah " +
            "FROM keranjang k JOIN produk p ON k.id_barang = p.id WHERE k.email = ?");
        psKeranjang.setString(1, email);
        ResultSet rs = psKeranjang.executeQuery();

        while (rs.next()) {
            int jumlah = rs.getInt("jumlah");

            // Pastikan stok cukup (stok baru dikurangi saat pesanan diselesaikan di riwayatuser.jsp)
            if (rs.getInt("stok") < jumlah) {
                throw new Exception("Stok \"" + rs.getString("nama_barang") + "\" tidak mencukupi.");
            }

            idBarangList.add(rs.getInt("id"));
            jumlahList.add(jumlah);
            totalJumlah += jumlah;
            total += rs.getLong("harga_satuan") * jumlah;

            if (daftarBarang.length() > 0) daftarBarang.append(", ");
            daftarBarang.append(rs.getString("nama_barang"));
        }
        rs.close();
        psKeranjang.close();

        if (idBarangList.isEmpty()) {
            conn.rollback();
            conn.close();
            response.sendRedirect("keranjang.jsp");
            return;
        }

        // 2. Simpan ke tabel transaksi (status 'menunggu' agar tombol Batalkan muncul di riwayat)
        PreparedStatement ps = conn.prepareStatement(
            "INSERT INTO transaksi (email, nama_penerima, alamat, metode_pembayaran, total_harga, status, tanggal, jumlah, nama_barang) " +
            "VALUES (?, ?, ?, ?, ?, 'menunggu', NOW(), ?, ?)",
            Statement.RETURN_GENERATED_KEYS);
        ps.setString(1, email);
        ps.setString(2, namaPenerima.trim());
        ps.setString(3, alamat.trim());
        ps.setString(4, metode);
        ps.setLong(5, total);
        ps.setInt(6, totalJumlah);
        ps.setString(7, daftarBarang.toString());
        ps.executeUpdate();

        ResultSet keys = ps.getGeneratedKeys();
        if (!keys.next()) {
            throw new Exception("Gagal membuat transaksi.");
        }
        int transaksiId = keys.getInt(1);
        keys.close();
        ps.close();

        // 3. Simpan rincian barang (dipakai riwayatuser.jsp saat tombol "Selesaikan" ditekan)
        PreparedStatement psDetail = conn.prepareStatement(
            "INSERT INTO detail_transaksi (transaksi_id, produk_id, jumlah_beli) VALUES (?, ?, ?)");
        for (int i = 0; i < idBarangList.size(); i++) {
            psDetail.setInt(1, transaksiId);
            psDetail.setInt(2, idBarangList.get(i));
            psDetail.setInt(3, jumlahList.get(i));
            psDetail.addBatch();
        }
        psDetail.executeBatch();
        psDetail.close();

        // 4. Kosongkan keranjang
        PreparedStatement psDelete = conn.prepareStatement("DELETE FROM keranjang WHERE email = ?");
        psDelete.setString(1, email);
        psDelete.executeUpdate();
        psDelete.close();

        conn.commit();
        conn.close();

        // 5. Lanjut ke halaman riwayat
        response.sendRedirect("riwayatuser.jsp");
        return;

    } catch (Exception e) {
        pesanError = e.getMessage();
        try { if (conn != null) { conn.rollback(); conn.close(); } } catch (Exception ignore) {}
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>FurniCraft - Checkout Gagal</title>
    <style>
        body { margin: 0; min-height: 100vh; display: flex; align-items: center; justify-content: center;
               font-family: 'Segoe UI', Arial, sans-serif; background: #f3f5f4; color: #16212c; }
        .box { max-width: 440px; margin: 20px; padding: 32px; background: #fff; border: 1px solid #e0e5e3;
               border-radius: 14px; text-align: center; }
        h1 { margin: 0 0 10px; font-size: 20px; }
        p { margin: 0 0 22px; color: #b5432f; font-size: 14px; }
        a { display: inline-block; padding: 12px 28px; border-radius: 999px; background: #d4a05a;
            color: #111a24; font-weight: 700; text-decoration: none; }
    </style>
</head>
<body>
    <div class="box">
        <h1>Checkout gagal</h1>
        <p><%= pesanError == null ? "" : pesanError.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;") %></p>
        <a href="keranjang.jsp">Kembali ke Keranjang</a>
    </div>
</body>
</html>
