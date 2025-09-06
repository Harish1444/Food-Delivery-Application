package com.tap.DAOImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

import com.tap.DAO.MenuDAO;
import com.tap.models.Menu;
import com.tap.util.DBConnection;

public class MenuDAOImpl implements MenuDAO {

    private String INSERT = "INSERT INTO menu(`menuId`, `restaurantId`, `itemName`, `description`, `price`, `availability`) VALUES (?, ?, ?, ?, ?, ?)";
    private String SELECT = "SELECT * FROM menu WHERE menuId = ?";
    private String UPDATE = "UPDATE menu SET restaurantId = ?, itemName = ?, description = ?, price = ?, availability = ? WHERE menuId = ?";
    private String DELETE = "DELETE FROM menu WHERE menuId = ?";
    private String GET_ALL_MENUS = "SELECT * FROM menu";
    private String GET_ALL_MENUS_BY_RESTAURANT_ID = "select * from menu where restaurantid = ?";

    Connection con = DBConnection.getConnection();

    @Override
    public void addMenu(Menu menu) {
        try {
            PreparedStatement pst = con.prepareStatement(INSERT);
            pst.setInt(1, menu.getMenuId());
            pst.setInt(2, menu.getRestaurantId());
            pst.setString(3, menu.getItemName());
            pst.setString(4, menu.getDescription());
            pst.setDouble(5, menu.getPrice());
            pst.setBoolean(6, menu.isAvailable());

            pst.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void updateMenu(Menu menu) {
        try {
            PreparedStatement pst = con.prepareStatement(UPDATE);
            pst.setInt(1, menu.getRestaurantId());
            pst.setString(2, menu.getItemName());
            pst.setString(3, menu.getDescription());
            pst.setDouble(4, menu.getPrice());
            pst.setBoolean(5, menu.isAvailable());
            pst.setInt(6, menu.getMenuId());

            pst.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void deleteMenu(int id) {
        try {
            PreparedStatement pst = con.prepareStatement(DELETE);
            pst.setInt(1, id);

            pst.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public Menu getMenu(int id) {
        Menu menu = null;
        try {
            PreparedStatement pst = con.prepareStatement(SELECT);
            pst.setInt(1, id);

            ResultSet rs = pst.executeQuery();
            if (rs.next()) {
                menu = new Menu();
                menu.setMenuId(rs.getInt("menuId"));
                menu.setRestaurantId(rs.getInt("restaurantId"));
                menu.setItemName(rs.getString("itemName"));
                menu.setDescription(rs.getString("description"));
                menu.setPrice(rs.getDouble("price"));
                menu.setAvailable(rs.getBoolean("availability"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return menu;
    }

    @Override
    public ArrayList<Menu> getAllMenus() {
        ArrayList<Menu> menus = new ArrayList<>();
        try {
            PreparedStatement pst = con.prepareStatement(GET_ALL_MENUS);
            ResultSet rs = pst.executeQuery();

            while (rs.next()) {
                Menu menu = new Menu();
                menu.setMenuId(rs.getInt("menuId"));
                menu.setRestaurantId(rs.getInt("restaurantId"));
                menu.setItemName(rs.getString("itemName"));
                menu.setDescription(rs.getString("description"));
                menu.setPrice(rs.getDouble("price"));
                menu.setAvailable(rs.getBoolean("availability"));

                menus.add(menu);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return menus;
    }
    
    @Override
    public ArrayList<Menu> getAllMenusByRestaurantId(int restaurantId) {
        ArrayList<Menu> menus = new ArrayList<>();
        try {
            PreparedStatement pst = con.prepareStatement(GET_ALL_MENUS_BY_RESTAURANT_ID);
            pst.setInt(1, restaurantId);

            ResultSet rs = pst.executeQuery();
            while (rs.next()) {
                Menu menu = new Menu();
                menu.setMenuId(rs.getInt("menuId"));
                menu.setRestaurantId(rs.getInt("restaurantId"));
                menu.setItemName(rs.getString("itemName"));
                menu.setDescription(rs.getString("description"));
                menu.setPrice(rs.getDouble("price"));
                menu.setRatings(rs.getDouble("ratings"));
                menu.setAvailable(rs.getBoolean("isAvailable"));
                menu.setImagePath(rs.getString("imagePath")); // make sure DB column exists

                menus.add(menu);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return menus;
    }

}
