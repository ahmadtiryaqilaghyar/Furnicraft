<%-- 
    Document   : logout
    Created on : 21 May 2025, 08.22.48
    Author     : Lenovo
--%>

<%@ page contentType="text/html;charset=UTF-8" %>
<%
    session.invalidate();
    response.sendRedirect("login.jsp");
%>

