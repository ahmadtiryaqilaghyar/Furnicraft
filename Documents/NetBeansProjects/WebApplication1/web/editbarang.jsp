<%@ page import="java.sql.*" %>
<%@ page import="java.io.*" %>
<%@ page import="jakarta.servlet.http.Part" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page session="true" %>
<%
    request.setCharacterEncoding("UTF-8");

    String id = request.getParameter("id");
    String nama = request.getParameter("nama_barang");
    String harga = request.getParameter("harga");
    String stok = request.getParameter("stok");

    // Upload Gambar
    String fileName = "";
    String uploadPath = application.getRealPath("") + File.separator + "uploads";
    File uploadDir = new File(uploadPath);
    if (!uploadDir.exists()) uploadDir.mkdir();

    Part filePart = request.getPart("gambar");
    if (filePart != null && filePart.getSize() > 0) {
        fileName = new File(filePart.getSubmittedFileName()).getName();
        InputStream inputStream = filePart.getInputStream();
FileOutputStream outputStream = new FileOutputStream(new File(uploadPath, fileName));

byte[] buffer = new byte[1024];
int bytesRead;
while ((bytesRead = inputStream.read(buffer)) != -1) {
    outputStream.write(buffer, 0, bytesRead);
}
outputStream.close();
inputStream.close();

    }

    Connection conn = null;
    PreparedStatement pst = null;

    StringBuilder query = new StringBuilder("UPDATE barang SET ");
    boolean hasField = false;

    if (nama != null && !nama.isEmpty()) {
        query.append("nama_barang=?");
        hasField = true;
    }
    if (harga != null && !harga.isEmpty()) {
        if (hasField) query.append(", ");
        query.append("harga=?");
        hasField = true;
    }
    if (stok != null && !stok.isEmpty()) {
        if (hasField) query.append(", ");
        query.append("stok=?");
        hasField = true;
    }
    if (fileName != null && !fileName.isEmpty()) {
        if (hasField) query.append(", ");
        query.append("gambar=?");
        hasField = true;
    }

    if (!hasField) {
        out.println("<p style='color:red;'>Minimal isi satu field untuk update.</p>");
        return;
    }

    query.append(" WHERE id=?");

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dbweb", "root", "");
        pst = conn.prepareStatement(query.toString());

        int i = 1;
        if (nama != null && !nama.isEmpty()) pst.setString(i++, nama);
        if (harga != null && !harga.isEmpty()) pst.setInt(i++, Integer.parseInt(harga));
        if (stok != null && !stok.isEmpty()) pst.setInt(i++, Integer.parseInt(stok));
        if (fileName != null && !fileName.isEmpty()) pst.setString(i++, fileName);

        pst.setInt(i, Integer.parseInt(id));

        int result = pst.executeUpdate();
        if (result > 0) {
            response.sendRedirect("masterbarang.jsp?success=2");
        } else {
            out.println("<p style='color:red;'>Gagal mengupdate data.</p>");
        }

        conn.close();
    } catch (Exception e) {
        out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
    }
%>