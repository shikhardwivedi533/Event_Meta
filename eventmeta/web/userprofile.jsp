<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page import="java.sql.*" %>

<%
    // 设置响应头和字符编码
    response.setContentType("text/html;charset=UTF-8");
    
    // 获取要查看的用户ID（从URL参数获取）
    String userIdParam = request.getParameter("user_id");
    String currentUserId = null;
    
    // 检查当前用户是否登录
    HttpSession hs = request.getSession(false);
    boolean isLoggedIn = false;
    
    if (hs != null && hs.getAttribute("user_id") != null) {
        isLoggedIn = true;
        currentUserId = hs.getAttribute("user_id").toString();
    }
    
    // 如果没有传递user_id参数，使用当前登录用户的ID
    if (userIdParam == null || userIdParam.trim().isEmpty()) {
        if (isLoggedIn) {
            userIdParam = currentUserId;
        } else {
            // 未登录且没有指定用户ID，重定向到登录页
            response.sendRedirect("login.jsp");
            return;
        }
    }
    
    // 用户资料变量
    String userName = "User";
    String fullName = "Not Available";
    String email = "Not Available";
    String mobile = "Not Available";
    String address = "Not Available";
    String profileImage = "https://ui-avatars.com/api/?name=User&background=4f46e5&color=fff&size=128";
    String joinDate = "Not Available";
    String userRole = "User";
    String bio = "No bio available.";
    int totalEvents = 0;
    int attendingEvents = 0;
    int completedEvents = 0;
    
    // 数据库配置 - 根据您的环境修改这些值
    String dbUrl = "jdbc:mysql://localhost:3306/eventmeta_db";
    String dbUser = "root";
    String dbPassword = "password"; // 修改为您的密码
    
    // 默认连接成功状态
    boolean dbConnected = true;
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    try {
        // 加载MySQL驱动
        Class.forName("com.mysql.cj.jdbc.Driver");
        
        // 建立数据库连接
        conn = DriverManager.getConnection(dbUrl, dbUser, dbPassword);
        
        // 查询1：获取用户基本信息
        String userQuery = "SELECT username, full_name, email, mobile, address, profile_image, created_at, role, bio FROM users WHERE id = ?";
        pstmt = conn.prepareStatement(userQuery);
        pstmt.setInt(1, Integer.parseInt(userIdParam));
        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            userName = rs.getString("username");
            fullName = rs.getString("full_name");
            email = rs.getString("email");
            mobile = rs.getString("mobile");
            address = rs.getString("address");
            
            // 处理可能为null的字段
            if (fullName == null || fullName.trim().isEmpty()) fullName = userName;
            if (email == null || email.trim().isEmpty()) email = "Not Available";
            if (mobile == null || mobile.trim().isEmpty()) mobile = "Not Available";
            if (address == null || address.trim().isEmpty()) address = "Not Available";
            
            // 处理头像
            String img = rs.getString("profile_image");
            if (img != null && !img.trim().isEmpty()) {
                profileImage = img;
            } else {
                // 使用默认头像API
                profileImage = "https://ui-avatars.com/api/?name=" + userName + "&background=4f46e5&color=fff&size=128";
            }
            
            // 处理日期
            Timestamp joinTimestamp = rs.getTimestamp("created_at");
            if (joinTimestamp != null) {
                joinDate = new java.text.SimpleDateFormat("MMMM dd, yyyy").format(joinTimestamp);
            }
            
            // 其他字段
            String role = rs.getString("role");
            if (role != null && !role.trim().isEmpty()) userRole = role;
            
            String userBio = rs.getString("bio");
            if (userBio != null && !userBio.trim().isEmpty()) bio = userBio;
        } else {
            // 用户不存在
            userName = "User Not Found";
            fullName = "User Not Found";
            dbConnected = false;
        }
        
        rs.close();
        pstmt.close();
        
        // 查询2：获取用户的统计数据
        if (dbConnected) {
            // 总创建事件数
            String eventsQuery = "SELECT COUNT(*) as count FROM events WHERE created_by = ?";
            pstmt = conn.prepareStatement(eventsQuery);
            pstmt.setInt(1, Integer.parseInt(userIdParam));
            rs = pstmt.executeQuery();
            if (rs.next()) totalEvents = rs.getInt("count");
            rs.close();
            pstmt.close();
            
            // 参加中的事件数
            String attendingQuery = "SELECT COUNT(DISTINCT e.id) as count FROM events e JOIN event_participants ep ON e.id = ep.event_id WHERE ep.user_id = ? AND e.event_date >= CURDATE()";
            pstmt = conn.prepareStatement(attendingQuery);
            pstmt.setInt(1, Integer.parseInt(userIdParam));
            rs = pstmt.executeQuery();
            if (rs.next()) attendingEvents = rs.getInt("count");
            rs.close();
            pstmt.close();
            
            // 已完成事件数
            String completedQuery = "SELECT COUNT(DISTINCT e.id) as count FROM events e JOIN event_participants ep ON e.id = ep.event_id WHERE ep.user_id = ? AND e.event_date < CURDATE()";
            pstmt = conn.prepareStatement(completedQuery);
            pstmt.setInt(1, Integer.parseInt(userIdParam));
            rs = pstmt.executeQuery();
            if (rs.next()) completedEvents = rs.getInt("count");
            rs.close();
            pstmt.close();
        }
        
    } catch (ClassNotFoundException e) {
        e.printStackTrace();
        dbConnected = false;
    } catch (SQLException e) {
        e.printStackTrace();
        dbConnected = false;
    } catch (NumberFormatException e) {
        userName = "Invalid User ID";
        fullName = "Invalid User ID";
        dbConnected = false;
    } finally {
        // 关闭数据库资源
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
        try { if (conn != null) conn.close(); } catch (Exception e) {}
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= fullName %>'s Profile | EventMeta</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #4f46e5;
            --primary-dark: #4338ca;
            --secondary: #f0f4ff;
            --text: #333;
            --text-light: #666;
            --bg: #f8fafc;
            --white: #ffffff;
            --border: #e2e8f0;
            --success: #10b981;
            --warning: #f59e0b;
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Poppins', sans-serif;
            background-color: var(--bg);
            color: var(--text);
            line-height: 1.6;
        }
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }
        
        /* 顶部导航栏 */
        .navbar {
            background: var(--white);
            border-radius: 12px;
            padding: 15px 25px;
            margin-bottom: 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
        }
        
        .logo {
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 22px;
            font-weight: 700;
            color: var(--primary);
            text-decoration: none;
        }
        
        .logo i {
            font-size: 26px;
        }
        
        .nav-links {
            display: flex;
            gap: 25px;
            align-items: center;
        }
        
        .nav-links a {
            color: var(--text-light);
            text-decoration: none;
            font-weight: 500;
            transition: color 0.3s;
        }
        
        .nav-links a:hover {
            color: var(--primary);
        }
        
        .btn {
            padding: 10px 22px;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
            border: none;
            font-size: 15px;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }
        
        .btn-primary {
            background: var(--primary);
            color: var(--white);
        }
        
        .btn-primary:hover {
            background: var(--primary-dark);
            transform: translateY(-2px);
        }
        
        .btn-secondary {
            background: var(--secondary);
            color: var(--primary);
            border: 1px solid var(--primary);
        }
        
        .btn-secondary:hover {
            background: var(--primary);
            color: var(--white);
        }
        
        /* 用户资料主体 */
        .profile-header {
            background: var(--white);
            border-radius: 16px;
            padding: 40px;
            margin-bottom: 30px;
            display: flex;
            gap: 40px;
            align-items: center;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.06);
        }
        
        .avatar-container {
            position: relative;
        }
        
        .avatar {
            width: 150px;
            height: 150px;
            border-radius: 50%;
            object-fit: cover;
            border: 5px solid var(--secondary);
        }
        
        .role-badge {
            position: absolute;
            bottom: 10px;
            right: 0;
            background: var(--primary);
            color: var(--white);
            padding: 5px 15px;
            border-radius: 20px;
            font-size: 14px;
            font-weight: 600;
        }
        
        .profile-info h1 {
            font-size: 32px;
            margin-bottom: 8px;
            color: var(--text);
        }
        
        .profile-info .username {
            color: var(--text-light);
            font-size: 18px;
            margin-bottom: 15px;
        }
        
        .profile-info .bio {
            max-width: 600px;
            margin: 20px 0;
            color: var(--text-light);
            font-size: 16px;
        }
        
        .contact-info {
            display: flex;
            gap: 30px;
            margin-top: 20px;
            flex-wrap: wrap;
        }
        
        .contact-item {
            display: flex;
            align-items: center;
            gap: 10px;
            color: var(--text-light);
        }
        
        .contact-item i {
            color: var(--primary);
            font-size: 18px;
        }
        
        /* 统计卡片 */
        .stats-section {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 25px;
            margin-bottom: 30px;
        }
        
        .stat-card {
            background: var(--white);
            border-radius: 12px;
            padding: 25px;
            text-align: center;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
            transition: transform 0.3s;
        }
        
        .stat-card:hover {
            transform: translateY(-5px);
        }
        
        .stat-icon {
            font-size: 36px;
            color: var(--primary);
            margin-bottom: 15px;
        }
        
        .stat-number {
            font-size: 36px;
            font-weight: 700;
            color: var(--text);
            margin-bottom: 5px;
        }
        
        .stat-label {
            color: var(--text-light);
            font-size: 15px;
        }
        
        /* 详细信息卡片 */
        .details-section {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 25px;
            margin-bottom: 30px;
        }
        
        .detail-card {
            background: var(--white);
            border-radius: 12px;
            padding: 30px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
        }
        
        .detail-card h3 {
            display: flex;
            align-items: center;
            gap: 10px;
            color: var(--primary);
            margin-bottom: 20px;
            font-size: 20px;
        }
        
        .detail-card h3 i {
            font-size: 22px;
        }
        
        .detail-item {
            margin-bottom: 18px;
            padding-bottom: 18px;
            border-bottom: 1px solid var(--border);
        }
        
        .detail-item:last-child {
            border-bottom: none;
            margin-bottom: 0;
            padding-bottom: 0;
        }
        
        .detail-label {
            font-weight: 600;
            color: var(--text);
            margin-bottom: 5px;
            display: block;
        }
        
        .detail-value {
            color: var(--text-light);
        }
        
        /* 行动按钮区域 */
        .actions-section {
            background: var(--white);
            border-radius: 12px;
            padding: 30px;
            text-align: center;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
        }
        
        .actions-section h3 {
            margin-bottom: 25px;
            color: var(--text);
        }
        
        .action-buttons {
            display: flex;
            justify-content: center;
            gap: 20px;
            flex-wrap: wrap;
        }
        
        /* 响应式设计 */
        @media (max-width: 768px) {
            .profile-header {
                flex-direction: column;
                text-align: center;
                padding: 30px 20px;
            }
            
            .contact-info {
                justify-content: center;
            }
            
            .nav-links {
                display: none;
            }
            
            .navbar {
                justify-content: center;
            }
            
            .action-buttons {
                flex-direction: column;
            }
            
            .action-buttons .btn {
                width: 100%;
                justify-content: center;
            }
        }
        
        /* 错误状态 */
        .error-state {
            background: var(--white);
            border-radius: 12px;
            padding: 60px 40px;
            text-align: center;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
        }
        
        .error-icon {
            font-size: 64px;
            color: #e74c3c;
            margin-bottom: 20px;
        }
        
        .error-state h2 {
            color: var(--text);
            margin-bottom: 15px;
        }
        
        .error-state p {
            color: var(--text-light);
            margin-bottom: 30px;
            max-width: 500px;
            margin-left: auto;
            margin-right: auto;
        }
    </style>
</head>
<body>
    <div class="container">
        <!-- 顶部导航栏 -->
        <nav class="navbar">
            <a href="homeusers.jsp" class="logo">
                <i class="fas fa-calendar-alt"></i>
                <span>EventMeta</span>
            </a>
            
            <div class="nav-links">
                <a href="homeusers.jsp"><i class="fas fa-home"></i> Home</a>
                <a href="events.jsp"><i class="fas fa-calendar"></i> Events</a>
                <a href="createEvent.jsp"><i class="fas fa-plus-circle"></i> Create</a>
                <% if (isLoggedIn && userIdParam.equals(currentUserId)) { %>
                    <a href="userprofile.jsp?user_id=<%= currentUserId %>" class="btn btn-secondary">
                        <i class="fas fa-user"></i> My Profile
                    </a>
                <% } else if (isLoggedIn) { %>
                    <a href="userprofile.jsp?user_id=<%= currentUserId %>" class="btn btn-secondary">
                        <i class="fas fa-user"></i> Switch to My Profile
                    </a>
                <% } %>
                
                <% if (isLoggedIn) { %>
                    <a href="userlogout" class="btn btn-primary">
                        <i class="fas fa-sign-out-alt"></i> Logout
                    </a>
                <% } else { %>
                    <a href="login.jsp" class="btn btn-primary">
                        <i class="fas fa-sign-in-alt"></i> Login
                    </a>
                <% } %>
            </div>
        </nav>
        
        <% if (!dbConnected) { %>
            <!-- 错误状态显示 -->
            <div class="error-state">
                <div class="error-icon">
                    <i class="fas fa-exclamation-triangle"></i>
                </div>
                <h2>User Profile Not Found</h2>
                <p>The user you are looking for does not exist or there was an error connecting to the database.</p>
                <div class="action-buttons">
                    <a href="homeusers.jsp" class="btn btn-primary">
                        <i class="fas fa-home"></i> Return to Home
                    </a>
                    <% if (isLoggedIn) { %>
                        <a href="userprofile.jsp" class="btn btn-secondary">
                            <i class="fas fa-user"></i> View My Profile
                        </a>
                    <% } %>
                </div>
            </div>
        <% } else { %>
            <!-- 用户资料内容 -->
            <div class="profile-header">
                <div class="avatar-container">
                    <img src="<%= profileImage %>" alt="<%= fullName %>" class="avatar">
                    <div class="role-badge"><%= userRole %></div>
                </div>
                
                <div class="profile-info">
                    <h1><%= fullName %></h1>
                    <div class="username">@<%= userName %></div>
                    
                    <div class="bio">
                        <%= bio %>
                    </div>
                    
                    <div class="contact-info">
                        <div class="contact-item">
                            <i class="fas fa-envelope"></i>
                            <span><%= email %></span>
                        </div>
                        
                        <div class="contact-item">
                            <i class="fas fa-phone"></i>
                            <span><%= mobile %></span>
                        </div>
                        
                        <div class="contact-item">
                            <i class="fas fa-calendar-plus"></i>
                            <span>Joined <%= joinDate %></span>
                        </div>
                        
                        <% if (address != null && !address.equals("Not Available")) { %>
                        <div class="contact-item">
                            <i class="fas fa-map-marker-alt"></i>
                            <span><%= address %></span>
                        </div>
                        <% } %>
                    </div>
                </div>
            </div>
            
            <!-- 用户统计数据 -->
            <div class="stats-section">
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-calendar-plus"></i>
                    </div>
                    <div class="stat-number"><%= totalEvents %></div>
                    <div class="stat-label">Events Created</div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-users"></i>
                    </div>
                    <div class="stat-number"><%= attendingEvents %></div>
                    <div class="stat-label">Currently Attending</div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-check-circle"></i>
                    </div>
                    <div class="stat-number"><%= completedEvents %></div>
                    <div class="stat-label">Events Completed</div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-star"></i>
                    </div>
                    <div class="stat-number"><%= totalEvents + attendingEvents + completedEvents %></div>
                    <div class="stat-label">Total Activities</div>
                </div>
            </div>
            
            <!-- 详细信息 -->
            <div class="details-section">
                <div class="detail-card">
                    <h3><i class="fas fa-id-card"></i> Personal Information</h3>
                    
                    <div class="detail-item">
                        <span class="detail-label">Full Name</span>
                        <div class="detail-value"><%= fullName %></div>
                    </div>
                    
                    <div class="detail-item">
                        <span class="detail-label">Username</span>
                        <div class="detail-value">@<%= userName %></div>
                    </div>
                    
                    <div class="detail-item">
                        <span class="detail-label">Email Address</span>
                        <div class="detail-value"><%= email %></div>
                    </div>
                    
                    <div class="detail-item">
                        <span class="detail-label">Phone Number</span>
                        <div class="detail-value"><%= mobile %></div>
                    </div>
                </div>
                
                <div class="detail-card">
                    <h3><i class="fas fa-map-marker-alt"></i> Location Information</h3>
                    
                    <div class="detail-item">
                        <span class="detail-label">Address</span>
                        <div class="detail-value"><%= address %></div>
                    </div>
                    
                    <div class="detail-item">
                        <span class="detail-label">Member Since</span>
                        <div class="detail-value"><%= joinDate %></div>
                    </div>
                    
                    <div class="detail-item">
                        <span class="detail-label">User Role</span>
                        <div class="detail-value"><%= userRole %></div>
                    </div>
                    
                    <div class="detail-item">
                        <span class="detail-label">User ID</span>
                        <div class="detail-value">#<%= userIdParam %></div>
                    </div>
                </div>
            </div>
            
            <!-- 行动按钮 -->
            <div class="actions-section">
                <h3>Profile Actions</h3>
                <div class="action-buttons">
                    <% if (isLoggedIn && userIdParam.equals(currentUserId)) { %>
                        <button class="btn btn-primary" onclick="location.href='editprofile.jsp'">
                            <i class="fas fa-edit"></i> Edit My Profile
                        </button>
                        
                        <button class="btn btn-secondary" onclick="location.href='events.jsp?user_id=<%= userIdParam %>'">
                            <i class="fas fa-calendar-alt"></i> View My Events
                        </button>
                    <% } else { %>
                        <button class="btn btn-primary" onclick="location.href='message.jsp?to_user=<%= userIdParam %>'">
                            <i class="fas fa-envelope"></i> Send Message
                        </button>
                        
                        <button class="btn btn-secondary" onclick="location.href='events.jsp?created_by=<%= userIdParam %>'">
                            <i class="fas fa-calendar-alt"></i> View User's Events
                        </button>
                    <% } %>
                    
                    <button class="btn btn-secondary" onclick="window.print()">
                        <i class="fas fa-print"></i> Print Profile
                    </button>
                </div>
            </div>
        <% } %>
    </div>
    
    <script>
        // 简单的页面交互
        document.addEventListener('DOMContentLoaded', function() {
            // 添加一些动态效果
            const statCards = document.querySelectorAll('.stat-card');
            statCards.forEach(card => {
                card.addEventListener('mouseenter', function() {
                    this.style.boxShadow = '0 8px 25px rgba(79, 70, 229, 0.15)';
                });
                
                card.addEventListener('mouseleave', function() {
                    this.style.boxShadow = '0 4px 12px rgba(0, 0, 0, 0.05)';
                });
            });
            
            // 打印按钮提示
            const printBtn = document.querySelector('button[onclick="window.print()"]');
            if (printBtn) {
                printBtn.addEventListener('click', function() {
                    console.log('Printing profile of <%= fullName %>');
                });
            }
        });
    </script>
</body>
</html>