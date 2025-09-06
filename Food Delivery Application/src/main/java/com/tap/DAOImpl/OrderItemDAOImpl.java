package com.tap.DAOImpl;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import com.tap.DAO.OrderItemDAO;
import com.tap.models.OrderItem;
import com.tap.util.DBConnection;


public class OrderItemDAOImpl implements OrderItemDAO {

    // Queries
    private static final String INSERT_ORDER_ITEM = 
        "INSERT INTO OrderItem (orderId, menuId, quantity, price) VALUES (?, ?, ?, ?)";
    
    private static final String SELECT_ORDER_ITEM_BY_ID = 
        "SELECT * FROM OrderItem WHERE orderItemId = ?";
    
    private static final String UPDATE_ORDER_ITEM = 
        "UPDATE OrderItem SET orderId = ?, menuId = ?, quantity = ?, price = ? WHERE orderItemId = ?";
    
    private static final String DELETE_ORDER_ITEM = 
        "DELETE FROM OrderItem WHERE orderItemId = ?";
    
    private static final String SELECT_ORDER_ITEMS_BY_ORDER_ID = 
        "SELECT * FROM OrderItem WHERE orderId = ?";
    
    private static final String SELECT_ALL_ORDER_ITEMS = 
        "SELECT * FROM OrderItem";
    
    Connection con = DBConnection.getConnection();

    @Override
    public boolean addOrderItem(OrderItem orderItem) {
        try (
        		
             PreparedStatement ps = con.prepareStatement(INSERT_ORDER_ITEM)) {
             
            ps.setInt(1, orderItem.getOrderId());
            ps.setInt(2, orderItem.getMenuId());
            ps.setInt(3, orderItem.getQuantity());
            ps.setDouble(4, orderItem.getPrice());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public OrderItem getOrderItemById(int orderItemId) {
        try (
             PreparedStatement ps = con.prepareStatement(SELECT_ORDER_ITEM_BY_ID)) {
             
            ps.setInt(1, orderItemId);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                return new OrderItem(
                    rs.getInt("orderItemId"),
                    rs.getInt("orderId"),
                    rs.getInt("menuId"),
                    rs.getInt("quantity"),
                    rs.getDouble("price")
                );
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public boolean updateOrderItem(OrderItem orderItem) {
        try (
             PreparedStatement ps = con.prepareStatement(UPDATE_ORDER_ITEM)) {
             
            ps.setInt(1, orderItem.getOrderId());
            ps.setInt(2, orderItem.getMenuId());
            ps.setInt(3, orderItem.getQuantity());
            ps.setDouble(4, orderItem.getPrice());
            ps.setInt(5, orderItem.getOrderItemId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public boolean deleteOrderItem(int orderItemId) {
        try (
             PreparedStatement ps = con.prepareStatement(DELETE_ORDER_ITEM)) {
             
            ps.setInt(1, orderItemId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public List<OrderItem> getOrderItemsByOrderId(int orderId) {
        List<OrderItem> items = new ArrayList<>();
        try (
             PreparedStatement ps = con.prepareStatement(SELECT_ORDER_ITEMS_BY_ORDER_ID)) {
             
            ps.setInt(1, orderId);
            ResultSet rs = ps.executeQuery();
            
            while (rs.next()) {
                items.add(new OrderItem(
                    rs.getInt("orderItemId"),
                    rs.getInt("orderId"),
                    rs.getInt("menuId"),
                    rs.getInt("quantity"),
                    rs.getDouble("price")
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return items;
    }

    @Override
    public List<OrderItem> getAllOrderItems() {
        List<OrderItem> items = new ArrayList<>();
        try (
             PreparedStatement ps = con.prepareStatement(SELECT_ALL_ORDER_ITEMS);
             ResultSet rs = ps.executeQuery()) {
             
            while (rs.next()) {
                items.add(new OrderItem(
                    rs.getInt("orderItemId"),
                    rs.getInt("orderId"),
                    rs.getInt("menuId"),
                    rs.getInt("quantity"),
                    rs.getDouble("price")
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return items;
    }
}
