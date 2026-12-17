<%@ page import="java.sql.*" %>
<%@ page session="true" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%!
    // Escape HTML supaya pesan error aman ditampilkan
    static String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
%>

<%
    String pesanError = null;

    // LOGIN BIASA
    if (request.getParameter("login") != null) {
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            String url  = System.getenv("DB_URL");
String user = System.getenv("DB_USER");
String pass = System.getenv("DB_PASS");
if (url == null)  url  = "jdbc:mysql://localhost:3306/dbweb";
if (user == null) user = "root";
if (pass == null) pass = "";

Connection conn = DriverManager.getConnection(url, user, pass);
            PreparedStatement pst = conn.prepareStatement("SELECT * FROM users WHERE email = ? AND password = ?");
            pst.setString(1, email);
            pst.setString(2, password);
            ResultSet rs = pst.executeQuery();

            if (rs.next()) {
                String role = rs.getString("role");
                session.setAttribute("email", email);
                session.setAttribute("role", role);

                if ("admin".equals(role)) {
                    response.sendRedirect("admin.jsp");
                } else {
                    response.sendRedirect("user.jsp");
                }
                return;
            } else {
                pesanError = "Login gagal. Periksa kembali email dan password Anda.";
            }
            conn.close();
        } catch (Exception e) {
            pesanError = "Error: " + e.getMessage();
        }
    }

    // LOGIN GOOGLE
    String gEmail = request.getParameter("email");
    String gName = request.getParameter("name");

    if (request.getParameter("login") == null && gEmail != null && gName != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            String url  = System.getenv("DB_URL");
String user = System.getenv("DB_USER");
String pass = System.getenv("DB_PASS");
if (url == null)  url  = "jdbc:mysql://localhost:3306/dbweb";
if (user == null) user = "root";
if (pass == null) pass = "";

Connection conn = DriverManager.getConnection(url, user, pass);

            PreparedStatement checkStmt = conn.prepareStatement("SELECT * FROM users WHERE email = ?");
            checkStmt.setString(1, gEmail);
            ResultSet rs = checkStmt.executeQuery();

            if (!rs.next()) {
                PreparedStatement insertStmt = conn.prepareStatement("INSERT INTO users (email, nama, password, role) VALUES (?, ?, ?, ?)");
                insertStmt.setString(1, gEmail);
                insertStmt.setString(2, gName);
                insertStmt.setString(3, "");
                insertStmt.setString(4, "user");
                insertStmt.executeUpdate();
            }
            conn.close();

            session.setAttribute("email", gEmail);
            session.setAttribute("role", "user");
            response.sendRedirect("user.jsp");
            return;

        } catch (Exception e) {
            pesanError = "Login Google error: " + e.getMessage();
        }
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Login</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">

    <!-- Firebase SDK -->
    <script src="https://www.gstatic.com/firebasejs/9.22.2/firebase-app-compat.js"></script>
    <script src="https://www.gstatic.com/firebasejs/9.22.2/firebase-auth-compat.js"></script>

    <script>
        const firebaseConfig = {
            apiKey: "AIzaSyBxOncSkn6tyA5ot3QBfFb-40R2-wIIopA",
            authDomain: "tbweb-515ec.firebaseapp.com",
            projectId: "tbweb-515ec",
            storageBucket: "tbweb-515ec.firebasestorage.app",
            messagingSenderId: "34266644956",
            appId: "1:34266644956:web:868c47db9c6221d6988f19"
        };
        firebase.initializeApp(firebaseConfig);

        function loginWithGoogle() {
            const provider = new firebase.auth.GoogleAuthProvider();
            provider.setCustomParameters({ prompt: 'select_account' }); // munculkan pilihan akun

            firebase.auth().signInWithPopup(provider)
                .then(result => {
                    const email = result.user.email;
                    const name = result.user.displayName;
                    window.location.href = "login.jsp?email=" + encodeURIComponent(email) + "&name=" + encodeURIComponent(name);
                })
                .catch(error => {
                    alert("Login dengan Google gagal: " + error.message);
                });
        }
    </script>

    <style>
        :root {
            --ink: #111a24;
            --ink-2: #1a2633;
            --ink-3: #243445;
            --ink-text: #9fb0c2;
            --oak: #d4a05a;
            --oak-soft: rgba(212, 160, 90, .14);
            --paper: #f3f5f4;
            --card: #ffffff;
            --line: #e5e9e7;
            --text: #16212c;
            --muted: #6b7885;
            --danger: #e5484d;
            --radius: 14px;
        }
        * { box-sizing: border-box; }

        body {
            margin: 0;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 24px;
            position: relative;
            overflow: hidden;
            font-family: 'Plus Jakarta Sans', 'Segoe UI', sans-serif;
            background:
                radial-gradient(ellipse 60% 50% at 50% 42%, rgba(212, 160, 90, .16) 0%, transparent 70%),
                linear-gradient(180deg, var(--ink-2) 0%, var(--ink) 100%);
            color: var(--text);
        }

        /* ===== Latar belakang furniture ===== */
        .bg-pattern {
            position: fixed; inset: 0;
            width: 100%; height: 100%;
            opacity: .1;
            pointer-events: none;
        }
        .pendants {
            position: absolute; top: 0; left: 0;
            width: 100%; height: auto;
            max-height: 300px;
            pointer-events: none;
        }
        .scene {
            position: absolute;
            left: 50%; bottom: 0;
            transform: translateX(-50%);
            width: 100%;
            max-width: 1500px;
            min-width: 900px;
            opacity: .75;
            pointer-events: none;
        }
        .scene svg { width: 100%; height: auto; display: block; }

        /* ===== Form ===== */
        .form-side {
            position: relative;
            z-index: 1;
            width: 100%;
            display: flex;
            justify-content: center;
        }
        .login-card {
            width: 100%;
            max-width: 400px;
            background: var(--card);
            border: 1px solid var(--line);
            border-radius: var(--radius);
            padding: 32px 30px 28px;
            box-shadow: 0 24px 60px rgba(0, 0, 0, .35);
        }
        .card-brand { display: flex; align-items: center; gap: 12px; margin-bottom: 22px; }
        .card-brand .brand-mark {
            width: 40px; height: 40px; border-radius: 11px;
            background: var(--oak); color: var(--ink);
            display: flex; align-items: center; justify-content: center;
            font-weight: 700; font-size: 19px;
        }
        .card-brand .brand-name { color: var(--text); font-weight: 700; font-size: 17px; line-height: 1.2; }
        .card-brand .brand-name small { display: block; font-weight: 400; font-size: 12px; color: var(--muted); }
        .login-card h1 { margin: 0 0 4px; font-size: 24px; font-weight: 700; letter-spacing: -.01em; }
        .login-card .sub { margin: 0 0 22px; font-size: 14px; color: var(--muted); }

        .alert {
            padding: 11px 14px; margin-bottom: 16px;
            border-radius: 10px; font-size: 13px; font-weight: 500;
            background: #fdecec; color: #b3282d; border: 1px solid #f3b9bb;
        }

        .field { margin-bottom: 14px; }
        .field label { display: block; margin-bottom: 6px; font-size: 12px; font-weight: 600; color: var(--muted); }
        .input-wrap { position: relative; }
        .field input {
            width: 100%;
            padding: 12px 14px;
            border: 1px solid var(--line);
            border-radius: 10px;
            background: var(--card);
            color: var(--text);
            font-family: inherit; font-size: 14px;
            transition: border-color .15s, box-shadow .15s;
        }
        .field input::placeholder { color: #a3adb7; }
        .field input:focus { outline: none; border-color: var(--oak); box-shadow: 0 0 0 3px var(--oak-soft); }
        .input-wrap input { padding-right: 46px; }
        .toggle-pass {
            position: absolute; top: 50%; right: 6px; transform: translateY(-50%);
            width: 34px; height: 34px; border-radius: 8px;
            border: none; background: transparent; color: var(--muted);
            display: flex; align-items: center; justify-content: center; cursor: pointer;
            transition: background .15s, color .15s;
        }
        .toggle-pass:hover { background: var(--paper); color: var(--text); }
        .ic { width: 18px; height: 18px; fill: none; stroke: currentColor; stroke-width: 1.8; stroke-linecap: round; stroke-linejoin: round; }

        .btn {
            display: flex; align-items: center; justify-content: center; gap: 10px;
            width: 100%;
            padding: 12px 14px;
            border-radius: 10px;
            font-family: inherit; font-size: 14px; font-weight: 600;
            cursor: pointer; text-decoration: none;
            transition: background .15s, border-color .15s;
        }
        .btn.primary { margin-top: 6px; border: 1px solid var(--oak); background: var(--oak); color: var(--ink); }
        .btn.primary:hover { background: #c8944e; border-color: #c8944e; }
        .btn.google { border: 1px solid var(--line); background: var(--card); color: var(--text); font-weight: 500; }
        .btn.google:hover { background: var(--paper); border-color: #cfd6d3; }
        .btn svg { width: 18px; height: 18px; flex-shrink: 0; }

        .divider { display: flex; align-items: center; gap: 12px; margin: 18px 0; font-size: 12px; color: var(--muted); }
        .divider::before, .divider::after { content: ''; flex: 1; height: 1px; background: var(--line); }

        .register { margin: 20px 0 0; text-align: center; font-size: 13px; color: var(--muted); }
        .register a { color: #a8742c; font-weight: 600; text-decoration: none; }
        .register a:hover { text-decoration: underline; }

        .btn:focus-visible, .toggle-pass:focus-visible, .register a:focus-visible {
            outline: 2px solid var(--oak); outline-offset: 2px;
        }

        @media (max-height: 700px) {
            .scene { display: none; }
        }
        @media (max-width: 480px) {
            body { padding: 16px; }
            .login-card { padding: 26px 22px 22px; }
        }
        @media (prefers-reduced-motion: reduce) {
            .field input, .btn, .toggle-pass { transition: none; }
        }
    </style>
</head>
<body>

<!-- Pola ikon furniture memenuhi seluruh halaman -->
<svg class="bg-pattern" aria-hidden="true" xmlns="http://www.w3.org/2000/svg">
    <defs>
        <pattern id="furnPattern" width="400" height="340" patternUnits="userSpaceOnUse">
            <g fill="none" stroke="#d4a05a" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <!-- kursi -->
                <g transform="translate(24 26) rotate(-8)"><path d="M8 0V30M8 30H38M8 30V56M38 30V56M8 6H22M8 16H22"/></g>
                <!-- lampu meja -->
                <g transform="translate(150 20) rotate(6)"><path d="M10 0H34L40 22H4ZM22 22V50M12 52H32"/></g>
                <!-- bingkai foto -->
                <g transform="translate(262 28) rotate(-4)"><rect width="46" height="36" rx="2"/><rect x="6" y="6" width="34" height="24"/><path d="M8 26L18 16L26 22L32 14L38 26"/></g>
                <!-- tanaman -->
                <g transform="translate(326 110) rotate(5)"><path d="M12 34L16 54H32L36 34ZM24 34C16 20 8 16 4 6C16 8 24 18 24 34ZM24 34C30 18 38 12 46 6C40 20 32 28 24 34Z"/></g>
                <!-- rak buku -->
                <g transform="translate(36 128) rotate(4)"><rect width="44" height="58"/><path d="M0 19H44M0 38H44M8 6V19M14 9V19M20 6V19M30 24V38M36 27V38M8 44V58M16 46V58"/></g>
                <!-- sofa -->
                <g transform="translate(140 146) rotate(-3)"><path d="M2 20Q2 8 14 8H50Q62 8 62 20V40H2ZM2 28H62M10 40V48M54 40V48"/></g>
                <!-- cermin bulat -->
                <g transform="translate(262 158) rotate(8)"><ellipse cx="22" cy="28" rx="20" ry="26"/><ellipse cx="22" cy="28" rx="14" ry="20"/></g>
                <!-- lemari -->
                <g transform="translate(30 244) rotate(-5)"><rect width="40" height="62"/><path d="M20 0V62M16 30V36M24 30V36"/></g>
                <!-- meja samping -->
                <g transform="translate(138 252) rotate(4)"><ellipse cx="24" cy="6" rx="24" ry="6"/><path d="M6 10L0 50M42 10L48 50"/></g>
                <!-- kursi bar -->
                <g transform="translate(250 246) rotate(-6)"><ellipse cx="18" cy="4" rx="18" ry="5"/><path d="M18 9V44M6 52L18 44L30 52"/></g>
                <!-- lampu gantung kecil -->
                <g transform="translate(336 262) rotate(3)"><path d="M24 0V16M10 16H38L44 34H4Z"/></g>
            </g>
        </pattern>
    </defs>
    <rect width="100%" height="100%" fill="url(#furnPattern)"/>
</svg>

<!-- Lampu gantung di bagian atas -->
<svg class="pendants" aria-hidden="true" viewBox="0 0 1200 190" preserveAspectRatio="xMidYMin slice" xmlns="http://www.w3.org/2000/svg" fill="none" stroke-linecap="round" stroke-linejoin="round">
    <g stroke="#d4a05a" stroke-width="2.5">
        <line x1="220" y1="0" x2="220" y2="64"/>
        <path d="M186 106Q186 66 220 66Q254 66 254 106Z" fill="rgba(212,160,90,.2)"/>
        <circle cx="220" cy="114" r="5" fill="#d4a05a"/>
        <circle cx="220" cy="114" r="26" fill="rgba(212,160,90,.1)" stroke="none"/>

        <line x1="600" y1="0" x2="600" y2="92"/>
        <path d="M560 138Q560 94 600 94Q640 94 640 138Z" fill="rgba(212,160,90,.2)"/>
        <circle cx="600" cy="146" r="5" fill="#d4a05a"/>
        <circle cx="600" cy="146" r="30" fill="rgba(212,160,90,.1)" stroke="none"/>

        <line x1="980" y1="0" x2="980" y2="54"/>
        <path d="M948 94Q948 56 980 56Q1012 56 1012 94Z" fill="rgba(212,160,90,.2)"/>
        <circle cx="980" cy="102" r="5" fill="#d4a05a"/>
        <circle cx="980" cy="102" r="24" fill="rgba(212,160,90,.1)" stroke="none"/>
    </g>
</svg>

<div class="scene" aria-hidden="true">
    <svg viewBox="0 0 1200 320" xmlns="http://www.w3.org/2000/svg" fill="none" stroke-linecap="round" stroke-linejoin="round">
        <!-- lantai kayu -->
        <rect x="0" y="300" width="1200" height="20" fill="#16222f"/>
        <line x1="0" y1="300" x2="1200" y2="300" stroke="#243445" stroke-width="2"/>
        <path d="M120 300V320M300 300V320M480 300V320M660 300V320M840 300V320M1020 300V320" stroke="#1d2b3a" stroke-width="2"/>

        <g stroke="#d4a05a" stroke-width="3">
            <!-- rak buku besar -->
            <rect x="40" y="70" width="130" height="230" fill="#1a2633"/>
            <path d="M40 128H170M40 186H170M40 244H170" stroke-width="2.5"/>
            <rect x="50" y="90" width="12" height="38" fill="#243445" stroke-width="2"/>
            <rect x="66" y="98" width="10" height="30" fill="rgba(212,160,90,.25)" stroke-width="2"/>
            <rect x="80" y="88" width="14" height="40" fill="#243445" stroke-width="2"/>
            <rect x="98" y="100" width="10" height="28" fill="rgba(212,160,90,.25)" stroke-width="2"/>
            <rect x="118" y="94" width="34" height="34" fill="#243445" stroke-width="2"/>
            <rect x="52" y="150" width="28" height="36" fill="rgba(212,160,90,.25)" stroke-width="2"/>
            <rect x="86" y="144" width="12" height="42" fill="#243445" stroke-width="2"/>
            <rect x="104" y="156" width="12" height="30" fill="rgba(212,160,90,.25)" stroke-width="2"/>
            <rect x="128" y="150" width="30" height="36" fill="#243445" stroke-width="2"/>
            <path d="M62 214H86L84 244H64Z" fill="#243445" stroke-width="2"/>
            <path d="M74 214C68 198 58 194 54 186C66 188 74 198 74 214ZM74 214C78 198 88 192 96 186C92 198 84 208 74 214Z" fill="rgba(212,160,90,.25)" stroke-width="2"/>
            <rect x="46" y="250" width="58" height="46" fill="#243445" stroke-width="2"/>
            <rect x="108" y="250" width="58" height="46" fill="#243445" stroke-width="2"/>

            <!-- lampu lantai -->
            <ellipse cx="236" cy="300" rx="24" ry="5" fill="#243445" stroke="none"/>
            <line x1="236" y1="298" x2="236" y2="140"/>
            <path d="M212 140L260 140L248 100L224 100Z" fill="rgba(212,160,90,.18)"/>

            <!-- bingkai di dinding -->
            <rect x="340" y="26" width="60" height="78" fill="rgba(212,160,90,.06)" stroke-width="2.5"/>
            <path d="M348 92L362 72L372 84L380 66L392 92" stroke-width="2"/>
            <rect x="416" y="46" width="84" height="58" fill="rgba(212,160,90,.06)" stroke-width="2.5"/>
            <circle cx="438" cy="66" r="7" stroke-width="2"/>
            <path d="M424 98L450 80L466 90L480 72L494 98" stroke-width="2"/>

            <!-- kursi santai -->
            <g transform="translate(210 0)">
                <rect x="140" y="128" width="140" height="112" rx="26" fill="#243445"/>
                <rect x="106" y="168" width="36" height="96" rx="17" fill="#1a2633"/>
                <rect x="278" y="168" width="36" height="96" rx="17" fill="#1a2633"/>
                <rect x="128" y="214" width="164" height="46" rx="14" fill="#2c4056"/>
                <line x1="210" y1="146" x2="210" y2="206" stroke-width="2" opacity=".5"/>
                <line x1="134" y1="262" x2="122" y2="300"/>
                <line x1="286" y1="262" x2="298" y2="300"/>
            </g>

            <!-- sofa besar -->
            <rect x="580" y="136" width="240" height="94" rx="26" fill="#243445"/>
            <rect x="554" y="176" width="42" height="94" rx="18" fill="#1a2633"/>
            <rect x="804" y="176" width="42" height="94" rx="18" fill="#1a2633"/>
            <rect x="584" y="214" width="232" height="52" rx="14" fill="#2c4056"/>
            <path d="M662 222V258M738 222V258" stroke-width="2" opacity=".5"/>
            <rect x="604" y="176" width="44" height="44" rx="12" fill="rgba(212,160,90,.22)" stroke-width="2.5"/>
            <rect x="752" y="180" width="44" height="40" rx="12" fill="rgba(212,160,90,.12)" stroke-width="2.5"/>
            <line x1="580" y1="268" x2="572" y2="300"/>
            <line x1="820" y1="268" x2="828" y2="300"/>

            <!-- meja samping + tanaman -->
            <ellipse cx="900" cy="236" rx="34" ry="7" fill="#243445"/>
            <line x1="880" y1="240" x2="872" y2="300"/>
            <line x1="920" y1="240" x2="928" y2="300"/>
            <path d="M888 230L892 200H908L912 230Z" fill="#1a2633"/>
            <path d="M900 200C894 180 882 172 876 160C892 162 900 176 900 200Z" fill="rgba(212,160,90,.25)" stroke-width="2.5"/>
            <path d="M900 200C904 176 916 166 928 158C922 176 912 186 900 200Z" fill="rgba(212,160,90,.25)" stroke-width="2.5"/>

            <!-- lemari -->
            <rect x="976" y="70" width="124" height="230" fill="#1a2633"/>
            <rect x="970" y="60" width="136" height="12" rx="4" fill="#243445"/>
            <line x1="1038" y1="72" x2="1038" y2="300" stroke-width="2.5"/>
            <rect x="1028" y="170" width="5" height="36" fill="#d4a05a" stroke="none"/>
            <rect x="1043" y="170" width="5" height="36" fill="#d4a05a" stroke="none"/>
            <rect x="990" y="90" width="38" height="190" stroke-width="2" opacity=".4"/>
            <rect x="1048" y="90" width="38" height="190" stroke-width="2" opacity=".4"/>

            <!-- cermin berdiri -->
            <ellipse cx="1148" cy="150" rx="32" ry="74" fill="#243445"/>
            <ellipse cx="1148" cy="150" rx="22" ry="62" fill="#1a2633" stroke-width="2"/>
            <path d="M1138 110L1156 90" stroke-width="3" opacity=".5"/>
            <path d="M1148 222L1132 300M1148 222L1164 300"/>
        </g>
    </svg>
</div>

<main class="form-side">
    <div class="login-card">
        <div class="card-brand">
            <div class="brand-mark">A</div>
            <div class="brand-name">FurniCraft<small>Furniture &amp; Interior</small></div>
        </div>

        <h1>Masuk</h1>
        <p class="sub">Gunakan akun Anda untuk melanjutkan.</p>

        <% if (pesanError != null) { %>
        <div class="alert" role="alert"><%= esc(pesanError) %></div>
        <% } %>

        <form method="post">
            <div class="field">
                <label for="email">Email</label>
                <input type="email" id="email" name="email" placeholder="nama@email.com" autocomplete="email" required>
            </div>
            <div class="field">
                <label for="password">Password</label>
                <div class="input-wrap">
                    <input type="password" id="password" name="password" placeholder="Masukkan password" autocomplete="current-password" required>
                    <button type="button" class="toggle-pass" id="togglePass" aria-label="Tampilkan password">
                        <svg class="ic" viewBox="0 0 24 24"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></svg>
                    </button>
                </div>
            </div>
            <button type="submit" name="login" class="btn primary">Masuk</button>
        </form>

        <div class="divider">atau</div>

        <button type="button" class="btn google" onclick="loginWithGoogle()">
            <svg viewBox="0 0 24 24" aria-hidden="true">
                <path fill="#4285F4" d="M22.5 12.27c0-.79-.07-1.54-.2-2.27H12v4.3h5.9a5.05 5.05 0 0 1-2.19 3.31v2.75h3.54c2.07-1.91 3.25-4.72 3.25-8.09z"/>
                <path fill="#34A853" d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.54-2.75c-.98.66-2.24 1.05-3.74 1.05-2.88 0-5.31-1.94-6.18-4.55H2.15v2.84A11 11 0 0 0 12 23z"/>
                <path fill="#FBBC05" d="M5.82 14.09a6.6 6.6 0 0 1 0-4.18V7.07H2.15a11 11 0 0 0 0 9.86l3.67-2.84z"/>
                <path fill="#EA4335" d="M12 5.36c1.62 0 3.07.56 4.21 1.65l3.15-3.15C17.45 2.09 14.97 1 12 1A11 11 0 0 0 2.15 7.07l3.67 2.84C6.69 7.3 9.12 5.36 12 5.36z"/>
            </svg>
            Masuk dengan Google
        </button>

        <p class="register">Belum punya akun? <a href="register.jsp">Daftar di sini</a></p>
    </div>
</main>

<script>
    // Tampilkan / sembunyikan password
    (function () {
        var input = document.getElementById('password');
        var btn = document.getElementById('togglePass');
        btn.addEventListener('click', function () {
            var tampil = input.type === 'password';
            input.type = tampil ? 'text' : 'password';
            btn.setAttribute('aria-label', tampil ? 'Sembunyikan password' : 'Tampilkan password');
        });
    })();
</script>

</body>
</html>
