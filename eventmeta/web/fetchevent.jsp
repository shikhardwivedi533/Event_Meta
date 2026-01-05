<%-- 
    Document   : fetchevent
    Created on : Dec 22, 2025, 11:50:57 AM
    Author     : Dell
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<%@ page import="java.sql.Date" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Events</title>
    <style>
        /* Your existing CSS styles here - keep them exactly as they were */
        *{ box-sizing:border-box; }
        body{ margin:0; font-family:"Segoe UI", Arial, sans-serif; background:#f1f5f9; }
        .topbar{ height:60px; background:#0f172a; color:white; display:flex; justify-content:space-between; align-items:center; padding:0 25px; }
        .topbar h2{ margin:0; font-size:20px; }
        .admin{ display:flex; align-items:center; gap:15px; }
        .logout-btn{ background:#ef4444; color:white; padding:7px 15px; text-decoration:none; border-radius:6px; font-size:14px; }
        .logout-btn:hover{ background:#dc2626; }
        .layout{ display:flex; }
        .sidebar{ width:230px; min-height:calc(100vh - 60px); background:#1e293b; padding-top:20px; }
        .sidebar h3{ color:#e5e7eb; text-align:center; margin-bottom:25px; }
        .sidebar a{ display:block; color:#cbd5f5; padding:12px 25px; text-decoration:none; font-size:15px; }
        .sidebar a:hover{ background:#334155; color:white; }
        .content{ flex:1; padding:30px; }
        .header{ display:flex; justify-content:space-between; align-items:center; margin-bottom:15px; }
        .add-btn{ background:#16a34a; color:white; border:none; padding:10px 15px; font-size:15px; font-weight:bold; border-radius:6px; cursor:pointer; text-decoration:none; }
        .add-btn:hover{ background:#15803d; }
        .form-container{ display:none; background:#fff; padding:20px; border-radius:8px; margin-bottom:20px; box-shadow:0 5px 15px rgba(0,0,0,0.08); }
        .row{ display:flex; gap:15px; margin-bottom:10px; }
        .col{ flex:1; }
        label{ font-weight:bold; display:block; margin-bottom:5px; }
        input{ width:100%; padding:10px; border:1px solid #ddd; border-radius:4px; font-size:14px; }
        input:focus{ outline:none; border-color:#2563eb; box-shadow:0 0 0 3px rgba(37, 99, 235, 0.1); }
        .save-btn{ background:#2563eb; color:white; border:none; padding:10px 20px; font-weight:bold; border-radius:6px; cursor:pointer; font-size:14px; margin-right:10px; }
        .save-btn:hover{ background:#1d4ed8; }
        .cancel-btn{ background:#6b7280; color:white; border:none; padding:10px 20px; border-radius:6px; cursor:pointer; font-size:14px; }
        .cancel-btn:hover{ background:#4b5563; }
        .form-actions{ margin-top:20px; display:flex; gap:10px; }
        table{ width:100%; border-collapse:collapse; background:#fff; box-shadow:0 2px 10px rgba(0,0,0,0.05); }
        th,td{ padding:12px; border:1px solid #ddd; text-align:center; }
        th{ background:#f8fafc; font-weight:600; color:#1e293b; }
        tr:hover{ background:#f8fafc; }
        .poster{ width:70px; height:45px; object-fit:cover; border-radius:4px; }
        .action-buttons{ display:flex; gap:8px; justify-content:center; }
        .edit-btn{ background:#2563eb; color:white; border:none; padding:6px 12px; border-radius:4px; cursor:pointer; font-size:13px; text-decoration:none; }
        .edit-btn:hover{ background:#1d4ed8; }
        .delete-btn{ background:#ef4444; color:white; border:none; padding:6px 12px; border-radius:4px; cursor:pointer; font-size:13px; }
        .delete-btn:hover{ background:#dc2626; }
        .required::after{ content:" *"; color:#ef4444; }
        .success-message{ background:#10b981; color:white; padding:10px; border-radius:5px; margin-bottom:15px; }
        .error-message{ background:#ef4444; color:white; padding:10px; border-radius:5px; margin-bottom:15px; }
        .no-data{ text-align:center; padding:40px; color:#6b7280; font-size:16px; }
        .price-free { color:#10b981; font-weight:bold; }
        .price-paid { color:#2563eb; font-weight:bold; }
    </style>
</head>
<body>

<%
    // Database connection variables
    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;
    
    // Message variables
    String successMsg = (String) request.getAttribute("success");
    String errorMsg = (String) request.getAttribute("error");
    
    // For date formatting
    SimpleDateFormat displayFormat = new SimpleDateFormat("dd-MMM-yyyy");
    SimpleDateFormat inputFormat = new SimpleDateFormat("yyyy-MM-dd");
%>

<!-- ===== TOP BAR ===== -->
<div class="topbar">
    <h2>EventMeta Admin</h2>
    <div class="admin">
        <span>Welcome, <b>Admin</b></span>
        <a href="index.html" class="logout-btn">Logout</a>
    </div>
</div>

<!-- ===== MAIN LAYOUT ===== -->
<div class="layout">

<!-- ===== SIDEBAR ===== -->
<div class="sidebar">
    <h3>Admin Menu</h3>
    <a href="admindashboard.html">Dashboard</a>
    <a href="fetchevent.jsp">Manage Users</a>
    <a href="profile.jsp">User Profiles</a>
    <a href="#">Reports</a>
    <a href="#">Settings</a>
</div>

<!-- ===== CONTENT ===== -->
<div class="content">

    <!-- Display Messages -->
    <% if(successMsg != null) { %>
        <div class="success-message"><%= successMsg %></div>
    <% } %>
    
    <% if(errorMsg != null) { %>
        <div class="error-message"><%= errorMsg %></div>
    <% } %>

    <div class="header">
        <h2>Manage Events</h2>
        <a href="addevent.jsp" class="add-btn">➕ Add Event</a>
    </div>

    <!-- EVENT TABLE -->
    <table>
        <thead>
            <tr>
                <th>ID</th>
                <th>Poster</th>
                <th>Event</th>
                <th>City</th>
                <th>Venue</th>
                <th>Date</th>
                <th>Show In</th>
                <th>Show Out</th>
                <th>Ticket Price</th>
                <th>Action</th>
            </tr>
        </thead>
        <tbody>
            <%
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
                    
                    boolean hasData = false;
                    
                    while(rs.next()) {
                        hasData = true;
                        int eventId = rs.getInt("id");
                        String eventName = rs.getString("event_name");
                        String city = rs.getString("city");
                        String venue = rs.getString("venue");
                        java.sql.Date eventDate = rs.getDate("event_date");
                        String showIn = rs.getString("show_in");
                        String showOut = rs.getString("show_out");
                        String poster = rs.getString("poster");
                        
                        // Get ticket price - handle null and column not exists
                        String ticketPriceStr = "";
                        String priceClass = "";
                        try {
                            double ticketPrice = rs.getDouble("ticket_price");
                            if (!rs.wasNull()) {
                                if (ticketPrice == 0) {
                                    ticketPriceStr = "FREE";
                                    priceClass = "price-free";
                                } else {
                                    ticketPriceStr = String.format("$%.2f", ticketPrice);
                                    priceClass = "price-paid";
                                }
                            } else {
                                ticketPriceStr = "N/A";
                            }
                        } catch (SQLException e) {
                            // Column doesn't exist yet
                            ticketPriceStr = "N/A";
                        }
                        
                        // Format date for display
                        String formattedDate = "";
                        if(eventDate != null) {
                            formattedDate = displayFormat.format(eventDate);
                        }
                        
                        // Format time (first 5 characters)
                        String showInFormatted = "";
                        if (showIn != null && showIn.length() >= 5) {
                            showInFormatted = showIn.substring(0, 5);
                        }
                        
                        String showOutFormatted = "";
                        if (showOut != null && showOut.length() >= 5) {
                            showOutFormatted = showOut.substring(0, 5);
                        }
                        
                        // Build image path
                        String imagePath = "";
                        if (poster != null && !poster.isEmpty()) {
                            if (poster.startsWith("uploads")) {
                                imagePath = poster;
                            } else {
                                imagePath = "uploads/" + poster;
                            }
                        }
            %>
            <tr>
                <td><%= eventId %></td>
                <td>
                    <% if(poster != null && !poster.isEmpty()) { %>
                        <img class="poster" src="<%= imagePath %>" 
                             alt="<%= eventName %> Poster" 
                             onerror="this.src='https://via.placeholder.com/70x45/e2e8f0/64748b?text=No+Image'">
                    <% } else { %>
                        <img class="poster" src="https://via.placeholder.com/70x45/e2e8f0/64748b?text=No+Image" 
                             alt="No Image">
                    <% } %>
                </td>
                <td><%= eventName %></td>
                <td><%= city %></td>
                <td><%= venue %></td>
                <td><%= formattedDate %></td>
                <td><%= showInFormatted %></td>
                <td><%= showOutFormatted %></td>
                <td class="<%= priceClass %>">
                    <%= ticketPriceStr %>
                </td>
                <td>
                    <div class="action-buttons">
                        <a href="update.jsp?id=<%= eventId %>" class="edit-btn">Edit</a>
                        <button class="delete-btn"  action="deleat" onclick="deleteEvent(<%= eventId %>, '<%= eventName.replace("'", "\\'") %>')">Delete</button>
                    </div>
                </td>
            </tr>
            <%
                    }
                    
                    if(!hasData) {
            %>
            <tr>
                <td colspan="10" class="no-data">
                    No events found. Click "Add Event" to create one.
                </td>
            </tr>
            <%
                    }
                    
                } catch(Exception e) {
                    e.printStackTrace();
            %>
            <tr>
                <td colspan="10" class="no-data" style="color:#ef4444;">
                    Error loading events: <%= e.getMessage() %>
                </td>
            </tr>
            <%
                } finally {
                    // Close resources
                    try { if(rs != null) rs.close(); } catch(Exception e) {}
                    try { if(stmt != null) stmt.close(); } catch(Exception e) {}
                    try { if(conn != null) conn.close(); } catch(Exception e) {}
                }
            %>
        </tbody>
    </table>

</div>
</div>

<script>
function deleteEvent(eventId, eventName) {
    if(confirm("Are you sure you want to delete event: " + eventName + "?")) {
        // Create form to submit delete request
        const form = document.createElement('form');
        form.method = 'POST';
        form.action = 'DeleteEventServlet';
        
        // Add event ID as hidden input
        const input = document.createElement('input');
        input.type = 'hidden';
        input.name = 'eventId';
        input.value = eventId;
        form.appendChild(input);
        
        // Submit form
        document.body.appendChild(form);
        form.submit();
    }
}

// Auto-hide messages after 5 seconds
setTimeout(function() {
    const messages = document.querySelectorAll('.success-message, .error-message');
    messages.forEach(msg => {
        if(msg.style.display !== 'none') {
            msg.style.display = 'none';
        }
    });
}, 5000);
</script>

</body>
</html>