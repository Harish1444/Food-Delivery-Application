package com.tap.controller;

import java.io.IOException;
import java.util.ArrayList;

import com.tap.DAOImpl.MenuDAOImpl;
import com.tap.models.Menu;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;


@WebServlet("/GetMenus")
public class GetMenuServlet extends HttpServlet
{
	@Override
	protected void service(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

			int rest_id = Integer.parseInt(req.getParameter("rest_id"));
			
			
			MenuDAOImpl mdi = new MenuDAOImpl();
			ArrayList<Menu> menus = mdi.getAllMenusByRestaurantId(rest_id);
			
			
			req.setAttribute("menus", menus);
			
			RequestDispatcher rd = req.getRequestDispatcher("Menus.jsp");
			rd.forward(req, resp);

	}
}
