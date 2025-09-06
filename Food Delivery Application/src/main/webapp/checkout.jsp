<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.Collection" %>
<%@ page import="com.tap.Cart" %>
<%@ page import="com.tap.models.CartItem" %>
<%
    // Check if user is logged in
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    String userEmail = (String) session.getAttribute("userEmail");
    
    // Get user's existing address from session (set during login)
    // You'll need to add this to your LoginServlet
    String existingAddress = (String) session.getAttribute("userAddress");
    
    Cart cart = (Cart) session.getAttribute("cart");
    Integer restaurantId = (Integer) session.getAttribute("restaurantId");
    
    // Redirect if cart is empty
    if (cart == null || cart.getItems().isEmpty()) {
        response.sendRedirect("cart.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Checkout - Place Your Order</title>
<style>
    :root {
        --primary: #ff7b54;
        --secondary: #ffb26b;
        --bg-light: #fff6f0;
        --text-dark: #2e2e2e;
        --accent: #ff4b5c;
        --success: #4CAF50;
    }

    body {
        font-family: 'Poppins', sans-serif;
        background: var(--bg-light);
        margin: 0;
        padding: 20px;
        color: var(--text-dark);
    }

    .checkout-container {
        max-width: 1000px;
        margin: 0 auto;
        display: grid;
        grid-template-columns: 1fr 400px;
        gap: 30px;
    }

    .checkout-form {
        background: white;
        border-radius: 15px;
        padding: 30px;
        box-shadow: 0 8px 25px rgba(0,0,0,0.1);
    }

    .order-summary {
        background: white;
        border-radius: 15px;
        padding: 30px;
        box-shadow: 0 8px 25px rgba(0,0,0,0.1);
        height: fit-content;
        position: sticky;
        top: 20px;
    }

    h1, h2 {
        color: var(--primary);
        margin-bottom: 25px;
    }

    .section {
        margin-bottom: 35px;
        padding-bottom: 25px;
        border-bottom: 2px solid #f0f0f0;
    }

    .section:last-child {
        border-bottom: none;
    }

    .form-group {
        margin-bottom: 20px;
    }

    .form-group label {
        display: block;
        margin-bottom: 8px;
        font-weight: 600;
        color: var(--text-dark);
    }

    .form-group input, 
    .form-group select, 
    .form-group textarea {
        width: 100%;
        padding: 12px 15px;
        border: 2px solid #e0e0e0;
        border-radius: 8px;
        font-size: 14px;
        transition: border-color 0.3s ease;
        box-sizing: border-box;
    }

    .form-group input:focus, 
    .form-group select:focus, 
    .form-group textarea:focus {
        outline: none;
        border-color: var(--primary);
    }

    .address-options {
        display: flex;
        gap: 20px;
        margin-bottom: 20px;
    }

    .address-option {
        flex: 1;
        padding: 15px;
        border: 2px solid #e0e0e0;
        border-radius: 8px;
        cursor: pointer;
        transition: all 0.3s ease;
        text-align: center;
    }

    .address-option.selected {
        border-color: var(--primary);
        background: rgba(255, 123, 84, 0.1);
    }

    .address-option:hover {
        border-color: var(--secondary);
    }

    .payment-methods {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(120px, 1fr));
        gap: 15px;
        margin-top: 15px;
    }

    .payment-option {
        padding: 15px;
        border: 2px solid #e0e0e0;
        border-radius: 8px;
        cursor: pointer;
        transition: all 0.3s ease;
        text-align: center;
        background: white;
    }

    .payment-option.selected {
        border-color: var(--primary);
        background: rgba(255, 123, 84, 0.1);
    }

    .payment-option:hover {
        border-color: var(--secondary);
    }

    .order-item {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 15px 0;
        border-bottom: 1px solid #f0f0f0;
    }

    .order-item:last-child {
        border-bottom: none;
    }

    .item-details h4 {
        margin: 0 0 5px 0;
        color: var(--primary);
    }

    .item-details p {
        margin: 0;
        color: #666;
        font-size: 14px;
    }

    .item-price {
        font-weight: 600;
        color: var(--text-dark);
    }

    .summary-row {
        display: flex;
        justify-content: space-between;
        margin: 10px 0;
        padding: 8px 0;
    }

    .summary-row.total {
        border-top: 2px solid var(--primary);
        font-size: 1.2em;
        font-weight: bold;
        color: var(--accent);
        margin-top: 20px;
        padding-top: 15px;
    }

    .place-order-btn {
        width: 100%;
        padding: 18px;
        background: linear-gradient(135deg, var(--accent), var(--primary));
        color: white;
        border: none;
        border-radius: 10px;
        font-size: 1.2em;
        font-weight: 600;
        cursor: pointer;
        transition: all 0.3s ease;
        margin-top: 20px;
    }

    .place-order-btn:hover {
        transform: translateY(-2px);
        box-shadow: 0 5px 15px rgba(255, 75, 92, 0.4);
    }

    .back-to-cart {
        display: inline-block;
        color: var(--primary);
        text-decoration: none;
        margin-bottom: 20px;
        font-weight: 600;
    }

    .back-to-cart:hover {
        text-decoration: underline;
    }

    .login-prompt {
        background: #fff3cd;
        border: 1px solid #ffeaa7;
        color: #856404;
        padding: 20px;
        border-radius: 8px;
        margin-bottom: 20px;
        text-align: center;
    }

    .login-btn {
        background: var(--primary);
        color: white;
        padding: 10px 20px;
        border: none;
        border-radius: 5px;
        text-decoration: none;
        display: inline-block;
        margin-top: 10px;
    }

    @media (max-width: 768px) {
        .checkout-container {
            grid-template-columns: 1fr;
        }
        
        .address-options {
            flex-direction: column;
        }
        
        .payment-methods {
            grid-template-columns: 1fr;
        }
    }
</style>
</head>
<body>

<div class="checkout-container">
    <!-- Checkout Form -->
    <div class="checkout-form">
        <a href="cart.jsp" class="back-to-cart">← Back to Cart</a>
        <h1>Checkout</h1>
        
        <% if (userId == null) { %>
            <!-- Guest User - Prompt to Login -->
            <div class="login-prompt">
                <h3>Login for Better Experience</h3>
                <p>Login to save your address and view order history</p>
                <a href="welcome.jsp" class="login-btn">Login</a>
                <p style="margin-top: 15px;"><strong>Or continue as guest below:</strong></p>
            </div>
        <% } %>
        
        <form action="CheckoutServlet" method="post">
            <!-- User Information Section -->
            <div class="section">
                <h2>Contact Information</h2>
                
                <div class="form-group">
                    <label for="customerName">Full Name *</label>
                    <input type="text" id="customerName" name="customerName" 
                           value="<%= userName != null ? userName : "" %>" required>
                </div>
                
                <div class="form-group">
                    <label for="customerEmail">Email *</label>
                    <input type="email" id="customerEmail" name="customerEmail" 
                           value="<%= userEmail != null ? userEmail : "" %>" required>
                </div>
                
                <div class="form-group">
                    <label for="customerPhone">Phone Number *</label>
                    <input type="tel" id="customerPhone" name="customerPhone" required>
                </div>
            </div>

            <!-- Address Selection Section -->
            <div class="section">
                <h2>Delivery Address</h2>
                
                <% if (existingAddress != null && !existingAddress.isEmpty()) { %>
                    <div class="address-options">
                        <div class="address-option selected" onclick="selectAddress('existing')">
                            <h4>Use Saved Address</h4>
                            <p><%= existingAddress %></p>
                            <input type="radio" name="addressType" value="existing" checked style="display:none;">
                        </div>
                        <div class="address-option" onclick="selectAddress('new')">
                            <h4>Use New Address</h4>
                            <p>Enter a different address</p>
                            <input type="radio" name="addressType" value="new" style="display:none;">
                        </div>
                    </div>
                <% } %>
                
                <div id="newAddressSection" style="<%= existingAddress != null ? "display:none;" : "" %>">
                    <div class="form-group">
                        <label for="deliveryAddress">Complete Address *</label>
                        <textarea id="deliveryAddress" name="deliveryAddress" rows="3" 
                                  placeholder="House/Flat No, Building, Street, Landmark" 
                                  <%= existingAddress == null ? "required" : "" %>></textarea>
                    </div>
                </div>
                
                <!-- Hidden field for existing address -->
                <% if (existingAddress != null) { %>
                    <input type="hidden" name="existingAddress" value="<%= existingAddress %>">
                <% } %>
            </div>

            <!-- Payment Method Section -->
            <div class="section">
                <h2>Payment Method</h2>
                
                <div class="payment-methods">
                    <div class="payment-option selected" onclick="selectPayment('cash')">
                        <h4>Cash on Delivery</h4>
                        <p>Pay when delivered</p>
                        <input type="radio" name="paymentMode" value="cash" checked style="display:none;">
                    </div>
                    <div class="payment-option" onclick="selectPayment('card')">
                        <h4>Credit/Debit Card</h4>
                        <p>Visa, MasterCard</p>
                        <input type="radio" name="paymentMode" value="card" style="display:none;">
                    </div>
                    <div class="payment-option" onclick="selectPayment('upi')">
                        <h4>UPI</h4>
                        <p>GPay, PhonePe, Paytm</p>
                        <input type="radio" name="paymentMode" value="upi" style="display:none;">
                    </div>
                    <div class="payment-option" onclick="selectPayment('wallet')">
                        <h4>Digital Wallet</h4>
                        <p>Paytm, Amazon Pay</p>
                        <input type="radio" name="paymentMode" value="wallet" style="display:none;">
                    </div>
                </div>
            </div>

            <button type="submit" class="place-order-btn">
                Place Order - ₹<%= String.format("%.2f", cart.getTotalPrice() + 30 + (cart.getTotalPrice() * 0.05)) %>
            </button>
        </form>
    </div>

    <!-- Order Summary -->
    <div class="order-summary">
        <h2>Order Summary</h2>
        
        <% for (CartItem item : cart.getItems().values()) { %>
            <div class="order-item">
                <div class="item-details">
                    <h4><%= item.getItemName() %></h4>
                    <p>Qty: <%= item.getQuantity() %> × ₹<%= item.getPrice() %></p>
                </div>
                <div class="item-price">
                    ₹<%= String.format("%.2f", item.getTotalPrice()) %>
                </div>
            </div>
        <% } %>
        
        <div class="summary-row">
            <span>Subtotal (<%= cart.getTotalQuantity() %> items)</span>
            <span>₹<%= String.format("%.2f", cart.getTotalPrice()) %></span>
        </div>
        
        <div class="summary-row">
            <span>Delivery Fee</span>
            <span>₹30.00</span>
        </div>
        
        <div class="summary-row">
            <span>Taxes & Charges</span>
            <span>₹<%= String.format("%.2f", cart.getTotalPrice() * 0.05) %></span>
        </div>
        
        <div class="summary-row total">
            <span>Total Amount</span>
            <span>₹<%= String.format("%.2f", cart.getTotalPrice() + 30 + (cart.getTotalPrice() * 0.05)) %></span>
        </div>
    </div>
</div>

<script>
    function selectAddress(type) {
        const options = document.querySelectorAll('.address-option');
        const newAddressSection = document.getElementById('newAddressSection');
        const deliveryAddressInput = document.getElementById('deliveryAddress');
        
        options.forEach(option => option.classList.remove('selected'));
        event.currentTarget.classList.add('selected');
        
        if (type === 'existing') {
            newAddressSection.style.display = 'none';
            deliveryAddressInput.required = false;
            document.querySelector('input[name="addressType"][value="existing"]').checked = true;
        } else {
            newAddressSection.style.display = 'block';
            deliveryAddressInput.required = true;
            document.querySelector('input[name="addressType"][value="new"]').checked = true;
        }
    }
    
    function selectPayment(method) {
        const options = document.querySelectorAll('.payment-option');
        options.forEach(option => option.classList.remove('selected'));
        event.currentTarget.classList.add('selected');
        
        document.querySelector(`input[name="paymentMode"][value="${method}"]`).checked = true;
    }
</script>

</body>
</html>