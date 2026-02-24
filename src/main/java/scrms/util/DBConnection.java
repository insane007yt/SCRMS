package scrms.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    // Prefer using the existing JDBCUtil which reads from src/main/resources/db.properties
    public static Connection getConnection() {
        try {
            return JDBCUtil.getConnection();
        } catch (Exception ex) {
            // Fallback to direct SQL Server connection using a sensible default
            try {
                Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
                String url = "jdbc:sqlserver://LAPTOP-QO1RTL5O\\MSSQL:1433;databaseName=SCRMS;encrypt=true;trustServerCertificate=true";
                String user = "scrms_user";
                String pass = "Scrms123@";
                return DriverManager.getConnection(url, user, pass);
            } catch (ClassNotFoundException | SQLException e) {
                throw new RuntimeException("Failed to connect to SQL Server. Check driver, URL, user/pass, and server.", e);
            }
        }
    }
}
