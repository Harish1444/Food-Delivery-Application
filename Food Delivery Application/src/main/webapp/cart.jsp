<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.util.Collection" %>
<%@ page import="com.tap.Cart" %>
<%@ page import="com.tap.models.CartItem" %>
<%
    Cart cart = (Cart) session.getAttribute("cart");
    Integer restaurantId = (Integer) session.getAttribute("restaurantId");
    
    String successMessage = (String) session.getAttribute("successMessage");
    String errorMessage = (String) session.getAttribute("errorMessage");
    
    // Clear messages after displaying
    session.removeAttribute("successMessage");
    session.removeAttribute("errorMessage");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Your Cart</title>
<style>
    :root {
        --primary: #ff7b54;
        --secondary: #ffb26b;
        --bg-light: #fff6f0;
        --text-dark: #2e2e2e;
        --accent: #ff4b5c;
    }

    body {
        font-family: 'Poppins', sans-serif;
        background: var(--bg-light);
        margin: 0;
        padding: 20px;
        color: var(--text-dark);
    }

    h1 {
        text-align: center;
        color: var(--primary);
        margin-bottom: 30px;
        font-size: 2.5em;
        font-weight: 700;
    }

    .cart-container {
        max-width: 900px;
        margin: 0 auto;
        background: white;
        border-radius: 15px;
        padding: 30px;
        box-shadow: 0 8px 25px rgba(0,0,0,0.1);
    }

    .cart-item {
        display: flex;
        align-items: center;
        justify-content: space-between;
        padding: 25px 0;
        border-bottom: 2px solid #f0f0f0;
        gap: 20px;
    }

    .cart-item:last-child {
        border-bottom: none;
    }

    .cart-item-details {
        flex: 1;
    }

    .cart-item-details h3 {
        color: var(--primary);
        margin: 0 0 10px 0;
        font-size: 1.4em;
        font-weight: 600;
    }

    .cart-item-details p {
        margin: 5px 0;
        font-size: 1.1em;
        color: var(--text-dark);
    }

    .price {
        color: var(--secondary);
        font-weight: 600;
    }

    .total-price {
        color: var(--accent);
        font-weight: bold;
    }

    .quantity-controls {
        display: flex;
        align-items: center;
        gap: 15px;
        margin-right: 20px;
    }

    .quantity-btn {
        background: var(--primary);
        border: none;
        width: 40px;
        height: 40px;
        border-radius: 50%;
        color: white;
        font-size: 1.2em;
        font-weight: bold;
        cursor: pointer;
        display: flex;
        align-items: center;
        justify-content: center;
        transition: all 0.3s ease;
    }

    .quantity-btn:hover {
        background: #e66b44;
        transform: scale(1.1);
    }

    .quantity-btn:disabled {
        background: #ccc;
        cursor: not-allowed;
        transform: none;
    }

    .quantity-display {
        font-size: 1.3em;
        font-weight: bold;
        color: var(--primary);
        min-width: 30px;
        text-align: center;
    }

    .remove-btn {
        background: var(--accent);
        color: white;
        border: none;
        padding: 10px 20px;
        border-radius: 25px;
        cursor: pointer;
        font-weight: 600;
        transition: all 0.3s ease;
    }

    .remove-btn:hover {
        background: #e63b4c;
        transform: translateY(-2px);
    }

    .cart-summary {
        background: var(--bg-light);
        padding: 25px;
        border-radius: 15px;
        margin-top: 30px;
        text-align: center;
    }

    .summary-row {
        display: flex;
        justify-content: space-between;
        margin: 15px 0;
        font-size: 1.1em;
    }

    .total-amount {
        font-size: 1.6em;
        font-weight: bold;
        color: var(--accent);
        border-top: 2px solid var(--primary);
        padding-top: 15px;
        margin-top: 20px;
    }

    .action-buttons {
        display: flex;
        gap: 20px;
        justify-content: center;
        margin-top: 30px;
        flex-wrap: wrap;
    }

    .btn {
        padding: 15px 30px;
        border: none;
        border-radius: 25px;
        font-size: 1.1em;
        font-weight: 600;
        cursor: pointer;
        text-decoration: none;
        display: inline-block;
        text-align: center;
        transition: all 0.3s ease;
        min-width: 150px;
    }

    .btn-primary {
        background: var(--accent);
        color: white;
    }

    .btn-secondary {
        background: var(--secondary);
        color: white;
    }

    .btn-danger {
        background: #dc3545;
        color: white;
    }

    .btn:hover {
        transform: translateY(-3px);
        box-shadow: 0 5px 15px rgba(0,0,0,0.2);
    }

    .empty-cart {
        text-align: center;
        padding: 80px 20px;
        color: #666;
    }

    .empty-cart h3 {
        font-size: 2em;
        color: var(--primary);
        margin-bottom: 20px;
    }

    .success-message {
        background: #4CAF50;
        color: white;
        padding: 15px 20px;
        border-radius: 10px;
        margin-bottom: 25px;
        text-align: center;
        font-weight: 600;
    }

    .error-message {
        background: #f44336;
        color: white;
        padding: 15px 20px;
        border-radius: 10px;
        margin-bottom: 25px;
        text-align: center;
        font-weight: 600;
    }

    @media (max-width: 768px) {
        .cart-item {
            flex-direction: column;
            align-items: flex-start;
            gap: 15px;
        }
        
        .quantity-controls {
            margin-right: 0;
        }
        
        .action-buttons {
            flex-direction: column;
            align-items: center;
        }
        
        .btn {
            width: 100%;
            max-width: 300px;
        }
    }
</style>
</head>
<body>

<h1>🛒 Your Cart</h1>

<div class="cart-container">
    <!-- Success/Error Messages -->
    <% if (successMessage != null) { %>
        <div class="success-message">
            <%= successMessage %>
        </div>
    <% } %>
    
    <% if (errorMessage != null) { %>
        <div class="error-message">
            <%= errorMessage %>
        </div>
    <% } %>

    <%
    if (cart != null && !cart.getItems().isEmpty()) {
        for (CartItem item : cart.getItems().values()) {
    %>
        <div class="cart-item">
            <div class="cart-item-details">
                <h3><%= item.getItemName() %></h3>
                <p class="price">Price: ₹<%= item.getPrice() %></p>
                <p class="total-price">Total: ₹<%= item.getTotalPrice() %></p>
            </div>
            
            <div class="quantity-controls">
                <!-- Decrease Quantity Form -->
                <form action="cartServlet" method="post" style="display: inline;">
                    <input type="hidden" name="menuId" value="<%= item.getMenuId() %>">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="quantity" value="<%= item.getQuantity() - 1 %>">
                    <button class="quantity-btn" type="submit" <% if (item.getQuantity() <= 1) { %>disabled<% } %>>-</button>
                </form>
                
                <!-- Current Quantity Display -->
                <p class="quantity-display"><%= item.getQuantity() %></p>
                
                <!-- Increase Quantity Form -->
                <form action="cartServlet" method="post" style="display: inline;">
                    <input type="hidden" name="menuId" value="<%= item.getMenuId() %>">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="quantity" value="<%= item.getQuantity() + 1 %>">
                    <button class="quantity-btn" type="submit">+</button>
                </form>
            </div>
            
            <!-- Remove Item Form -->
            <form action="cartServlet" method="post" style="display: inline;">
                <input type="hidden" name="menuId" value="<%= item.getMenuId() %>">
                <input type="hidden" name="action" value="remove">
                <button type="submit" class="remove-btn" 
                        onclick="return confirm('Remove <%= item.getItemName() %> from cart?')">
                    Remove
                </button>
            </form>
        </div>
    <% } %>
    
    <!-- Cart Summary -->
    <div class="cart-summary">
        <div class="summary-row">
            <span>Total Items:</span>
            <span><%= cart.getCartSize() %></span>
        </div>
        <div class="summary-row">
            <span>Total Quantity:</span>
            <span><%= cart.getTotalQuantity() %></span>
        </div>
        <div class="summary-row total-amount">
            <span>Total Amount:</span>
            <span>₹<%= String.format("%.2f", cart.getTotalPrice()) %></span>
        </div>
    </div>
    
    <!-- Action Buttons -->
    <div class="action-buttons">
        <a href="GetMenus<%= restaurantId != null ? "?rest_id=" + restaurantId : "" %>" class="btn btn-secondary">
            Continue Shopping
        </a>
        
        <form action="cartServlet" method="post" style="display: inline;">
            <input type="hidden" name="action" value="clear">
            <button type="submit" class="btn btn-danger" 
                    onclick="return confirm('Are you sure you want to clear your entire cart?')">
                Clear Cart
            </button>
        </form>
        
        <a href="checkout.jsp" class="btn btn-primary">Proceed to Checkout</a>
    </div>

    
    <% } else { %>
        <!-- Empty Cart -->
        <div class="empty-cart">
            <h3>🍽️ Your cart is empty!</h3>
            <p>Looks like you haven't added any delicious items yet.</p>
            <p>Browse our menu and add some tasty food to get started!</p>
            <a href="GetMenus<%= restaurantId != null ? "?rest_id=" + restaurantId : "" %>" class="btn btn-primary" style="margin-top: 20px;">Browse Menu</a>
        </div>
    <% } %>
</div>

</body>
</html>