<%@ page import="java.io.*, jakarta.servlet.*, jakarta.servlet.http.*, jakarta.servlet.annotation.*, java.sql.*, java.nio.file.*, java.util.UUID" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<%
if ("POST".equalsIgnoreCase(request.getMethod())) {
    String nama = request.getParameter("nama_barang");
    String hargaStr = request.getParameter("harga");
    String stokStr = request.getParameter("stok");
    
    if (nama != null && hargaStr != null && stokStr != null &&
        !nama.trim().isEmpty() && !hargaStr.isEmpty() && !stokStr.isEmpty()) {
        
        try {
            int harga = Integer.parseInt(hargaStr);
            int stok = Integer.parseInt(stokStr);
            
            // Handle file upload
            Part filePart = request.getPart("gambar");
            String fileName = null;
            String savedFileName = null;
            
            if (filePart != null && filePart.getSize() > 0) {
                // Get original filename
                String originalFileName = filePart.getSubmittedFileName();
                if (originalFileName != null && !originalFileName.isEmpty()) {
                    // Clean filename and add UUID to prevent conflicts
                    String cleanFileName = originalFileName.replaceAll("[^a-zA-Z0-9\\.\\-]", "");
                    String fileExtension = "";
                    int lastDot = cleanFileName.lastIndexOf('.');
                    if (lastDot > 0) {
                        fileExtension = cleanFileName.substring(lastDot);
                        cleanFileName = cleanFileName.substring(0, lastDot);
                    }
                    savedFileName = cleanFileName + "_" + UUID.randomUUID().toString().substring(0, 8) + fileExtension;
                    
                    // Create upload directory path using ServletContext
                    String uploadPath = getServletContext().getRealPath("/uploads");
                    if (uploadPath == null) {
                        // Fallback if getRealPath returns null
                        uploadPath = System.getProperty("java.io.tmpdir") + File.separator + "uploads";
                    }
                    
                    File uploadDir = new File(uploadPath);
                    if (!uploadDir.exists()) {
                        uploadDir.mkdirs();
                    }
                    
                    // Create file path
                    File targetFile = new File(uploadDir, savedFileName);
                    
                    // Debug logging
                    System.out.println("Upload directory: " + uploadDir.getAbsolutePath());
                    System.out.println("Target file: " + targetFile.getAbsolutePath());
                    System.out.println("Directory exists: " + uploadDir.exists());
                    System.out.println("Directory writable: " + uploadDir.canWrite());
                    
                    // Save file using InputStream to avoid path issues
                    try (InputStream fileContent = filePart.getInputStream();
                         FileOutputStream fos = new FileOutputStream(targetFile)) {
                        
                        byte[] buffer = new byte[1024];
                        int bytesRead;
                        while ((bytesRead = fileContent.read(buffer)) != -1) {
                            fos.write(buffer, 0, bytesRead);
                        }
                        
                        fileName = savedFileName; // Only set if save was successful
                        System.out.println("File saved successfully: " + targetFile.getAbsolutePath());
                    }
                }
            }
            
            // Save to database
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/dbweb", "root", "")) {
                PreparedStatement pst = conn.prepareStatement(
                    "INSERT INTO barang (nama_barang, harga, stok, gambar) VALUES (?, ?, ?, ?)"
                );
                pst.setString(1, nama.trim());
                pst.setInt(2, harga);
                pst.setInt(3, stok);
                pst.setString(4, fileName); // This can be null if no file uploaded
                
                int result = pst.executeUpdate();
                if (result > 0) {
                    response.sendRedirect("masterbarang.jsp?success=1");
                    return;
                } else {
                    throw new SQLException("Failed to insert data");
                }
            }
            
        } catch (NumberFormatException e) {
            out.println("<div class='alert alert-danger'>Error: Harga dan stok harus berupa angka yang valid!</div>");
            System.err.println("Number format error: " + e.getMessage());
        } catch (SQLException e) {
            out.println("<div class='alert alert-danger'>Database Error: " + e.getMessage() + "</div>");
            System.err.println("Database error: " + e.getMessage());
            e.printStackTrace();
        } catch (IOException e) {
            out.println("<div class='alert alert-danger'>File Upload Error: " + e.getMessage() + "</div>");
            System.err.println("File upload error: " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) {
            out.println("<div class='alert alert-danger'>Unexpected Error: " + e.getMessage() + "</div>");
            System.err.println("Unexpected error: " + e.getMessage());
            e.printStackTrace();
        }
    } else {
        out.println("<div class='alert alert-warning'>Semua field harus diisi!</div>");
    }
}
%>