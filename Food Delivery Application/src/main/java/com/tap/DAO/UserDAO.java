package com.tap.DAO;

import java.util.ArrayList;
import com.tap.models.User;

public interface UserDAO {
    
    int addUser(User user);
    
    User getUserByEmail(String email);
    
    User getUserByUsername(String username);
    
    User getUserById(int userId);
    
    int updateUser(User user);
    
    int deleteUser(int userId);
    
    ArrayList<User> getAllUsers();
    
    int updateLastLoginDate(int userId);
}
