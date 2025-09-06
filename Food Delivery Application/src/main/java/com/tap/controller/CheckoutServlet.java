package com.tap.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Timestamp;

import com.tap.Cart;
import com.tap.DAOImpl.OrderItemDAOImpl;
import com.tap.DAOImpl.OrdersDAOImpl;
import com.tap.models.CartItem;
import com.tap.models.OrderItem;
import com.tap.models.Orders;
import com.tap.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/CheckoutServlet")
public class CheckoutServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        System.out.println("CheckoutServlet: Processing checkout request");
        
        HttpSession session = req.getSession();
        Cart cart = (Cart) session.getAttribute("cart");
        Integer restaurantId = (Integer) session.getAttribute("restaurantId");
        Integer userId = (Integer) session.getAttribute("userId");
        
        // Validate cart exists and is not empty
        if (cart == null || cart.getItems().isEmpty()) {
            System.out.println("CheckoutServlet: Cart is empty, redirecting");
            resp.sendRedirect("cart.jsp?message=" + java.net.URLEncoder.encode("Your cart is empty", "UTF-8") + "&type=error");
            return;
        }
        
        // Get form parameters
        String customerName = req.getParameter("customerName");
        String customerEmail = req.getParameter("customerEmail");
        String customerPhone = req.getParameter("customerPhone");
        String addressType = req.getParameter("addressType");
        String deliveryAddress = req.getParameter("deliveryAddress");
        String existingAddress = req.getParameter("existingAddress");
        String paymentMode = req.getParameter("paymentMode");
        
        System.out.println("CheckoutServlet: Form data - Name: " + customerName + ", Email: " + customerEmail);
        System.out.println("CheckoutServlet: Address Type: " + addressType + ", Payment: " + paymentMode);
        
        // Validate required fields
        if (isNullOrEmpty(customerName) || isNullOrEmpty(customerEmail) || 
            isNullOrEmpty(customerPhone) || isNullOrEmpty(paymentMode)) {
            System.out.println("CheckoutServlet: Missing required fields");
            resp.sendRedirect("checkout.jsp?message=" + java.net.URLEncoder.encode("Please fill all required fields", "UTF-8") + "&type=error");
            return;
        }
        
        // Determine final delivery address
        String finalAddress;
        if ("existing".equals(addressType) && !isNullOrEmpty(existingAddress)) {
            finalAddress = existingAddress;
        } else if ("new".equals(addressType) && !isNullOrEmpty(deliveryAddress)) {
            finalAddress = deliveryAddress;
        } else if (!isNullOrEmpty(deliveryAddress)) {
            finalAddress = deliveryAddress;
        } else {
            System.out.println("CheckoutServlet: No delivery address provided");
            resp.sendRedirect("checkout.jsp?message=" + java.net.URLEncoder.encode("Please provide delivery address", "UTF-8") + "&type=error");
            return;
        }
        
        // Calculate total amount (including delivery and taxes)
        double subtotal = cart.getTotalPrice();
        double deliveryFee = 30.0;
        double taxes = subtotal * 0.05; // 5% tax
        double totalAmount = subtotal + deliveryFee + taxes;
        
        System.out.println("CheckoutServlet: Order totals - Subtotal: " + subtotal + ", Total: " + totalAmount);
        
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) {
                System.out.println("CheckoutServlet: Database connection failed");
                resp.sendRedirect("checkout.jsp?message=" + java.net.URLEncoder.encode("Database connection failed", "UTF-8") + "&type=error");
                return;
            }
            
            conn.setAutoCommit(false); // Start transaction
            
            // Insert order
            String insertOrderSQL = "INSERT INTO orders (userId, restaurantId, totalAmount, status, orderDate, paymentmode, address) VALUES (?, ?, ?, ?, ?, ?, ?)";
            PreparedStatement orderStmt = conn.prepareStatement(insertOrderSQL, Statement.RETURN_GENERATED_KEYS);
            
            orderStmt.setInt(1, userId != null ? userId : 0);
            orderStmt.setInt(2, restaurantId != null ? restaurantId : 0);
            orderStmt.setDouble(3, totalAmount);
            orderStmt.setString(4, "Pending");
            orderStmt.setTimestamp(5, new Timestamp(System.currentTimeMillis()));
            orderStmt.setString(6, paymentMode);
            orderStmt.setString(7, finalAddress);
            
            int orderResult = orderStmt.executeUpdate();
            System.out.println("CheckoutServlet: Order insert result: " + orderResult);
            
            if (orderResult <= 0) {
                conn.rollback();
                resp.sendRedirect("checkout.jsp?message=" + java.net.URLEncoder.encode("Failed to create order", "UTF-8") + "&type=error");
                return;
            }
            
            // Get generated order ID
            int orderId = 0;
            ResultSet generatedKeys = orderStmt.getGeneratedKeys();
            if (generatedKeys.next()) {
                orderId = generatedKeys.getInt(1);
                System.out.println("CheckoutServlet: Generated Order ID: " + orderId);
            } else {
                conn.rollback();
                resp.sendRedirect("checkout.jsp?message=" + java.net.URLEncoder.encode("Failed to get order ID", "UTF-8") + "&type=error");
                return;
            }
            
            // Insert order items
            String insertOrderItemSQL = "INSERT INTO orderitem (orderId, menuId, quantity, totalPrice) VALUES (?, ?, ?, ?)";
            PreparedStatement itemStmt = conn.prepareStatement(insertOrderItemSQL);
            
            for (CartItem cartItem : cart.getItems().values()) {
                itemStmt.setInt(1, orderId);
                itemStmt.setInt(2, cartItem.getMenuId());
                itemStmt.setInt(3, cartItem.getQuantity());
                itemStmt.setDouble(4, cartItem.getTotalPrice());
                
                int itemResult = itemStmt.executeUpdate();
                System.out.println("CheckoutServlet: Order item insert result for menuId " + cartItem.getMenuId() + ": " + itemResult);
                
                if (itemResult <= 0) {
                    System.out.println("CheckoutServlet: Failed to insert order item for menuId: " + cartItem.getMenuId());
                    conn.rollback();
                    resp.sendRedirect("checkout.jsp?message=" + java.net.URLEncoder.encode("Failed to save order items", "UTF-8") + "&type=error");
                    return;
                }
            }
            
            // Commit transaction
            conn.commit();
            System.out.println("CheckoutServlet: Transaction committed successfully");
            
            // Store order details in session for confirmation page
            session.setAttribute("lastOrderId", orderId);
            session.setAttribute("lastOrderTotal", totalAmount);
            session.setAttribute("lastOrderAddress", finalAddress);
            session.setAttribute("lastOrderPayment", paymentMode);
            session.setAttribute("lastOrderCustomerName", customerName);
            session.setAttribute("lastOrderCustomerEmail", customerEmail);
            session.setAttribute("lastOrderCustomerPhone", customerPhone);
            session.setAttribute("lastOrderSubtotal", subtotal);
            session.setAttribute("lastOrderDeliveryFee", deliveryFee);
            session.setAttribute("lastOrderTaxes", taxes);
            
            // Clear cart after successful order
            cart.clearCart();
            
            System.out.println("CheckoutServlet: Redirecting to success page");
            // Redirect to success page
            resp.sendRedirect("orderSuccess.jsp");
            
        } catch (Exception e) {
            System.out.println("CheckoutServlet: Exception occurred: " + e.getMessage());
            e.printStackTrace();
            try {
                if (conn != null) conn.rollback();
            } catch (Exception rollbackEx) {
                rollbackEx.printStackTrace();
            }
            resp.sendRedirect("checkout.jsp?message=" + java.net.URLEncoder.encode("An error occurred while placing your order", "UTF-8") + "&type=error");
        } finally {
            try {
                if (conn != null) {
                    conn.setAutoCommit(true);
                    conn.close();
                }
            } catch (Exception closeEx) {
                closeEx.printStackTrace();
            }
        }
    }
    
    private boolean isNullOrEmpty(String str) {
        return str == null || str.trim().isEmpty();
    }
}