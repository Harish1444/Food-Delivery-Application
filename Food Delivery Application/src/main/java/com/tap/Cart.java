package com.tap;
import java.util.Collection;
import java.util.HashMap;
import java.util.Map;

import com.tap.models.CartItem;

public class Cart {

	Map<Integer,CartItem> cart = new HashMap<>();
	
    public void addItem(CartItem ci) {

            int menuId = ci.getMenuId();
            
            if (cart.containsKey(menuId)) {
                // If item already exists, update quantity
                CartItem existingItem = cart.get(menuId);
                existingItem.setQuantity(existingItem.getQuantity() + ci.getQuantity());
            } else {
                // Add new item to cart
                cart.put(menuId, ci);
            }
        
    }
    
    public void updateItem(int menuId, int quantity) {
        if (cart.containsKey(menuId)) {
            if (quantity <= 0) {
                // Remove item if quantity is 0 or negative
                cart.remove(menuId);
            } else {
                // Get the existing item and update its quantity
                CartItem existingItem = cart.get(menuId);
                existingItem.setQuantity(quantity);
                // Put it back in the cart (though not strictly necessary since we're modifying the object reference)
                cart.put(menuId, existingItem);
            }
        }
    }

//    // Alternative more concise version:
//    public void updateItem(int menuId, int quantity) {
//        if (cart.containsKey(menuId)) {
//            if (quantity <= 0) {
//                cart.remove(menuId);
//            } else {
//                cart.get(menuId).setQuantity(quantity);
//            }
//        }
//    }
    
    
    // Delete item from cart
    public void deleteItem(int id) {
        cart.remove(id);
    }
    
    
    
    
    // **METHODS REQUIRED BY YOUR JSP:**

    // Get all items in the cart - used in JSP: cart.getItems().isEmpty() and cart.getItems().values()
    public Map<Integer, CartItem> getItems() {
        return cart;
    }

    // Check if cart is empty - used in JSP: !cart.getItems().isEmpty()
    public boolean isEmpty() {
        return cart.isEmpty();
    }

    // Get total number of unique items in cart - used in JSP: cart.getCartSize()
    public int getCartSize() {
        return cart.size();
    }

    // Get total quantity of all items - used in JSP: cart.getTotalQuantity()
    public int getTotalQuantity() {
        return cart.values().stream()
                   .mapToInt(CartItem::getQuantity)
                   .sum();
    }

    // Get total price of all items in cart - used in JSP: cart.getTotalPrice()
    public double getTotalPrice() {
        return cart.values().stream()
                   .mapToDouble(item -> item.getPrice() * item.getQuantity())
                   .sum();
    }

    // Clear entire cart - used in JSP action "clear"
    public void clearCart() {
        cart.clear();
    }

    // **ADDITIONAL USEFUL METHODS:**

    // Get a specific item by menu ID
    public CartItem getItem(int menuId) {
        return cart.get(menuId);
    }

    // Check if cart contains a specific item
    public boolean containsItem(int menuId) {
        return cart.containsKey(menuId);
    }

    // Get quantity of a specific item
    public int getQuantity(int menuId) {
        CartItem item = cart.get(menuId);
        return item != null ? item.getQuantity() : 0;
    }

    // Get all cart items as a collection
    public Collection<CartItem> getCartItems() {
        return cart.values();
    }
	
}
