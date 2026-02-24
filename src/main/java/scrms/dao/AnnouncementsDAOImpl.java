package scrms.dao;

import scrms.model.Announcement;
import scrms.util.JDBCUtil;

import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class AnnouncementsDAOImpl implements AnnouncementsDAO {
    @Override
    public List<Announcement> findAll() {
        List<Announcement> list = new ArrayList<>();
        String sql = "SELECT announcement_id, title, message, priority, audience, created_at FROM announcements ORDER BY created_at DESC";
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
    public void create(Announcement a) {
        String sql = "INSERT INTO announcements(title, message, priority, audience, created_at) VALUES (?,?,?,?,SYSUTCDATETIME())";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, a.getTitle());
            ps.setString(2, a.getMessage());
            ps.setString(3, a.getPriority());
            ps.setString(4, a.getAudience() == null ? "All" : a.getAudience());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys != null && keys.next()) {
                    a.setId(keys.getInt(1));
                } else {
                    try (PreparedStatement lk = conn.prepareStatement("SELECT TOP 1 announcement_id FROM announcements WHERE title = ? ORDER BY announcement_id DESC")) {
                        lk.setString(1, a.getTitle());
                        try (ResultSet rs = lk.executeQuery()) { if (rs.next()) a.setId(rs.getInt(1)); }
                    }
                }
            }
            // fetch created_at
            try (PreparedStatement lk = conn.prepareStatement("SELECT created_at FROM announcements WHERE announcement_id = ?")) {
                lk.setInt(1, a.getId());
                try (ResultSet rs = lk.executeQuery()) { if (rs.next()) a.setCreatedAt(rs.getTimestamp(1).toLocalDateTime()); }
            }
        } catch (SQLException e) { e.printStackTrace(); }
    }

    @Override
    public void delete(int id) {
        String sql = "DELETE FROM announcements WHERE announcement_id = ?";
        try (Connection conn = JDBCUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
    }

    private Announcement map(ResultSet rs) throws SQLException {
        Announcement a = new Announcement();
        a.setId(rs.getInt("announcement_id"));
        a.setTitle(rs.getString("title"));
        a.setMessage(rs.getString("message"));
        a.setPriority(rs.getString("priority"));
        a.setAudience(rs.getString("audience"));
        Timestamp ts = rs.getTimestamp("created_at");
        a.setCreatedAt(ts != null ? ts.toLocalDateTime() : LocalDateTime.now());
        return a;
    }
}
