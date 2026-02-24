package scrms.util;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

public class JDBCUtil {
    private static final Properties props = new Properties();

    static {
        try (InputStream is = JDBCUtil.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (is == null) throw new IOException("db.properties not found in classpath");
            props.load(is);
            // Load appropriate database driver based on URL
            String dbUrl = props.getProperty("db.url");
            if (dbUrl.contains("h2")) {
                Class.forName("org.h2.Driver");
            } else if (dbUrl.contains("mysql")) {
                Class.forName("com.mysql.cj.jdbc.Driver");
            } else if (dbUrl.contains("sqlserver")) {
                Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
            }
        } catch (Exception e) {
            throw new ExceptionInInitializerError(e);
        }
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(props.getProperty("db.url"), props.getProperty("db.user"), props.getProperty("db.password"));
    }
}
