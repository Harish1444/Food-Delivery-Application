package com.tap.DAOImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.sql.Statement;
import com.tap.DAO.UserDAO;
import com.tap.util.DBConnection;
import com.tap.models.User;

public class UserDAOImpl implements UserDAO {

    // Use backticks to be safe and lowercase column names matching DB schema
    private static final String INSERT_USER =
        "INSERT INTO `user` (name, username, password, email, phone, address, role, createddate) " +
        "VALUES (?, ?, ?, ?, ?, ?, ?, CURRENT_TIMESTAMP)";

    private static final String SELECT_USER_BY_EMAIL =
        "SELECT * FROM `user` WHERE email = ?";

    private static final String SELECT_USER_BY_USERNAME =
        "SELECT * FROM `user` WHERE username = ?";

    private static final String SELECT_USER_BY_ID =
        "SELECT * FROM `user` WHERE userid = ?";

    private static final String UPDATE_USER =
        "UPDATE `user` SET name = ?, username = ?, password = ?, email = ?, phone = ?, address = ?, role = ? WHERE userid = ?";

    private static final String DELETE_USER =
        "DELETE FROM `user` WHERE userid = ?";

    private static final String SELECT_ALL_USERS =
        "SELECT * FROM `user` ORDER BY createddate DESC";

    private static final String UPDATE_LAST_LOGIN =
        "UPDATE `user` SET lastlogindate = CURRENT_TIMESTAMP WHERE userid = ?";

    @Override
    public int addUser(User user) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement ps = connection.prepareStatement(INSERT_USER, Statement.RETURN_GENERATED_KEYS)) {

            if (connection == null) {
                System.err.println("Failed to get database connection");
                return 0;
            }

            ps.setString(1, user.getName());
            ps.setString(2, user.getUserName());
            ps.setString(3, user.getPassword());
            ps.setString(4, user.getEmail());
            ps.setString(5, user.getPhone());
            ps.setString(6, user.getAddress());
            ps.setString(7, user.getRole());

            int affected = ps.executeUpdate();

            // Optionally read generated key if needed
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    user.setUserId(id);
                }
            } catch (SQLException ex) {
                // ignore if driver doesn't return keys
            }

            return affected;
        } catch (SQLException e) {
            System.err.println("SQL Error in addUser: " + e.getMessage());
            e.printStackTrace();
            return 0;
        }
    }

    @Override
    public User getUserByEmail(String email) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement ps = connection.prepareStatement(SELECT_USER_BY_EMAIL)) {

            if (connection == null) {
                System.err.println("Failed to get database connection");
                return null;
            }

            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return extractUserFromResultSet(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("SQL Error in getUserByEmail: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public User getUserByUsername(String username) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement ps = connection.prepareStatement(SELECT_USER_BY_USERNAME)) {

            if (connection == null) {
                System.err.println("Failed to get database connection");
                return null;
            }

            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return extractUserFromResultSet(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("SQL Error in getUserByUsername: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public User getUserById(int userId) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement ps = connection.prepareStatement(SELECT_USER_BY_ID)) {

            if (connection == null) {
                System.err.println("Failed to get database connection");
                return null;
            }

            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return extractUserFromResultSet(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("SQL Error in getUserById: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public int updateUser(User user) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement ps = connection.prepareStatement(UPDATE_USER)) {

            if (connection == null) {
                System.err.println("Failed to get database connection");
                return 0;
            }

            ps.setString(1, user.getName());
            ps.setString(2, user.getUserName());
            ps.setString(3, user.getPassword());
            ps.setString(4, user.getEmail());
            ps.setString(5, user.getPhone());
            ps.setString(6, user.getAddress());
            ps.setString(7, user.getRole());
            ps.setInt(8, user.getUserId());

            return ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("SQL Error in updateUser: " + e.getMessage());
            e.printStackTrace();
            return 0;
        }
    }

    @Override
    public int deleteUser(int userId) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement ps = connection.prepareStatement(DELETE_USER)) {

            if (connection == null) {
                System.err.println("Failed to get database connection");
                return 0;
            }

            ps.setInt(1, userId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("SQL Error in deleteUser: " + e.getMessage());
            e.printStackTrace();
            return 0;
        }
    }

    @Override
    public ArrayList<User> getAllUsers() {
        ArrayList<User> list = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement ps = connection.prepareStatement(SELECT_ALL_USERS);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(extractUserFromResultSet(rs));
            }
        } catch (SQLException e) {
            System.err.println("SQL Error in getAllUsers: " + e.getMessage());
            e.printStackTrace();
        }
        return list;
    }

    @Override
    public int updateLastLoginDate(int userId) {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement ps = connection.prepareStatement(UPDATE_LAST_LOGIN)) {

            if (connection == null) {
                System.err.println("Failed to get database connection");
                return 0;
            }

            ps.setInt(1, userId);
            int result = ps.executeUpdate();
            System.out.println("Last login updated for user ID: " + userId);
            return result;
        } catch (SQLException e) {
            System.err.println("SQL Error in updateLastLoginDate: " + e.getMessage());
            e.printStackTrace();
            return 0;
        }
    }

    private User extractUserFromResultSet(ResultSet rs) throws SQLException {
        User user = new User();

        // use lowercase column names matching your DB schema
        user.setUserId(rs.getInt("userid"));
        user.setName(rs.getString("name"));
        user.setUserName(rs.getString("username"));
        user.setPassword(rs.getString("password"));
        user.setEmail(rs.getString("email"));
        user.setPhone(rs.getString("phone"));
        user.setAddress(rs.getString("address"));
        user.setRole(rs.getString("role"));
        user.setCreatedDate(rs.getTimestamp("createddate"));
        user.setLastLoginDate(rs.getTimestamp("lastlogindate"));
        return user;
    }
}
