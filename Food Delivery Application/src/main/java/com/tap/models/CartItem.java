package com.tap.models;

public class CartItem 
{

	private int menuId;
	private int restaurantId;
	private String itemName;
	private double price;
	private int quantity;
	
	public CartItem() {

	}

	public CartItem(int menuId, int restaurantId, String itemName, double price, int quantity) {
		super();
		this.menuId = menuId;
		this.restaurantId = restaurantId;
		this.itemName = itemName;
		this.price = price;
		this.quantity = quantity;
	}

	public int getMenuId() {
		return menuId;
	}

	public void setMenuId(int menuId) {
		this.menuId = menuId;
	}

	public int getRestaurantId() {
		return restaurantId;
	}

	public void setRestaurantId(int restaurantId) {
		this.restaurantId = restaurantId;
	}

	public String getItemName() {
		return itemName;
	}

	public void setItemName(String itemName) {
		this.itemName = itemName;
	}

	public double getPrice() {
		return price;
	}

	public void setPrice(double d) {
		this.price = d;
	}

	public int getQuantity() {
		return quantity;
	}

	public void setQuantity(int quantity) {
		this.quantity = quantity;
	}
	
	

    /**
     * Calculate and return the total price for this cart item
     * @return total price (price * quantity)
     */
    public double getTotalPrice() {
        return this.price * this.quantity;
    }
	
}
