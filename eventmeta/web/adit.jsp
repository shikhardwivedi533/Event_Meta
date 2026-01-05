<%-- 
    Document   : profile.adit
    Created on : Dec 26, 2025, 1:42:12 AM
    Author     : Dell
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Edit User</title>
    <style>
        *{ box-sizing:border-box; margin:0; padding:0; }
        body{ font-family:"Segoe UI", Arial, sans-serif; background:#f1f5f9; }
        
        .topbar{ height:60px; background:#0f172a; color:white; display:flex; justify-content:space-between; align-items:center; padding:0 25px; }
        .topbar h2{ margin:0; font-size:20px; }
        .admin{ display:flex; align-items:center; gap:15px; }
        .back-btn{ background:#475569; color:white; padding:7px 15px; text-decoration:none; border-radius:6px; font-size:14px; }
        .back-btn:hover{ background:#334155; }
        
        .layout{ display:flex; min-height:calc(100vh - 60px); }
        .sidebar{ width:230px; background:#1e293b; padding-top:20px; }
        .sidebar h3{ color:#e5e7eb; text-align:center; margin-bottom:25px; }
        .sidebar a{ display:block; color:#cbd5f5; padding:12px 25px; text-decoration:none; font-size:15px; }
        .sidebar a:hover{ background:#334155; color:white; }
        
        .content{ flex:1; padding:30px; }
        
        .edit-form-container{ max-width:800px; margin:0 auto; background:#fff; border-radius:12px; box-shadow:0 5px 20px rgba(0,0,0,0.08); overflow:hidden; }
        
        .form-header{ background:linear-gradient(135deg, #3b82f6, #6366f1); color:white; padding:30px 40px; }
        .form-header h1{ font-size:28px; margin-bottom:10px; }
        .form-header p{ opacity:0.9; }
        
        .form-body{ padding:40px; }
        
        .form-group{ margin-bottom:25px; }
        .form-group label{ display:block; font-weight:600; color:#374151; margin-bottom:8px; font-size:15px; }
        .form-group input, .form-group select, .form-group textarea{ 
            width:100%; padding:12px 15px; border:1px solid #d1d5db; border-radius:8px; 
            font-size:15px; transition:border 0.3s; background:#f9fafb;
        }
        .form-group input:focus, .form-group select:focus, .form-group textarea:focus{ 
            outline:none; border-color:#3b82f6; background:#fff; box-shadow:0 0 0 3px rgba(59,130,246,0.1);
        }
        .form-row{ display:flex; gap:20px; }
        .form-row .form-group{ flex:1; }
        
        .form-actions{ display:flex; gap:15px; justify-content:flex-end; padding-top:30px; border-top:1px solid #e5e7eb; }
        .btn{ padding:12px 25px; border-radius:8px; font-weight:600; cursor:pointer; text-decoration:none; display:inline-flex; align-items:center; gap:8px; border:none; font-size:15px; }
        .btn-save{ background:#10b981; color:white; }
        .btn-save:hover{ background:#059669; }
        .btn-cancel{ background:#6b7280; color:white; }
        .btn-cancel:hover{ background:#4b5563; }
        .btn-reset{ background:#f59e0b; color:white; }
        .btn-reset:hover{ background:#d97706; }
        
        .message{ padding:15px; border-radius:8px; margin-bottom:25px; }
        .success-message{ background:#d1fae5; color:#065f46; border-left:4px solid #10b981; }
        .error-message{ background:#fee2e2; color:#991b1b; border-left:4px solid #ef4444; }
        .warning-message{ background:#fef3c7; color:#92400e; border-left:4px solid #f59e0b; }
        
        .avatar-preview{ text-align:center; margin-bottom:25px; }
        .avatar-circle{ width:100px; height:100px; border-radius:50%; background:#3b82f6; color:white; 
                        display:inline-flex; align-items:center; justify-content:center; 
                        font-size:36px; font-weight:bold; margin-bottom:15px; border:4px solid #e5e7eb; }
        .avatar-label{ font-size:14px; color:#6b7280; }
        
        .status-badge{ display:inline-flex; align-items:center; gap:5px; padding:5px 12px; border-radius:20px; font-size:14px; }
        .status-active{ background:#d1fae5; color:#065f46; }
        .status-inactive{ background:#fee2e2; color:#991b1b; }
        .status-pending{ background:#fef3c7; color:#92400e; }
    </style>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>

<%
    // Get user ID from request parameter
    String userId = request.getParameter("id");
    
    if(userId == null || userId.trim().isEmpty()) {
        response.sendRedirect("users.jsp?error=No user specified for editing");
        return;
    }
    
    // Database variables
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    // User variables
    String name = "";
    String email = "";
    String phone = "";
    String address = "";
    String userType = "User";
    String status = "Active";
    String avatarLetter = "U";
    
    // Form submission handling
    boolean isPost = "POST".equals(request.getMethod());
    String message = "";
    String messageType = "";
    
    try {
        // Load MySQL driver
        Class.forName("com.mysql.cj.jdbc.Driver");
        
        // Connect to database
        conn = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/eventmeta_pro", "root", "root");
        
        if(isPost) {
            // Handle form submission
            String newName = request.getParameter("name");
            String newEmail = request.getParameter("email");
            String newPhone = request.getParameter("phone");
            String newAddress = request.getParameter("address");
            String newUserType = request.getParameter("user_type");
            String newStatus = request.getParameter("status");
            
            // Update user in database
            String updateSql = "UPDATE users SET name = ?, email = ?, phone = ?, address = ?, user_type = ?, status = ? WHERE id = ?";
            pstmt = conn.prepareStatement(updateSql);
            pstmt.setString(1, newName);
            pstmt.setString(2, newEmail);
            pstmt.setString(3, newPhone);
            pstmt.setString(4, newAddress);
            pstmt.setString(5, newUserType);
            pstmt.setString(6, newStatus);
            pstmt.setInt(7, Integer.parseInt(userId));
            
            int rowsAffected = pstmt.executeUpdate();
            
            if(rowsAffected > 0) {
                message = "User updated successfully!";
                messageType = "success";
                
                // Update local variables with new values
                name = newName;
                email = newEmail;
                phone = newPhone;
                address = newAddress;
                userType = newUserType;
                status = newStatus;
            } else {
                message = "No changes made or user not found.";
                messageType = "warning";
            }
            
            pstmt.close();
        }
        
        // Query to get current user details
        String sql = "SELECT * FROM users WHERE id = ?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, Integer.parseInt(userId));
        rs = pstmt.executeQuery();
        
        if(rs.next()) {
            name = rs.getString("name");
            email = rs.getString("email");
            phone = rs.getString("phone");
            address = rs.getString("address");
            userType = rs.getString("user_type");
            status = rs.getString("status");
            
            if(name != null && !name.isEmpty()) {
                avatarLetter = name.substring(0, 1).toUpperCase();
            }
            
            // Set defaults if null
            if(userType == null) userType = "User";
            if(status == null) status = "Active";
            if(address == null) address = "";
            if(phone == null) phone = "";
            
        } else {
            // User not found
            response.sendRedirect("users.jsp?error=User not found with ID: " + userId);
            return;
        }
        
    } catch(Exception e) {
        e.printStackTrace();
        message = "Error: " + e.getMessage();
        messageType = "error";
    } finally {
        try { if(rs != null) rs.close(); } catch(Exception e) {}
        try { if(pstmt != null) pstmt.close(); } catch(Exception e) {}
        try { if(conn != null) conn.close(); } catch(Exception e) {}
    }
%>

<!-- ===== TOP BAR ===== -->
<div class="topbar">
    <h2><i class="fas fa-user-edit"></i> Edit User</h2>
    <div class="admin">
        <span>Admin Panel</span>
        <a href="viewuser.jsp?id=<%= userId %>" class="back-btn"><i class="fas fa-eye"></i> View User</a>
    </div>
</div>

<!-- ===== MAIN LAYOUT ===== -->
<div class="layout">

<!-- ===== SIDEBAR ===== -->
<div class="sidebar">
    <h3>Admin Menu</h3>
    <a href="admindashboard.html"><i class="fas fa-tachometer-alt"></i> Dashboard</a>
    <a href="fetchevent.jsp"><i class="fas fa-calendar-alt"></i> Manage Events</a>
    <a href="users.jsp"><i class="fas fa-users"></i> Manage Users</a>
    <a href="profile.jsp"><i class="fas fa-id-card"></i> User Profiles</a>
    <a href="#"><i class="fas fa-chart-bar"></i> Reports</a>
    <a href="#"><i class="fas fa-cog"></i> Settings</a>
</div>

<!-- ===== CONTENT ===== -->
<div class="content">
    <div class="edit-form-container">
        
        <!-- Form Header -->
        <div class="form-header">
            <h1>Edit User Profile</h1>
            <p>Update user information for ID: #<%= userId %></p>
        </div>
        
        <!-- Display Messages -->
        <% if(!message.isEmpty()) { %>
            <div class="message <%= messageType %>-message">
                <i class="fas fa-<%= messageType.equals("success") ? "check-circle" : messageType.equals("error") ? "exclamation-circle" : "exclamation-triangle" %>"></i>
                <%= message %>
            </div>
        <% } %>
        
        <!-- Edit Form -->
        <form method="POST" action="edituser.jsp?id=<%= userId %>" class="form-body">
            
            <!-- Avatar Preview -->
            <div class="avatar-preview">
                <div class="avatar-circle">
                    <%= avatarLetter %>
                </div>
                <div class="avatar-label">Avatar will update automatically when name changes</div>
            </div>
            
            <!-- Personal Information -->
            <h3 style="color:#374151; margin-bottom:20px; padding-bottom:10px; border-bottom:2px solid #e5e7eb;">
                <i class="fas fa-user"></i> Personal Information
            </h3>
            
            <div class="form-group">
                <label for="name">Full Name *</label>
                <input type="text" id="name" name="name" value="<%= name %>" required>
            </div>
            
            <div class="form-row">
                <div class="form-group">
                    <label for="email">Email Address *</label>
                    <input type="email" id="email" name="email" value="<%= email %>" required>
                </div>
                <div class="form-group">
                    <label for="phone">Phone Number</label>
                    <input type="tel" id="phone" name="phone" value="<%= phone %>" placeholder="+91 9876543210">
                </div>
            </div>
            
            <div class="form-group">
                <label for="address">Address</label>
                <textarea id="address" name="address" rows="3"><%= address %></textarea>
            </div>
            
            <!-- Account Settings -->
            <h3 style="color:#374151; margin:30px 0 20px; padding-bottom:10px; border-bottom:2px solid #e5e7eb;">
                <i class="fas fa-cog"></i> Account Settings
            </h3>
            
            <div class="form-row">
                <div class="form-group">
                    <label for="user_type">User Type *</label>
                    <select id="user_type" name="user_type" required>
                        <option value="User" <%= userType.equals("User") ? "selected" : "" %>>User</option>
                        <option value="Admin" <%= userType.equals("Admin") ? "selected" : "" %>>Admin</option>
                        <option value="Organizer" <%= userType.equals("Organizer") ? "selected" : "" %>>Event Organizer</option>
                        <option value="VIP" <%= userType.equals("VIP") ? "selected" : "" %>>VIP User</option>
                    </select>
                </div>
                <div class="form-group">
                    <label for="status">Account Status *</label>
                    <select id="status" name="status" required>
                        <option value="Active" <%= status.equals("Active") ? "selected" : "" %>>Active</option>
                        <option value="Inactive" <%= status.equals("Inactive") ? "selected" : "" %>>Inactive</option>
                        <option value="Suspended" <%= status.equals("Suspended") ? "selected" : "" %>>Suspended</option>
                        <option value="Pending" <%= status.equals("Pending") ? "selected" : "" %>>Pending</option>
                    </select>
                </div>
            </div>
            
            <!-- Current Status Display -->
            <div style="background:#f9fafb; padding:15px; border-radius:8px; margin-bottom:25px;">
                <strong>Current Status:</strong>
                <span class="status-badge <%= 
                    status.equals("Active") ? "status-active" : 
                    status.equals("Inactive") ? "status-inactive" : 
                    "status-pending" %>">
                    <i class="fas fa-circle" style="font-size:10px;"></i>
                    <%= status %>
                </span>
                <p style="color:#6b7280; font-size:14px; margin-top:5px;">
                    Changing status will affect user's ability to login and use the system.
                </p>
            </div>
            
            <!-- Password Reset (Optional) -->
            <h3 style="color:#374151; margin:30px 0 20px; padding-bottom:10px; border-bottom:2px solid #e5e7eb;">
                <i class="fas fa-key"></i> Password Management (Optional)
            </h3>
            
            <div class="form-group">
                <label for="new_password">New Password</label>
                <input type="password" id="new_password" name="new_password" placeholder="Leave blank to keep current password">
                <p style="color:#6b7280; font-size:13px; margin-top:5px;">
                    If you enter a new password, it will be updated. Otherwise, current password remains unchanged.
                </p>
            </div>
            
            <!-- Form Actions -->
            <div class="form-actions">
                <button type="button" class="btn btn-reset" onclick="resetForm()">
                    <i class="fas fa-undo"></i> Reset
                </button>
                <a href="viewuser.jsp?id=<%= userId %>" class="btn btn-cancel">
                    <i class="fas fa-times"></i> Cancel
                </a>
                <button type="submit" class="btn btn-save">
                    <i class="fas fa-save"></i> Save Changes
                </button>
            </div>
            
        </form>
    </div>
</div>

</div>
</div>

<script>
// Form validation
function validateForm() {
    const name = document.getElementById('name').value.trim();
    const email = document.getElementById('email').value.trim();
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    
    if(name === '') {
        alert('Please enter the full name');
        return false;
    }
    
    if(!emailRegex.test(email)) {
        alert('Please enter a valid email address');
        return false;
    }
    
    return true;
}

// Reset form to original values
function resetForm() {
    if(confirm('Are you sure you want to reset all changes?')) {
        document.querySelector('form').reset();
        
        // Restore original selects
        document.getElementById('user_type').value = '<%= userType %>';
        document.getElementById('status').value = '<%= status %>';
    }
}

// Update avatar preview when name changes
document.getElementById('name').addEventListener('input', function() {
    const name = this.value.trim();
    const avatarCircle = document.querySelector('.avatar-circle');
    
    if(name.length > 0) {
        avatarCircle.textContent = name.substring(0, 1).toUpperCase();
    } else {
        avatarCircle.textContent = 'U';
    }
});

// Confirm before leaving if changes were made
let formChanged = false;
const formInputs = document.querySelectorAll('input, select, textarea');
formInputs.forEach(input => {
    input.addEventListener('change', () => {
        formChanged = true;
    });
});

window.addEventListener('beforeunload', function(e) {
    if(formChanged) {
        e.preventDefault();
        e.returnValue = 'You have unsaved changes. Are you sure you want to leave?';
    }
});

// Attach validation to form submit
document.querySelector('form').addEventListener('submit', function(e) {
    if(!validateForm()) {
        e.preventDefault();
    }
});
</script>

</body>
</html>