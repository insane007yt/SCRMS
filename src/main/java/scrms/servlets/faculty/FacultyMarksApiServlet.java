package scrms.servlets.faculty;

import com.google.gson.Gson;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import scrms.dao.DAOFactory;
import scrms.dao.MarksDAO;
import scrms.model.Marks;

@WebServlet(name = "FacultyMarksApiServlet", urlPatterns = {"/api/faculty/marks"})
public class FacultyMarksApiServlet extends HttpServlet {
    private final MarksDAO marksDAO = DAOFactory.getMarksDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String studentIdStr = req.getParameter("studentId");
        String subject = req.getParameter("subject");
        String scoreStr = req.getParameter("score");
        if (studentIdStr == null || subject == null || scoreStr == null) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"error\":\"missing_fields\"}");
            return;
        }
        try {
            int studentId = Integer.parseInt(studentIdStr);
            int score = (int) Math.round(Double.parseDouble(scoreStr));
            Marks m = new Marks();
            m.setStudentId(studentId);
            m.setSubject(subject);
            m.setMarks(score);
            marksDAO.create(m);
            resp.setContentType("application/json");
            resp.getWriter().write(new Gson().toJson(java.util.Map.of("success", true)));
        } catch (Exception ex) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"error\":\"db\",\"message\":\"" + ex.getMessage().replace("\"","'") + "\"}");
        }
    }
}
