<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.util.ArrayList" %>
<%@ page import="com.tap.models.Menu" %>
<%@ page import="com.tap.Cart" %>
<%
    ArrayList<Menu> menus = (ArrayList<Menu>) request.getAttribute("menus");
    // Get cart from session for header display
    Cart cart = (Cart) session.getAttribute("cart");
    int cartItemCount = (cart != null) ? cart.getCartSize() : 0;
    int cartTotalQuantity = (cart != null) ? cart.getTotalQuantity() : 0;
    Integer restaurantId = (Integer) session.getAttribute("restaurantId");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Restaurant Menu</title>
<style>
    /* 🍂 Color Palette (Warm & Inviting) */
    :root {
        --primary: #ff7b54;   /* Warm orange for highlights */
        --secondary: #ffb26b; /* Soft peach for accents */
        --bg-light: #fff6f0;  /* Light neutral background */
        --text-dark: #2e2e2e; /* Deep charcoal text */
        --accent: #ff4b5c;    /* Attention-grabbing red for buttons */
    }

    body {
        font-family: 'Poppins', sans-serif;
        background: var(--bg-light);
        margin: 0;
        padding: 0;
        color: var(--text-dark);
    }

    /* 🏪 Header with Cart */
    .header {
        background: white;
        padding: 15px 20px;
        box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        display: flex;
        justify-content: space-between;
        align-items: center;
        position: sticky;
        top: 0;
        z-index: 100;
    }

    .header h1 {
        margin: 0;
        font-size: 1.8em;
        font-weight: 700;
        color: var(--primary);
    }

    /* 🛒 Cart Icon Section */
    .cart-section {
        display: flex;
        align-items: center;
        gap: 20px;
    }

    .cart-icon {
        position: relative;
        background: var(--accent);
        color: white;
        padding: 12px 15px;
        border-radius: 25px;
        text-decoration: none;
        font-weight: 600;
        transition: all 0.3s ease;
        display: flex;
        align-items: center;
        gap: 8px;
        box-shadow: 0 3px 10px rgba(255, 75, 92, 0.3);
    }

    .cart-icon:hover {
        background: #e63b4c;
        transform: translateY(-2px);
        box-shadow: 0 5px 15px rgba(255, 75, 92, 0.4);
    }

    /* 🔢 Cart Counter Badge */
    .cart-counter {
        position: absolute;
        top: -8px;
        right: -8px;
        background: #ff3333;
        color: white;
        font-size: 0.75em;
        font-weight: bold;
        padding: 4px 8px;
        border-radius: 50%;
        min-width: 20px;
        height: 20px;
        display: flex;
        align-items: center;
        justify-content: center;
        animation: bounce 0.6s ease;
    }

    @keyframes bounce {
        0%, 20%, 50%, 80%, 100% { transform: translateY(0); }
        40% { transform: translateY(-5px); }
        60% { transform: translateY(-3px); }
    }

    /* 📊 Cart Info */
    .cart-info {
        font-size: 0.9em;
        color: var(--text-dark);
    }

    h2 {
        text-align: center;
        padding: 25px 10px;
        font-size: 2.2em;
        font-weight: 700;
        color: var(--primary);
        margin: 0;
    }

    /* 🍱 Menu Grid - Always 3 per row on desktop */
    .menu-container {
        display: grid;
        grid-template-columns: repeat(3, 1fr);
        gap: 25px;
        padding: 20px;
        max-width: 1100px;
        margin: auto;
    }

    /* 📦 Card Styling */
    .card {
        background: white;
        border-radius: 16px;
        overflow: hidden;
        box-shadow: 0 6px 15px rgba(0,0,0,0.08);
        display: flex;
        flex-direction: column;
        transition: transform 0.2s ease, box-shadow 0.2s ease;
    }

    .card:hover {
        transform: translateY(-6px);
        box-shadow: 0 10px 20px rgba(0,0,0,0.12);
    }

    /* 🖼 Image Styling */
    .card img {
        width: 100%;
        height: 200px;
        object-fit: cover;
    }

    /* 📄 Content */
    .card-content {
        padding: 16px;
        flex: 1;
        display: flex;
        flex-direction: column;
    }

    .card-title {
        font-size: 1.3em;
        font-weight: 600;
        margin-bottom: 8px;
        color: var(--primary);
    }

    .card-description {
        font-size: 0.95em;
        color: #555;
        margin-bottom: 12px;
        flex-grow: 1;
    }

    .card-price {
        font-size: 1.1em;
        font-weight: 600;
        margin-bottom: 8px;
        color: var(--secondary);
    }

    .availability {
        font-size: 0.9em;
        margin-bottom: 15px;
        font-weight: 500;
    }
    .availability.available {
        color: green;
    }
    .availability.not {
        color: red;
    }

    /* 🛒 Button */
    .btn {
        background: var(--accent);
        border: none;
        padding: 10px;
        border-radius: 8px;
        font-size: 0.95em;
        font-weight: bold;
        color: white;
        cursor: pointer;
        text-align: center;
        transition: background 0.3s ease;
    }
    .btn:hover {
        background: #e63b4c;
    }

    /* 📱 Mobile Responsive */
    @media (max-width: 900px) {
        .menu-container {
            grid-template-columns: repeat(2, 1fr);
        }
        
        .header {
            padding: 10px 15px;
        }
        
        .header h1 {
            font-size: 1.4em;
        }
        
        .cart-section {
            gap: 10px;
        }
        
        .cart-info {
            display: none;
        }
    }
    
    @media (max-width: 600px) {
        .menu-container {
            grid-template-columns: 1fr;
        }
        
        .header {
            flex-direction: column;
            gap: 15px;
            position: relative;
        }
    }

    /* 🎯 Empty Cart State */
    .empty-cart-text {
        color: #999;
        font-size: 0.9em;
    }
</style>
</head>
<body>

<!-- 🏪 Header with Cart Icon -->
<div class="header">
    <h1>🍽️ Delicious Bites</h1>
    
    <div class="cart-section">
        <% if (cartItemCount > 0) { %>
            <div class="cart-info">
                <strong><%= cartTotalQuantity %></strong> items in cart
            </div>
        <% } %>
        
        <a href="cart.jsp" class="cart-icon">
            🛒 
            <span>
                <% if (cartItemCount > 0) { %>
                    View Cart
                <% } else { %>
                    <span class="empty-cart-text">Cart Empty</span>
                <% } %>
            </span>
            
            <% if (cartItemCount > 0) { %>
                <span class="cart-counter"><%= cartItemCount %></span>
            <% } %>
        </a>
    </div>
</div>

<h2>Our Delicious Menu</h2>

<%
if (menus != null && !menus.isEmpty()) {
%>
    <div class="menu-container">
        <%
        for (Menu menu : menus) {
        %>
        <div class="card">
            <img src="<%= menu.getImagePath() %>" alt="<%= menu.getItemName() %>">
            <div class="card-content">
                <div class="card-title"><%= menu.getItemName() %></div>
                <div class="card-description"><%= menu.getDescription() %></div>
                <div class="card-price">₹<%= menu.getPrice() %></div>
                <div class="availability <%= menu.isAvailable() ? "available" : "not" %>">
                    <%= menu.isAvailable() ? "Available" : "Not Available" %>
                </div>
                
                <form action="cartServlet">
                    <input type="hidden" name="menuId" value="<%= menu.getMenuId() %>">
                    <input type="hidden" name="quantity" value="1">
                    <input type="hidden" name="restaurantId" value="<%= menu.getRestaurantId() %>">
                    <input type="hidden" name="action" value="add">
                    <button class="btn" <%= !menu.isAvailable() ? "disabled" : "" %>>
                        <%= menu.isAvailable() ? "Add to Cart" : "Unavailable" %>
                    </button>
                </form>
                
            </div>
        </div>
        <% } %>
    </div>
<%
} else {
%>
    <p style="text-align:center; font-size:1.2em;">No menu items found for this restaurant.</p>
<%
}
%>

</body>
</html>