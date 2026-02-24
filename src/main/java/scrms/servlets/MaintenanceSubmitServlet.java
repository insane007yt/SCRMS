package scrms.servlets;

import com.google.gson.Gson;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import scrms.dao.DAOFactory;
import scrms.dao.MaintenanceDAO;
import scrms.model.MaintenanceRequest;
import scrms.model.User;

@WebServlet(name = "MaintenanceSubmitServlet", urlPatterns = {"/api/maintenance/submit"})
public class MaintenanceSubmitServlet extends HttpServlet {
    private final MaintenanceDAO maintenanceDAO = DAOFactory.getMaintenanceDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String labIdStr = req.getParameter("labId");
        String issue = req.getParameter("issue");
        String priority = req.getParameter("priority");
        if (issue == null || issue.isBlank()) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"error\":\"missing_fields\"}");
            return;
        }
        Integer labId = null;
        try { if (labIdStr != null && !labIdStr.isBlank()) labId = Integer.parseInt(labIdStr); } catch (Exception ignored) {}
        HttpSession session = req.getSession(false);
        Integer userId = null;
        if (session != null) {
            Object u = session.getAttribute("user");
            if (u instanceof User) userId = ((User) u).getId();
        }
        MaintenanceRequest m = new MaintenanceRequest();
        m.setLabId(labId);
        m.setIssue(issue);
        m.setPriority(priority == null ? "Medium" : priority);
        m.setStatus("Pending");
        m.setRequestedByUserId(userId);
        try {
            maintenanceDAO.create(m);
            if (m.getId() <= 0) {
                resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                resp.setContentType("application/json");
                resp.getWriter().write("{\"error\":\"insert_failed\",\"message\":\"ID not generated\"}");
                return;
            }
            resp.setContentType("application/json");
            resp.getWriter().write(new Gson().toJson(java.util.Map.of("success", true, "id", m.getId())));
        } catch (Exception ex) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"error\":\"db\",\"message\":\"" + ex.getMessage().replace("\\\"","'") + "\"}");
        }
    }
}
