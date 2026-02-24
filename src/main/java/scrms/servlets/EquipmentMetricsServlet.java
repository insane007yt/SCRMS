package scrms.servlets;

import com.google.gson.Gson;
import scrms.dao.DAOFactory;
import scrms.dao.EquipmentDAO;
import scrms.model.Equipment;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet(name = "EquipmentMetricsServlet", urlPatterns = {"/api/equipment/metrics"})
public class EquipmentMetricsServlet extends HttpServlet {
    private final EquipmentDAO equipmentDAO = DAOFactory.getEquipmentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String idParam = req.getParameter("equipmentId");
        if (idParam == null) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"error\":\"missing_equipmentId\"}");
            return;
        }

        int equipmentId;
        try {
            equipmentId = Integer.parseInt(idParam);
        } catch (NumberFormatException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"error\":\"invalid_equipmentId\"}");
            return;
        }

        Equipment eq = equipmentDAO.findById(equipmentId);
        if (eq != null) {
            Map<String, Object> m = new HashMap<>();
            m.put("usageHours", eq.getUsageHours());
            m.put("errorCount", eq.getErrorCount());
            m.put("ageYears", eq.getAgeYears());
            resp.setContentType("application/json");
            resp.getWriter().write(new Gson().toJson(m));
            return;
        }

        resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
        resp.getWriter().write("{\"error\":\"not_found\"}");
    }
}
