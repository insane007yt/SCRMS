package scrms.servlets.faculty;

import com.google.gson.Gson;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDate;
import scrms.dao.DAOFactory;
import scrms.dao.AttendanceDAO;
import scrms.model.Attendance;

@WebServlet(name = "FacultyAttendanceApiServlet", urlPatterns = {"/api/faculty/attendance"})
public class FacultyAttendanceApiServlet extends HttpServlet {
    private final AttendanceDAO attendanceDAO = DAOFactory.getAttendanceDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String studentIdStr = req.getParameter("studentId");
        String dateStr = req.getParameter("date");
        String status = req.getParameter("status"); // P/A or present/absent
        if (studentIdStr == null || dateStr == null || status == null) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"error\":\"missing_fields\"}");
            return;
        }
        try {
            int studentId = Integer.parseInt(studentIdStr);
            LocalDate date = LocalDate.parse(dateStr);
            String st = status.trim().toUpperCase();
            // Normalize to legacy P/A used by AttendanceDAOImpl
            String legacy = ("PRESENT".equals(st) || "P".equals(st)) ? "P" : "A";
            Attendance a = new Attendance();
            a.setStudentId(studentId);
            a.setDate(date);
            a.setStatus(legacy);
            attendanceDAO.create(a);
            resp.setContentType("application/json");
            resp.getWriter().write(new Gson().toJson(java.util.Map.of("success", true)));
        } catch (Exception ex) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"error\":\"db\",\"message\":\"" + ex.getMessage().replace("\"","'") + "\"}");
        }
    }
}
