package scrms.servlets.api;

import com.google.gson.Gson;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import scrms.dao.DAOFactory;
import scrms.dao.EquipmentDAO;
import scrms.model.Equipment;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet(name = "EquipmentMetricsApiServlet", urlPatterns = {"/api/equipment/metrics-alt"})
public class EquipmentMetricsApiServlet extends HttpServlet {
    private final EquipmentDAO equipmentDAO = DAOFactory.getEquipmentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String idParam = req.getParameter("equipmentId");
        int equipmentId = 0;
        try { equipmentId = Integer.parseInt(idParam); } catch (Exception ignored) {}

        int usageHours = 0;
        int errorCount = 0;
        int ageYears = 0;

        if (equipmentId > 0) {
            Equipment eq = equipmentDAO.findById(equipmentId);
            if (eq != null) {
                usageHours = eq.getUsageHours();
                errorCount = eq.getErrorCount();
                ageYears = eq.getAgeYears();
            } else {
                // fallback defaults if equipment not found
                usageHours = 3;
                errorCount = 1;
                ageYears = 2;
            }
        } else {
            // No ID provided; return aggregate-ish safe defaults
            usageHours = 4;
            errorCount = 0;
            ageYears = 3;
        }

        Map<String, Object> out = new HashMap<>();
        out.put("usageHours", usageHours);
        out.put("errorCount", errorCount);
        out.put("ageYears", ageYears);

        resp.setContentType("application/json");
        resp.getWriter().write(new Gson().toJson(out));
    }
}
