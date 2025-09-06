<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Get order details from session
    Integer orderId = (Integer) session.getAttribute("lastOrderId");
    Double totalAmount = (Double) session.getAttribute("lastOrderTotal");
    String deliveryAddress = (String) session.getAttribute("lastOrderAddress");
    String paymentMode = (String) session.getAttribute("lastOrderPayment");
    String customerName = (String) session.getAttribute("lastOrderCustomerName");
    String customerEmail = (String) session.getAttribute("lastOrderCustomerEmail");
    String customerPhone = (String) session.getAttribute("lastOrderCustomerPhone");
    Double subtotal = (Double) session.getAttribute("lastOrderSubtotal");
    Double deliveryFee = (Double) session.getAttribute("lastOrderDeliveryFee");
    Double taxes = (Double) session.getAttribute("lastOrderTaxes");
    
    // Redirect if no order details found
    if (orderId == null || totalAmount == null) {
        response.sendRedirect("GetAllRestaurantsServlet");
        return;
    }
    
    // Clear order details from session
    session.removeAttribute("lastOrderId");
    session.removeAttribute("lastOrderTotal");
    session.removeAttribute("lastOrderAddress");
    session.removeAttribute("lastOrderPayment");
    session.removeAttribute("lastOrderCustomerName");
    session.removeAttribute("lastOrderCustomerEmail");
    session.removeAttribute("lastOrderCustomerPhone");
    session.removeAttribute("lastOrderSubtotal");
    session.removeAttribute("lastOrderDeliveryFee");
    session.removeAttribute("lastOrderTaxes");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Order Placed Successfully</title>
<style>
    :root {
        --primary: #ff7b54;
        --secondary: #ffb26b;
        --bg-light: #fff6f0;
        --text-dark: #2e2e2e;
        --success: #4CAF50;
        --accent: #ff4b5c;
    }

    body {
        font-family: 'Poppins', sans-serif;
        background: var(--bg-light);
        margin: 0;
        padding: 20px;
        color: var(--text-dark);
        min-height: 100vh;
        display: flex;
        align-items: center;
        justify-content: center;
    }

    .success-container {
        max-width: 600px;
        width: 100%;
        background: white;
        border-radius: 20px;
        padding: 40px;
        box-shadow: 0 15px 40px rgba(0,0,0,0.15);
        text-align: center;
        position: relative;
    }

    .success-icon {
        width: 100px;
        height: 100px;
        background: var(--success);
        border-radius: 50%;
        margin: 0 auto 30px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 50px;
        color: white;
        animation: bounce 0.6s ease-in-out;
    }

    @keyframes bounce {
        0%, 20%, 50%, 80%, 100% {
            transform: translateY(0);
        }
        40% {
            transform: translateY(-15px);
        }
        60% {
            transform: translateY(-5px);
        }
    }

    h1 {
        color: var(--success);
        font-size: 2.5em;
        margin-bottom: 10px;
        font-weight: 700;
    }

    .order-id {
        font-size: 1.1em;
        color: #666;
        margin-bottom: 30px;
        background: #f8f9fa;
        padding: 15px;
        border-radius: 10px;
        border-left: 4px solid var(--success);
    }

    .order-details {
        text-align: left;
        margin: 30px 0;
        background: #f8f9fa;
        border-radius: 15px;
        padding: 25px;
    }

    .detail-section {
        margin-bottom: 25px;
        padding-bottom: 20px;
        border-bottom: 2px solid #e9ecef;
    }

    .detail-section:last-child {
        border-bottom: none;
        margin-bottom: 0;
    }

    .detail-section h3 {
        color: var(--primary);
        margin-bottom: 12px;
        font-size: 1.3em;
        display: flex;
        align-items: center;
        gap: 10px;
    }

    .detail-row {
        display: flex;
        justify-content: space-between;
        margin: 8px 0;
        padding: 5px 0;
    }

    .detail-label {
        font-weight: 600;
        color: var(--text-dark);
    }

    .detail-value {
        color: #666;
        text-align: right;
        flex: 1;
        margin-left: 20px;
    }

    .total-amount {
        font-size: 1.4em;
        font-weight: bold;
        color: var(--accent);
        background: white;
        padding: 15px;
        border-radius: 10px;
        margin-top: 15px;
        border: 2px solid var(--success);
    }

    .action-buttons {
        display: flex;
        gap: 20px;
        justify-content: center;
        margin-top: 40px;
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
        background: var(--primary);
        color: white;
    }

    .btn-secondary {
        background: var(--secondary);
        color: white;
    }

    .btn:hover {
        transform: translateY(-3px);
        box-shadow: 0 8px 25px rgba(0,0,0,0.15);
    }

    .estimated-time {
        background: linear-gradient(135deg, var(--primary), var(--secondary));
        color: white;
        padding: 20px;
        border-radius: 15px;
        margin: 30px 0;
        font-size: 1.1em;
    }

    .status-badge {
        display: inline-block;
        background: var(--success);
        color: white;
        padding: 8px 16px;
        border-radius: 20px;
        font-size: 0.9em;
        font-weight: 600;
        margin-left: 10px;
    }

    @media (max-width: 480px) {
        .success-container {
            padding: 30px 20px;
            margin: 10px;
        }
        
        .action-buttons {
            flex-direction: column;
            align-items: center;
        }
        
        .btn {
            width: 100%;
            max-width: 300px;
        }
        
        h1 {
            font-size: 2em;
        }
        
        .success-icon {
            width: 80px;
            height: 80px;
            font-size: 40px;
        }
    }
</style>
</head>
<body>

<div class="success-container">
    <div class="success-icon">✓</div>
    
    <h1>Order Placed Successfully!</h1>
    
    <div class="order-id">
        <strong>Order ID:</strong> #<%= orderId %>
        <span class="status-badge">Confirmed</span>
    </div>
    
    <div class="estimated-time">
        🍽️ <strong>Estimated Delivery Time:</strong> 30-45 minutes<br>
        📱 You will receive SMS updates on your order status
    </div>
    
    <div class="order-details">
        <!-- Customer Information -->
        <div class="detail-section">
            <h3>👤 Customer Details</h3>
            <div class="detail-row">
                <span class="detail-label">Name:</span>
                <span class="detail-value"><%= customerName %></span>
            </div>
            <div class="detail-row">
                <span class="detail-label">Email:</span>
                <span class="detail-value"><%= customerEmail %></span>
            </div>
            <div class="detail-row">
                <span class="detail-label">Phone:</span>
                <span class="detail-value"><%= customerPhone %></span>
            </div>
        </div>
        
        <!-- Delivery Information -->
        <div class="detail-section">
            <h3>📍 Delivery Information</h3>
            <div class="detail-row">
                <span class="detail-label">Address:</span>
                <span class="detail-value"><%= deliveryAddress %></span>
            </div>
            <div class="detail-row">
                <span class="detail-label">Payment Method:</span>
                <span class="detail-value">
                    <%= paymentMode.equals("cash") ? "Cash on Delivery" :
                        paymentMode.equals("card") ? "Credit/Debit Card" :
                        paymentMode.equals("upi") ? "UPI Payment" :
                        paymentMode.equals("wallet") ? "Digital Wallet" : paymentMode %>
                </span>
            </div>
        </div>
        
        <!-- Order Summary -->
        <div class="detail-section">
            <h3>💰 Order Summary</h3>
            <div class="detail-row">
                <span class="detail-label">Subtotal:</span>
                <span class="detail-value">₹<%= String.format("%.2f", subtotal) %></span>
            </div>
            <div class="detail-row">
                <span class="detail-label">Delivery Fee:</span>
                <span class="detail-value">₹<%= String.format("%.2f", deliveryFee) %></span>
            </div>
            <div class="detail-row">
                <span class="detail-label">Taxes & Charges:</span>
                <span class="detail-value">₹<%= String.format("%.2f", taxes) %></span>
            </div>
            
            <div class="total-amount">
                <div class="detail-row">
                    <span class="detail-label">Total Amount:</span>
                    <span class="detail-value">₹<%= String.format("%.2f", totalAmount) %></span>
                </div>
            </div>
        </div>
    </div>
    
    <div class="action-buttons">
        <a href="GetAllRestaurantsServlet" class="btn btn-primary">Order Again</a>
    </div>
    
    <p style="margin-top: 30px; color: #666; font-size: 14px;">
        Thank you for choosing QuickBite! Your food is being prepared with care.<br>
        For any queries, contact us at support@quickbite.com
    </p>
</div>

</body>
</html>