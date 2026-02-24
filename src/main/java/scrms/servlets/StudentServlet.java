package scrms.servlets;

import scrms.dao.DAOFactory;
import scrms.dao.AttendanceDAO;
import scrms.dao.StudentDAO;
import scrms.model.User;
import scrms.model.Student;
import scrms.model.Attendance;
import com.google.gson.Gson;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;
import java.io.IOException;
import java.util.List;
import java.util.Collections;
import java.util.HashMap;
import java.util.Map;

@WebServlet(name = "StudentServlet", urlPatterns = {"/student"})
public class StudentServlet extends HttpServlet {
    private final StudentDAO studentDAO = DAOFactory.getStudentDAO();
    private final AttendanceDAO attendanceDAO = DAOFactory.getAttendanceDAO();
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        if (user == null || !"STUDENT".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }
        
        // Get student profile
        Student student = studentDAO.findByUserId(user.getId());
        if (student == null) {
            // Demo mode support: if demo user (negative id), synthesize a student profile
            if (user.getId() < 0) {
                student = new Student();
                student.setId(-1);
                student.setUserId(-1);
                student.setName(user.getUsername());
                student.setDepartment("CSE");
            } else {
                req.setAttribute("error", "Student profile not found");
                resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
                return;
            }
        }
        
        String action = req.getParameter("action");
        if ("attendance-data".equals(action)) {
            handleAttendanceDataRequest(req, resp, student.getId());
            return;
        }
        
        // Prepare dashboard data
        List<Attendance> attendanceList;
        double attendancePercentage;
        if (student.getId() < 0) {
            // Demo defaults
            attendanceList = Collections.emptyList();
            attendancePercentage = 86.0;
        } else {
            attendanceList = attendanceDAO.findByStudentId(student.getId());
            attendancePercentage = attendanceDAO.getAttendancePercentage(student.getId());
        }
        
        req.setAttribute("student", student);
        req.setAttribute("attendanceList", attendanceList);
        req.setAttribute("attendancePercentage", attendancePercentage);
        
        req.getRequestDispatcher("/jsp/studentDashboard.jsp").forward(req, resp);
    }
    
    private void handleAttendanceDataRequest(HttpServletRequest req, HttpServletResponse resp, int studentId) throws IOException {
        List<Attendance> attendanceList;
        double attendancePercentage;
        if (studentId < 0) {
            attendanceList = Collections.emptyList();
            attendancePercentage = 86.0;
        } else {
            attendanceList = attendanceDAO.findByStudentId(studentId);
            attendancePercentage = attendanceDAO.getAttendancePercentage(studentId);
        }
        
        Map<String, Object> data = new HashMap<>();
        data.put("attendance", attendanceList);
        data.put("percentage", attendancePercentage);
        
        resp.setContentType("application/json");
        resp.getWriter().write(new Gson().toJson(data));
    }
}
