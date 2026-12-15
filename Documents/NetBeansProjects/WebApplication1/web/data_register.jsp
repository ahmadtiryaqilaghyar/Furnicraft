<%-- 
    Document   : data_register
    Created on : 7 May 2025, 14.25.35
    Author     : Lenovo
--%>

<%@ page import="java.sql.*" %> 
<h3>Data Register</h3> 
<table border="1" cellpadding="10" cellspacing="0" width="100%"> 
    <tr style="background-color: #343a40; color:white;"> 
        <th>No</th> 
        <th>Nama</th> 
        <th>Email</th> 
    </tr> 
<% 
    Connection conn = null; 
    Statement stmt = null; 
    ResultSet rs = null; 
    int no = 1; 
 
    try { 
        Class.forName("com.mysql.cj.jdbc.Driver"); 
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3307/ogitu", "root", ""); 
        stmt = conn.createStatement(); 
        rs = stmt.executeQuery("SELECT * FROM user"); 
 
        while(rs.next()) { 
%> 
    <tr> 
        <td><%= no++ %></td> 
        <td><%= rs.getString("nama") %></td> 
        <td><%= rs.getString("email") %></td> 
    </tr> 
<% 
} 
} catch(Exception e) { 
out.println("<tr><td colspan='3'>Error: " + e.getMessage() + "</td></tr>"); 
} finally { 
if (rs != null) rs.close(); 
if (stmt != null) stmt.close(); 
if (conn != null) conn.close(); 
} 
%> 
</table>