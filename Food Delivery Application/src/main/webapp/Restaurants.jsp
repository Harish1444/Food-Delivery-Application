<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.tap.models.Restaurant" %>
<%
    // Get user session information
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    String userEmail = (String) session.getAttribute("userEmail");
    boolean isLoggedIn = (userId != null);
    
    // Check for messages
    String message = request.getParameter("message");
    String messageType = request.getParameter("type");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Discover Restaurants - Food Delivery</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Poppins', sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
        }
        
        /* User header with login info */
        .user-header {
            background: rgba(255, 255, 255, 0.95);
            padding: 15px 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            backdrop-filter: blur(10px);
        }
        
        .user-info {
            display: flex;
            align-items: center;
            gap: 15px;
        }
        
        .user-avatar {
            width: 40px;
            height: 40px;
            background: linear-gradient(135deg, #667eea, #764ba2);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: 600;
            font-size: 1.2rem;
        }
        
        .user-details h3 {
            margin: 0;
            color: #2d3748;
            font-size: 1.1rem;
        }
        
        .user-details p {
            margin: 0;
            color: #64748b;
            font-size: 0.9rem;
        }
        
        .header-actions {
            display: flex;
            align-items: center;
            gap: 15px;
        }
        
        .btn-logout {
            background: #e53e3e;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 20px;
            text-decoration: none;
            font-weight: 600;
            font-size: 0.9rem;
            transition: all 0.3s ease;
        }
        
        .btn-logout:hover {
            background: #c53030;
            transform: translateY(-2px);
        }
        
        .btn-login {
            background: #667eea;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 20px;
            text-decoration: none;
            font-weight: 600;
            font-size: 0.9rem;
            transition: all 0.3s ease;
        }
        
        .btn-login:hover {
            background: #5a67d8;
            transform: translateY(-2px);
        }
        
        .btn-history {
            background: #48bb78;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 20px;
            text-decoration: none;
            font-weight: 600;
            font-size: 0.9rem;
            transition: all 0.3s ease;
        }
        
        .btn-history:hover {
            background: #38a169;
            transform: translateY(-2px);
        }
        
        /* Message styling */
        .message {
            padding: 15px 20px;
            margin: 0;
            text-align: center;
            font-weight: 600;
        }
        
        .message.success {
            background: #48bb78;
            color: white;
        }
        
        .message.error {
            background: #e53e3e;
            color: white;
        }
        
        .header {
            text-align: center;
            padding: 60px 20px 40px;
            color: white;
        }
        
        .header h1 {
            font-size: 3rem;
            font-weight: 700;
            margin-bottom: 10px;
            text-shadow: 2px 4px 8px rgba(0, 0, 0, 0.3);
        }
        
        .header p {
            font-size: 1.2rem;
            opacity: 0.9;
            font-weight: 300;
        }
        
        .main-container {
            background: #f8fafc;
            min-height: 70vh;
            border-radius: 30px 30px 0 0;
            margin-top: -20px;
            padding: 40px 20px;
        }
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        .restaurant-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(350px, 1fr));
            gap: 30px;
        }
        
        .restaurant-card {
            background: white;
            border-radius: 20px;
            overflow: hidden;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
            transition: all 0.4s ease;
            cursor: pointer;
            position: relative;
        }
        
        .restaurant-card:hover {
            transform: translateY(-10px);
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.15);
        }
        
        .image-container {
            position: relative;
            height: 220px;
            overflow: hidden;
        }
        
        .restaurant-image {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.4s ease;
        }
        
        .restaurant-card:hover .restaurant-image {
            transform: scale(1.1);
        }
        
        .card-content {
            padding: 25px;
        }
        
        .restaurant-name {
            font-size: 1.5rem;
            font-weight: 600;
            color: #1a202c;
            margin-bottom: 8px;
            line-height: 1.3;
        }
        
        .restaurant-cuisine {
            background: linear-gradient(135deg, #667eea, #764ba2);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            font-weight: 500;
            font-size: 0.9rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            margin-bottom: 20px;
        }
        
        .restaurant-details {
            display: grid;
            gap: 12px;
        }
        
        .detail-item {
            display: flex;
            align-items: center;
            gap: 12px;
            color: #64748b;
            font-size: 0.95rem;
        }
        
        .detail-icon {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
            stroke: #667eea;
        }
        
        .star-rating {
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .star {
            width: 18px;
            height: 18px;
            fill: #e2e8f0;
        }
        
        .star.filled {
            fill: #fbbf24;
        }
        
        .rating-text {
            font-weight: 600;
            color: #1a202c;
            margin-left: 5px;
        }
        
        .eta-badge {
            background: linear-gradient(135deg, #ff6b6b, #ff8e8e);
            color: white;
            padding: 6px 12px;
            border-radius: 15px;
            font-size: 0.8rem;
            font-weight: 600;
            white-space: nowrap;
        }
        
        .no-restaurants {
            grid-column: 1 / -1;
            text-align: center;
            padding: 60px 30px;
            background: white;
            border-radius: 20px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
        }
        
        .no-restaurants h2 {
            font-size: 2rem;
            color: #1a202c;
            margin-bottom: 15px;
        }
        
        .no-restaurants p {
            color: #64748b;
            font-size: 1.1rem;
        }
        
        @media (max-width: 768px) {
            .user-header {
                flex-direction: column;
                gap: 15px;
                text-align: center;
            }
            
            .header h1 {
                font-size: 2.2rem;
            }
            
            .restaurant-grid {
                grid-template-columns: 1fr;
                gap: 20px;
            }
            
            .main-container {
                padding: 30px 15px;
            }
        }
        
        @media (max-width: 480px) {
            .restaurant-grid {
                grid-template-columns: 1fr;
            }
            
            .restaurant-card {
                margin: 0 10px;
            }
        }
    </style>
</head>
<body>
    <!-- User Header -->
    <div class="user-header">
        <% if (isLoggedIn) { %>
            <div class="user-info">
                <div class="user-avatar">
                    <%= userName.substring(0, 1).toUpperCase() %>
                </div>
                <div class="user-details">
                    <h3>Welcome back, <%= userName %>!</h3>
                    <p><%= userEmail %></p>
                </div>
            </div>
            <div class="header-actions">
                <a href="orderHistory.jsp" class="btn-history">Order History</a>
                <a href="LogoutServlet" class="btn-logout" 
                   onclick="return confirm('Are you sure you want to logout?')">
                    Logout
                </a>
            </div>
        <% } else { %>
            <div class="user-info">
                <div class="user-details">
                    <h3>Welcome, Guest!</h3>
                    <p>Login for a better experience</p>
                </div>
            </div>
            <div class="header-actions">
                <a href="welcome.jsp" class="btn-login">
                    Login / Sign Up
                </a>
            </div>
        <% } %>
    </div>
    
    <!-- Success/Error Messages -->
    <% if (message != null && messageType != null) { %>
        <div class="message <%= messageType %>">
            <%= message %>
        </div>
    <% } %>
    
    <header class="header">
        <h1>Discover Amazing Restaurants</h1>
        <p>Fresh, delicious food delivered to your doorstep</p>
    </header>
    
    <main class="main-container">
        <div class="container">
            <section class="restaurant-grid">
                <%
                    ArrayList<Restaurant> restaurants = (ArrayList<Restaurant>) request.getAttribute("restaurants");
                    if (restaurants != null && !restaurants.isEmpty()) {
                        for (Restaurant r : restaurants) {
                            double rating = r.getRating();
                            int filledStars = (int) Math.floor(rating);
                %>
                    <a href="GetMenus?rest_id=<%= r.getRestaurantId() %>" style="text-decoration: none; color: inherit;">
                    <article class="restaurant-card" 
                             data-cuisine="<%= r.getCuisineType().toLowerCase().replace(" ", "") %>">
                        
                        <div class="image-container">
                            <img src="<%= r.getImagePath() %>" 
                                 alt="<%= r.getName() %> restaurant"
                                 class="restaurant-image"
                                 loading="lazy"
                                 onerror="this.src='https://images.unsplash.com/photo-1504674900247-0877df9cc836?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&h=300&q=80'">
                        </div>
                        
                        <div class="card-content">
                            <h2 class="restaurant-name"><%= r.getName() %></h2>
                            <p class="restaurant-cuisine"><%= r.getCuisineType() %></p>
                            
                            <div class="restaurant-details">
                                <div class="detail-item">
                                    <svg class="detail-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0118 0z"/>
                                        <circle cx="12" cy="10" r="3"/>
                                    </svg>
                                    <span><%= r.getAddress() %></span>
                                </div>
                                
                                <div class="detail-item">
                                    <svg class="detail-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <path d="M22 16.92v3a2 2 0 01-2.18 2 19.79 19.79 0 01-8.63-3.07 19.5 19.5 0 01-6-6 19.79 19.79 0 01-3.07-8.67A2 2 0 014.11 2h3a2 2 0 012 1.72 12.84 12.84 0 00.7 2.81 2 2 0 01-.45 2.11L8.09 9.91a16 16 0 006 6l1.27-1.27a2 2 0 012.11-.45 12.84 12.84 0 002.81.7A2 2 0 0122 16.92z"/>
                                    </svg>
                                    <span><%= r.getPhone() %></span>
                                </div>
                                
                                <div class="detail-item">
                                    <div class="star-rating">
                                        <% for (int i = 1; i <= 5; i++) { %>
                                            <svg class="star <%= (i <= filledStars) ? "filled" : "" %>" viewBox="0 0 24 24">
                                                <path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"/>
                                            </svg>
                                        <% } %>
                                        <span class="rating-text"><%= r.getRating() %></span>
                                    </div>
                                </div>
                                
                                <div class="detail-item">
                                    <svg class="detail-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <circle cx="12" cy="12" r="10"/>
                                        <polyline points="12,6 12,12 16,14"/>
                                    </svg>
                                    <span class="eta-badge"><%= r.getEta() %> mins delivery</span>
                                </div>
                            </div>
                        </div>
                    </article>
                    </a>
                <%
                        }
                    } else {
                %>
                    <div class="no-restaurants">
                        <h2>No restaurants found</h2>
                        <p>We're working hard to bring more amazing restaurants to your area. Please check back soon!</p>
                    </div>
                <%
                    }
                %>
            </section>
        </div>
    </main>
    
</body>
</html>