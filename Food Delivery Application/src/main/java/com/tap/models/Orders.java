package com.tap.models;

import java.sql.Timestamp;


public class Orders {

    private int orderId;
    private int userId;
    private int restaurantId;
    private double totalAmount;
    private String status; // e.g., "PLACED", "IN_PROGRESS", "DELIVERED", "CANCELLED"
    private Timestamp orderDate;
    private String paymentmode;
	
    public Orders() {

    }

	public Orders(int orderId, int userId, int restaurantId, double totalAmount, String status, Timestamp orderDate,
			String paymentmode) {
		super();
		this.orderId = orderId;
		this.userId = userId;
		this.restaurantId = restaurantId;
		this.totalAmount = totalAmount;
		this.status = status;
		this.orderDate = orderDate;
		this.paymentmode = paymentmode;
	}

	public int getOrderId() {
		return orderId;
	}

	public void setOrderId(int orderId) {
		this.orderId = orderId;
	}

	public int getUserId() {
		return userId;
	}

	public void setUserId(int userId) {
		this.userId = userId;
	}

	public int getRestaurantId() {
		return restaurantId;
	}

	public void setRestaurantId(int restaurantId) {
		this.restaurantId = restaurantId;
	}

	public double getTotalAmount() {
		return totalAmount;
	}

	public void setTotalAmount(double totalAmount) {
		this.totalAmount = totalAmount;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public Timestamp getOrderDate() {
		return orderDate;
	}

	public void setOrderDate(Timestamp orderDate) {
		this.orderDate = orderDate;
	}

	public String getPaymentmode() {
		return paymentmode;
	}

	public void setPaymentmode(String paymentmode) {
		this.paymentmode = paymentmode;
	}

	@Override
	public String toString() {
		return "Orders [orderId=" + orderId + ", userId=" + userId + ", restaurantId=" + restaurantId + ", totalAmount="
				+ totalAmount + ", status=" + status + ", orderDate=" + orderDate + ", paymentmode=" + paymentmode
				+ "]";
	}
    
    
    
}
