package scrms.dao;

import scrms.model.LabInfo;
import scrms.util.JDBCUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class LabsDAOImpl implements LabsDAO {
    @Override
    public List<LabInfo> findAll() {
        List<LabInfo> labs = new ArrayList<>();
        String sql = "SELECT lab_id, name, capacity, equipment, status FROM labs ORDER BY lab_id DESC";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    labs.add(map(rs));
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return labs;
    }

    @Override
    public LabInfo findById(int id) {
        String sql = "SELECT lab_id, name, capacity, equipment, status FROM labs WHERE lab_id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return map(rs);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    @Override
    public void create(LabInfo lab) {
        String sql = "INSERT INTO labs(name, capacity, equipment, status) VALUES (?,?,?,?)";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, lab.getName());
            ps.setInt(2, lab.getCapacity());
            ps.setString(3, lab.getEquipment());
            ps.setString(4, lab.getStatus() == null ? "Available" : lab.getStatus());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys != null && keys.next()) {
                    lab.setId(keys.getInt(1));
                } else {
                    // Fallback
                    try (PreparedStatement lookup = conn.prepareStatement("SELECT TOP 1 lab_id FROM labs WHERE name = ? ORDER BY lab_id DESC")) {
                        lookup.setString(1, lab.getName());
                        try (ResultSet rs = lookup.executeQuery()) { if (rs.next()) lab.setId(rs.getInt(1)); }
                    } catch (SQLException ignored) {}
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
    }

    @Override
    public void update(LabInfo lab) {
        String sql = "UPDATE labs SET name = ?, capacity = ?, equipment = ?, status = ? WHERE lab_id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, lab.getName());
            ps.setInt(2, lab.getCapacity());
            ps.setString(3, lab.getEquipment());
            ps.setString(4, lab.getStatus());
            ps.setInt(5, lab.getId());
            ps.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
    }

    @Override
    public void delete(int id) {
        String sql = "DELETE FROM labs WHERE lab_id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
    }

    private LabInfo map(ResultSet rs) throws SQLException {
        LabInfo l = new LabInfo();
        l.setId(rs.getInt("lab_id"));
        l.setName(rs.getString("name"));
        l.setCapacity(rs.getInt("capacity"));
        l.setEquipment(rs.getString("equipment"));
        l.setStatus(rs.getString("status"));
        return l;
    }
}
