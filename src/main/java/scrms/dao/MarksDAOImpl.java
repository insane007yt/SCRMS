package scrms.dao;

import scrms.model.Marks;
import scrms.util.JDBCUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class MarksDAOImpl implements MarksDAO {
    
    @Override
    public List<Marks> findByStudentId(int studentId) {
        List<Marks> marksList = new ArrayList<>();
        String sql = "SELECT id, student_id, subject, marks FROM marks_app WHERE student_id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, studentId);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Marks marks = new Marks();
                marks.setId(rs.getInt("id"));
                marks.setStudentId(rs.getInt("student_id"));
                marks.setSubject(rs.getString("subject"));
                marks.setMarks(rs.getInt("marks"));
                marksList.add(marks);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return marksList;
    }
    
    @Override
    public List<Marks> findBySubject(String subject) {
        List<Marks> marksList = new ArrayList<>();
        String sql = "SELECT id, student_id, subject, marks FROM marks_app WHERE subject = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, subject);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Marks marks = new Marks();
                marks.setId(rs.getInt("id"));
                marks.setStudentId(rs.getInt("student_id"));
                marks.setSubject(rs.getString("subject"));
                marks.setMarks(rs.getInt("marks"));
                marksList.add(marks);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return marksList;
    }
    
    @Override
    public double getAverageMarksByStudentId(int studentId) {
        String sql = "SELECT AVG(marks) as avg_marks FROM marks_app WHERE student_id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, studentId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getDouble("avg_marks");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0.0;
    }
    
    @Override
    public double getAverageMarksBySubject(String subject) {
        String sql = "SELECT AVG(marks) as avg_marks FROM marks_app WHERE subject = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, subject);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getDouble("avg_marks");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0.0;
    }
    
    @Override
    public void create(Marks marks) {
        // Map subject string to subject_id (try by code first, then name)
        try (Connection conn = JDBCUtil.getConnection()) {
            Integer subjectId = resolveSubjectId(conn, marks.getSubject());
            if (subjectId == null) {
                // Create a placeholder subject with code = subject text
                subjectId = createSubject(conn, marks.getSubject());
            }

            String sql = "INSERT INTO marks (student_id, subject_id, assessment_type, score, max_score, assessed_on) VALUES (?,?,?,?,?,? )";
            try (PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                stmt.setInt(1, marks.getStudentId());
                stmt.setInt(2, subjectId);
                stmt.setString(3, "final"); // legacy create treated as final exam
                stmt.setDouble(4, marks.getMarks());
                stmt.setDouble(5, 100.0);
                stmt.setDate(6, new Date(System.currentTimeMillis()));
                stmt.executeUpdate();

                try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        marks.setId(generatedKeys.getInt(1));
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    @Override
    public void update(Marks marks) {
        // Update normalized marks table
        try (Connection conn = JDBCUtil.getConnection()) {
            Integer subjectId = resolveSubjectId(conn, marks.getSubject());
            if (subjectId == null) subjectId = createSubject(conn, marks.getSubject());

            String sql = "UPDATE marks SET subject_id = ?, score = ?, max_score = ?, assessed_on = ? WHERE mark_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setInt(1, subjectId);
                stmt.setDouble(2, marks.getMarks());
                stmt.setDouble(3, 100.0);
                stmt.setDate(4, new Date(System.currentTimeMillis()));
                stmt.setInt(5, marks.getId());
                stmt.executeUpdate();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    @Override
    public void delete(int id) {
        String sql = "DELETE FROM marks WHERE mark_id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    @Override
    public Marks findById(int id) {
        String sql = "SELECT id, student_id, subject, marks FROM marks_app WHERE id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                Marks marks = new Marks();
                marks.setId(rs.getInt("id"));
                marks.setStudentId(rs.getInt("student_id"));
                marks.setSubject(rs.getString("subject"));
                marks.setMarks(rs.getInt("marks"));
                return marks;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    @Override
    public List<Marks> findAll() {
        List<Marks> marksList = new ArrayList<>();
        String sql = "SELECT id, student_id, subject, marks FROM marks_app";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                Marks marks = new Marks();
                marks.setId(rs.getInt("id"));
                marks.setStudentId(rs.getInt("student_id"));
                marks.setSubject(rs.getString("subject"));
                marks.setMarks(rs.getInt("marks"));
                marksList.add(marks);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return marksList;
    }

    private Integer resolveSubjectId(Connection conn, String subject) {
        if (subject == null || subject.isBlank()) return null;
        String byCode = "SELECT subject_id FROM subjects WHERE code = ?";
        String byName = "SELECT subject_id FROM subjects WHERE name = ?";
        try (PreparedStatement ps = conn.prepareStatement(byCode)) {
            ps.setString(1, subject);
            try (ResultSet rs = ps.executeQuery()) { if (rs.next()) return rs.getInt(1); }
        } catch (SQLException ignored) {}
        try (PreparedStatement ps = conn.prepareStatement(byName)) {
            ps.setString(1, subject);
            try (ResultSet rs = ps.executeQuery()) { if (rs.next()) return rs.getInt(1); }
        } catch (SQLException ignored) {}
        return null;
    }

    private Integer createSubject(Connection conn, String subject) throws SQLException {
        String ins = "INSERT INTO subjects (code, name, credits, department) VALUES (?,?,?,?)";
        try (PreparedStatement ps = conn.prepareStatement(ins, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, subject);
            ps.setString(2, subject);
            ps.setInt(3, 0);
            ps.setString(4, "GENERAL");
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) { if (rs.next()) return rs.getInt(1); }
        }
        return null;
    }
}
