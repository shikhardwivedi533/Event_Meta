<%-- 
    Document   : frofile
    Created on : Dec 18, 2025, 1:19:55 AM
    Author     : Dell
--%>


<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.*,java.util.*,java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Users</title>
    <style>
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
        table{ width:100%; border-collapse:collapse; background:#fff; box-shadow:0 2px 10px rgba(0,0,0,0.05); }
        th,td{ padding:12px; border:1px solid #ddd; text-align:center; }
        th{ background:#f8fafc; font-weight:600; color:#1e293b; }
        tr:hover{ background:#f8fafc; }
        .action-buttons{ display:flex; gap:8px; justify-content:center; }
        .edit-btn{ background:#2563eb; color:white; border:none; padding:6px 12px; border-radius:4px; cursor:pointer; font-size:13px; text-decoration:none; }
        .edit-btn:hover{ background:#1d4ed8; }
        .delete-btn{ background:#ef4444; color:white; border:none; padding:6px 12px; border-radius:4px; cursor:pointer; font-size:13px; }
        .delete-btn:hover{ background:#dc2626; }
        .success-message{ background:#10b981; color:white; padding:10px; border-radius:5px; margin-bottom:15px; }
        .error-message{ background:#ef4444; color:white; padding:10px; border-radius:5px; margin-bottom:15px; }
        .no-data{ text-align:center; padding:40px; color:#6b7280; font-size:16px; }
        .user-avatar{ width:40px; height:40px; border-radius:50%; background:#667eea; color:white; display:flex; align-items:center; justify-content:center; font-weight:bold; font-size:16px; margin:0 auto; }
        .view-btn{ background:#8b5cf6; color:white; border:none; padding:6px 12px; border-radius:4px; cursor:pointer; font-size:13px; text-decoration:none; }
        .view-btn:hover{ background:#7c3aed; }
        .search-box{ padding:8px 12px; border:1px solid #ddd; border-radius:4px; width:250px; }
        .export-btn{ background:#f59e0b; color:white; border:none; padding:10px 15px; font-size:15px; font-weight:bold; border-radius:6px; cursor:pointer; }
        .export-btn:hover{ background:#d97706; }
    </style>
</head>
<body>

<%
    // Database connection variables
    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;
    
    // Message variables
    String successMsg = (String) session.getAttribute("success");
    String errorMsg = (String) session.getAttribute("error");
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
    <a href="fetchevent.jsp">Manage Events</a>
    <a href="users.jsp" style="background:#334155; color:white;">Manage Users</a>
    <a href="profile.jsp">User Profiles</a>
    <a href="#">Reports</a>
    <a href="#">Settings</a>
</div>

<!-- ===== CONTENT ===== -->
<div class="content">

    <!-- Display Messages -->
    <% if(successMsg != null) { %>
        <div class="success-message"><%= successMsg %></div>
    <% 
        session.removeAttribute("success");
    } %>
    
    <% if(errorMsg != null) { %>
        <div class="error-message"><%= errorMsg %></div>
    <% 
        session.removeAttribute("error");
    } %>

    <div class="header">
        <h2>Manage Registered Users</h2>
        <div style="display:flex; gap:10px; align-items:center;">
            <input type="text" class="search-box" placeholder="Search users..." id="searchInput">
            <button class="export-btn" onclick="exportUsers()">📊 Export</button>
        </div>
    </div>

    <!-- USERS TABLE -->
    <table id="usersTable">
        <thead>
            <tr>
                <th>ID</th>
                <th>Avatar</th>
                <th>Name</th>
                <th>Email</th>
                <th>Phone</th>
                <th>Password</th>
                <th>Registered Date</th>
                <th>Actions</th>
            </tr>
        </thead>
        <tbody>
            <%
                try {
                    // Load MySQL driver
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    
                    // Connect to database (use your existing connection)
                    conn = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/eventmeta_pro", "root", "root");
                    
                    // Create SQL query - adjust table/column names as per your database
                    String sql = "SELECT * FROM users ORDER BY id DESC";
                    stmt = conn.createStatement();
                    rs = stmt.executeQuery(sql);
                    
                    boolean hasData = false;
                    
                    while(rs.next()) {
                        hasData = true;
                        int userId = rs.getInt("id");
                        String name = rs.getString("name");
                        String email = rs.getString("email");
                        String phone = rs.getString("phone");
                        String userPassword = rs.getString("password");
                        java.sql.Timestamp createdAt = rs.getTimestamp("created_at");
                        
                        // Format date for display
                        String registeredDate = "";
                        if(createdAt != null) {
                            SimpleDateFormat sdf = new SimpleDateFormat("dd-MMM-yyyy");
                            registeredDate = sdf.format(createdAt);
                        }
                        
                        // Get first letter for avatar
                        String avatarLetter = "";
                        if(name != null && !name.isEmpty()) {
                            avatarLetter = name.substring(0, 1).toUpperCase();
                        } else {
                            avatarLetter = "U";
                        }
                        
                        // Format password for display (show first 2 chars, rest as stars)
                        String displayPassword = "";
                        if(userPassword != null && userPassword.length() > 2) {
                            displayPassword = userPassword.substring(0, 2) + "***";
                        } else if(userPassword != null) {
                            displayPassword = userPassword;
                        }
            %>
            <tr>
                <td><%= userId %></td>
                <td>
                    <div class="user-avatar">
                        <%= avatarLetter %>
                    </div>
                </td>
                <td><%= name != null ? name : "N/A" %></td>
                <td><%= email %></td>
                <td><%= phone != null && !phone.isEmpty() ? phone : "N/A" %></td>
                <td><%= displayPassword %></td>
                <td><%= registeredDate %></td>
                <td>
                    <div class="action-buttons">
                        <a href="view.jsp?id<%= userId %>" class="view-btn">View</a>
                        <a href="adit.jsp"<%= userId %>" class="edit-btn">Edit</a>
                        <button class="delete-btn" action="deleatprofile.jsp" onclick="deleteUser(<%= userId %>, '<%= name != null ? name.replace("'", "\\'") : "User" %>')">Delete</button>
                    </div>
                </td>
            </tr>
            <%
                    }
                    
                    if(!hasData) {
            %>
            <tr>
                <td colspan="8" class="no-data">
                    No registered users found.
                </td>
            </tr>
            <%
                    }
                    
                } catch(Exception e) {
                    e.printStackTrace();
            %>
            <tr>
                <td colspan="8" class="no-data" style="color:#ef4444;">
                    Error loading users: <%= e.getMessage() %>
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
function deleteUser(userId, userName) {
    if(confirm("Are you sure you want to delete user: " + userName + "?")) {
        // Redirect to delete user JSP
        window.location.href = "deleteuser.jsp?userId=" + userId;
    }
}

function exportUsers() {
    // Simple export to CSV
    let csv = [];
    let rows = document.querySelectorAll("#usersTable tr");
    
    for (let i = 0; i < rows.length; i++) {
        let row = [], cols = rows[i].querySelectorAll("td, th");
        
        for (let j = 0; j < cols.length; j++) {
            // Skip avatar column (index 1)
            if (j !== 1) {
                row.push('"' + cols[j].innerText.replace(/"/g, '""') + '"');
            }
        }
        csv.push(row.join(","));        
    }
    
    // Download CSV file
    let csvFile = new Blob([csv.join("\n")], {type: "text/csv"});
    let downloadLink = document.createElement("a");
    downloadLink.download = "users_export_" + new Date().toISOString().split('T')[0] + ".csv";
    downloadLink.href = window.URL.createObjectURL(csvFile);
    downloadLink.style.display = "none";
    document.body.appendChild(downloadLink);
    downloadLink.click();
    document.body.removeChild(downloadLink);
}

// Search functionality
document.getElementById('searchInput').addEventListener('keyup', function() {
    const searchTerm = this.value.toLowerCase();
    const rows = document.querySelectorAll('#usersTable tbody tr');
    
    rows.forEach(row => {
        const text = row.textContent.toLowerCase();
        if (text.includes(searchTerm)) {
            row.style.display = '';
        } else {
            row.style.display = 'none';
        }
    });
});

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