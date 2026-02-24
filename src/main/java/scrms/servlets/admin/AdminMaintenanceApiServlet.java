package scrms.servlets.admin;

import com.google.gson.Gson;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.*;
import scrms.dao.DAOFactory;
import scrms.dao.MaintenanceDAO;
import scrms.model.MaintenanceRequest;

@WebServlet(name = "AdminMaintenanceApiServlet", urlPatterns = {"/api/admin/maintenance"})
public class AdminMaintenanceApiServlet extends HttpServlet {
    private final MaintenanceDAO maintenanceDAO = DAOFactory.getMaintenanceDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            var list = maintenanceDAO.findAll();
            List<Map<String,Object>> dto = new ArrayList<>();
            for (MaintenanceRequest r : list) {
                Map<String,Object> m = new LinkedHashMap<>();
                m.put("id", r.getId());
                m.put("lab", r.getLabName() != null ? r.getLabName() : (r.getLabId() != null ? ("Lab " + r.getLabId()) : ""));
                m.put("issue", r.getIssue());
                m.put("priority", r.getPriority());
                m.put("status", r.getStatus());
                m.put("date", r.getRequestedAt() != null ? r.getRequestedAt().toLocalDate().toString() : "");
                dto.add(m);
            }
            resp.setContentType("application/json");
            resp.getWriter().write(new Gson().toJson(Map.of("requests", dto)));
        } catch (Exception ex) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"error\":\"db\",\"message\":\"" + ex.getMessage().replace("\"","'") + "\"}");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String id = req.getParameter("id");
        String status = req.getParameter("status");
        if (id == null || status == null) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"error\":\"missing_fields\"}");
            return;
        }
        try {
            int n = Integer.parseInt(id.replaceAll("[^0-9]",""));
            maintenanceDAO.updateStatus(n, status);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\":true}");
        } catch (Exception ex) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"error\":\"db\",\"message\":\"" + ex.getMessage().replace("\"","'") + "\"}");
        }
    }
}
