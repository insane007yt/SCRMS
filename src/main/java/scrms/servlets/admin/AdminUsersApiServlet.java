package scrms.servlets.admin;

import com.google.gson.Gson;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.*;
import scrms.dao.DAOFactory;
import scrms.dao.UserDAOImpl;
import scrms.model.User;
import org.mindrot.jbcrypt.BCrypt;

@WebServlet(name = "AdminUsersApiServlet", urlPatterns = {"/api/admin/users"})
public class AdminUsersApiServlet extends HttpServlet {
    private final UserDAOImpl userDAO = (UserDAOImpl) DAOFactory.getUserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        List<User> users = userDAO.findAll();
        List<Map<String,Object>> dto = new ArrayList<>();
        for (User u : users) {
            Map<String,Object> m = new LinkedHashMap<>();
            m.put("id", u.getId());
            m.put("name", u.getUsername());
            m.put("role", toTitleCase(u.getRole()));
            m.put("email", u.getUsername());
            m.put("status", "Active");
            dto.add(m);
        }
        resp.setContentType("application/json");
        resp.getWriter().write(new Gson().toJson(Map.of("users", dto)));
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String role = req.getParameter("role");
        String password = req.getParameter("password");
        if ((email == null || email.isBlank()) && (name == null || name.isBlank())) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"error\":\"missing_fields\"}");
            return;
        }
        if (password == null || password.isBlank()) {
            password = "ChangeMe@123"; // default initial password
        }
        // Prefer email as username (unique, login-friendly). Fallback to slug of name.
        String username;
        if (email != null && !email.isBlank()) {
            username = email.trim();
        } else {
            String base = (name != null ? name : "user").trim().toLowerCase().replaceAll("[^a-z0-9]+",".");
            if (base.isEmpty()) base = "user";
            username = base + "@example.com";
            email = username;
        }

        String roleNormalized = (role == null || role.isBlank()) ? "STUDENT" : role.toUpperCase();

        // Prevent duplicates
        User existing = userDAO.findByUsername(username);
        if (existing != null) {
            resp.setStatus(HttpServletResponse.SC_CONFLICT);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"error\":\"duplicate\",\"message\":\"User already exists\"}");
            return;
        }
        User u = new User();
        u.setUsername(username);
        u.setRole(roleNormalized);
        u.setPasswordHash(BCrypt.hashpw(password, BCrypt.gensalt()));
        try {
            userDAO.create(u);
            if (u.getId() <= 0) {
                throw new RuntimeException("ID not generated");
            }
        } catch (Exception ex) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"error\":\"db\",\"message\":\"" + ex.getMessage().replace("\"","'") + "\"}");
            return;
        }

        Map<String,Object> m = new LinkedHashMap<>();
        m.put("id", u.getId());
        m.put("name", (name == null || name.isBlank()) ? username : name);
        m.put("role", toTitleCase(u.getRole()));
        m.put("email", email);
        m.put("status", "Active");
        resp.setContentType("application/json");
        resp.getWriter().write(new Gson().toJson(Map.of("success", true, "user", m)));
    }

    @Override
    protected void doDelete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String idStr = req.getParameter("id");
        if (idStr == null) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"error\":\"missing_id\"}");
            return;
        }
        try {
            int id = Integer.parseInt(idStr.replaceAll("[^0-9]", ""));
            userDAO.delete(id);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\":true}");
        } catch (NumberFormatException ex) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"error\":\"invalid_id\"}");
        }
    }

    private String toTitleCase(String s){
        if (s == null) return "";
        String lower = s.toLowerCase();
        return Character.toUpperCase(lower.charAt(0)) + lower.substring(1);
    }
}
