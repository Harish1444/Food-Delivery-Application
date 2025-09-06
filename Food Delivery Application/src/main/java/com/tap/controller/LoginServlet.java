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
import jakarta.servlet.http.HttpSession;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private static final Pattern EMAIL_PATTERN = Pattern.compile(
            "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$");

    @Override
    protected void doGet(jakarta.servlet.http.HttpServletRequest req, jakarta.servlet.http.HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendRedirect("welcome.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String email = req.getParameter("email");
        String password = req.getParameter("password");

        if (isNullOrEmpty(email) || isNullOrEmpty(password)) {
            resp.sendRedirect("welcome.jsp?message=" +
                    java.net.URLEncoder.encode("Please fill in all fields", "UTF-8") +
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
                    java.net.URLEncoder.encode("Invalid email or password", "UTF-8") +
                    "&type=error");
            return;
        }

        try {
            UserDAOImpl userDAO = new UserDAOImpl();
            // normalize email to lower-case (signup stored lower-case)
            User user = userDAO.getUserByEmail(email.trim().toLowerCase());

            if (user != null) {
                boolean passwordMatches = false;

                // If stored password looks like SHA-256 (hex length 64), compare hashes
                String storedPwd = user.getPassword();
                if (storedPwd != null && storedPwd.length() == 64) {
                    String hashedInput = hashPassword(password);
                    passwordMatches = storedPwd.equals(hashedInput);
                } else {
                    // fallback for plain text passwords, if any exist in DB
                    passwordMatches = storedPwd != null && storedPwd.equals(password);
                }

                if (passwordMatches) {
                    HttpSession session = req.getSession();
                    session.setAttribute("userId", user.getUserId());
                    session.setAttribute("userName", user.getName());
                    session.setAttribute("userEmail", user.getEmail());
                    session.setAttribute("userRole", user.getRole());
                 // In LoginServlet.java, after setting other session attributes
                    session.setAttribute("userAddress", user.getAddress());
                    session.setMaxInactiveInterval(30 * 60); // 30 minutes

                    // Update last login date
                    userDAO.updateLastLoginDate(user.getUserId());

                    resp.sendRedirect("GetAllRestaurantsServlet?message=" +
                            java.net.URLEncoder.encode("Welcome back, " + user.getName() + "!", "UTF-8") +
                            "&type=success");
                    return;
                } else {
                    resp.sendRedirect("welcome.jsp?message=" +
                            java.net.URLEncoder.encode("Invalid email or password", "UTF-8") +
                            "&type=error");
                    return;
                }
            } else {
                resp.sendRedirect("welcome.jsp?message=" +
                        java.net.URLEncoder.encode("Invalid email or password", "UTF-8") +
                        "&type=error");
                return;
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
