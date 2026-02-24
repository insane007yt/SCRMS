package scrms.dao;

import scrms.model.MaintenanceRequest;
import scrms.util.JDBCUtil;

import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class MaintenanceDAOImpl implements MaintenanceDAO {
    @Override
    public List<MaintenanceRequest> findAll() {
        List<MaintenanceRequest> list = new ArrayList<>();
        String sql = "SELECT mr.request_id, mr.lab_id, l.name AS lab_name, mr.issue, mr.priority, mr.status, mr.requested_by_user_id, mr.requested_at " +
                     "FROM maintenance_requests mr LEFT JOIN labs l ON l.lab_id = mr.lab_id ORDER BY mr.requested_at DESC";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(map(rs));
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    @Override
    public void create(MaintenanceRequest req) {
        String sql = "INSERT INTO maintenance_requests(lab_id, issue, priority, status, requested_by_user_id, requested_at) VALUES (?,?,?,?,?,SYSUTCDATETIME())";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            if (req.getLabId() == null) ps.setNull(1, Types.INTEGER); else ps.setInt(1, req.getLabId());
            ps.setString(2, req.getIssue());
            ps.setString(3, req.getPriority());
            ps.setString(4, req.getStatus() == null ? "Pending" : req.getStatus());
            if (req.getRequestedByUserId() == null) ps.setNull(5, Types.INTEGER); else ps.setInt(5, req.getRequestedByUserId());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys != null && keys.next()) {
                    req.setId(keys.getInt(1));
                } else {
                    try (PreparedStatement lk = conn.prepareStatement(
                            "SELECT TOP 1 request_id FROM maintenance_requests WHERE issue = ? ORDER BY request_id DESC")) {
                        lk.setString(1, req.getIssue());
                        try (ResultSet rs = lk.executeQuery()) { if (rs.next()) req.setId(rs.getInt(1)); }
                    }
                }
            }
            // Load requested_at
            if (req.getId() > 0) {
                try (PreparedStatement lk2 = conn.prepareStatement("SELECT requested_at FROM maintenance_requests WHERE request_id = ?")) {
                    lk2.setInt(1, req.getId());
                    try (ResultSet rs2 = lk2.executeQuery()) { if (rs2.next()) req.setRequestedAt(rs2.getTimestamp(1).toLocalDateTime()); }
                }
            }
        } catch (SQLException e) { throw new RuntimeException(e); }
    }

    @Override
    public void updateStatus(int id, String status) {
        String sql = "UPDATE maintenance_requests SET status = ? WHERE request_id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, id);
            ps.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
    }

    private MaintenanceRequest map(ResultSet rs) throws SQLException {
        MaintenanceRequest m = new MaintenanceRequest();
        m.setId(rs.getInt("request_id"));
        int labId = rs.getInt("lab_id");
        m.setLabId(rs.wasNull()? null : labId);
        m.setLabName(rs.getString("lab_name"));
        m.setIssue(rs.getString("issue"));
        m.setPriority(rs.getString("priority"));
        m.setStatus(rs.getString("status"));
        int by = rs.getInt("requested_by_user_id");
        m.setRequestedByUserId(rs.wasNull()? null : by);
        Timestamp ts = rs.getTimestamp("requested_at");
        m.setRequestedAt(ts != null ? ts.toLocalDateTime() : LocalDateTime.now());
        return m;
    }
}
