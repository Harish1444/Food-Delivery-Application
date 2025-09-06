package com.tap.DAO;

import java.util.ArrayList;
import com.tap.models.Restaurant;

public interface RestaurantDAO {
    public void addRestaurant(Restaurant restaurant);
    public void updateRestaurant(Restaurant restaurant);
    public void deleteRestaurant(int id);
    public Restaurant getRestaurant(int id);
    public ArrayList<Restaurant> getAllRestaurants();
}
