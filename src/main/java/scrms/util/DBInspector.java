package scrms.util;

import org.mindrot.jbcrypt.BCrypt;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class DBInspector {
    public static void main(String[] args) throws Exception {
        try (Connection conn = JDBCUtil.getConnection()) {
            String sql = "SELECT id, username, password_hash, role FROM users";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                try (ResultSet rs = ps.executeQuery()) {
                    System.out.println("Users in database:");
                    while (rs.next()) {
                        int id = rs.getInt("id");
                        String username = rs.getString("username");
                        String role = rs.getString("role");
                        String hash = rs.getString("password_hash");
                        boolean ok = BCrypt.checkpw("password123", hash);
                        System.out.printf("id=%d username=%s role=%s password_ok=%s password_hash=%s\n",
                                id, username, role, ok, hash);
                    }
                }
            }
        }
    }
}
