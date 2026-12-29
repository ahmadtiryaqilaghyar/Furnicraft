<%@ page import="java.io.*, java.sql.*, java.util.*, jakarta.servlet.http.Part" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page session="true" %>
<%
    // Hanya admin yang boleh mengubah barang
    if (!"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendRedirect("masterbarang.jsp");
        return;
    }
    request.setCharacterEncoding("UTF-8");

    String id = request.getParameter("id");
    String nama = request.getParameter("nama_barang");
    String harga = request.getParameter("harga");
    String stok = request.getParameter("stok");

    try {
        int idProduk = Integer.parseInt(id);
        List<String> kolom = new ArrayList<String>();
        List<Object> nilai = new ArrayList<Object>();

        if (nama != null && !nama.trim().isEmpty()) {
            kolom.add("nama_barang=?");
            nilai.add(nama.trim());
        }
        if (harga != null && !harga.isEmpty()) {
            kolom.add("harga_satuan=?");
            nilai.add(Long.parseLong(harga));
        }
        if (stok != null && !stok.isEmpty()) {
            kolom.add("stok=?");
            nilai.add(Integer.parseInt(stok));
        }

        // Upload gambar (opsional)
        Part filePart = request.getPart("gambar");
        if (filePart != null && filePart.getSize() > 0) {
            String asli = new File(filePart.getSubmittedFileName()).getName()
                    .replaceAll("[^a-zA-Z0-9.\\-]", "");
            if (!asli.toLowerCase().matches(".+\\.(jpg|jpeg|png|webp|jfif)")) {
                out.println("File harus berupa gambar (jpg, jpeg, png, webp, jfif).");
                return;
            }
            String fileName = UUID.randomUUID().toString().substring(0, 8) + "_" + asli;

            File uploadDir = new File(application.getRealPath("/"), "uploads");
            if (!uploadDir.exists()) uploadDir.mkdirs();

            try (InputStream in = filePart.getInputStream();
                 OutputStream os = new FileOutputStream(new File(uploadDir, fileName))) {
                in.transferTo(os);
            }
            kolom.add("gambar=?");
            nilai.add(fileName);
        }

        if (kolom.isEmpty()) {
            out.println("Minimal isi satu field untuk update.");
            return;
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
                 "UPDATE produk SET " + String.join(", ", kolom) + " WHERE id=?")) {
            int i = 1;
            for (Object v : nilai) pst.setObject(i++, v);
            pst.setInt(i, idProduk);

            if (pst.executeUpdate() > 0) {
                response.sendRedirect("masterbarang.jsp?success=2");
            } else {
                out.println("Gagal mengupdate data.");
            }
        }
    } catch (NumberFormatException e) {
        out.println("ID, harga, dan stok harus berupa angka.");
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    }
%>
