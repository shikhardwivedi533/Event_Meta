<%-- 
    Document   : adminhome
    Created on : Dec 19, 2025, 3:23:40 AM
    Author     : Dell
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="jakarta.servlet.http.HttpSession" %>

<%
    HttpSession hs = request.getSession(false);
    if (hs == null || hs.getAttribute("naam") == null) {
        response.sendRedirect("index.html");
        return;
    }
    String adminName = (String) hs.getAttribute("naam");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: "Segoe UI", Arial, sans-serif;
            background: #f1f5f9;
        }

        /* ===== TOP BAR ===== */
        .topbar {
            height: 60px;
            background: #0f172a;
            color: white;
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 0 25px;
        }

        .topbar h2 {
            margin: 0;
            font-size: 20px;
        }

        .topbar .admin {
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .logout-btn {
            background: #ef4444;
            color: white;
            padding: 7px 15px;
            text-decoration: none;
            border-radius: 6px;
            font-size: 14px;
        }

        .logout-btn:hover {
            background: #dc2626;
        }

        /* ===== LAYOUT ===== */
        .layout {
            display: flex;
        }

        /* ===== SIDEBAR ===== */
        .sidebar {
            width: 230px;
            min-height: calc(100vh - 60px);
            background: #1e293b;
            padding-top: 20px;
        }

        .sidebar h3 {
            color: #e5e7eb;
            text-align: center;
            margin-bottom: 25px;
        }

        .sidebar a {
            display: block;
            color: #cbd5f5;
            padding: 12px 25px;
            text-decoration: none;
            font-size: 15px;
        }

        .sidebar a:hover {
            background: #334155;
            color: white;
        }

        /* ===== CONTENT ===== */
        .content {
            flex: 1;
            padding: 30px;
        }

        .cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 20px;
        }

        .card {
            background: white;
            border-radius: 10px;
            padding: 25px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.08);
        }

        .card h3 {
            margin: 0;
            font-size: 18px;
            color: #0f172a;
        }

        .card p {
            margin-top: 10px;
            color: #475569;
            font-size: 14px;
        }

        .welcome {
            margin-bottom: 30px;
        }

        .welcome h2 {
            margin: 0;
            font-size: 24px;
            color: #0f172a;
        }
    </style>
</head>

<body>

<!-- ===== TOP BAR ===== -->
<div class="topbar">
    <h2>EventMeta Admin</h2>
    <div class="admin">
        <span>Welcome, <b><%= adminName %></b></span>
        <a href="adminlogout" class="logout-btn">Logout</a>
    </div>
</div>

<!-- ===== MAIN LAYOUT ===== -->
<div class="layout">

    <!-- ===== SIDEBAR ===== -->
    <div class="sidebar">
        <h3>Admin Menu</h3>
        <a href="#">Dashboard</a>
        <a href="fetchevent.jsp">manage Events</a>
        <a href="manageevent.html">upload Events</a>
        <a href="profile.jsp">User Profiles</a>
        <a href="#">Reports</a>
        <a href="#">Settings</a>
    </div>

    <!-- ===== CONTENT ===== -->
    <div class="content">

        <div class="welcome">
            <h2>Dashboard Overview</h2>
            <p>Control and manage your system from one place.</p>
        </div>

        <div class="cards">
            <div class="card">
                <h3>👥 Users</h3>
                <p>View, edit and delete registered users.</p>
            </div>

            <div class="card">
                <h3>📅 Events</h3>
                <p>Create and manage all events.</p>
            </div>

            <div class="card">
                <h3>📊 Reports</h3>
                <p>System analytics and performance.</p>
            </div>

            <div class="card">
                <h3>⚙ Settings</h3>
                <p>Manage admin and system settings.</p>
            </div>
        </div>

    </div>
</div>

</body>
</html>
