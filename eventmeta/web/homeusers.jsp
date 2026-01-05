<%-- 
    Document   : homeusers
    Created on : Dec 17, 2025, 3:05:33 AM
    Author     : Dell
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%
    HttpSession hs = request.getSession(false);
    if (hs == null || hs.getAttribute("naam") == null) {
        response.sendRedirect("index.html");
        return;
    }
    String name = (String) hs.getAttribute("naam");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>EventMeta | User Dashboard</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
        * { box-sizing: border-box; font-family: 'Segoe UI', sans-serif; }
        body { margin: 0; background: #f4f6fb; }
        header {
            background: linear-gradient(135deg, #4f46e5, #9333ea);
            color: #fff;
            padding: 20px 40px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        header h1 { margin: 0; font-size: 22px; }
        header a { color: #fff; text-decoration: none; font-weight: 600; }

        .container { display: flex; }
        .sidebar {
            width: 240px;
            background: #111827;
            min-height: 100vh;
            padding-top: 20px;
        }
        .sidebar a {
            display: block;
            padding: 14px 24px;
            color: #cbd5e1;
            text-decoration: none;
        }
        .sidebar a:hover { background: #1f2933; color: #fff; }

        .content { flex: 1; padding: 30px; }
        .welcome {
            background: #fff;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.08);
            margin-bottom: 25px;
        }
        .cards { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 20px; }
        .card {
            background: #fff;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.08);
        }
        .card h3 { margin-top: 0; color: #4f46e5; }
        .card p { color: #555; }
    </style>
</head>
<body>

<header>
    <h1>EventMeta Dashboard</h1>
    <div>Welcome, <strong><%= name %></strong> | <a href="userlogout">Logout</a></div>
</header>

<div class="container">
    <div class="sidebar">
        <a href="booking.html">Dashboard</a>
        <a href="userprofile.jsp">My Profile</a>
        <a href="userfetchingevent.jsp">My Events</a>
        <a href="userfetchingevent.jsp">Create Event</a>
        <a href="settings.jsp">Settings</a>
    </div>

    <div class="content">
        <div class="welcome">
            <h2>Welcome to EventMeta 🎉</h2>
            <p>Manage your events, track registrations, and explore new opportunities.</p>
        </div>

        <div class="cards">
            <div class="card">
                <h3>Total Events</h3>
                <p>5 Active Events</p>
            </div>
            <div class="card">
                <h3>Registrations</h3>
                <p>120 Users Registered</p>
            </div>
            <div class="card">
                <h3>Upcoming</h3>
                <p>2 Events This Week</p>
            </div>
            <div class="card">
                <h3>Status</h3>
                <p>Account Active</p>
            </div>
        </div>
    </div>
</div>

</body>
</html>
```
