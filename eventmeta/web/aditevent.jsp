<%-- 
    Document   : aditevent
    Created on : Dec 23, 2025, 2:55:19 AM
    Author     : Dell
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Edit Event</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Segoe UI', Arial, sans-serif; background: #f1f5f9; }
        .topbar { height: 60px; background: #0f172a; color: white; display: flex; justify-content: space-between; align-items: center; padding: 0 25px; }
        .topbar h2 { margin: 0; font-size: 20px; }
        .admin { display: flex; align-items: center; gap: 15px; }
        .logout-btn { background: #ef4444; color: white; padding: 7px 15px; text-decoration: none; border-radius: 6px; font-size: 14px; }
        .logout-btn:hover { background: #dc2626; }
        .layout { display: flex; }
        .sidebar { width: 230px; min-height: calc(100vh - 60px); background: #1e293b; padding-top: 20px; }
        .sidebar h3 { color: #e5e7eb; text-align: center; margin-bottom: 25px; }
        .sidebar a { display: block; color: #cbd5f5; padding: 12px 25px; text-decoration: none; font-size: 15px; }
        .sidebar a:hover { background: #334155; color: white; }
        .content { flex: 1; padding: 30px; }
        .form-container { max-width: 800px; margin: 0 auto; background: white; padding: 30px; border-radius: 10px; box-shadow: 0 5px 20px rgba(0,0,0,0.08); }
        .form-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px; border-bottom: 2px solid #e2e8f0; padding-bottom: 15px; }
        .form-header h2 { color: #1e293b; font-size: 24px; }
        .back-btn { background: #6b7280; color: white; padding: 8px 16px; text-decoration: none; border-radius: 6px; font-size: 14px; }
        .back-btn:hover { background: #4b5563; }
        .row { display: flex; gap: 20px; margin-bottom: 20px; }
        .col { flex: 1; }
        label { display: block; margin-bottom: 8px; font-weight: 600; color: #374151; }
        .required::after { content: " *"; color: #ef4444; }
        input, select { width: 100%; padding: 12px; border: 1px solid #d1d5db; border-radius: 6px; font-size: 15px; }
        input:focus, select:focus { outline: none; border-color: #2563eb; box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.1); }
        .form-actions { margin-top: 30px; display: flex; gap: 15px; }
        .save-btn { background: #10b981; color: white; border: none; padding: 12px 30px; border-radius: 6px; font-size: 16px; font-weight: 600; cursor: pointer; }
        .save-btn:hover { background: #059669; }
        .cancel-btn { background: #6b7280; color: white; border: none; padding: 12px 30px; border-radius: 6px; font-size: 16px; cursor: pointer; text-decoration: none; text-align: center; }
        .cancel-btn:hover { background: #4b5563; }
        .current-image { margin-top: 10px; }
        .current-image img { max-width: 150px; max-height: 100px; border-radius: 5px; border: 1px solid #d1d5db; }
        .form-note { margin-top: 5px; font-size: 13px; color: #6b7280; }
        .file-info { margin-top: 5px; font-size: 13px; color: #2563eb; }
        .error-message { background: #fee2e2; color: #dc2626; padding: 12px; border-radius: 6px; margin-bottom: 20px; border: 1px solid #fecaca; }
    </style>
</head>
<body>

<%
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    // Initialize variables
    int eventId = 0;
    String eventName = "";
    String city = "";
    String venue = "";
    String eventDate = "";
    String showIn = "";
    String showOut = "";
    String poster = "";
    String errorMsg = "";
    
    // Get event ID from request
    String idParam = request.getParameter("id");
    
    if (idParam == null || idParam.trim().isEmpty()) {
        errorMsg = "Event ID is required";
    } else {
        try {
            eventId = Integer.parseInt(idParam);
            
            // Load MySQL driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // Connect to database
            conn = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/eventmeta_pro", "root", "root");
            
            // Get event data
            String sql = "SELECT * FROM events WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, eventId);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                eventName = rs.getString("event_name");
                city = rs.getString("city");
                venue = rs.getString("venue");
                
                // Handle date
                java.sql.Date sqlDate = rs.getDate("event_date");
                if (sqlDate != null) {
                    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                    eventDate = sdf.format(sqlDate);
                }
                
                // Handle time
                showIn = rs.getString("show_in");
                showOut = rs.getString("show_out");
                
                // Handle poster
                poster = rs.getString("poster");
            } else {
                errorMsg = "Event not found with ID: " + eventId;
            }
            
        } catch (NumberFormatException e) {
            errorMsg = "Invalid Event ID format";
        } catch (Exception e) {
            e.printStackTrace();
            errorMsg = "Error loading event: " + e.getMessage();
        } finally {
            // Close resources
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
    }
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
        <a href="#">Manage Users</a>
        <a href="fetchevent.jsp">Manage Events</a>
        <a href="profile.jsp">User Profiles</a>
        <a href="#">Reports</a>
        <a href="#">Settings</a>
    </div>

    <!-- ===== CONTENT ===== -->
    <div class="content">
        
        <% if (errorMsg != null && !errorMsg.isEmpty()) { %>
            <div class="error-message">
                <%= errorMsg %>. <a href="fetchevent.jsp">Return to Events List</a>
            </div>
        <% } else { %>
        
        <div class="form-container">
            <div class="form-header">
                <h2>Edit Event</h2>
                <a href="fetchevent.jsp" class="back-btn">← Back to Events</a>
            </div>
            
            <form action="UpdateEventServlet" method="POST" enctype="multipart/form-data">
                <input type="hidden" name="eventId" value="<%= eventId %>">
                <input type="hidden" name="currentPoster" value="<%= poster != null ? poster : "" %>">
                
                <div class="row">
                    <div class="col">
                        <label for="event_name" class="required">Event Name</label>
                        <input type="text" id="event_name" name="event_name" 
                               value="<%= eventName != null ? eventName : "" %>" required>
                    </div>
                    <div class="col">
                        <label for="city" class="required">City</label>
                        <input type="text" id="city" name="city" 
                               value="<%= city != null ? city : "" %>" required>
                    </div>
                </div>
                
                <div class="row">
                    <div class="col">
                        <label for="venue" class="required">Venue</label>
                        <input type="text" id="venue" name="venue" 
                               value="<%= venue != null ? venue : "" %>" required>
                    </div>
                    <div class="col">
                        <label for="event_date" class="required">Event Date</label>
                        <input type="date" id="event_date" name="event_date" 
                               value="<%= eventDate != null ? eventDate : "" %>" required>
                    </div>
                </div>
                
                <div class="row">
                    <div class="col">
                        <label for="show_in">Show In Time</label>
                        <input type="time" id="show_in" name="show_in" 
                               value="<%= showIn != null ? showIn : "" %>">
                    </div>
                    <div class="col">
                        <label for="show_out">Show Out Time</label>
                        <input type="time" id="show_out" name="show_out" 
                               value="<%= showOut != null ? showOut : "" %>">
                    </div>
                </div>
                
                <div class="row">
                    <div class="col">
                        <label for="poster">Event Poster</label>
                        <input type="file" id="poster" name="poster" accept="image/*">
                        <div class="form-note">Leave empty to keep current image</div>
                        
                        <% if (poster != null && !poster.isEmpty()) { 
                            String imagePath = poster.startsWith("uploads") ? poster : "uploads/" + poster;
                        %>
                        <div class="current-image">
                            <p><strong>Current Image:</strong></p>
                            <img src="<%= imagePath %>" alt="Current Poster" 
                                 onerror="this.src='https://via.placeholder.com/150x100/e2e8f0/64748b?text=No+Image'">
                            <div class="file-info"><%= poster %></div>
                        </div>
                        <% } %>
                    </div>
                </div>
                
                <div class="form-actions">
                    <button type="submit" action="update" class="save-btn">Update Event</button>
                    <a href="fetchevent.jsp" class="cancel-btn">Cancel</a>
                </div>
            </form>
        </div>
        
        <% } %>
        
    </div>
</div>

</body>
</html>