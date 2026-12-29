<%@ page import="java.io.*, java.sql.*, java.util.UUID, jakarta.servlet.http.Part" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page session="true" %>
<%
    // Hanya admin yang boleh menambah barang
    if (!"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendRedirect("masterbarang.jsp");
        return;
    }
    request.setCharacterEncoding("UTF-8");

    String nama = request.getParameter("nama_barang");
    String hargaStr = request.getParameter("harga");
    String stokStr = request.getParameter("stok");

    if (nama == null || nama.trim().isEmpty() || hargaStr == null || hargaStr.isEmpty()
            || stokStr == null || stokStr.isEmpty()) {
        out.println("Semua field harus diisi!");
        return;
    }

    try {
        long harga = Long.parseLong(hargaStr);
        int stok = Integer.parseInt(stokStr);

        // Upload gambar
        String fileName = null;
        Part filePart = request.getPart("gambar");
        if (filePart != null && filePart.getSize() > 0) {
            String asli = new File(filePart.getSubmittedFileName()).getName()
                    .replaceAll("[^a-zA-Z0-9.\\-]", "");
            if (!asli.toLowerCase().matches(".+\\.(jpg|jpeg|png|webp|jfif)")) {
                out.println("File harus berupa gambar (jpg, jpeg, png, webp, jfif).");
                return;
            }
            fileName = UUID.randomUUID().toString().substring(0, 8) + "_" + asli;

            File uploadDir = new File(application.getRealPath("/"), "uploads");
            if (!uploadDir.exists()) uploadDir.mkdirs();

            try (InputStream in = filePart.getInputStream();
                 OutputStream os = new FileOutputStream(new File(uploadDir, fileName))) {
                in.transferTo(os);
            }
        }

        String url  = System.getenv("DB_URL");
        String user = System.getenv("DB_USER");
        String pass = System.getenv("DB_PASS");
        if (url == null)  url  = "jdbc:mysql://localhost:3306/dbweb";
        if (user == null) user = "root";
        if (pass == null) pass = "";

        Class.forName("com.mysql.cj.jdbc.Driver");
        try (Connection conn = DriverManager.getConnection(url, user, pass);
             PreparedStatement pst = conn.prepareStatement(
                 "INSERT INTO produk (nama_barang, harga_satuan, stok, gambar) VALUES (?, ?, ?, ?)")) {
            pst.setString(1, nama.trim());
            pst.setLong(2, harga);
            pst.setInt(3, stok);
            pst.setString(4, fileName);
            pst.executeUpdate();
        }
        response.sendRedirect("masterbarang.jsp?success=1");
    } catch (NumberFormatException e) {
        out.println("Harga dan stok harus berupa angka.");
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    }
%>
