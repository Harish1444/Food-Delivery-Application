package com.tap.DAO;

import java.util.List;
import com.tap.models.Orders;

public interface OrdersDAO {
    
    public boolean addOrder(Orders order);

    public Orders getOrderById(String orderId);

    public boolean updateOrder(Orders order);

    public boolean deleteOrder(String orderId);

    public List<Orders> getAllOrders();
}
