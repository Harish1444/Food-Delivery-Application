package com.tap.DAOImpl;

import com.tap.DAO.OrdersDAO;
import com.tap.models.Orders;
import com.tap.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class OrdersDAOImpl implements OrdersDAO {

    private Connection conn;

    public OrdersDAOImpl() {
        conn = DBConnection.getConnection(); // Assumes you have a utility class for DB connection
    }

    @Override
    public boolean addOrder(Orders order) {
        String sql = "INSERT INTO orders (userId, restaurantId, totalAmount, status, orderDate, paymentmode) VALUES (?, ?, ?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, order.getUserId());
            ps.setInt(2, order.getRestaurantId());
            ps.setDouble(3, order.getTotalAmount());
            ps.setString(4, order.getStatus());
            ps.setTimestamp(5, order.getOrderDate());
            ps.setString(6, order.getPaymentmode());

            int rowsInserted = ps.executeUpdate();
            
            if (rowsInserted > 0) {
                // Get the generated order ID
                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        order.setOrderId(generatedKeys.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public Orders getOrderById(String orderId) {
        String sql = "SELECT * FROM orders WHERE orderId = ?";
        Orders order = null;

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, Integer.parseInt(orderId));
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                order = new Orders(
                    rs.getInt("orderId"),
                    rs.getInt("userId"),
                    rs.getInt("restaurantId"),
                    rs.getDouble("totalAmount"),
                    rs.getString("status"),
                    rs.getTimestamp("orderDate"),
                    rs.getString("paymentmode")
                );
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return order;
    }

    @Override
    public boolean updateOrder(Orders order) {
        String sql = "UPDATE orders SET userId = ?, restaurantId = ?, totalAmount = ?, status = ?, orderDate = ?, paymentmode = ? WHERE orderId = ?";

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, order.getUserId());
            ps.setInt(2, order.getRestaurantId());
            ps.setDouble(3, order.getTotalAmount());
            ps.setString(4, order.getStatus());
            ps.setTimestamp(5, order.getOrderDate());
            ps.setString(6, order.getPaymentmode());
            ps.setInt(7, order.getOrderId());

            int rowsUpdated = ps.executeUpdate();
            return rowsUpdated > 0;

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public boolean deleteOrder(String orderId) {
        String sql = "DELETE FROM orders WHERE orderId = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, Integer.parseInt(orderId));
            int rowsDeleted = ps.executeUpdate();
            return rowsDeleted > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public List<Orders> getAllOrders() {
        List<Orders> ordersList = new ArrayList<>();
        String sql = "SELECT * FROM orders";

        try (Statement stmt = conn.createStatement(); ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                Orders order = new Orders(
                    rs.getInt("orderId"),
                    rs.getInt("userId"),
                    rs.getInt("restaurantId"),
                    rs.getDouble("totalAmount"),
                    rs.getString("status"),
                    rs.getTimestamp("orderDate"),
                    rs.getString("paymentmode")
                );
                ordersList.add(order);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return ordersList;
    }
    
    
    public List<Orders> getOrdersByUserId(int userId) {
        List<Orders> userOrders = new ArrayList<>();
        String sql = "SELECT * FROM orders WHERE userId = ? ORDER BY orderDate DESC";
        
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            
            while (rs.next()) {
                Orders order = new Orders(
                    rs.getInt("orderId"),
                    rs.getInt("userId"),
                    rs.getInt("restaurantId"),
                    rs.getDouble("totalAmount"),
                    rs.getString("status"),
                    rs.getTimestamp("orderDate"),
                    rs.getString("paymentmode")
                );
                userOrders.add(order);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return userOrders;
    }
}
