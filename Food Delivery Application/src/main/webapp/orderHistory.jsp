<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="com.tap.models.Orders" %>
<%@ page import="com.tap.models.OrderItem" %>
<%@ page import="com.tap.DAOImpl.OrdersDAOImpl" %>
<%@ page import="com.tap.DAOImpl.OrderItemDAOImpl" %>
<%@ page import="com.tap.DAOImpl.MenuDAOImpl" %>
<%@ page import="com.tap.models.Menu" %>
<%
    // Check if user is logged in
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    
    if (userId == null) {
        response.sendRedirect("welcome.jsp?message=" + java.net.URLEncoder.encode("Please login to view order history", "UTF-8") + "&type=error");
        return;
    }
    
    // Get user's orders
    OrdersDAOImpl ordersDAO = new OrdersDAOImpl();
    List<Orders> userOrders = ordersDAO.getOrdersByUserId(userId);
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Order History - QuickBite</title>
<style>
    :root {
        --primary: #ff7b54;
        --secondary: #ffb26b;
        --bg-light: #fff6f0;
        --text-dark: #2e2e2e;
        --accent: #ff4b5c;
        --success: #4CAF50;
        --warning: #ff9800;
        --info: #2196F3;
    }

    body {
        font-family: 'Poppins', sans-serif;
        background: var(--bg-light);
        margin: 0;
        padding: 20px;
        color: var(--text-dark);
    }

    .header {
        background: white;
        padding: 20px;
        border-radius: 15px;
        margin-bottom: 30px;
        box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        display: flex;
        justify-content: space-between;
        align-items: center;
    }

    .header h1 {
        color: var(--primary);
        margin: 0;
        font-size: 2.2em;
    }

    .back-btn {
        background: var(--secondary);
        color: white;
        padding: 10px 20px;
        border: none;
        border-radius: 8px;
        text-decoration: none;
        font-weight: 600;
        transition: all 0.3s ease;
    }

    .back-btn:hover {
        background: var(--primary);
        transform: translateY(-2px);
    }

    .orders-container {
        max-width: 1000px;
        margin: 0 auto;
    }

    .order-card {
        background: white;
        border-radius: 15px;
        padding: 25px;
        margin-bottom: 25px;
        box-shadow: 0 6px 20px rgba(0,0,0,0.1);
        border-left: 5px solid var(--primary);
    }

    .order-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 20px;
        padding-bottom: 15px;
        border-bottom: 2px solid #f0f0f0;
    }

    .order-id {
        font-size: 1.3em;
        font-weight: bold;
        color: var(--primary);
    }

    .order-status {
        padding: 8px 16px;
        border-radius: 20px;
        font-weight: 600;
        font-size: 0.9em;
    }

    .status-pending {
        background: #fff3cd;
        color: #856404;
    }

    .status-confirmed {
        background: #d1ecf1;
        color: #0c5460;
    }

    .status-preparing {
        background: #ffeaa7;
        color: #6c5ce7;
    }

    .status-delivered {
        background: #d4edda;
        color: #155724;
    }

    .status-cancelled {
        background: #f8d7da;
        color: #721c24;
    }

    .order-info {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
        gap: 20px;
        margin-bottom: 20px;
    }

    .info-item {
        background: #f8f9fa;
        padding: 15px;
        border-radius: 8px;
    }

    .info-label {
        font-weight: 600;
        color: var(--text-dark);
        margin-bottom: 5px;
    }

    .info-value {
        color: #666;
    }

    .order-items {
        margin-top: 20px;
    }

    .order-items-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        cursor: pointer;
        padding: 10px 15px;
        background: #f8f9fa;
        border-radius: 10px;
        margin-bottom: 15px;
        transition: all 0.3s ease;
        border: 2px solid transparent;
    }

    .order-items-header:hover {
        background: #e9ecef;
        border-color: var(--secondary);
    }

    .order-items h4 {
        color: var(--primary);
        margin: 0;
        font-size: 1.2em;
    }

    .dropdown-icon {
        font-size: 1.1em;
        color: var(--primary);
        transition: transform 0.3s ease;
        font-weight: bold;
    }

    .dropdown-icon.rotated {
        transform: rotate(180deg);
    }

    .order-items-content {
        display: none;
        background: white;
        border-radius: 10px;
        border: 1px solid #e9ecef;
        overflow: hidden;
    }

    .order-items-content.expanded {
        display: block;
        animation: slideDown 0.3s ease-out;
    }

    @keyframes slideDown {
        from {
            opacity: 0;
            transform: translateY(-10px);
        }
        to {
            opacity: 1;
            transform: translateY(0);
        }
    }

    .item-row {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 15px 20px;
        border-bottom: 1px solid #f0f0f0;
    }

    .item-row:last-child {
        border-bottom: none;
    }

    .item-details {
        flex: 1;
    }

    .item-name {
        font-weight: 600;
        color: var(--text-dark);
        margin-bottom: 3px;
    }

    .item-quantity {
        color: #666;
        font-size: 0.9em;
    }

    .item-total {
        font-weight: 600;
        color: var(--accent);
    }

    .order-total {
        background: linear-gradient(135deg, var(--primary), var(--secondary));
        color: white;
        padding: 15px 20px;
        border-radius: 10px;
        margin-top: 20px;
        display: flex;
        justify-content: space-between;
        align-items: center;
        font-size: 1.2em;
        font-weight: bold;
    }

    .empty-orders {
        text-align: center;
        background: white;
        padding: 60px 40px;
        border-radius: 15px;
        box-shadow: 0 6px 20px rgba(0,0,0,0.1);
    }

    .empty-orders h3 {
        color: var(--primary);
        font-size: 1.8em;
        margin-bottom: 15px;
    }

    .empty-orders p {
        color: #666;
        margin-bottom: 25px;
        font-size: 1.1em;
    }

    .order-btn {
        background: var(--primary);
        color: white;
        padding: 15px 30px;
        border: none;
        border-radius: 25px;
        text-decoration: none;
        font-weight: 600;
        display: inline-block;
        transition: all 0.3s ease;
    }

    .order-btn:hover {
        background: var(--accent);
        transform: translateY(-2px);
        box-shadow: 0 5px 15px rgba(255, 75, 92, 0.4);
    }

    .loading {
        text-align: center;
        padding: 40px;
        color: #666;
    }

    @media (max-width: 768px) {
        .header {
            flex-direction: column;
            gap: 15px;
            text-align: center;
        }
        
        .order-header {
            flex-direction: column;
            gap: 10px;
            align-items: flex-start;
        }
        
        .order-info {
            grid-template-columns: 1fr;
        }
        
        .item-row {
            flex-direction: column;
            align-items: flex-start;
            gap: 8px;
        }
    }
</style>
</head>
<body>

<div class="header">
    <h1>Order History</h1>
    <a href="GetAllRestaurantsServlet" class="back-btn">Back to Restaurants</a>
</div>

<div class="orders-container">
    <% if (userOrders != null && !userOrders.isEmpty()) { %>
        <% 
        OrderItemDAOImpl orderItemDAO = new OrderItemDAOImpl();
        MenuDAOImpl menuDAO = new MenuDAOImpl();
        
        // Sequential numbering starting from 1
        int sequentialNumber = 1;
        
        for (Orders order : userOrders) { 
            List<OrderItem> orderItems = orderItemDAO.getOrderItemsByOrderId(order.getOrderId());
        %>
            <div class="order-card">
                <div class="order-header">
                    <div class="order-id">Order #<%= sequentialNumber %></div>
                    <div class="order-status status-<%= order.getStatus().toLowerCase() %>">
                        <%= order.getStatus() %>
                    </div>
                </div>
                
                <div class="order-info">
                    <div class="info-item">
                        <div class="info-label">Order Date</div>
                        <div class="info-value"><%= order.getOrderDate() %></div>
                    </div>
                    
                    <div class="info-item">
                        <div class="info-label">Payment Method</div>
                        <div class="info-value">
                            <%= order.getPaymentmode().equals("cash") ? "Cash on Delivery" :
                                order.getPaymentmode().equals("card") ? "Credit/Debit Card" :
                                order.getPaymentmode().equals("upi") ? "UPI Payment" :
                                order.getPaymentmode().equals("wallet") ? "Digital Wallet" : order.getPaymentmode() %>
                        </div>
                    </div>
                    
                    <div class="info-item">
                        <div class="info-label">Total Items</div>
                        <div class="info-value"><%= orderItems.size() %> items</div>
                    </div>
                </div>
                
                <div class="order-items">
                    <div class="order-items-header" onclick="toggleOrderItems(<%= order.getOrderId() %>)">
                        <h4>Order Items (<%= orderItems.size() %> items)</h4>
                        <span class="dropdown-icon" id="items-icon-<%= order.getOrderId() %>">▼</span>
                    </div>
                    
                    <div class="order-items-content" id="items-content-<%= order.getOrderId() %>">
                        <div class="items-container">
                            <% for (OrderItem item : orderItems) { 
                                Menu menu = menuDAO.getMenu(item.getMenuId());
                                String itemName = (menu != null) ? menu.getItemName() : "Item #" + item.getMenuId();
                            %>
                                <div class="item-row">
                                    <div class="item-details">
                                        <div class="item-name"><%= itemName %></div>
                                        <div class="item-quantity-info">
                                            <span class="quantity-badge"><%= item.getQuantity() %>x</span>
                                            <span class="unit-price">₹<%= String.format("%.2f", item.getPrice()) %> each</span>
                                        </div>
                                    </div>
                                    <div class="item-total">₹<%= String.format("%.2f", item.getTotalPrice()) %></div>
                                </div>
                            <% } %>
                        </div>
                    </div>
                </div>
                
                <div class="order-total">
                    <span>Total Amount Paid</span>
                    <span>₹<%= String.format("%.2f", order.getTotalAmount()) %></span>
                </div>
            </div>
        <% 
            sequentialNumber++; // Increment for next order
        } %>
        
    <% } else { %>
        <!-- Empty Orders State -->
        <div class="empty-orders">
            <h3>No Orders Yet</h3>
            <p>You haven't placed any orders yet. Start exploring delicious food options!</p>
            <a href="GetAllRestaurantsServlet" class="order-btn">Browse Restaurants</a>
        </div>
    <% } %>
</div>

<script>
function toggleOrderItems(orderId) {
    console.log('Toggling order items for order ID:', orderId); // Debug log
    
    const content = document.getElementById('items-content-' + orderId);
    const icon = document.getElementById('items-icon-' + orderId);
    
    console.log('Content element:', content); // Debug log
    console.log('Icon element:', icon); // Debug log
    
    if (content && icon) {
        if (content.classList.contains('expanded')) {
            // Collapse
            content.classList.remove('expanded');
            icon.classList.remove('rotated');
            icon.textContent = '▼';
            console.log('Collapsed order items'); // Debug log
        } else {
            // Expand
            content.classList.add('expanded');
            icon.classList.add('rotated');
            icon.textContent = '▲';
            console.log('Expanded order items'); // Debug log
        }
    } else {
        console.error('Could not find content or icon elements for order:', orderId);
    }
}

// Test function to expand all order items (for debugging)
function expandAllOrderItems() {
    const allContent = document.querySelectorAll('.order-items-content');
    const allIcons = document.querySelectorAll('.dropdown-icon');
    
    allContent.forEach(content => {
        content.classList.add('expanded');
    });
    
    allIcons.forEach(icon => {
        icon.classList.add('rotated');
        icon.textContent = '▲';
    });
    
    console.log('Expanded all order items for debugging');
}

// Call this after page loads for testing
window.onload = function() {
    console.log('Page loaded. Found', document.querySelectorAll('.order-items-content').length, 'order item sections');
    
    // Uncomment the next line to expand all items for testing
    // expandAllOrderItems();
};
</script>

</body>
</html>