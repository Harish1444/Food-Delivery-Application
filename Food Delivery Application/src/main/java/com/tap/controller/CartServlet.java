package com.tap.controller;

import java.io.IOException;

import com.tap.Cart;
import com.tap.DAO.MenuDAO;
import com.tap.DAOImpl.MenuDAOImpl;
import com.tap.models.CartItem;
import com.tap.models.Menu;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/cartServlet")
public class CartServlet extends HttpServlet {

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        
        HttpSession session = req.getSession();
        Cart cart = (Cart) session.getAttribute("cart");
        
        // Get restaurant IDs
        String newRestaurantIdParam = req.getParameter("restaurantId");
        Integer sessionRestaurantId = (Integer) session.getAttribute("restaurantId");
        
        // Handle case where restaurantId parameter might be null
        int newRestaurantId = 0;
        if (newRestaurantIdParam != null && !newRestaurantIdParam.isEmpty()) {
            try {
                newRestaurantId = Integer.parseInt(newRestaurantIdParam);
            } catch (NumberFormatException e) {
                session.setAttribute("errorMessage", "Invalid restaurant ID");
                resp.sendRedirect("cart.jsp");
                return;
            }
        }
        
        // Initialize cart if it doesn't exist or if switching restaurants
        if (cart == null || (newRestaurantId != 0 && (sessionRestaurantId == null || newRestaurantId != sessionRestaurantId))) {
            cart = new Cart();
            session.setAttribute("cart", cart);
            if (newRestaurantId != 0) {
                session.setAttribute("restaurantId", newRestaurantId);
            }
        }

        String action = req.getParameter("action");
        
        if (action == null) {
            session.setAttribute("errorMessage", "No action specified");
            resp.sendRedirect("cart.jsp");
            return;
        }

        try {
            if (action.equals("add")) {
                addItemToCart(req, cart, session);
            } else if (action.equals("update")) {
                updateCartItem(req, cart, session);
            } else if (action.equals("remove")) {
                removeItemFromCart(req, cart, session);
            } else if (action.equals("clear")) {
                clearCart(cart, session);
            } else {
                session.setAttribute("errorMessage", "Invalid action: " + action);
            }
        } catch (Exception e) {
            session.setAttribute("errorMessage", "An error occurred: " + e.getMessage());
            e.printStackTrace();
        }

        resp.sendRedirect("cart.jsp");
    }

    private void addItemToCart(HttpServletRequest req, Cart cart, HttpSession session) {
        try {
            int menuId = Integer.parseInt(req.getParameter("menuId"));
            int quantity = Integer.parseInt(req.getParameter("quantity"));

            if (quantity <= 0) {
                session.setAttribute("errorMessage", "Invalid quantity");
                return;
            }

            MenuDAOImpl mdi = new MenuDAOImpl();
            Menu menu = mdi.getMenu(menuId);

            if (menu != null) {
                CartItem cartItem = new CartItem();
                cartItem.setMenuId(menu.getMenuId());
                cartItem.setRestaurantId(menu.getRestaurantId());
                cartItem.setItemName(menu.getItemName());
                cartItem.setPrice(menu.getPrice());
                cartItem.setQuantity(quantity);

                cart.addItem(cartItem);
                session.setAttribute("successMessage", menu.getItemName() + " added to cart successfully!");
            } else {
                session.setAttribute("errorMessage", "Menu item not found");
            }
        } catch (NumberFormatException e) {
            session.setAttribute("errorMessage", "Invalid menu ID or quantity");
        }
    }

    private void updateCartItem(HttpServletRequest req, Cart cart, HttpSession session) {
        try {
            // Check both "menuId" and "itemId" parameters for flexibility
            String menuIdParam = req.getParameter("menuId");
            String itemIdParam = req.getParameter("itemId");
            
            int menuId = 0;
            if (menuIdParam != null && !menuIdParam.isEmpty()) {
                menuId = Integer.parseInt(menuIdParam);
            } else if (itemIdParam != null && !itemIdParam.isEmpty()) {
                menuId = Integer.parseInt(itemIdParam);
            } else {
                session.setAttribute("errorMessage", "No item ID provided for update");
                return;
            }

            int quantity = Integer.parseInt(req.getParameter("quantity"));

            if (quantity < 0) {
                session.setAttribute("errorMessage", "Invalid quantity");
                return;
            }

            CartItem existingItem = cart.getItem(menuId);
            if (existingItem != null) {
                String itemName = existingItem.getItemName();
                cart.updateItem(menuId, quantity);
                
                if (quantity == 0) {
                    session.setAttribute("successMessage", itemName + " removed from cart");
                } else {
                    session.setAttribute("successMessage", itemName + " quantity updated to " + quantity);
                }
            } else {
                session.setAttribute("errorMessage", "Item not found in cart");
            }
        } catch (NumberFormatException e) {
            session.setAttribute("errorMessage", "Invalid item ID or quantity");
        }
    }

    private void removeItemFromCart(HttpServletRequest req, Cart cart, HttpSession session) {
        try {
            // Check both "menuId" and "itemId" parameters for flexibility
            String menuIdParam = req.getParameter("menuId");
            String itemIdParam = req.getParameter("itemId");
            
            int menuId = 0;
            if (menuIdParam != null && !menuIdParam.isEmpty()) {
                menuId = Integer.parseInt(menuIdParam);
            } else if (itemIdParam != null && !itemIdParam.isEmpty()) {
                menuId = Integer.parseInt(itemIdParam);
            } else {
                session.setAttribute("errorMessage", "No item ID provided for removal");
                return;
            }

            CartItem existingItem = cart.getItem(menuId);
            if (existingItem != null) {
                String itemName = existingItem.getItemName();
                cart.deleteItem(menuId);
                session.setAttribute("successMessage", itemName + " removed from cart successfully!");
            } else {
                session.setAttribute("errorMessage", "Item not found in cart");
            }
        } catch (NumberFormatException e) {
            session.setAttribute("errorMessage", "Invalid item ID");
        }
    }

    private void clearCart(Cart cart, HttpSession session) {
        cart.clearCart();
        session.setAttribute("successMessage", "Cart cleared successfully!");
    }
}