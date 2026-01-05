<%-- 
    Document   : deleatprofile
    Created on : Dec 26, 2025, 2:03:36 AM
    Author     : Dell
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.*" %>
<%
    // Get user ID from request parameter
    String userId = request.getParameter("id");
    
    if(userId == null || userId.trim().isEmpty()) {
        response.sendRedirect("users.jsp?error=No user specified for deletion");
        return;
    }
    
    // Database variables
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    String userName = "";
    String redirectMessage = "";
    
    try {
        // Load MySQL driver
        Class.forName("com.mysql.cj.jdbc.Driver");
        
        // Connect to database
        conn = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/eventmeta_pro", "root", "root");
        
        // First, get user name for confirmation
        String selectSql = "SELECT name FROM users WHERE id = ?";
        pstmt = conn.prepareStatement(selectSql);
        pstmt.setInt(1, Integer.parseInt(userId));
        rs = pstmt.executeQuery();
        
        if(rs.next()) {
            userName = rs.getString("name");
        } else {
            response.sendRedirect("users.jsp?error=User not found with ID: " + userId);
            return;
        }
        
        rs.close();
        pstmt.close();
        
        // Check if this is a confirmation request
        String confirm = request.getParameter("confirm");
        
        if("true".equals(confirm)) {
            // Delete user from database
            String deleteSql = "DELETE FROM users WHERE id = ?";
            pstmt = conn.prepareStatement(deleteSql);
            pstmt.setInt(1, Integer.parseInt(userId));
            
            int rowsAffected = pstmt.executeUpdate();
            
            if(rowsAffected > 0) {
                redirectMessage = "User '" + userName + "' has been deleted successfully.";
            } else {
                redirectMessage = "Failed to delete user. Please try again.";
            }
            
            // Redirect back to users list with message
            session.setAttribute("success", redirectMessage);
            response.sendRedirect("users.jsp");
            return;
        }
        
    } catch(SQLIntegrityConstraintViolationException e) {
        // Handle foreign key constraint violation
        redirectMessage = "Cannot delete user '" + userName + "' because they have associated events or data. Please remove their events first.";
        session.setAttribute("error", redirectMessage);
        response.sendRedirect("users.jsp");
        return;
    } catch(Exception e) {
        e.printStackTrace();
        redirectMessage = "Error deleting user: " + e.getMessage();
        session.setAttribute("error", redirectMessage);
        response.sendRedirect("users.jsp");
        return;
    } finally {
        try { if(rs != null) rs.close(); } catch(Exception e) {}
        try { if(pstmt != null) pstmt.close(); } catch(Exception e) {}
        try { if(conn != null) conn.close(); } catch(Exception e) {}
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Confirm User Deletion</title>
    <style>
        *{ box-sizing:border-box; margin:0; padding:0; }
        body{ font-family:"Segoe UI", Arial, sans-serif; background:#f1f5f9; min-height:100vh; display:flex; align-items:center; justify-content:center; }
        
        .delete-container{ background:#fff; border-radius:12px; box-shadow:0 10px 30px rgba(0,0,0,0.1); max-width:500px; width:100%; overflow:hidden; }
        
        .delete-header{ background:linear-gradient(135deg, #ef4444, #dc2626); color:white; padding:30px; text-align:center; }
        .delete-header i{ font-size:48px; margin-bottom:20px; }
        .delete-header h1{ font-size:24px; margin-bottom:10px; }
        
        .delete-body{ padding:40px; }
        .user-info{ display:flex; align-items:center; gap:20px; margin-bottom:30px; padding:20px; background:#fef2f2; border-radius:8px; }
        .user-avatar{ width:60px; height:60px; border-radius:50%; background:#ef4444; color:white; display:flex; align-items:center; justify-content:center; font-size:24px; font-weight:bold; }
        .user-details h3{ color:#1f2937; margin-bottom:5px; }
        .user-details p{ color:#6b7280; font-size:14px; }
        
        .warning-message{ background:#fef3c7; border-left:4px solid #f59e0b; padding:15px; border-radius:6px; margin-bottom:30px; }
        .warning-message h4{ color:#92400e; margin-bottom:5px; display:flex; align-items:center; gap:8px; }
        .warning-message p{ color:#92400e; font-size:14px; }
        
        .action-buttons{ display:flex; gap:15px; }
        .btn{ flex:1; padding:14px; border-radius:8px; font-weight:600; cursor:pointer; text-decoration:none; display:flex; align-items:center; justify-content:center; gap:8px; border:none; font-size:16px; }
        .btn-delete{ background:#ef4444; color:white; }
        .btn-delete:hover{ background:#dc2626; }
        .btn-cancel{ background:#6b7280; color:white; }
        .btn-cancel:hover{ background:#4b5563; }
        
        .consequences-list{ margin:25px 0; }
        .consequences-list li{ padding:8px 0; color:#6b7280; border-bottom:1px solid #e5e7eb; }
        .consequences-list li:last-child{ border-bottom:none; }
        .consequences-list i{ color:#ef4444; margin-right:10px; }
    </style>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>

<div class="delete-container">
    
    <!-- Header -->
    <div class="delete-header">
        <i class="fas fa-exclamation-triangle"></i>
        <h1>Confirm User Deletion</h1>
        <p>This action cannot be undone</p>
    </div>
    
    <!-- Body -->
    <div class="delete-body">
        
        <!-- User Information -->
        <div class="user-info">
            <div class="user-avatar">
                <%= userName.substring(0, 1).toUpperCase() %>
            </div>
            <div class="user-details">
                <h3><%= userName %></h3>
                <p>User ID: #<%= userId %></p>
            </div>
        </div>
        
        <!-- Warning Message -->
        <div class="warning-message">
            <h4><i class="fas fa-exclamation-circle"></i> Important Warning</h4>
            <p>You are about to permanently delete this user account. This will remove all user data from the system.</p>
        </div>
        
        <!-- Consequences List -->
        <h4 style="color:#1f2937; margin-bottom:15px;">What will be deleted:</h4>
        <ul class="consequences-list">
            <li><i class="fas fa-times-circle"></i> User account and login credentials</li>
            <li><i class="fas fa-times-circle"></i> Personal information and profile</li>
            <li><i class="fas fa-times-circle"></i> All events created by this user</li>
            <li><i class="fas fa-times-circle"></i> Event participation records</li>
            <li><i class="fas fa-times-circle"></i> Any uploaded files or media</li>
        </ul>
        
        <!-- Action Buttons -->
        <div class="action-buttons">
            <a href="users.jsp" class="btn btn-cancel">
                <i class="fas fa-arrow-left"></i> Cancel
            </a>
            <a href="deleteuser.jsp?id=<%= userId %>&confirm=true" class="btn btn-delete" onclick="return confirmFinalDeletion()">
                <i class="fas fa-trash-alt"></i> Delete Permanently
            </a>
        </div>
        
    </div>
</div>

<script>
// Final confirmation before deletion
function confirmFinalDeletion() {
    const userConfirmed = confirm("FINAL WARNING: Are you absolutely sure you want to delete user '<%= userName %>'? This action is PERMANENT and cannot be undone!");
    return userConfirmed;
}

// Prevent accidental back button after deciding to delete
window.addEventListener('pageshow', function(event) {
    if (event.persisted) {
        window.location.reload();
    }
});
</script>

</body>
</html>