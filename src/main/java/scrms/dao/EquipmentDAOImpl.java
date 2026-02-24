package scrms.dao;

import scrms.model.Equipment;
import scrms.util.JDBCUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class EquipmentDAOImpl implements EquipmentDAO {
    
    @Override
    public Equipment findById(int id) {
        String sql = "SELECT id, lab_id, name, status, usage_hours, error_count, age_years FROM equipment WHERE id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                Equipment eq = new Equipment();
                eq.setId(rs.getInt("id"));
                eq.setLabId(rs.getInt("lab_id"));
                eq.setName(rs.getString("name"));
                eq.setStatus(rs.getString("status"));
                eq.setUsageHours(rs.getInt("usage_hours"));
                eq.setErrorCount(rs.getInt("error_count"));
                eq.setAgeYears(rs.getInt("age_years"));
                return eq;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    @Override
    public List<Equipment> findByLabId(int labId) {
        List<Equipment> equipment = new ArrayList<>();
        String sql = "SELECT id, lab_id, name, status, usage_hours, error_count, age_years FROM equipment WHERE lab_id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, labId);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Equipment eq = new Equipment();
                eq.setId(rs.getInt("id"));
                eq.setLabId(rs.getInt("lab_id"));
                eq.setName(rs.getString("name"));
                eq.setStatus(rs.getString("status"));
                eq.setUsageHours(rs.getInt("usage_hours"));
                eq.setErrorCount(rs.getInt("error_count"));
                eq.setAgeYears(rs.getInt("age_years"));
                equipment.add(eq);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return equipment;
    }
    
    @Override
    public List<Equipment> findByStatus(String status) {
        List<Equipment> equipment = new ArrayList<>();
        String sql = "SELECT id, lab_id, name, status, usage_hours, error_count, age_years FROM equipment WHERE status = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, status);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Equipment eq = new Equipment();
                eq.setId(rs.getInt("id"));
                eq.setLabId(rs.getInt("lab_id"));
                eq.setName(rs.getString("name"));
                eq.setStatus(rs.getString("status"));
                eq.setUsageHours(rs.getInt("usage_hours"));
                eq.setErrorCount(rs.getInt("error_count"));
                eq.setAgeYears(rs.getInt("age_years"));
                equipment.add(eq);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return equipment;
    }
    
    @Override
    public List<Equipment> findAll() {
        List<Equipment> equipment = new ArrayList<>();
        String sql = "SELECT id, lab_id, name, status, usage_hours, error_count, age_years FROM equipment";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                Equipment eq = new Equipment();
                eq.setId(rs.getInt("id"));
                eq.setLabId(rs.getInt("lab_id"));
                eq.setName(rs.getString("name"));
                eq.setStatus(rs.getString("status"));
                eq.setUsageHours(rs.getInt("usage_hours"));
                eq.setErrorCount(rs.getInt("error_count"));
                eq.setAgeYears(rs.getInt("age_years"));
                equipment.add(eq);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return equipment;
    }
    
    @Override
    public void create(Equipment equipment) {
        String sql = "INSERT INTO equipment (lab_id, name, status, usage_hours, error_count, age_years) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            stmt.setInt(1, equipment.getLabId());
            stmt.setString(2, equipment.getName());
            stmt.setString(3, equipment.getStatus());
            stmt.setInt(4, equipment.getUsageHours());
            stmt.setInt(5, equipment.getErrorCount());
            stmt.setInt(6, equipment.getAgeYears());
            
            stmt.executeUpdate();
            
            ResultSet generatedKeys = stmt.getGeneratedKeys();
            if (generatedKeys.next()) {
                equipment.setId(generatedKeys.getInt(1));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    @Override
    public void update(Equipment equipment) {
        String sql = "UPDATE equipment SET lab_id = ?, name = ?, status = ?, usage_hours = ?, error_count = ?, age_years = ? WHERE id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, equipment.getLabId());
            stmt.setString(2, equipment.getName());
            stmt.setString(3, equipment.getStatus());
            stmt.setInt(4, equipment.getUsageHours());
            stmt.setInt(5, equipment.getErrorCount());
            stmt.setInt(6, equipment.getAgeYears());
            stmt.setInt(7, equipment.getId());
            
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    @Override
    public void delete(int id) {
        String sql = "DELETE FROM equipment WHERE id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}
