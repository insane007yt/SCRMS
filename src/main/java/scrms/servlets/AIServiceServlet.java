package scrms.servlets;

import scrms.ai.PerformancePredictor;
import scrms.ai.MaintenancePredictor;
import scrms.dao.DAOFactory;
import scrms.dao.StudentDAO;
import scrms.dao.AttendanceDAO;
import scrms.dao.MarksDAO;
import scrms.dao.EquipmentDAO;
import scrms.model.User;
import scrms.model.Student;
import scrms.model.Equipment;
import com.google.gson.Gson;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;
import java.io.IOException;
import java.util.List;
import java.util.HashMap;
import java.util.Map;
import java.util.ArrayList;

/**
 * Servlet implementation class AIServiceServlet
 */
@WebServlet(name = "AIServiceServlet", urlPatterns = {"/ai"})
public class AIServiceServlet extends HttpServlet {
    private final StudentDAO studentDAO = DAOFactory.getStudentDAO();
    private final AttendanceDAO attendanceDAO = DAOFactory.getAttendanceDAO();
    private final MarksDAO marksDAO = DAOFactory.getMarksDAO();
    private final EquipmentDAO equipmentDAO = DAOFactory.getEquipmentDAO();
    private final PerformancePredictor performancePredictor = new PerformancePredictor();
    private final MaintenancePredictor maintenancePredictor = new MaintenancePredictor();
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        if (user == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            resp.setContentType("application/json");
            resp.getWriter().write(new Gson().toJson(Map.of("error","unauthorized")));
            return;
        }
        
        String action = req.getParameter("action");
        resp.setContentType("application/json");
        
        try {
            Map<String, Object> result = new HashMap<>();
            
            switch (action) {
                case "performance-predictions":
                    result = generatePerformancePredictions(user);
                    break;
                case "maintenance-predictions":
                    if ("ADMIN".equals(user.getRole()) || "FACULTY".equals(user.getRole())) {
                        result = generateMaintenancePredictions();
                    }
                    break;
                case "student-risk-analysis":
                    if ("FACULTY".equals(user.getRole()) || "ADMIN".equals(user.getRole())) {
                        result = analyzeStudentRisks();
                    }
                    break;
                case "analytics-dashboard":
                    result = generateAnalyticsDashboard(user);
                    break;
                default:
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    resp.getWriter().write(new Gson().toJson(Map.of("error","unknown_action")));
                    return;
            }
            
            resp.getWriter().write(new Gson().toJson(result));
            
        } catch (Exception e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            Map<String, String> error = new HashMap<>();
            error.put("error", e.getMessage());
            resp.getWriter().write(new Gson().toJson(error));
        }
    }
    
    private Map<String, Object> generatePerformancePredictions(User user) {
        Map<String, Object> result = new HashMap<>();
        List<Map<String, Object>> predictions = new ArrayList<>();
        
        if ("STUDENT".equals(user.getRole())) {
            // Single student prediction
            Student student = studentDAO.findByUserId(user.getId());
            if (student != null) {
                double attendanceRate = attendanceDAO.getAttendancePercentage(student.getId());
                double avgMarks = marksDAO.getAverageMarksByStudentId(student.getId());
                double participation = Math.random() * 100; // Simulated participation score
                
                double prediction = performancePredictor.predict(attendanceRate, avgMarks, participation);
                
                Map<String, Object> studentPrediction = new HashMap<>();
                studentPrediction.put("studentName", student.getName());
                studentPrediction.put("attendanceRate", attendanceRate);
                studentPrediction.put("avgMarks", avgMarks);
                studentPrediction.put("participationScore", participation);
                studentPrediction.put("predictedPerformance", prediction);
                studentPrediction.put("riskLevel", prediction < 60 ? "HIGH" : prediction < 75 ? "MEDIUM" : "LOW");
                
                predictions.add(studentPrediction);
            }
        } else {
            // All students predictions for faculty/admin
            List<Student> students = studentDAO.findAll();
            for (Student student : students) {
                double attendanceRate = attendanceDAO.getAttendancePercentage(student.getId());
                double avgMarks = marksDAO.getAverageMarksByStudentId(student.getId());
                double participation = Math.random() * 100; // Simulated participation score
                
                double prediction = performancePredictor.predict(attendanceRate, avgMarks, participation);
                
                Map<String, Object> studentPrediction = new HashMap<>();
                studentPrediction.put("studentId", student.getId());
                studentPrediction.put("studentName", student.getName());
                studentPrediction.put("department", student.getDepartment());
                studentPrediction.put("attendanceRate", Math.round(attendanceRate * 100.0) / 100.0);
                studentPrediction.put("avgMarks", Math.round(avgMarks * 100.0) / 100.0);
                studentPrediction.put("participationScore", Math.round(participation * 100.0) / 100.0);
                studentPrediction.put("predictedPerformance", Math.round(prediction * 100.0) / 100.0);
                studentPrediction.put("riskLevel", prediction < 60 ? "HIGH" : prediction < 75 ? "MEDIUM" : "LOW");
                
                predictions.add(studentPrediction);
            }
        }
        
        result.put("predictions", predictions);
        result.put("totalStudents", predictions.size());
        
        // Calculate summary statistics
        long highRisk = predictions.stream().mapToLong(p -> "HIGH".equals(p.get("riskLevel")) ? 1 : 0).sum();
        long mediumRisk = predictions.stream().mapToLong(p -> "MEDIUM".equals(p.get("riskLevel")) ? 1 : 0).sum();
        long lowRisk = predictions.stream().mapToLong(p -> "LOW".equals(p.get("riskLevel")) ? 1 : 0).sum();
        
        Map<String, Long> riskSummary = new HashMap<>();
        riskSummary.put("high", highRisk);
        riskSummary.put("medium", mediumRisk);
        riskSummary.put("low", lowRisk);
        result.put("riskSummary", riskSummary);
        
        return result;
    }
    
    private Map<String, Object> generateMaintenancePredictions() {
        Map<String, Object> result = new HashMap<>();
        List<Map<String, Object>> predictions = new ArrayList<>();
        
        List<Equipment> equipment = equipmentDAO.findAll();
        for (Equipment eq : equipment) {
            double riskScore = maintenancePredictor.predictMaintenanceRisk(
                eq.getUsageHours(), 
                eq.getErrorCount(), 
                eq.getAgeYears()
            );
            
            Map<String, Object> equipmentPrediction = new HashMap<>();
            equipmentPrediction.put("equipmentId", eq.getId());
            equipmentPrediction.put("equipmentName", eq.getName());
            equipmentPrediction.put("currentStatus", eq.getStatus());
            equipmentPrediction.put("usageHours", eq.getUsageHours());
            equipmentPrediction.put("errorCount", eq.getErrorCount());
            equipmentPrediction.put("ageYears", eq.getAgeYears());
            equipmentPrediction.put("maintenanceRisk", Math.round(riskScore * 100.0) / 100.0);
            equipmentPrediction.put("priority", riskScore > 75 ? "URGENT" : riskScore > 50 ? "HIGH" : riskScore > 25 ? "MEDIUM" : "LOW");
            
            // Estimate days until maintenance needed
            int daysUntilMaintenance = (int)(30 - (riskScore * 0.3));
            equipmentPrediction.put("daysUntilMaintenance", Math.max(1, daysUntilMaintenance));
            
            predictions.add(equipmentPrediction);
        }
        
        result.put("predictions", predictions);
        result.put("totalEquipment", predictions.size());
        
        // Calculate priority summary
        long urgent = predictions.stream().mapToLong(p -> "URGENT".equals(p.get("priority")) ? 1 : 0).sum();
        long high = predictions.stream().mapToLong(p -> "HIGH".equals(p.get("priority")) ? 1 : 0).sum();
        long medium = predictions.stream().mapToLong(p -> "MEDIUM".equals(p.get("priority")) ? 1 : 0).sum();
        long low = predictions.stream().mapToLong(p -> "LOW".equals(p.get("priority")) ? 1 : 0).sum();
        
        Map<String, Long> prioritySummary = new HashMap<>();
        prioritySummary.put("urgent", urgent);
        prioritySummary.put("high", high);
        prioritySummary.put("medium", medium);
        prioritySummary.put("low", low);
        result.put("prioritySummary", prioritySummary);
        
        return result;
    }
    
    private Map<String, Object> analyzeStudentRisks() {
        Map<String, Object> result = new HashMap<>();
        List<Map<String, Object>> riskAnalysis = new ArrayList<>();
        
        List<Student> students = studentDAO.findAll();
        for (Student student : students) {
            double attendanceRate = attendanceDAO.getAttendancePercentage(student.getId());
            double avgMarks = marksDAO.getAverageMarksByStudentId(student.getId());
            
            Map<String, Object> analysis = new HashMap<>();
            analysis.put("studentId", student.getId());
            analysis.put("studentName", student.getName());
            analysis.put("department", student.getDepartment());
            analysis.put("attendanceRate", Math.round(attendanceRate * 100.0) / 100.0);
            analysis.put("avgMarks", Math.round(avgMarks * 100.0) / 100.0);
            
            List<String> riskFactors = new ArrayList<>();
            if (attendanceRate < 75) riskFactors.add("Low Attendance");
            if (avgMarks < 60) riskFactors.add("Poor Performance");
            if (attendanceRate < 50) riskFactors.add("Critical Attendance");
            if (avgMarks < 40) riskFactors.add("Failing Grades");
            
            analysis.put("riskFactors", riskFactors);
            analysis.put("overallRisk", riskFactors.size() > 2 ? "HIGH" : riskFactors.size() > 0 ? "MEDIUM" : "LOW");
            
            List<String> recommendations = new ArrayList<>();
            if (attendanceRate < 75) recommendations.add("Monitor attendance closely");
            if (avgMarks < 60) recommendations.add("Provide additional tutoring");
            if (riskFactors.size() > 2) recommendations.add("Schedule parent meeting");
            
            analysis.put("recommendations", recommendations);
            
            if (!riskFactors.isEmpty()) {
                riskAnalysis.add(analysis);
            }
        }
        
        result.put("riskAnalysis", riskAnalysis);
        result.put("studentsAtRisk", riskAnalysis.size());
        
        return result;
    }
    
    private Map<String, Object> generateAnalyticsDashboard(User user) {
        Map<String, Object> result = new HashMap<>();
        
        // Basic statistics
        List<Student> students = studentDAO.findAll();
        result.put("totalStudents", students.size());
        
        if (equipmentDAO != null) {
            List<Equipment> equipment = equipmentDAO.findAll();
            result.put("totalEquipment", equipment.size());
            
            long workingEquipment = equipment.stream().mapToLong(e -> "OK".equals(e.getStatus()) ? 1 : 0).sum();
            result.put("workingEquipment", workingEquipment);
            result.put("equipmentUtilization", equipment.isEmpty() ? 0 : (workingEquipment * 100.0 / equipment.size()));
        }
        
        // Performance trends (simulated)
        List<Double> performanceTrend = new ArrayList<>();
        for (int i = 0; i < 7; i++) {
            performanceTrend.add(75.0 + Math.random() * 15.0); // Random trend data
        }
        result.put("performanceTrend", performanceTrend);
        
        // Department-wise statistics
        Map<String, Integer> departmentStats = new HashMap<>();
        for (Student student : students) {
            String dept = student.getDepartment();
            departmentStats.put(dept, departmentStats.getOrDefault(dept, 0) + 1);
        }
        result.put("departmentStats", departmentStats);
        
        return result;
    }
}