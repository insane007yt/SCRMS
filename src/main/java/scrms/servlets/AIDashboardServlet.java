package scrms.servlets;

import scrms.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;
import java.io.IOException;

@WebServlet(name = "AIDashboardServlet", urlPatterns = {"/ai-dashboard"})
public class AIDashboardServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        if (user == null) {
            resp.sendRedirect("jsp/login.jsp");
            return;
        }
        
        // AI dashboard is available to all authenticated users
        req.getRequestDispatcher("jsp/aiDashboard.jsp").forward(req, resp);
    }
}