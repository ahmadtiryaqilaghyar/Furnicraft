<%-- 
    Document   : expression
    Created on : 19 Mar 2025, 13.34.52
    Author     : Lenovo
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>JSP Page</title>
    </head>
    <body>
        Ekspresi:
        <p>
            Tanggal hari ini adalah: <%= (new java.util.Date()).toLocaleString()%>
            <%!
            String nama;
            String makanan;
            int harga = 15000;
            %>
            </p>
            
        <h3>Berikut penggunaan Operator Aritmatika:</h3>
    <%
        int nilai1 = 10;
        int nilai2 = 2;
    %>
    <p>Diketahui Nilai 1 = <%= nilai1 %></p>
    <p>Diketahui Nilai 2 = <%= nilai2 %></p>

    <h3>Maka Hasil Perhitungan Berikut adalah</h3>
    <p><%= nilai1 %> + <%= nilai2 %> = <%= nilai1 + nilai2 %></p>
    <p><%= nilai1 %> - <%= nilai2 %> = <%= nilai1 - nilai2 %></p>
    <p><%= nilai1 %> * <%= nilai2 %> = <%= nilai1 * nilai2 %></p>
    <p><%= nilai1 %> / <%= nilai2 %> = <%= (double) nilai1 / nilai2 %></p>
    <p><%= nilai1 %> % <%= nilai2 %> = <%= nilai1 % nilai2 %></p>
        
    <h3>Masukkan Nama Anda:</h3>
    <form method="post">
        Nama: <input type="text" name="nama" required><br><br>
        
        <!-- Tombol Submit dipindah ke bawah -->
        <button type="submit">Submit</button>
    </form>

    <h3></h3>
    <%
        String nama = request.getParameter("nama");
        if (nama != null && !nama.trim().isEmpty()) {
    %>
        <p>Nama saya <%= nama %></p>
    <%
        }
    %>
   

    
    </body>
</html>
