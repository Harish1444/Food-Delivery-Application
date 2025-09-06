package com.tap.controller;

import java.io.IOException;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.regex.Pattern;

import com.tap.DAOImpl.UserDAOImpl;
import com.tap.models.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/SignupServlet")
public class SignupServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    // simple email regex
    private static final Pattern EMAIL_PATTERN = Pattern.compile(
            "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$");

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendRedirect("welcome.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Read parameters (names must match form input name attributes)
        String name = safe(req.getParameter("name"));
        String userName = safe(req.getParameter("userName"));
        String email = safe(req.getParameter("email"));
        String phone = safe(req.getParameter("phone"));
        String address = safe(req.getParameter("address"));
        String password = req.getParameter("password");

        // Server-side validation (mirror client rules)
        if (isNullOrEmpty(name) || isNullOrEmpty(userName) || isNullOrEmpty(email)
                || isNullOrEmpty(phone) || isNullOrEmpty(address) || isNullOrEmpty(password)) {

            resp.sendRedirect("welcome.jsp?message=" +
                    java.net.URLEncoder.encode("All fields are required", "UTF-8") +
                    "&type=error");
            return;
        }

        if (!EMAIL_PATTERN.matcher(email.trim()).matches()) {
            resp.sendRedirect("welcome.jsp?message=" +
                    java.net.URLEncoder.encode("Please enter a valid email address", "UTF-8") +
                    "&type=error");
            return;
        }

        if (password.length() < 6) {
            resp.sendRedirect("welcome.jsp?message=" +
                    java.net.URLEncoder.encode("Password must be at least 6 characters long", "UTF-8") +
                    "&type=error");
            return;
        }

        // normalize email/username to lower-case for uniqueness checks
        email = email.trim().toLowerCase();
        userName = userName.trim();

        try {
            UserDAOImpl userDAO = new UserDAOImpl();
            // Check if email or username already exists
            if (userDAO.getUserByEmail(email) != null) {
                resp.sendRedirect("welcome.jsp?message=" +
                        java.net.URLEncoder.encode("Email already registered", "UTF-8") +
                        "&type=error");
                return;
            }
            if (userDAO.getUserByUsername(userName) != null) {
                resp.sendRedirect("welcome.jsp?message=" +
                        java.net.URLEncoder.encode("Username already taken", "UTF-8") +
                        "&type=error");
                return;
            }

            // Hash the password (SHA-256 here — consider migrating to bcrypt/Argon2)
            String hashedPwd = hashPassword(password);

            User newUser = new User();
            newUser.setName(name.trim());
            newUser.setUserName(userName);
            newUser.setPassword(hashedPwd);
            newUser.setEmail(email);
            newUser.setPhone(phone.trim());
            newUser.setAddress(address.trim());
            newUser.setRole("user"); // default role

            int result = userDAO.addUser(newUser);
            if (result > 0) {
            	resp.sendRedirect("welcome.jsp?message=" +
            	        java.net.URLEncoder.encode("Signup successful! Please login with your credentials.", "UTF-8") +
            	        "&type=success&showLogin=true");
            } else {
                resp.sendRedirect("welcome.jsp?message=" +
                        java.net.URLEncoder.encode("Failed to register user. Try again.", "UTF-8") +
                        "&type=error");
            }
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect("welcome.jsp?message=" +
                    java.net.URLEncoder.encode("Server error occurred. Check logs.", "UTF-8") +
                    "&type=error");
        }
    }

    private boolean isNullOrEmpty(String s) {
        return s == null || s.trim().isEmpty();
    }

    private String safe(String s) {
        return s == null ? "" : s;
    }

    /**
     * SHA-256 hashing for compatibility with existing DB. Strongly consider migrating
     * to bcrypt/Argon2 for production. (See OWASP guidelines.)
     */
    private String hashPassword(String password) {
        if (password == null) return null;
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hashedBytes = md.digest(password.getBytes());
            StringBuilder sb = new StringBuilder();
            for (byte b : hashedBytes) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            e.printStackTrace();
            return password; // fallback — not recommended
        }
    }
}
