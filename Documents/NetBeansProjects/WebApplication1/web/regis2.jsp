<%-- 
    Document   : regis2
    Created on : 30 Apr 2025, 14.13.46
    Author     : Lenovo
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>Subscription Confirmation</title>
</head>
<body style="font-family: Arial, sans-serif; text-align: center; margin-top: 100px;">
    <h1>Thank You for Subscribing!</h1>
    <p>Here are the details you submitted:</p>
    <ul style="list-style: none;">
        <li><strong>First Name:</strong> <%= request.getParameter("firstName") %></li>
        <li><strong>Last Name:</strong> <%= request.getParameter("lastName") %></li>
        <li><strong>Email:</strong> <%= request.getParameter("email") %></li>
    </ul>
</body>
</html>
