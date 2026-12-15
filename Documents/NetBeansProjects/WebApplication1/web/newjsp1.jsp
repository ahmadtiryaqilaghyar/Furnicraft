<%-- 
    Document   : newjsp1
    Created on : 26 Mar 2025, 13.57.55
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
    <center>
        <h1>Using POST Method to Road Form Data</h1>
        
        <ul>
            <li><p><b> First Name:</b>
                <%= request.getParameter("first_name")%>
            </p></li>
            <li><p><b> Last Name:</b>
                <%= request.getParameter("last_name")%>
            </p></li>
        </ul>
    </body>
</html>
