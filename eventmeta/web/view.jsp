<%-- 
    Document   : view
    Created on : Dec 26, 2025, 1:50:11 AM
    Author     : Dell
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Users Management</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            background-color: #f5f5f5;
            padding-top: 20px;
        }
        .header {
            background: linear-gradient(135deg, #6a11cb 0%, #2575fc 100%);
            color: white;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 30px;
        }
        .user-card {
            background: white;
            border-radius: 10px;
            padding: 20px;
            margin-bottom: 15px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        .avatar {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background: #6a11cb;
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
            font-weight: bold;
        }
        .status-active {
            color: green;
            font-weight: bold;
        }
        .status-inactive {
            color: red;
            font-weight: bold;
        }
    </style>
</head>
<body>
    <div class="container">
        
        <!-- Header -->
        <div class="header">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <h1><i class="fas fa-users"></i> Users Management</h1>
                    <p class="mb-0">Manage system users</p>
                </div>
                <div>
                    <a href="dashboard.jsp" class="btn btn-light">
                        <i class="fas fa-home"></i> Dashboard
                    </a>
                </div>
            </div>
        </div>

        <!-- Messages -->
        <%
            String success = request.getParameter("success");
            String error = request.getParameter("error");
            
            if (success != null) {
        %>
        <div class="alert alert-success alert-dismissible fade show">
            <i class="fas fa-check-circle"></i> <%= success %>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
        <%
            }
            
            if (error != null) {
        %>
        <div class="alert alert-danger alert-dismissible fade show">
            <i class="fas fa-exclamation-circle"></i> <%= error %>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
        <%
            }
        %>

        <!-- User Cards -->
        <div class="row">
            <div class="col-md-12">
                <div class="card">
                    <div class="card-header">
                        <h5 class="mb-0">All Users</h5>
                    </div>
                    <div class="card-body">
                        
                        <%
                            // Test if JSP is working
                            out.println("<p class='text-success'><i class='fas fa-check'></i> JSP is working correctly</p>");
                            
                            // Try database connection
                            try {
                                // Test database connection
                                Class.forName("com.mysql.cj.jdbc.Driver");
                                out.println("<p class='text-success'><i class='fas fa-check'></i> MySQL Driver loaded</p>");
                                
                                // Create connection
                                java.sql.Connection conn = java.sql.DriverManager.getConnection(
                                    "jdbc:mysql://localhost:3306/testdb", "root", "");
                                
                                out.println("<p class='text-success'><i class='fas fa-check'></i> Database connected</p>");
                                
                                // Close connection
                                conn.close();
                                
                            } catch (ClassNotFoundException e) {
                                out.println("<div class='alert alert-warning'>");
                                out.println("<h5><i class='fas fa-exclamation-triangle'></i> MySQL Driver Missing</h5>");
                                out.println("<p>Please add MySQL Connector JAR to WEB-INF/lib folder</p>");
                                out.println("<p>Error: " + e.getMessage() + "</p>");
                                out.println("</div>");
                                
                                // Show sample data
                                out.println("<h6 class='mt-4'>Sample Users (Database not connected):</h6>");
                        %>
                        
                        <!-- Sample Data Table -->
                        <table class="table table-bordered mt-3">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Name</th>
                                    <th>Email</th>
                                    <th>Type</th>
                                    <th>Status</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td>1</td>
                                    <td>
                                        <div class="d-flex align-items-center">
                                            <div class="avatar me-3">J</div>
                                            <div>John Doe</div>
                                        </div>
                                    </td>
                                    <td>john@example.com</td>
                                    <td><span class="badge bg-primary">Admin</span></td>
                                    <td><span class="status-active">Active</span></td>
                                    <td>
                                        <a href="#" class="btn btn-sm btn-info">View</a>
                                        <a href="#" class="btn btn-sm btn-warning">Edit</a>
                                        <a href="#" class="btn btn-sm btn-danger">Delete</a>
                                    </td>
                                </tr>
                                <tr>
                                    <td>2</td>
                                    <td>
                                        <div class="d-flex align-items-center">
                                            <div class="avatar me-3">J</div>
                                            <div>Jane Smith</div>
                                        </div>
                                    </td>
                                    <td>jane@example.com</td>
                                    <td><span class="badge bg-success">User</span></td>
                                    <td><span class="status-active">Active</span></td>
                                    <td>
                                        <a href="#" class="btn btn-sm btn-info">View</a>
                                        <a href="#" class="btn btn-sm btn-warning">Edit</a>
                                        <a href="#" class="btn btn-sm btn-danger">Delete</a>
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                        
                        <%
                            } catch (java.sql.SQLException e) {
                                out.println("<div class='alert alert-danger'>");
                                out.println("<h5><i class='fas fa-database'></i> Database Error</h5>");
                                out.println("<p>Cannot connect to database. Error: " + e.getMessage() + "</p>");
                                out.println("<p>Check if MySQL is running on localhost:3306</p>");
                                out.println("</div>");
                            } catch (Exception e) {
                                out.println("<div class='alert alert-danger'>");
                                out.println("<h5><i class='fas fa-bug'></i> General Error</h5>");
                                out.println("<p>Error: " + e.getMessage() + "</p>");
                                out.println("</div>");
                            }
                        %>
                        
                    </div>
                </div>
            </div>
        </div>
        
        <!-- Footer -->
        <footer class="mt-5 text-center text-muted">
            <p>Users Management System &copy; 2024</p>
        </footer>
        
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <!-- Font Awesome -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/js/all.min.js"></script>
    
    <script>
        // Simple JavaScript for alerts
        setTimeout(function() {
            var alerts = document.querySelectorAll('.alert');
            alerts.forEach(function(alert) {
                var bsAlert = new bootstrap.Alert(alert);
                bsAlert.close();
            });
        }, 5000);
        
        // Confirm delete
        function confirmDelete(name) {
            return confirm("Are you sure you want to delete " + name + "?");
        }
    </script>
</body>
</html>