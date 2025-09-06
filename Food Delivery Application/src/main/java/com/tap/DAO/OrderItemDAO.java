package com.tap.DAO;

import java.util.List;
import com.tap.models.OrderItem;

public interface OrderItemDAO {
    
    public boolean addOrderItem(OrderItem orderItem);

    public OrderItem getOrderItemById(int orderItemId);

    public boolean updateOrderItem(OrderItem orderItem);

    public boolean deleteOrderItem(int orderItemId);

    public List<OrderItem> getOrderItemsByOrderId(int orderId);

    public List<OrderItem> getAllOrderItems();
}
