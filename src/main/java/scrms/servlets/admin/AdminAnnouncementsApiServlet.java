package scrms.servlets.admin;

import com.google.gson.Gson;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.*;
import scrms.dao.DAOFactory;
import scrms.dao.AnnouncementsDAO;
import scrms.model.Announcement;

@WebServlet(name = "AdminAnnouncementsApiServlet", urlPatterns = {"/api/admin/announcements"})
public class AdminAnnouncementsApiServlet extends HttpServlet {
    private final AnnouncementsDAO annDAO = DAOFactory.getAnnouncementsDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            List<Announcement> list = annDAO.findAll();
            List<Map<String,Object>> dto = new ArrayList<>();
            for (Announcement a : list) {
                Map<String,Object> m = new LinkedHashMap<>();
                m.put("id", a.getId());
                m.put("title", a.getTitle());
                m.put("message", a.getMessage());
                m.put("priority", a.getPriority());
                m.put("date", a.getCreatedAt() != null ? a.getCreatedAt().toLocalDate().toString() : "");
                dto.add(m);
            }
            resp.setContentType("application/json");
            resp.getWriter().write(new Gson().toJson(Map.of("announcements", dto)));
        } catch (Exception ex) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"error\":\"db\",\"message\":\"" + ex.getMessage().replace("\"","'") + "\"}");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String title = req.getParameter("title");
        String message = req.getParameter("message");
        String priority = Optional.ofNullable(req.getParameter("priority")).orElse("Medium");
        String audience = Optional.ofNullable(req.getParameter("audience")).orElse("All");
        if (title == null || message == null) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"error\":\"missing_fields\"}");
            return;
        }
        Announcement a = new Announcement();
        a.setTitle(title);
        a.setMessage(message);
        a.setPriority(priority.substring(0,1).toUpperCase()+priority.substring(1).toLowerCase());
        a.setAudience(audience);
        try {
            annDAO.create(a);
            if (a.getId() <= 0) throw new RuntimeException("ID not generated");
            Map<String,Object> m = new LinkedHashMap<>();
            m.put("id", a.getId());
            m.put("title", a.getTitle());
            m.put("message", a.getMessage());
            m.put("priority", a.getPriority());
            m.put("date", a.getCreatedAt() != null ? a.getCreatedAt().toLocalDate().toString() : "");
            resp.setContentType("application/json");
            resp.getWriter().write(new Gson().toJson(Map.of("success", true, "announcement", m)));
        } catch (Exception ex) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"error\":\"db\",\"message\":\"" + ex.getMessage().replace("\"","'") + "\"}");
        }
    }

    @Override
    protected void doDelete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String id = req.getParameter("id");
        if (id == null) { resp.setStatus(HttpServletResponse.SC_BAD_REQUEST); resp.getWriter().write("{\"error\":\"missing_id\"}"); return; }
        try {
            int n = Integer.parseInt(id.replaceAll("[^0-9]",""));
            annDAO.delete(n);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\":true}");
        } catch (Exception ex) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"error\":\"db\",\"message\":\"" + ex.getMessage().replace("\"","'") + "\"}");
        }
    }
}
