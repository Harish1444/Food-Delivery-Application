package com.tap.DAO;

import java.util.ArrayList;
import com.tap.models.Menu;

public interface MenuDAO {
    public void addMenu(Menu menu);
    public void updateMenu(Menu menu);
    public void deleteMenu(int id);
    public Menu getMenu(int id);
    public ArrayList<Menu> getAllMenus();
    public ArrayList<Menu> getAllMenusByRestaurantId(int id);
}
