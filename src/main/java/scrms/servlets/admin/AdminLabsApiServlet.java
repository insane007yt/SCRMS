package scrms.servlets.admin;

import com.google.gson.Gson;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.*;
import scrms.dao.DAOFactory;
import scrms.dao.LabsDAO;
import scrms.model.LabInfo;

@WebServlet(name = "AdminLabsApiServlet", urlPatterns = {"/api/admin/labs"})
public class AdminLabsApiServlet extends HttpServlet {
    private final LabsDAO labsDAO = DAOFactory.getLabsDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            List<LabInfo> labs = labsDAO.findAll();
            List<Map<String,Object>> dto = new ArrayList<>();
            for (LabInfo l : labs) {
                Map<String,Object> m = new LinkedHashMap<>();
                m.put("id", l.getId());
                m.put("name", l.getName());
                m.put("capacity", l.getCapacity());
                m.put("equipment", l.getEquipment());
                m.put("status", l.getStatus());
                dto.add(m);
            }
            resp.setContentType("application/json");
            resp.getWriter().write(new Gson().toJson(Map.of("labs", dto)));
        } catch (Exception ex) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"error\":\"db\",\"message\":\"" + ex.getMessage().replace("\"","'") + "\"}");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String name = req.getParameter("name");
        String capacityStr = req.getParameter("capacity");
        String equipment = req.getParameter("equipment");
        String status = Optional.ofNullable(req.getParameter("status")).orElse("Available");
        if (name == null || capacityStr == null || equipment == null) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"error\":\"missing_fields\"}");
            return;
        }
        int capacity = 0; try { capacity = Integer.parseInt(capacityStr); } catch (Exception ignored) {}
        LabInfo lab = new LabInfo();
        lab.setName(name);
        lab.setCapacity(capacity);
        lab.setEquipment(equipment);
        lab.setStatus(status);
        try {
            labsDAO.create(lab);
            if (lab.getId() <= 0) throw new RuntimeException("ID not generated");
            Map<String,Object> m = new LinkedHashMap<>();
            m.put("id", lab.getId());
            m.put("name", lab.getName());
            m.put("capacity", lab.getCapacity());
            m.put("equipment", lab.getEquipment());
            m.put("status", lab.getStatus());
            resp.setContentType("application/json");
            resp.getWriter().write(new Gson().toJson(Map.of("success", true, "lab", m)));
        } catch (Exception ex) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"error\":\"db\",\"message\":\"" + ex.getMessage().replace("\"","'") + "\"}");
        }
    }
}
