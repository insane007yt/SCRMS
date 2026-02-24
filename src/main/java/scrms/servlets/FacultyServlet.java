package scrms.servlets;

import scrms.model.User;
import scrms.model.Faculty;
import scrms.dao.DAOFactory;
import scrms.dao.StudentDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;
import java.io.IOException;
import java.util.Map;
import java.util.HashMap;

@WebServlet(name = "FacultyServlet", urlPatterns = {"/faculty"})
public class FacultyServlet extends HttpServlet {
    private final StudentDAO studentDAO = DAOFactory.getStudentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        
        if (user == null || !"FACULTY".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        // Get faculty profile
        Faculty faculty = DAOFactory.getFacultyDAO().findByUserId(user.getId());
        if (faculty == null) {
            // Demo user: synthesize minimal profile so dashboard loads
            if (user.getId() < 0) {
                faculty = new Faculty();
                faculty.setId(-1);
                faculty.setUserId(-1);
                faculty.setName(user.getUsername());
                faculty.setDepartment("CSE");
            } else {
                req.setAttribute("error", "Faculty profile not found");
                resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
                return;
            }
        }

        // Load dashboard data
        Map<String, Object> stats = new HashMap<>();
        stats.put("totalStudents", studentDAO.countAll());
        stats.put("avgAttendance", 87.5); // TODO: Calculate from actual data
        stats.put("avgPerformance", 78.3); // TODO: Calculate from actual data
        stats.put("pendingAssignments", 3); // TODO: Get from assignments table

        req.setAttribute("faculty", faculty);
        req.setAttribute("stats", stats);
        req.getRequestDispatcher("/jsp/facultyDashboard.jsp").forward(req, resp);
    }
}
