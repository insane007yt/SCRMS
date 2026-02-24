package scrms.servlets;

import scrms.dao.DAOFactory;
import scrms.dao.AttendanceDAO;
import scrms.dao.StudentDAO;
import scrms.dao.MarksDAO;
import scrms.model.User;
import scrms.model.Student;
import com.google.gson.Gson;
import scrms.util.JDBCUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.HashMap;
import java.util.Map;

@WebServlet(name = "StudentMetricsServlet", urlPatterns = {"/api/student/metrics"})
public class StudentMetricsServlet extends HttpServlet {
    private final StudentDAO studentDAO = DAOFactory.getStudentDAO();
    private final AttendanceDAO attendanceDAO = DAOFactory.getAttendanceDAO();
    private final MarksDAO marksDAO = DAOFactory.getMarksDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        if (user == null || !"STUDENT".equals(user.getRole())) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            resp.getWriter().write("{\"error\":\"unauthorized\"}");
            return;
        }

        Student student = studentDAO.findByUserId(user.getId());
        if (student == null) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"error\":\"student_not_found\"}");
            return;
        }

        double attendancePercentage = attendanceDAO.getAttendancePercentage(student.getId());
        double avgMarks = marksDAO.getAverageMarksByStudentId(student.getId());
        double participation = computeParticipationScore(user.getId(), attendancePercentage);

        Map<String, Object> data = new HashMap<>();
        data.put("attendancePercentage", attendancePercentage);
        data.put("avgMarks", avgMarks);
        data.put("participation", participation);

        resp.setContentType("application/json");
        resp.getWriter().write(new Gson().toJson(data));
    }

    private double computeParticipationScore(int userId, double attendancePercentage) {
        // Heuristic: participation is 60% attendance + 40% recent feedback activity (last 90 days)
        int feedbackCount = 0;
        String sql = "SELECT COUNT(*) as cnt FROM feedback WHERE user_id = ? AND created_at >= DATEADD('DAY', -90, CURRENT_TIMESTAMP())";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) feedbackCount = rs.getInt("cnt");
        } catch (Exception e) {
            e.printStackTrace();
        }

        double feedbackScore = Math.min(feedbackCount, 10) / 10.0 * 100.0; // scale 0..100
        double participation = 0.6 * attendancePercentage + 0.4 * feedbackScore;
        return Math.max(0.0, Math.min(100.0, participation));
    }

    private double fetchAverageMarks(int studentId) {
        String sql = "SELECT AVG(marks) as avg_marks FROM marks WHERE student_id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, studentId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return rs.getDouble("avg_marks");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0.0;
    }
}

