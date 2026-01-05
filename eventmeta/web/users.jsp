<%-- 
    Document   : users.jsp
    Created on : Dec 18, 2025, 1:51:18 AM
    Author     : Dell
--%>

<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Users List</title>
    <style>
        table {
            border-collapse: collapse;
            width: 100%;
            margin: 20px 0;
        }
        th, td {
            border: 1px solid #ddd;
            padding: 12px;
            text-align: left;
        }
        th {
            background-color: #667eea;
            color: white;
        }
        tr:nth-child(even) {
            background-color: #f2f2f2;
        }
        .profile-link {
            background: #667eea;
            color: white;
            padding: 8px 15px;
            text-decoration: none;
            border-radius: 5px;
            display: inline-block;
        }
    </style>
</head>
<body>
    <h1>Users List</h1>
    <table>
        <tr>
            <th>ID</th>
            <th>Name</th>
            <th>Email</th>
            <th>Phone</th>
            <th>Actions</th>
        </tr>
        <%
            Connection conn = null;
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                conn = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/eventmeta_pro", 
                    "root", 
                    "root"
                );
                
                Statement stmt = conn.createStatement();
                ResultSet rs = stmt.executeQuery("SELECT * FROM users ORDER BY id");
                
                while (rs.next()) {
        %>
        <tr>
            <td><%= rs.getInt("id") %></td>
            <td><%= rs.getString("name") %></td>
            <td><%= rs.getString("email") %></td>
            <td><%= rs.getString("phone") != null ? rs.getString("phone") : "N/A" %></td>
            <td>
                <a href="frofile.jsp?id=<%= rs.getInt("id") %>" class="profile-link">
                    View Profile
                </a>
            </td>
        </tr>
        <%
                }
                rs.close();
                stmt.close();
            } catch (Exception e) {
                e.printStackTrace();
            } finally {
                if (conn != null) conn.close();
            }
        %>
    </table>
</body>
</html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.text.SimpleDateFormat, java.util.Date" %>
<%
    // Simple session handling
    String userId = (String) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    
    if (userId == null) {
        userId = "1";
        userName = "Guest User";
        session.setAttribute("userId", userId);
        session.setAttribute("userName", userName);
    }
    
    // Date formatting variables - MOVED TO TOP LEVEL
    SimpleDateFormat displayFormat = new SimpleDateFormat("dd MMM yyyy");
    SimpleDateFormat inputFormat = new SimpleDateFormat("yyyy-MM-dd");
    Date today = new Date();
    
    // Database connection
    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;
    
    // List to store events
    java.util.List<java.util.Map<String, Object>> eventsList = new java.util.ArrayList<>();
    
    try {
        // Load MySQL driver
        Class.forName("com.mysql.cj.jdbc.Driver");
        
        // Connect to database
        conn = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/eventmeta_pro", "root", "root");
        
        // Create SQL query
        String sql = "SELECT * FROM events ORDER BY event_date DESC";
        stmt = conn.createStatement();
        rs = stmt.executeQuery(sql);
        
        // Process results
        while(rs.next()) {
            java.util.Map<String, Object> event = new java.util.HashMap<>();
            event.put("id", rs.getInt("id"));
            event.put("event_name", rs.getString("event_name"));
            event.put("city", rs.getString("city"));
            event.put("venue", rs.getString("venue"));
            event.put("event_date", rs.getString("event_date"));
            event.put("show_in", rs.getString("show_in"));
            event.put("show_out", rs.getString("show_out"));
            event.put("poster", rs.getString("poster"));
            
            // Get ticket price
            double ticketPrice = 0;
            try {
                ticketPrice = rs.getDouble("ticket_price");
                if (rs.wasNull()) {
                    ticketPrice = 0;
                }
            } catch (SQLException e) {
                ticketPrice = 0;
            }
            event.put("ticket_price", ticketPrice);
            
            eventsList.add(event);
        }
        
    } catch(Exception e) {
        e.printStackTrace();
    } finally {
        // Close resources
        try { if(rs != null) rs.close(); } catch(Exception e) {}
        try { if(stmt != null) stmt.close(); } catch(Exception e) {}
        try { if(conn != null) conn.close(); } catch(Exception e) {}
    }
%>
