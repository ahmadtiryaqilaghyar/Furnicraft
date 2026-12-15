<%-- 
    Document   : main
    Created on : 26 Mar 2025, 14.23.34
    Author     : Lenovo
--%>

<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Data Mahasiswa</title>
</head>
<body>
    <h2>Data Mahasiswa yang Dimasukkan</h2>
    <p><strong>NIM:</strong> <%= request.getParameter("nim") %></p>
    <p><strong>Nama:</strong> <%= request.getParameter("nama") %></p>
    <p><strong>Jenis Kelamin:</strong> <%= request.getParameter("jenis_kelamin") %></p>
    <p><strong>Tanggal Lahir:</strong> <%= request.getParameter("tanggal") %> 
       <%= request.getParameter("bulan") %> 
       <%= request.getParameter("tahun") %>
    </p>
    <p><strong>Tempat Lahir:</strong> <%= request.getParameter("tempat_lahir") %></p>
    <p><strong>Jurusan:</strong> <%= request.getParameter("jurusan") %></p>
    <p><strong>Tahun Masuk:</strong> <%= request.getParameter("tahun_masuk") %></p>

    <a href="index.html">Kembali ke Form</a>
</body>
</html>