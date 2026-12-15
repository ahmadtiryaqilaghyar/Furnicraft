<%-- 
    Document   : home
    Created on : 23 Apr 2025, 14.15.14
    Author     : Lenovo
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <title>Beranda | Aplikasi JSP</title>
    <!-- Panggil Bootstrap lokal -->
    <link href="css/bootstrap.min.css" rel="stylesheet">
    <style>
        .header-hero {
            background: url('https://torch.id/cdn/shop/articles/Artikel_157_-_Preview.webp?v=1710759080') no-repeat center center;
            background-size: cover;
            color: white;
            height: 400px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            text-align: center;
        }
        .header-hero h1 {
            font-size: 3em;
            margin-bottom: 0.5em;
            font-weight: bold;
        }
        .header-hero p {
            font-size: 1.5em;
        }
    </style>
</head>
<body>
    <!-- Navbar -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-info">
        <div class="container-fluid">
            <a class="navbar-brand" href="#">SALTY</a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" 
                    data-bs-target="#navbarNav" aria-controls="navbarNav" aria-expanded="false" 
                    aria-label="Toggle navigation">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav ms-auto">
                    <li class="nav-item"><a class="nav-link active" href="#">Beranda</a></li>
                    <li class="nav-item"><a class="nav-link" href="#">Tentang</a></li>
                    <li class="nav-item"><a class="nav-link" href="#">Kontak</a></li>
                    <li class="nav-item"><a class="nav-link" href="T1.html">Registrasi</a></li>
                </ul>
            </div>
        </div>
    </nav>
    <!-- Header Hero Section -->
    <div class="header-hero">
        <h1>Selamat Datang di SALTY</h1>
        <p>Explore kami dan temukan apa yang kami tawarkan untuk Anda!</p>
        <a href="T1.html" class="btn btn-success btn-lg">Login</a>
    </div>
    <!-- Footer -->
    <footer class="bg-dark text-white text-center py-4 mt-5">
        <p class="mb-0">© 2025 Aplikasi JSP - Semua Hak Dilindungi</p>
    </footer>
    <!-- Panggil Bootstrap JS lokal -->
    <script src="js/bootstrap.bundle.min.js"></script>
</body>
</html>