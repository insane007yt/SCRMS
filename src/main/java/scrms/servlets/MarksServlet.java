package scrms.servlets;

import scrms.dao.DAOFactory;
import scrms.dao.MarksDAO;
import scrms.dao.StudentDAO;
import scrms.model.Marks;
import scrms.model.User;
import scrms.model.Student;
import com.google.gson.Gson;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;
import java.io.IOException;
import java.util.List;
import java.util.HashMap;
import java.util.Map;

/**
 * Servlet implementation class MarksServlet
 */
@WebServlet(name = "MarksServlet", urlPatterns = {"/marks"})
public class MarksServlet extends HttpServlet {
    private final MarksDAO marksDAO = DAOFactory.getMarksDAO();
    private final StudentDAO studentDAO = DAOFactory.getStudentDAO();
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        if (user == null) {
            resp.sendRedirect("jsp/login.jsp");
            return;
        }
        
        String action = req.getParameter("action");
        
        if ("api".equals(action)) {
            handleApiRequest(req, resp, user);
            return;
        }
        
        if ("FACULTY".equals(user.getRole()) || "ADMIN".equals(user.getRole())) {
            handleFacultyAdminView(req, resp, user);
        } else if ("STUDENT".equals(user.getRole())) {
            handleStudentView(req, resp, user);
        } else {
            resp.sendRedirect("jsp/login.jsp");
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        if (user == null || !"FACULTY".equals(user.getRole()) && !"ADMIN".equals(user.getRole())) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        
        String action = req.getParameter("action");
        
        try {
            switch (action) {
                case "create":
                    createMarks(req, resp);
                    break;
                case "update":
                    updateMarks(req, resp);
                    break;
                case "delete":
                    deleteMarks(req, resp);
                    break;
                default:
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            }
        } catch (Exception e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().write("{\"error\":\"" + e.getMessage() + "\"}");
        }
    }
    
    private void handleApiRequest(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        String type = req.getParameter("type");
        resp.setContentType("application/json");
        
        try {
            Map<String, Object> data = new HashMap<>();
            
            if ("student-marks".equals(type)) {
                Student student = studentDAO.findByUserId(user.getId());
                if (student != null) {
                    List<Marks> marks = marksDAO.findByStudentId(student.getId());
                    double average = marksDAO.getAverageMarksByStudentId(student.getId());
                    data.put("marks", marks);
                    data.put("average", average);
                }
            } else if ("all-marks".equals(type) && ("FACULTY".equals(user.getRole()) || "ADMIN".equals(user.getRole()))) {
                List<Marks> marks = marksDAO.findAll();
                data.put("marks", marks);
            }
            
            resp.getWriter().write(new Gson().toJson(data));
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().write("{\"error\":\"" + e.getMessage() + "\"}");
        }
    }
    
    private void handleStudentView(HttpServletRequest req, HttpServletResponse resp, User user) throws ServletException, IOException {
        Student student = studentDAO.findByUserId(user.getId());
        if (student != null) {
            List<Marks> marks = marksDAO.findByStudentId(student.getId());
            double average = marksDAO.getAverageMarksByStudentId(student.getId());
            
            req.setAttribute("marks", marks);
            req.setAttribute("average", average);
            req.setAttribute("student", student);
        }
        req.getRequestDispatcher("jsp/studentMarks.jsp").forward(req, resp);
    }
    
    private void handleFacultyAdminView(HttpServletRequest req, HttpServletResponse resp, User user) throws ServletException, IOException {
        List<Marks> allMarks = marksDAO.findAll();
        List<Student> allStudents = studentDAO.findAll();
        
        req.setAttribute("marks", allMarks);
        req.setAttribute("students", allStudents);
        req.getRequestDispatcher("jsp/manageMarks.jsp").forward(req, resp);
    }
    
    private void createMarks(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int studentId = Integer.parseInt(req.getParameter("studentId"));
        String subject = req.getParameter("subject");
        int marksValue = Integer.parseInt(req.getParameter("marks"));
        
        Marks marks = new Marks(studentId, subject, marksValue);
        marksDAO.create(marks);
        
        resp.setContentType("application/json");
        resp.getWriter().write("{\"success\":true,\"message\":\"Marks created successfully\"}");
    }
    
    private void updateMarks(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        String subject = req.getParameter("subject");
        int marksValue = Integer.parseInt(req.getParameter("marks"));
        
        Marks marks = marksDAO.findById(id);
        if (marks != null) {
            marks.setSubject(subject);
            marks.setMarks(marksValue);
            marksDAO.update(marks);
            
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\":true,\"message\":\"Marks updated successfully\"}");
        } else {
            resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            resp.getWriter().write("{\"error\":\"Marks not found\"}");
        }
    }
    
    private void deleteMarks(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        
        marksDAO.delete(id);
        resp.setContentType("application/json");
        resp.getWriter().write("{\"success\":true,\"message\":\"Marks deleted successfully\"}");
    }
}