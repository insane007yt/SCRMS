package scrms.servlets;

import scrms.dao.DAOFactory;
import scrms.dao.UserDAO;
import scrms.model.User;
import org.mindrot.jbcrypt.BCrypt;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;
import java.io.IOException;
import java.sql.*;
import scrms.util.JDBCUtil;

@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {
    private UserDAO userDAO = DAOFactory.getUserDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String roleParam = req.getParameter("role");
        String demo = req.getParameter("demo");

        String username = req.getParameter("username");
        String password = req.getParameter("password");

        if ("true".equalsIgnoreCase(demo)) {
            User demoUser = new User();
            demoUser.setId(-1);
            demoUser.setUsername(username != null && !username.isBlank() ? username : ("DEMO_" + roleParam));
            demoUser.setRole(roleParam != null ? roleParam.toUpperCase() : "STUDENT");
            HttpSession session = req.getSession(true);
            session.setAttribute("user", demoUser);
            switch (demoUser.getRole()) {
                case "STUDENT": resp.sendRedirect(req.getContextPath() + "/student"); return;
                case "FACULTY": resp.sendRedirect(req.getContextPath() + "/faculty"); return;
                case "ADMIN": resp.sendRedirect(req.getContextPath() + "/admin"); return;
                default: resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp?error=role"); return;
            }
        }

        User user = userDAO.findByUsername(username);
        System.out.println("[LoginServlet] login attempt for username=" + username + ", foundUser=" + (user != null));
        if (user != null) {
            System.out.println("[LoginServlet] user.role=" + user.getRole() + " passwordHash=" + user.getPasswordHash());
        }
        // Fallback: if not found by username/email, try student reg_no -> map to user
        if (user == null) {
            user = findUserByRegNo(username);
            if (user != null) {
                System.out.println("[LoginServlet] resolved via reg_no to username=" + user.getUsername());
            }
        }
        boolean passOk = (user != null && BCrypt.checkpw(password, user.getPasswordHash()));
        System.out.println("[LoginServlet] password check result=" + passOk);

        if (passOk) {
            // Optional: if role toggle is provided, ensure the selected role matches the user's role
            if (roleParam != null && user != null && !user.getRole().equalsIgnoreCase(roleParam)) {
                // If mismatch, still allow but flag it for UI to inform user
                System.out.println("[LoginServlet] role mismatch: selected=" + roleParam + ", actual=" + user.getRole());
            }

            HttpSession session = req.getSession(true);
            session.setAttribute("user", user);
            switch (user.getRole()) {
                case "STUDENT": resp.sendRedirect(req.getContextPath() + "/student"); break;
                case "FACULTY": resp.sendRedirect(req.getContextPath() + "/faculty"); break;
                case "ADMIN": resp.sendRedirect(req.getContextPath() + "/admin"); break;
                default: resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp?error=role");
            }
        } else {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp?error=auth");
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String logout = req.getParameter("logout");
        if ("true".equals(logout)) {
            HttpSession session = req.getSession(false);
            if (session != null) {
                session.invalidate();
            }
        }
        resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
    }

    private User findUserByRegNo(String regNo) {
        if (regNo == null || regNo.isBlank()) return null;
        // Try SQL Server schema first: students.student_id joins users.id
        String sqlServerStyle = "SELECT u.id, u.username, u.password_hash, u.role FROM users u JOIN students s ON s.student_id = u.id WHERE s.reg_no = ?";
        String mysqlStyle =     "SELECT u.id, u.username, u.password_hash, u.role FROM users u JOIN students s ON s.user_id = u.id WHERE s.reg_no = ?";
        try (Connection conn = JDBCUtil.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(sqlServerStyle)) {
                ps.setString(1, regNo);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) return mapUser(rs);
                }
            } catch (SQLException ignored) {
                // Fall through to mysqlStyle
            }
            try (PreparedStatement ps = conn.prepareStatement(mysqlStyle)) {
                ps.setString(1, regNo);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) return mapUser(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    private User mapUser(ResultSet rs) throws SQLException {
        User u = new User();
        u.setId(rs.getInt("id"));
        u.setUsername(rs.getString("username"));
        u.setPasswordHash(rs.getString("password_hash"));
        u.setRole(rs.getString("role"));
        return u;
    }
}
