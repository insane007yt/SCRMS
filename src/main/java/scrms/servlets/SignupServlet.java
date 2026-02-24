package scrms.servlets;

import com.google.gson.Gson;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.mindrot.jbcrypt.BCrypt;
import scrms.util.JDBCUtil;

import java.io.IOException;
import java.sql.*;

@WebServlet(name = "SignupServlet", urlPatterns = {"/signup"})
public class SignupServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("jsp/signup.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json");
        String fullName = trim(req.getParameter("fullName"));
        String email = trim(req.getParameter("email"));
        String password = req.getParameter("password");
        String role = trim(req.getParameter("role")); // STUDENT | FACULTY | ADMIN

        // Student extra
        String studentDept = trim(req.getParameter("department"));
        String semesterStr = trim(req.getParameter("semester"));
        Integer semester = null;
        try { if (semesterStr != null && !semesterStr.isBlank()) semester = Integer.parseInt(semesterStr); } catch (NumberFormatException ignored) {}
        String section = trim(req.getParameter("section"));
        // Faculty extra
        String facDept = trim(req.getParameter("facDepartment"));
        String designation = trim(req.getParameter("designation"));

        if (isEmpty(fullName) || isEmpty(email) || isEmpty(password) || isEmpty(role)) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write(new Gson().toJson(java.util.Map.of("error", "missing_fields")));
            return;
        }

        int roleId = switch (role.toUpperCase()) {
            case "STUDENT" -> 1;
            case "FACULTY" -> 2;
            case "ADMIN" -> 3;
            default -> 1;
        };

        String hash = BCrypt.hashpw(password, BCrypt.gensalt(10));

        try (Connection conn = JDBCUtil.getConnection()) {
            conn.setAutoCommit(false);

            // Insert into users (SQL Server schema) and also fill bridge columns
            String insertUser = "INSERT INTO users (full_name, email, password_hash, role_id, status, username, role) VALUES (?,?,?,?,?,?,?)";
            try (PreparedStatement ps = conn.prepareStatement(insertUser, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, fullName);
                ps.setString(2, email);
                ps.setString(3, hash);
                ps.setInt(4, roleId);
                ps.setString(5, "active");
                ps.setString(6, email); // username mirror
                ps.setString(7, role.toUpperCase());
                ps.executeUpdate();

                int userId;
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (!rs.next()) throw new SQLException("no_user_id");
                    userId = rs.getInt(1);
                }

                if ("STUDENT".equalsIgnoreCase(role)) {
                    // Ensure section default if blank
                    String ins = "INSERT INTO students (student_id, reg_no, department, semester, section, phone, name) VALUES (?,?,?,?,?,?,?)";
                    try (PreparedStatement ps2 = conn.prepareStatement(ins)) {
                        ps2.setInt(1, userId);
                        ps2.setString(2, "REG" + userId);
                        ps2.setString(3, studentDept);
                        if (semester == null) ps2.setNull(4, Types.INTEGER); else ps2.setInt(4, semester);
                        ps2.setString(5, section);
                        ps2.setNull(6, Types.VARCHAR); // phone optional
                        ps2.setString(7, fullName);
                        ps2.executeUpdate();
                    }
                } else if ("FACULTY".equalsIgnoreCase(role)) {
                    String ins = "INSERT INTO faculty (faculty_id, employee_no, department, designation, phone, name) VALUES (?,?,?,?,?,?)";
                    try (PreparedStatement ps3 = conn.prepareStatement(ins)) {
                        ps3.setInt(1, userId);
                        ps3.setString(2, "FAC" + userId);
                        ps3.setString(3, facDept);
                        ps3.setString(4, designation);
                        ps3.setNull(5, Types.VARCHAR); // phone optional
                        ps3.setString(6, fullName);
                        ps3.executeUpdate();
                    }
                } else if ("ADMIN".equalsIgnoreCase(role)) {
                    // Nothing else; already promoted via roleId=3 and role='ADMIN'
                }
            }

            conn.commit();
            resp.getWriter().write(new Gson().toJson(java.util.Map.of("success", true)));
        } catch (Exception e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().write(new Gson().toJson(java.util.Map.of("error", e.getMessage())));
        }
    }

    private static boolean isEmpty(String s) { return s == null || s.isBlank(); }
    private static String trim(String s) { return s == null ? null : s.trim(); }
}
