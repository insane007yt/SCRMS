package scrms.dao;

import scrms.model.Attendance;
import scrms.util.JDBCUtil;
import java.sql.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class AttendanceDAOImpl implements AttendanceDAO {
    
    @Override
    public List<Attendance> findByStudentId(int studentId) {
        List<Attendance> attendanceList = new ArrayList<>();
        String sql = "SELECT id, student_id, date, status FROM attendance_app WHERE student_id = ? ORDER BY date DESC";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, studentId);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Attendance attendance = new Attendance();
                attendance.setId(rs.getInt("id"));
                attendance.setStudentId(rs.getInt("student_id"));
                attendance.setDate(rs.getDate("date").toLocalDate());
                attendance.setStatus(rs.getString("status"));
                attendanceList.add(attendance);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return attendanceList;
    }
    
    @Override
    public List<Attendance> findByDateRange(int studentId, LocalDate from, LocalDate to) {
        List<Attendance> attendanceList = new ArrayList<>();
        String sql = "SELECT id, student_id, date, status FROM attendance_app WHERE student_id = ? AND date BETWEEN ? AND ? ORDER BY date DESC";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, studentId);
            stmt.setDate(2, Date.valueOf(from));
            stmt.setDate(3, Date.valueOf(to));
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Attendance attendance = new Attendance();
                attendance.setId(rs.getInt("id"));
                attendance.setStudentId(rs.getInt("student_id"));
                attendance.setDate(rs.getDate("date").toLocalDate());
                attendance.setStatus(rs.getString("status"));
                attendanceList.add(attendance);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return attendanceList;
    }
    
    @Override
    public double getAttendancePercentage(int studentId) {
        String sql = "SELECT COUNT(*) as total, SUM(CASE WHEN status = 'P' THEN 1 ELSE 0 END) as present FROM attendance_app WHERE student_id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, studentId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                int total = rs.getInt("total");
                int present = rs.getInt("present");
                return total > 0 ? (double) present / total * 100 : 0.0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0.0;
    }
    
    @Override
    public void create(Attendance attendance) {
        // SQL Server normalized schema: class_date and status present/absent
        String sql = "INSERT INTO attendance (student_id, subject_id, class_date, status) VALUES (?, ?, ?, ?)";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setInt(1, attendance.getStudentId());
            stmt.setNull(2, Types.INTEGER); // no subject context in legacy call
            stmt.setDate(3, Date.valueOf(attendance.getDate()));
            String st = attendance.getStatus();
            String normalized = ("P".equalsIgnoreCase(st)) ? "present" : ("A".equalsIgnoreCase(st) ? "absent" : st);
            stmt.setString(4, normalized);
            stmt.executeUpdate();
            try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    attendance.setId(generatedKeys.getInt(1));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    @Override
    public void update(Attendance attendance) {
        String sql = "UPDATE attendance SET class_date = ?, status = ? WHERE attendance_id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setDate(1, Date.valueOf(attendance.getDate()));
            String st = attendance.getStatus();
            String normalized = ("P".equalsIgnoreCase(st)) ? "present" : ("A".equalsIgnoreCase(st) ? "absent" : st);
            stmt.setString(2, normalized);
            stmt.setInt(3, attendance.getId());
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    @Override
    public void delete(int id) {
        String sql = "DELETE FROM attendance WHERE attendance_id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    @Override
    public List<Attendance> findAll() {
        List<Attendance> attendanceList = new ArrayList<>();
        String sql = "SELECT id, student_id, date, status FROM attendance_app ORDER BY date DESC";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                Attendance attendance = new Attendance();
                attendance.setId(rs.getInt("id"));
                attendance.setStudentId(rs.getInt("student_id"));
                attendance.setDate(rs.getDate("date").toLocalDate());
                attendance.setStatus(rs.getString("status"));
                attendanceList.add(attendance);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return attendanceList;
    }
}