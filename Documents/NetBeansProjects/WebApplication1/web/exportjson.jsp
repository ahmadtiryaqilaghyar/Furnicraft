<%@ page import="java.sql.*" %>
<%@ page contentType="application/json;charset=UTF-8" language="java" %>
<%
    response.setContentType("application/json;charset=UTF-8");
    response.setHeader("Content-Disposition", "attachment; filename=barang_manual.json");
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/dbweb?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true", 
            "root", 
            ""
        );
        
        String sql = "SELECT id, nama_barang, harga, stok, gambar FROM barang ORDER BY id";
        pstmt = conn.prepareStatement(sql);
        rs = pstmt.executeQuery();
        
        StringBuilder jsonOutput = new StringBuilder();
        jsonOutput.append("[\n");
        
        boolean firstEntry = true;
        while (rs.next()) {
            if (!firstEntry) {
                jsonOutput.append(",\n");
            }
            
            int id = rs.getInt("id");
            String namaBarang = rs.getString("nama_barang");
            Integer harga = rs.getObject("harga", Integer.class);
            Integer stok = rs.getObject("stok", Integer.class);
            String gambar = rs.getString("gambar");
            
            jsonOutput.append("  {\n");
            jsonOutput.append("    \"id\": ").append(id).append(",\n");
            jsonOutput.append("    \"nama_barang\": \"").append(
                escapeJsonString(namaBarang)
            ).append("\",\n");
            jsonOutput.append("    \"harga\": ").append(harga != null ? harga : "null").append(",\n");
            jsonOutput.append("    \"stok\": ").append(stok != null ? stok : "null").append(",\n");
            jsonOutput.append("    \"gambar\": \"").append(
                escapeJsonString(gambar)
            ).append("\"\n");
            jsonOutput.append("  }");
            
            firstEntry = false;
        }
        
        jsonOutput.append("\n]");
        out.print(jsonOutput.toString());
        
    } catch (SQLException e) {
        response.setStatus(500);
        out.print("{\"error\": \"Database error\", \"message\": \"" + 
                  escapeJsonString(e.getMessage()) + "\"}");
        
        // Log error untuk debugging
        System.err.println("Database error in barang export: " + e.getMessage());
        e.printStackTrace();
        
    } catch (ClassNotFoundException e) {
        response.setStatus(500);
        out.print("{\"error\": \"JDBC Driver not found\", \"message\": \"" + 
                  escapeJsonString(e.getMessage()) + "\"}");
        
    } catch (Exception e) {
        response.setStatus(500);
        out.print("{\"error\": \"An unexpected error occurred\", \"message\": \"" + 
                  escapeJsonString(e.getMessage()) + "\"}");
        
        // Log error untuk debugging
        System.err.println("Unexpected error in barang export: " + e.getMessage());
        e.printStackTrace();
        
    } finally {
        // Properly close resources dalam urutan terbalik
        if (rs != null) {
            try { 
                rs.close(); 
            } catch (SQLException e) { 
                System.err.println("Error closing ResultSet: " + e.getMessage());
            }
        }
        if (pstmt != null) {
            try { 
                pstmt.close(); 
            } catch (SQLException e) { 
                System.err.println("Error closing PreparedStatement: " + e.getMessage());
            }
        }
        if (conn != null) {
            try { 
                conn.close(); 
            } catch (SQLException e) { 
                System.err.println("Error closing Connection: " + e.getMessage());
            }
        }
    }
%>

<%!
    /**
     * Escape string untuk JSON format yang aman
     */
    private String escapeJsonString(String text) {
        if (text == null) {
            return "";
        }
        
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < text.length(); i++) {
            char c = text.charAt(i);
            switch (c) {
                case '"':
                    sb.append("\\\"");
                    break;
                case '\\':
                    sb.append("\\\\");
                    break;
                case '\b':
                    sb.append("\\b");
                    break;
                case '\f':
                    sb.append("\\f");
                    break;
                case '\n':
                    sb.append("\\n");
                    break;
                case '\r':
                    sb.append("\\r");
                    break;
                case '\t':
                    sb.append("\\t");
                    break;
                case '/':
                    sb.append("\\/");
                    break;
                default:
                    // Handle control characters dan unicode
                    if (c < 32 || (c >= 127 && c <= 159) || 
                        (c >= 0x2000 && c <= 0x200F) || 
                        (c >= 0x2028 && c <= 0x202F)) {
                        sb.append(String.format("\\u%04x", (int) c));
                    } else {
                        sb.append(c);
                    }
                    break;
            }
        }
        return sb.toString();
    }
%>