<%-- 
    Document   : update
    Created on : Dec 24, 2025, 2:09:14 AM
    Author     : Dell
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat, java.io.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Edit Event</title>
    <style>
        *{ box-sizing:border-box; margin:0; padding:0; }
        body{ font-family:"Segoe UI", Arial, sans-serif; background:#f1f5f9; padding:20px; }
        .container{ max-width:800px; margin:0 auto; background:white; border-radius:8px; box-shadow:0 5px 15px rgba(0,0,0,0.08); padding:30px; }
        .header{ display:flex; justify-content:space-between; align-items:center; margin-bottom:30px; border-bottom:1px solid #e2e8f0; padding-bottom:15px; }
        .header h1{ color:#1e293b; }
        .back-btn{ background:#64748b; color:white; padding:8px 15px; text-decoration:none; border-radius:6px; font-size:14px; }
        .back-btn:hover{ background:#475569; }
        .form-group{ margin-bottom:20px; }
        label{ display:block; margin-bottom:8px; font-weight:600; color:#334155; }
        .required::after{ content:" *"; color:#ef4444; }
        input[type="text"], input[type="date"], input[type="time"], input[type="number"], select, input[type="file"]{ 
            width:100%; padding:12px; border:1px solid #cbd5e1; border-radius:6px; font-size:15px; 
            transition:all 0.3s; 
        }
        input:focus, select:focus{ 
            outline:none; border-color:#2563eb; box-shadow:0 0 0 3px rgba(37, 99, 235, 0.1); 
        }
        .row{ display:flex; gap:20px; margin-bottom:20px; }
        .col{ flex:1; }
        .btn-group{ display:flex; gap:15px; margin-top:30px; }
        .save-btn{ background:#2563eb; color:white; border:none; padding:12px 25px; border-radius:6px; cursor:pointer; font-size:15px; font-weight:bold; }
        .save-btn:hover{ background:#1d4ed8; }
        .cancel-btn{ background:#6b7280; color:white; border:none; padding:12px 25px; border-radius:6px; cursor:pointer; font-size:15px; }
        .cancel-btn:hover{ background:#4b5563; }
        .message{ padding:15px; border-radius:6px; margin-bottom:20px; }
        .success{ background:#d1fae5; color:#065f46; border:1px solid #a7f3d0; }
        .error{ background:#fee2e2; color:#991b1b; border:1px solid #fecaca; }
        .preview-img{ max-width:200px; max-height:150px; object-fit:cover; border-radius:6px; margin-top:10px; border:1px solid #ddd; }
        .small-text{ font-size:12px; color:#6b7280; margin-top:5px; }
        .rupee-symbol{ color:#16a34a; font-weight:bold; }
    </style>
</head>
<body>

<%
    // Initialize variables
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    String id = request.getParameter("id");
    String eventName = "", city = "", venue = "", poster = "";
    String eventDate = "", showIn = "", showOut = "";
    double ticketPrice = 0;
    
    String message = "";
    String messageType = "";
    
    // Formatter for dates
    SimpleDateFormat dbFormat = new SimpleDateFormat("yyyy-MM-dd");
    
    // First, load the event data for display
    if (id != null && !id.trim().isEmpty()) {
        try {
            // Load MySQL driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // Connect to database
            conn = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/eventmeta_pro", "root", "root");
            
            // Get event data
            String sql = "SELECT * FROM events WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, Integer.parseInt(id));
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                eventName = rs.getString("event_name");
                city = rs.getString("city");
                venue = rs.getString("venue");
                poster = rs.getString("poster");
                
                // Get date
                java.sql.Date sqlDate = rs.getDate("event_date");
                if (sqlDate != null) {
                    eventDate = dbFormat.format(sqlDate);
                }
                
                showIn = rs.getString("show_in");
                showOut = rs.getString("show_out");
                
                // Get ticket price
                ticketPrice = rs.getDouble("ticket_price");
                if (rs.wasNull()) {
                    ticketPrice = 0;
                }
            } else {
                message = "Event not found!";
                messageType = "error";
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            message = "Error loading event: " + e.getMessage();
            messageType = "error";
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
    } else {
        message = "No event ID specified!";
        messageType = "error";
    }
%>

<div class="container">
    <div class="header">
        <h1>Edit Event</h1>
        <a href="fetchevent.jsp" class="back-btn">← Back to Events</a>
    </div>
    
    <% if (!message.isEmpty()) { %>
        <div class="message <%= messageType %>">
            <%= message %>
        </div>
    <% } %>
    
    <form method="POST" action="UpdateEventServlet" enctype="multipart/form-data">
        <input type="hidden" name="id" value="<%= id %>">
        <input type="hidden" name="old_poster" value="<%= poster != null ? poster : "" %>">
        
        <div class="row">
            <div class="col">
                <div class="form-group">
                    <label class="required">Event Name</label>
                    <input type="text" name="event_name" id="event_name" 
                           value="<%= eventName != null ? eventName : "" %>" 
                           placeholder="Enter event name" required>
                </div>
            </div>
            <div class="col">
                <div class="form-group">
                    <label class="required">City</label>
                    <input type="text" name="city" id="city" 
                           value="<%= city != null ? city : "" %>" 
                           placeholder="Enter city" required>
                </div>
            </div>
        </div>
        
        <div class="row">
            <div class="col">
                <div class="form-group">
                    <label class="required">Venue</label>
                    <input type="text" name="venue" id="venue" 
                           value="<%= venue != null ? venue : "" %>" 
                           placeholder="Enter venue" required>
                </div>
            </div>
            <div class="col">
                <div class="form-group">
                    <label class="required">Date</label>
                    <input type="date" name="event_date" id="event_date" 
                           value="<%= eventDate != null ? eventDate : "" %>" required>
                    <div class="small-text">Select event date</div>
                </div>
            </div>
        </div>
        
        <div class="row">
            <div class="col">
                <div class="form-group">
                    <label class="required">Show In</label>
                    <input type="time" name="show_in" id="show_in" 
                           value="<%= showIn != null ? showIn : "" %>" required>
                    <div class="small-text">Start time</div>
                </div>
            </div>
            <div class="col">
                <div class="form-group">
                    <label class="required">Show Out</label>
                    <input type="time" name="show_out" id="show_out" 
                           value="<%= showOut != null ? showOut : "" %>" required>
                    <div class="small-text">End time</div>
                </div>
            </div>
        </div>
        
        <div class="row">
            <div class="col">
                <div class="form-group">
                    <label class="required">Ticket Price (<span class="rupee-symbol">₹</span>)</label>
                    <input type="number" name="ticket_price" id="ticket_price" 
                           value="<%= ticketPrice %>" 
                           placeholder="0.00" step="0.01" min="0" required>
                    <div class="small-text">Enter price in Indian Rupees (₹). Enter 0 for free events</div>
                </div>
            </div>
            <div class="col">
                <div class="form-group">
                    <label>Event Poster</label>
                    <input type="file" name="poster" id="poster" accept="image/*">
                    <div class="small-text">Max size: 5MB, Accepted: JPG, PNG, GIF. Leave empty to keep current poster.</div>
                    
                    <% if (poster != null && !poster.isEmpty()) { 
                        String imagePath = poster.startsWith("uploads/") ? poster : "uploads/" + poster;
                    %>
                        <div style="margin-top:10px;">
                            <p class="small-text">Current Poster:</p>
                            <img class="preview-img" src="<%= imagePath %>" 
                                 onerror="this.src='https://via.placeholder.com/200x150/e2e8f0/64748b?text=No+Image'">
                        </div>
                    <% } %>
                </div>
            </div>
        </div>
        
        <div class="btn-group">
            <button type="submit" class="save-btn">Update Event</button>
            <a href="fetchevent.jsp" class="cancel-btn">Cancel</a>
        </div>
    </form>
</div>

<script>
    // Set minimum date to today
    document.addEventListener('DOMContentLoaded', function() {
        const today = new Date().toISOString().split('T')[0];
        const dateInput = document.getElementById('event_date');
        if (dateInput) {
            dateInput.min = today;
        }
        
        // Auto-hide messages after 5 seconds
        setTimeout(function() {
            const messages = document.querySelectorAll('.message');
            messages.forEach(msg => {
                msg.style.display = 'none';
            });
        }, 5000);
        
        // File input preview
        const fileInput = document.getElementById('poster');
        if (fileInput) {
            fileInput.addEventListener('change', function(e) {
                const file = e.target.files[0];
                if (file) {
                    // Check file size (5MB limit)
                    if (file.size > 5 * 1024 * 1024) {
                        alert('File size must be less than 5MB');
                        fileInput.value = '';
                        return;
                    }
                    
                    // Check file type
                    const validTypes = ['image/jpeg', 'image/jpg', 'image/png', 'image/gif'];
                    if (!validTypes.includes(file.type)) {
                        alert('Please select a valid image file (JPG, PNG, GIF)');
                        fileInput.value = '';
                        return;
                    }
                    
                    // Preview image
                    const reader = new FileReader();
                    reader.onload = function(e) {
                        // Create or update preview
                        let preview = document.querySelector('.preview-img');
                        if (!preview) {
                            const previewDiv = document.createElement('div');
                            previewDiv.innerHTML = '<p class="small-text">New Poster Preview:</p><img class="preview-img">';
                            fileInput.parentNode.appendChild(previewDiv);
                            preview = previewDiv.querySelector('.preview-img');
                        }
                        preview.src = e.target.result;
                    };
                    reader.readAsDataURL(file);
                }
            });
        }
    });
</script>

</body>
</html>