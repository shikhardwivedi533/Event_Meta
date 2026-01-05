<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    String userId = (String) session.getAttribute("userId");
    if(userId == null) userId = "guest";
    
    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;
    
    java.util.List<java.util.Map<String, String>> events = new java.util.ArrayList<>();
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/eventmeta_pro", "root", "root");
        stmt = conn.createStatement();
        rs = stmt.executeQuery("SELECT id, event_name, city, venue, event_date, show_in, poster, ticket_price FROM events ORDER BY event_date DESC");
        
        while(rs.next()) {
            java.util.Map<String, String> event = new java.util.HashMap<>();
            event.put("id", rs.getString("id"));
            event.put("name", rs.getString("event_name"));
            event.put("city", rs.getString("city"));
            event.put("venue", rs.getString("venue"));
            event.put("date", rs.getString("event_date"));
            event.put("time", rs.getString("show_in"));
            event.put("poster", rs.getString("poster"));
            event.put("price", rs.getString("ticket_price"));
            events.add(event);
        }
    } catch(Exception e) {
        e.printStackTrace();
    } finally {
        try { if(rs != null) rs.close(); } catch(Exception e) {}
        try { if(stmt != null) stmt.close(); } catch(Exception e) {}
        try { if(conn != null) conn.close(); } catch(Exception e) {}
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Event Booking System</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            margin: 0;
            padding: 0;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
        }
        
        .container {
            max-width: 1400px;
            margin: 0 auto;
            background: white;
            border-radius: 15px;
            overflow: hidden;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            margin-top: 20px;
            margin-bottom: 20px;
        }
        
        .header {
            background: linear-gradient(135deg, #2c3e50 0%, #3498db 100%);
            color: white;
            padding: 25px 40px;
            position: relative;
        }
        
        .header h1 {
            margin: 0;
            font-size: 2.5em;
            font-weight: 600;
        }
        
        .user-info {
            position: absolute;
            top: 25px;
            right: 40px;
            display: flex;
            align-items: center;
            gap: 15px;
        }
        
        .logout-btn {
            background: #ef4444;
            color: white;
            padding: 8px 20px;
            border-radius: 25px;
            text-decoration: none;
            font-weight: 600;
            transition: all 0.3s;
        }
        
        .logout-btn:hover {
            background: #dc2626;
            transform: translateY(-2px);
        }
        
        .search-box {
            padding: 25px 40px;
            background: #f8fafc;
            border-bottom: 1px solid #e5e7eb;
        }
        
        .search-input {
            width: 100%;
            padding: 15px 20px;
            border: 2px solid #e5e7eb;
            border-radius: 10px;
            font-size: 16px;
            transition: all 0.3s;
        }
        
        .search-input:focus {
            outline: none;
            border-color: #667eea;
            box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
        }
        
        .main {
            display: flex;
            min-height: 700px;
        }
        
        .events-side {
            width: 350px;
            border-right: 1px solid #e5e7eb;
            overflow-y: auto;
            max-height: 700px;
            background: #f8fafc;
        }
        
        .booking-side {
            flex: 1;
            padding: 30px;
            background: white;
        }
        
        .event-item {
            padding: 20px;
            border-bottom: 1px solid #e5e7eb;
            cursor: pointer;
            display: flex;
            gap: 15px;
            align-items: center;
            transition: all 0.3s;
        }
        
        .event-item:hover {
            background: white;
            transform: translateX(5px);
        }
        
        .event-item.active {
            background: white;
            border-left: 5px solid #667eea;
            box-shadow: 0 5px 15px rgba(102, 126, 234, 0.1);
        }
        
        .event-img {
            width: 80px;
            height: 80px;
            object-fit: cover;
            border-radius: 10px;
        }
        
        .event-info h4 {
            margin: 0 0 8px 0;
            color: #1f2937;
            font-size: 16px;
            font-weight: 600;
        }
        
        .event-meta {
            color: #6b7280;
            font-size: 13px;
            margin-bottom: 5px;
            display: flex;
            align-items: center;
            gap: 5px;
        }
        
        .event-price {
            color: #10b981;
            font-weight: bold;
            font-size: 16px;
        }
        
        .event-display {
            background: linear-gradient(135deg, #f8fafc 0%, #e5e7eb 100%);
            padding: 30px;
            border-radius: 15px;
            margin-bottom: 30px;
            border: 1px solid #e5e7eb;
        }
        
        .main-event-img {
            width: 100%;
            height: 300px;
            object-fit: cover;
            border-radius: 10px;
            margin-bottom: 20px;
            border: 3px solid white;
            box-shadow: 0 10px 25px rgba(0,0,0,0.1);
        }
        
        .seat-section {
            background: white;
            padding: 30px;
            border-radius: 15px;
            border: 1px solid #e5e7eb;
            margin-bottom: 30px;
        }
        
        .stage {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            text-align: center;
            padding: 15px;
            margin-bottom: 30px;
            border-radius: 10px;
            font-weight: bold;
            font-size: 18px;
            letter-spacing: 2px;
        }
        
        .seats-container {
            display: flex;
            flex-direction: column;
            gap: 10px;
            margin-bottom: 30px;
        }
        
        .seat-row {
            display: flex;
            justify-content: center;
            gap: 8px;
        }
        
        .row-label {
            width: 30px;
            font-weight: bold;
            color: #374151;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .seat {
            width: 45px;
            height: 45px;
            background: #10b981;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: bold;
            cursor: pointer;
            font-size: 13px;
            transition: all 0.3s;
            border: 2px solid transparent;
        }
        
        .seat:hover {
            transform: scale(1.1);
            box-shadow: 0 5px 15px rgba(16, 185, 129, 0.4);
        }
        
        .seat.selected {
            background: #2563eb;
            transform: scale(1.1);
            box-shadow: 0 5px 15px rgba(37, 99, 235, 0.4);
        }
        
        .seat.booked {
            background: #ef4444;
            cursor: not-allowed;
            opacity: 0.7;
        }
        
        .legend {
            display: flex;
            gap: 30px;
            justify-content: center;
            margin-bottom: 30px;
            padding: 20px;
            background: #f8fafc;
            border-radius: 10px;
        }
        
        .legend-item {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 14px;
            font-weight: 500;
        }
        
        .legend-box {
            width: 20px;
            height: 20px;
            border-radius: 5px;
        }
        
        .selected-seats {
            background: #e0f2fe;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 20px;
            border: 2px dashed #0ea5e9;
        }
        
        .payment-section {
            background: white;
            padding: 30px;
            border-radius: 15px;
            border: 1px solid #e5e7eb;
            margin-bottom: 30px;
        }
        
        .payment-tabs {
            display: flex;
            gap: 10px;
            margin-bottom: 30px;
            border-bottom: 1px solid #e5e7eb;
            padding-bottom: 20px;
        }
        
        .tab-btn {
            padding: 12px 30px;
            background: #f8fafc;
            border: 1px solid #e5e7eb;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
            transition: all 0.3s;
        }
        
        .tab-btn.active {
            background: #2563eb;
            color: white;
            border-color: #2563eb;
        }
        
        .payment-form {
            display: none;
        }
        
        .payment-form.active {
            display: block;
            animation: fadeIn 0.5s ease;
        }
        
        .form-group {
            margin-bottom: 20px;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #374151;
            font-weight: 500;
        }
        
        .form-input {
            width: 100%;
            padding: 12px 15px;
            border: 2px solid #e5e7eb;
            border-radius: 8px;
            font-size: 15px;
            transition: all 0.3s;
        }
        
        .form-input:focus {
            outline: none;
            border-color: #667eea;
            box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
        }
        
        .row {
            display: flex;
            gap: 20px;
        }
        
        .col {
            flex: 1;
        }
        
        .wallet-option {
            padding: 15px;
            background: #f8fafc;
            border: 1px solid #e5e7eb;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            gap: 10px;
            justify-content: center;
        }
        
        .wallet-option:hover {
            background: #e5e7eb;
        }
        
        .wallet-option.selected {
            border: 2px solid #2563eb;
            background: #dbeafe;
        }
        
        .summary {
            background: linear-gradient(135deg, #f8fafc 0%, #e5e7eb 100%);
            padding: 30px;
            border-radius: 15px;
            border: 1px solid #e5e7eb;
            margin-bottom: 30px;
        }
        
        .summary-row {
            display: flex;
            justify-content: space-between;
            margin-bottom: 15px;
            padding-bottom: 15px;
            border-bottom: 1px dashed #d1d5db;
        }
        
        .summary-row.total {
            font-size: 24px;
            font-weight: bold;
            color: #1f2937;
            border-bottom: none;
            padding-top: 15px;
            border-top: 2px solid #d1d5db;
        }
        
        .book-btn {
            width: 100%;
            padding: 20px;
            background: linear-gradient(135deg, #10b981 0%, #34d399 100%);
            color: white;
            border: none;
            border-radius: 12px;
            font-size: 20px;
            font-weight: bold;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .book-btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 25px rgba(16, 185, 129, 0.4);
        }
        
        .book-btn:disabled {
            background: #9ca3af;
            cursor: not-allowed;
            transform: none;
            box-shadow: none;
        }
        
        .no-event {
            text-align: center;
            padding: 100px 20px;
            color: #6b7280;
        }
        
        .no-event h3 {
            font-size: 28px;
            margin-bottom: 15px;
            color: #374151;
        }
        
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        @media (max-width: 1024px) {
            .main {
                flex-direction: column;
            }
            
            .events-side {
                width: 100%;
                max-height: 400px;
            }
            
            .row {
                flex-direction: column;
            }
        }
    </style>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body>
    <div class="container">
        <!-- Header -->
        <div class="header">
            <h1><i class="fas fa-calendar-check"></i> Event Booking System</h1>
            <div class="user-info">
                <span><i class="fas fa-user"></i> <%= userId %></span>
                <a href="logoutbookevent" class="logout-btn">
                    <i class="fas fa-sign-out-alt"></i> Logout
                </a>
            </div>
        </div>
        
        <!-- Search -->
        <div class="search-box">
            <input type="text" id="search" class="search-input" placeholder="🔍 Search events by name or city...">
        </div>
        
        <div class="main">
            <!-- Left: Events List -->
            <div class="events-side">
                <% if(events.isEmpty()) { %>
                    <div style="padding: 40px; text-align: center; color: #6b7280;">
                        <i class="fas fa-calendar-times" style="font-size: 48px; margin-bottom: 20px; color: #9ca3af;"></i>
                        <h3>No Events Available</h3>
                        <p>Check back later for upcoming events</p>
                    </div>
                <% } else { %>
                    <% for(java.util.Map<String, String> event : events) { %>
                    <div class="event-item" onclick="selectEvent(this, 
                        '<%= event.get("id") %>',
                        '<%= event.get("name").replace("'", "\\'") %>',
                        '<%= event.get("date") %>',
                        '<%= event.get("time") %>',
                        '<%= event.get("venue") %>',
                        '<%= event.get("city") %>',
                        '<%= event.get("price") %>',
                        '<%= event.get("poster") != null ? event.get("poster") : "" %>'
                    )">
                        <% 
                            String imgUrl;
                            if(event.get("poster") != null && !event.get("poster").isEmpty()) {
                                if(event.get("poster").startsWith("http")) {
                                    imgUrl = event.get("poster");
                                } else if(event.get("poster").startsWith("uploads")) {
                                    imgUrl = event.get("poster");
                                } else {
                                    imgUrl = "uploads/" + event.get("poster");
                                }
                            } else {
                                imgUrl = "https://via.placeholder.com/100x100/667eea/ffffff?text=Event";
                            }
                        %>
                        <img src="<%= imgUrl %>" class="event-img" alt="Event">
                        <div class="event-info">
                            <h4><%= event.get("name") %></h4>
                            <div class="event-meta">
                                <i class="fas fa-calendar"></i> <%= event.get("date") %>
                            </div>
                            <div class="event-meta">
                                <i class="fas fa-map-marker-alt"></i> <%= event.get("city") %>
                            </div>
                            <div class="event-price">₹<%= event.get("price") %></div>
                        </div>
                    </div>
                    <% } %>
                <% } %>
            </div>
            
            <!-- Right: Booking -->
            <div class="booking-side">
                <div id="noEvent" class="no-event">
                    <i class="fas fa-hand-pointer" style="font-size: 64px; color: #667eea; margin-bottom: 20px;"></i>
                    <h3>Select an Event</h3>
                    <p>Choose an event from the left panel to start booking</p>
                </div>
                
                <div id="bookingSection" style="display: none;">
                    <!-- Event Display -->
                    <div class="event-display">
                        <img id="mainImage" class="main-event-img" src="" alt="Event">
                        <div style="display: flex; justify-content: space-between; align-items: start;">
                            <div>
                                <h2 id="eventName" style="margin: 0 0 10px 0; color: #1f2937;"></h2>
                                <div style="display: flex; gap: 20px; color: #6b7280;">
                                    <div><i class="fas fa-calendar"></i> <span id="eventDate"></span></div>
                                    <div><i class="fas fa-clock"></i> <span id="eventTime"></span></div>
                                    <div><i class="fas fa-map-marker-alt"></i> <span id="eventVenue"></span></div>
                                </div>
                            </div>
                            <div style="font-size: 28px; font-weight: bold; color: #10b981;">
                                ₹<span id="eventPrice">0</span>
                            </div>
                        </div>
                    </div>
                    
                    <!-- Seat Selection -->
                    <div class="seat-section">
                        <h3 style="margin: 0 0 25px 0; color: #1f2937;">
                            <i class="fas fa-chair"></i> Select Your Seats
                        </h3>
                        
                        <div class="stage">
                            <i class="fas fa-play-circle"></i> STAGE AREA
                        </div>
                        
                        <div class="legend">
                            <div class="legend-item">
                                <div class="legend-box" style="background: #10b981;"></div>
                                <span>Available</span>
                            </div>
                            <div class="legend-item">
                                <div class="legend-box" style="background: #2563eb;"></div>
                                <span>Selected</span>
                            </div>
                            <div class="legend-item">
                                <div class="legend-box" style="background: #ef4444;"></div>
                                <span>Booked</span>
                            </div>
                        </div>
                        
                        <div class="seats-container" id="seatsContainer">
                            <!-- Seats will load here - ALL AVAILABLE INITIALLY -->
                        </div>
                        
                        <div class="selected-seats">
                            <h4 style="margin: 0 0 15px 0; color: #1f2937;">
                                <i class="fas fa-check-circle"></i> Selected Seats
                            </h4>
                            <div id="selectedList" style="font-size: 16px; color: #6b7280;">
                                No seats selected yet
                            </div>
                        </div>
                    </div>
                    
                    <!-- Payment Section -->
                    <div class="payment-section">
                        <h3 style="margin: 0 0 25px 0; color: #1f2937;">
                            <i class="fas fa-credit-card"></i> Payment Method
                        </h3>
                        
                        <div class="payment-tabs">
                            <button class="tab-btn active" onclick="showPaymentTab('card')">
                                <i class="fas fa-credit-card"></i> Credit/Debit Card
                            </button>
                            <button class="tab-btn" onclick="showPaymentTab('upi')">
                                <i class="fas fa-mobile-alt"></i> UPI
                            </button>
                            <button class="tab-btn" onclick="showPaymentTab('wallet')">
                                <i class="fas fa-wallet"></i> Wallet
                            </button>
                        </div>
                        
                        <!-- Card Payment -->
                        <div id="cardPayment" class="payment-form active">
                            <div class="form-group">
                                <label for="cardNumber">Card Number</label>
                                <input type="text" id="cardNumber" class="form-input" placeholder="1234 5678 9012 3456" maxlength="19">
                            </div>
                            <div class="row">
                                <div class="col">
                                    <div class="form-group">
                                        <label for="expiryDate">Expiry Date</label>
                                        <input type="text" id="expiryDate" class="form-input" placeholder="MM/YY" maxlength="5">
                                    </div>
                                </div>
                                <div class="col">
                                    <div class="form-group">
                                        <label for="cvv">CVV</label>
                                        <input type="password" id="cvv" class="form-input" placeholder="123" maxlength="3">
                                    </div>
                                </div>
                            </div>
                            <div class="form-group">
                                <label for="cardName">Name on Card</label>
                                <input type="text" id="cardName" class="form-input" placeholder="John Doe">
                            </div>
                        </div>
                        
                        <!-- UPI Payment -->
                        <div id="upiPayment" class="payment-form">
                            <div class="form-group">
                                <label for="upiId">UPI ID</label>
                                <input type="text" id="upiId" class="form-input" placeholder="username@upi">
                            </div>
                            <div style="text-align: center; padding: 20px; background: #f8fafc; border-radius: 10px; margin-top: 20px;">
                                <p style="color: #6b7280; margin-bottom: 15px;">Or scan QR code</p>
                                <div style="width: 150px; height: 150px; background: #667eea; margin: 0 auto; border-radius: 10px; display: flex; align-items: center; justify-content: center; color: white;">
                                    <i class="fas fa-qrcode" style="font-size: 60px;"></i>
                                </div>
                            </div>
                        </div>
                        
                        <!-- Wallet Payment -->
                        <div id="walletPayment" class="payment-form">
                            <div style="display: grid; grid-template-columns: repeat(2, 1fr); gap: 15px; margin-bottom: 20px;">
                                <button class="wallet-option" onclick="selectWallet(this, 'paytm')">
                                    <i class="fas fa-wallet" style="color: #00baf2;"></i> Paytm
                                </button>
                                <button class="wallet-option" onclick="selectWallet(this, 'phonepe')">
                                    <i class="fas fa-wallet" style="color: #5f259f;"></i> PhonePe
                                </button>
                                <button class="wallet-option" onclick="selectWallet(this, 'googlepay')">
                                    <i class="fab fa-google-pay" style="color: #4285f4;"></i> Google Pay
                                </button>
                                <button class="wallet-option" onclick="selectWallet(this, 'amazonpay')">
                                    <i class="fab fa-amazon-pay" style="color: #ff9900;"></i> Amazon Pay
                                </button>
                            </div>
                            <div class="form-group">
                                <label for="walletNumber">Mobile Number</label>
                                <input type="text" id="walletNumber" class="form-input" placeholder="Enter mobile number">
                            </div>
                        </div>
                    </div>
                    
                    <!-- Summary -->
                    <div class="summary">
                        <h3 style="margin: 0 0 25px 0; color: #1f2937;">
                            <i class="fas fa-receipt"></i> Booking Summary
                        </h3>
                        <div class="summary-row">
                            <span>Event Ticket Price</span>
                            <span>₹<span id="summaryPrice">0</span></span>
                        </div>
                        <div class="summary-row">
                            <span>Number of Seats</span>
                            <span id="summarySeats">0</span>
                        </div>
                        <div class="summary-row">
                            <span>Service Fee</span>
                            <span>₹<span id="serviceFee">0</span></span>
                        </div>
                        <div class="summary-row">
                            <span>Tax (18%)</span>
                            <span>₹<span id="taxAmount">0</span></span>
                        </div>
                        <div class="summary-row total">
                            <span>Total Amount</span>
                            <span>₹<span id="totalAmount">0</span></span>
                        </div>
                    </div>
                    
                    <!-- Book Button -->
                    <button class="book-btn" id="bookBtn" onclick="proceedToPayment()" disabled>
                        <i class="fas fa-lock"></i> PROCEED TO PAYMENT
                    </button>
                </div>
            </div>
        </div>
    </div>

    <script>
        let currentEvent = null;
        let selectedSeats = [];
        let paymentMethod = 'card';
        let selectedWallet = null;
        let bookedSeats = []; // Track booked seats
        
        // Search function
        document.getElementById('search').addEventListener('input', function() {
            const searchTerm = this.value.toLowerCase();
            const events = document.querySelectorAll('.event-item');
            
            events.forEach(event => {
                const name = event.querySelector('h4').textContent.toLowerCase();
                const metaElements = event.querySelectorAll('.event-meta');
                const city = metaElements[1] ? metaElements[1].textContent.toLowerCase() : '';
                
                if(name.includes(searchTerm) || city.includes(searchTerm)) {
                    event.style.display = 'flex';
                } else {
                    event.style.display = 'none';
                }
            });
        });
        
        // Event selection
        function selectEvent(element, id, name, date, time, venue, city, price, poster) {
            // Remove active class from all events
            document.querySelectorAll('.event-item').forEach(item => {
                item.classList.remove('active');
            });
            
            // Add active class to clicked event
            element.classList.add('active');
            
            // Set current event
            currentEvent = {
                id: id,
                name: name,
                date: date,
                time: time,
                venue: venue,
                city: city,
                price: parseFloat(price)
            };
            
            // Show booking section
            document.getElementById('noEvent').style.display = 'none';
            document.getElementById('bookingSection').style.display = 'block';
            
            // Update event info
            document.getElementById('eventName').textContent = name;
            document.getElementById('eventDate').textContent = date;
            document.getElementById('eventTime').textContent = time;
            document.getElementById('eventVenue').textContent = venue + ', ' + city;
            document.getElementById('eventPrice').textContent = price;
            
            // Update image
            const imgElement = document.getElementById('mainImage');
            if(poster && poster.trim() !== '') {
                imgElement.src = poster.startsWith('http') ? poster : 
                               (poster.startsWith('uploads') ? poster : 'uploads/' + poster);
            } else {
                imgElement.src = 'https://via.placeholder.com/800x400/667eea/ffffff?text=' + encodeURIComponent(name);
            }
            
            // Reset and generate new seats (ALL AVAILABLE)
            resetSeats();
            // Reset payment
            resetPayment();
            // Update summary
            updateDisplay();
        }
        
        function resetSeats() {
            const container = document.getElementById('seatsContainer');
            container.innerHTML = '';
            selectedSeats = [];
            
            // Create 6 rows (A-F) x 10 seats each - ALL AVAILABLE
            for(let row = 0; row < 6; row++) {
                const rowDiv = document.createElement('div');
                rowDiv.className = 'seat-row';
                
                const rowLabel = document.createElement('div');
                rowLabel.className = 'row-label';
                rowLabel.textContent = String.fromCharCode(65 + row);
                rowDiv.appendChild(rowLabel);
                
                for(let num = 1; num <= 10; num++) {
                    const seatId = String.fromCharCode(65 + row) + num;
                    const seat = document.createElement('div');
                    seat.className = 'seat';
                    seat.textContent = num;
                    seat.dataset.id = seatId;
                    
                    // Check if this seat is already booked
                    if(bookedSeats.includes(seatId)) {
                        seat.className = 'seat booked';
                        seat.onclick = null;
                    } else {
                        seat.onclick = function() {
                            toggleSeat(seatId, this);
                        };
                    }
                    
                    rowDiv.appendChild(seat);
                }
                container.appendChild(rowDiv);
            }
            
            // Update display
            updateSelectedSeatsList();
        }
        
        function toggleSeat(seatId, element) {
            const index = selectedSeats.indexOf(seatId);
            
            if(index === -1) {
                // Select seat
                selectedSeats.push(seatId);
                element.className = 'seat selected';
            } else {
                // Deselect seat
                selectedSeats.splice(index, 1);
                element.className = 'seat';
            }
            
            updateDisplay();
        }
        
        function updateSelectedSeatsList() {
            const listElement = document.getElementById('selectedList');
            if(selectedSeats.length === 0) {
                listElement.innerHTML = 'No seats selected yet';
                listElement.style.color = '#6b7280';
            } else {
                listElement.innerHTML = selectedSeats.join(', ');
                listElement.style.color = '#1f2937';
            }
        }
        
        function updateDisplay() {
            // Update selected seats list
            updateSelectedSeatsList();
            
            // Update summary
            if(currentEvent) {
                const seatCount = selectedSeats.length;
                const price = currentEvent.price;
                const subtotal = seatCount * price;
                const serviceFee = seatCount * 50; // ₹50 per seat service fee
                const tax = (subtotal + serviceFee) * 0.18;
                const total = subtotal + serviceFee + tax;
                
                document.getElementById('summaryPrice').textContent = price.toFixed(2);
                document.getElementById('summarySeats').textContent = seatCount;
                document.getElementById('serviceFee').textContent = serviceFee.toFixed(2);
                document.getElementById('taxAmount').textContent = tax.toFixed(2);
                document.getElementById('totalAmount').textContent = total.toFixed(2);
                
                // Enable/disable book button
                const bookBtn = document.getElementById('bookBtn');
                bookBtn.disabled = seatCount === 0;
                bookBtn.innerHTML = seatCount > 0 ? 
                    '<i class="fas fa-lock"></i> PROCEED TO PAYMENT ₹' + total.toFixed(2) :
                    '<i class="fas fa-lock"></i> PROCEED TO PAYMENT';
            }
        }
        
        function showPaymentTab(tab) {
            // Update active tab
            document.querySelectorAll('.tab-btn').forEach(btn => {
                btn.classList.remove('active');
            });
            event.target.classList.add('active');
            
            // Hide all forms
            document.querySelectorAll('.payment-form').forEach(form => {
                form.classList.remove('active');
            });
            
            // Show selected form
            document.getElementById(tab + 'Payment').classList.add('active');
            paymentMethod = tab;
        }
        
        function selectWallet(element, wallet) {
            // Reset all wallet buttons
            document.querySelectorAll('.wallet-option').forEach(btn => {
                btn.classList.remove('selected');
            });
            
            // Highlight selected wallet
            element.classList.add('selected');
            selectedWallet = wallet;
        }
        
        function resetPayment() {
            // Reset payment form
            document.getElementById('cardNumber').value = '';
            document.getElementById('expiryDate').value = '';
            document.getElementById('cvv').value = '';
            document.getElementById('cardName').value = '';
            document.getElementById('upiId').value = '';
            document.getElementById('walletNumber').value = '';
            
            // Reset wallet selection
            document.querySelectorAll('.wallet-option').forEach(btn => {
                btn.classList.remove('selected');
            });
            selectedWallet = null;
            
            // Reset to card tab
            document.querySelectorAll('.tab-btn').forEach(btn => btn.classList.remove('active'));
            document.querySelectorAll('.payment-form').forEach(form => form.classList.remove('active'));
            document.querySelector('.tab-btn').classList.add('active');
            document.getElementById('cardPayment').classList.add('active');
            paymentMethod = 'card';
        }
        
        function validatePayment() {
            if(paymentMethod === 'card') {
                const cardNumber = document.getElementById('cardNumber').value.replace(/\s/g, '');
                const expiryDate = document.getElementById('expiryDate').value;
                const cvv = document.getElementById('cvv').value;
                const cardName = document.getElementById('cardName').value.trim();
                
                if(!cardNumber || cardNumber.length !== 16) {
                    alert('Please enter a valid 16-digit card number');
                    return false;
                }
                if(!expiryDate.match(/^\d{2}\/\d{2}$/)) {
                    alert('Please enter expiry date in MM/YY format');
                    return false;
                }
                if(!cvv || cvv.length !== 3) {
                    alert('Please enter a valid 3-digit CVV');
                    return false;
                }
                if(!cardName) {
                    alert('Please enter name on card');
                    return false;
                }
            } else if(paymentMethod === 'upi') {
                const upiId = document.getElementById('upiId').value.trim();
                if(!upiId || !upiId.includes('@')) {
                    alert('Please enter a valid UPI ID');
                    return false;
                }
            } else if(paymentMethod === 'wallet') {
                if(!selectedWallet) {
                    alert('Please select a wallet');
                    return false;
                }
                const walletNumber = document.getElementById('walletNumber').value.trim();
                if(!walletNumber || walletNumber.length !== 10) {
                    alert('Please enter a valid 10-digit mobile number');
                    return false;
                }
            }
            return true;
        }
        
        function proceedToPayment() {
            if(!currentEvent || selectedSeats.length === 0) {
                alert('Please select seats first');
                return;
            }
            
            if(!validatePayment()) {
                return;
            }
            
            const total = parseFloat(document.getElementById('totalAmount').textContent);
            const confirmMsg = `Confirm payment of ₹${total.toFixed(2)}?\n\n` +
                              `Event: ${currentEvent.name}\n` +
                              `Seats: ${selectedSeats.join(', ')}\n` +
                              `Payment Method: ${paymentMethod.toUpperCase()}`;
            
            if(confirm(confirmMsg)) {
                // Show processing
                const btn = document.getElementById('bookBtn');
                const originalText = btn.innerHTML;
                btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> PROCESSING PAYMENT...';
                btn.disabled = true;
                
                // Simulate API call delay
                setTimeout(() => {
                    const isSuccess = Math.random() > 0.1; // 90% success rate
                    
                    if(isSuccess) {
                        const bookingId = 'BK' + Date.now().toString().substr(-8);
                        
                        // Add selected seats to booked seats
                        selectedSeats.forEach(seatId => {
                            if(!bookedSeats.includes(seatId)) {
                                bookedSeats.push(seatId);
                            }
                        });
                        
                        alert('✅ Payment Successful!\n\n' +
                              `Booking ID: ${bookingId}\n` +
                              `Event: ${currentEvent.name}\n` +
                              `Seats: ${selectedSeats.join(', ')}\n` +
                              `Total Paid: ₹${total.toFixed(2)}\n\n` +
                              'Thank you for your booking!');
                        
                        // Mark seats as booked
                        selectedSeats.forEach(seatId => {
                            const seatElement = document.querySelector(`.seat[data-id="${seatId}"]`);
                            if(seatElement) {
                                seatElement.className = 'seat booked';
                                seatElement.onclick = null;
                            }
                        });
                        
                        // Reset selection
                        selectedSeats = [];
                        updateDisplay();
                        resetPayment();
                    } else {
                        alert('❌ Payment Failed!\n\nPlease try again with a different payment method.');
                    }
                    
                    // Reset button
                    btn.innerHTML = originalText;
                    btn.disabled = selectedSeats.length === 0;
                    
                }, 2000); // 2 second delay for simulation
            }
        }
        
        // Format card number input
        document.getElementById('cardNumber').addEventListener('input', function(e) {
            let value = e.target.value.replace(/\D/g, '');
            value = value.replace(/(\d{4})(?=\d)/g, '$1 ');
            e.target.value = value.substring(0, 19);
        });
        
        // Format expiry date input
        document.getElementById('expiryDate').addEventListener('input', function(e) {
            let value = e.target.value.replace(/\D/g, '');
            if(value.length >= 2) {
                value = value.substring(0,2) + '/' + value.substring(2,4);
            }
            e.target.value = value.substring(0, 5);
        });
        
        // Initialize with no booked seats
        window.addEventListener('load', function() {
            // Start with empty booked seats array
            // All seats will be available when first selecting an event
            console.log('Page loaded. All seats available.');
        });
    </script>
</body>
</html>