# Tomcat 10.1 + JDK 21 (kode JSP Anda tidak memakai javax.*, jadi aman di Tomcat 10.1)
FROM tomcat:10.1-jdk21

# Hapus aplikasi bawaan Tomcat
RUN rm -rf /usr/local/tomcat/webapps/*

# Salin isi folder "web" (JSP, css, images, js, WEB-INF) sebagai aplikasi utama (ROOT)
# Alamat jadi: https://nama-service.onrender.com/login.jsp (tanpa /WebApplication1)
COPY web/ /usr/local/tomcat/webapps/ROOT/
ADD https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/8.4.0/mysql-connector-j-8.4.0.jar /usr/local/tomcat/webapps/ROOT/WEB-INF/lib/

# Tomcat berjalan di port 8080 -> isi environment variable PORT=8080 di Render
EXPOSE 8080

CMD ["catalina.sh", "run"]
