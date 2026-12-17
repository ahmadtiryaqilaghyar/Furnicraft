<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%
    String email = (String) session.getAttribute("email");
    if (email == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    try {
        int id_barang = Integer.parseInt(request.getParameter("id_barang"));
        int jumlah = Integer.parseInt(request.getParameter("jumlah"));

        String url  = System.getenv("DB_URL");
        String user = System.getenv("DB_USER");
        String pass = System.getenv("DB_PASS");
        if (url == null)  url  = "jdbc:mysql://localhost:3306/dbweb";
        if (user == null) user = "root";
        if (pass == null) pass = "";

        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection(url, user, pass);

        PreparedStatement ps = conn.prepareStatement("SELECT jumlah FROM keranjang WHERE email = ? AND id_barang = ?");
        ps.setString(1, email);
        ps.setInt(2, id_barang);
        ResultSet rs = ps.executeQuery();

        if (rs.next()) {
            PreparedStatement update = conn.prepareStatement("UPDATE keranjang SET jumlah = ? WHERE email = ? AND id_barang = ?");
            update.setInt(1, rs.getInt("jumlah") + jumlah);
            update.setString(2, email);
            update.setInt(3, id_barang);
            update.executeUpdate();
            update.close();
        } else {
            PreparedStatement insert = conn.prepareStatement("INSERT INTO keranjang (email, id_barang, jumlah) VALUES (?, ?, ?)");
            insert.setString(1, email);
            insert.setInt(2, id_barang);
            insert.setInt(3, jumlah);
            insert.executeUpdate();
            insert.close();
        }

        rs.close();
        ps.close();
        conn.close();

        response.sendRedirect("keranjang.jsp");

    } catch (Exception e) {
        out.println("<p>Error: " + e.getMessage() + "</p>");
    }
%>