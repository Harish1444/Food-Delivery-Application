package com.tap.controller;

import java.io.IOException;
import java.util.ArrayList;

import com.tap.DAOImpl.RestaurantDAOImpl;
import com.tap.models.Restaurant;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/GetAllRestaurantsServlet")
public class GetAllRestaurantsServlet extends HttpServlet
{
	
	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

		RestaurantDAOImpl res = new RestaurantDAOImpl();
		ArrayList<Restaurant> list = res.getAllRestaurants();
		
		req.setAttribute("restaurants", list);
		
		RequestDispatcher rd = req.getRequestDispatcher("Restaurants.jsp");
		rd.forward(req, resp);
		
	}
	
}
