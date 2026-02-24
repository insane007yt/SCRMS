package scrms.dao;

import scrms.model.Faculty;
import scrms.util.JDBCUtil;
import java.sql.*;

public class FacultyDAOImpl implements FacultyDAO {
    @Override
    public Faculty findByUserId(int userId) {
        String sql = "SELECT id, user_id, name, department FROM faculty WHERE user_id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                Faculty faculty = new Faculty();
                faculty.setId(rs.getInt("id"));
                faculty.setUserId(rs.getInt("user_id"));
                faculty.setName(rs.getString("name"));
                faculty.setDepartment(rs.getString("department"));
                return faculty;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
}