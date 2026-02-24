package scrms.servlets;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;
import java.io.IOException;
import java.io.PrintWriter;
import com.google.gson.Gson;
import scrms.ai.PerformancePredictor;
import scrms.ai.MaintenancePredictor;

@WebServlet(name = "PredictionServlet", urlPatterns = {"/predict"})
public class PredictionServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("jsp/predict.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();
        Gson gson = new Gson();

        String action = req.getParameter("action");
        if (action == null) action = req.getHeader("X-Action");

        try {
            if (action == null) {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.print(gson.toJson(java.util.Map.of("error","missing_action")));
                return;
            }

            if ("performance".equalsIgnoreCase(action)) {
                String a = req.getParameter("attendance");
                String m = req.getParameter("avgMarks");
                String p = req.getParameter("participation");
                if (a == null || m == null || p == null) {
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    out.print(gson.toJson(java.util.Map.of("error","missing_parameters","required", new String[]{"attendance","avgMarks","participation"})));
                    return;
                }
                double attendance, avgMarks, participation;
                try {
                    attendance = Double.parseDouble(a);
                    avgMarks = Double.parseDouble(m);
                    participation = Double.parseDouble(p);
                } catch (NumberFormatException nfe) {
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    out.print(gson.toJson(java.util.Map.of("error","invalid_number","details","attendance, avgMarks, participation must be numeric")));
                    return;
                }
                PerformancePredictor pred = new PerformancePredictor();
                double score = pred.predict(attendance, avgMarks, participation);
                out.print(gson.toJson(java.util.Map.of("type","performance","score",score)));
                return;
            } else if ("maintenance".equalsIgnoreCase(action)) {
                String uh = req.getParameter("usageHours");
                String ec = req.getParameter("errorCount");
                String ay = req.getParameter("ageYears");
                if (uh == null || ec == null || ay == null) {
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    out.print(gson.toJson(java.util.Map.of("error","missing_parameters","required", new String[]{"usageHours","errorCount","ageYears"})));
                    return;
                }
                double usageHours, errorCount, ageYears;
                try {
                    usageHours = Double.parseDouble(uh);
                    errorCount = Double.parseDouble(ec);
                    ageYears = Double.parseDouble(ay);
                } catch (NumberFormatException nfe) {
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    out.print(gson.toJson(java.util.Map.of("error","invalid_number","details","usageHours, errorCount, ageYears must be numeric")));
                    return;
                }
                MaintenancePredictor maint = new MaintenancePredictor();
                double risk = maint.predictMaintenanceRisk(usageHours, errorCount, ageYears);
                out.print(gson.toJson(java.util.Map.of("type","maintenance","risk",risk)));
                return;
            } else {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.print(gson.toJson(java.util.Map.of("error","unknown_action")));
            }
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print(gson.toJson(java.util.Map.of("error", e.getMessage())));
        }
    }
}
