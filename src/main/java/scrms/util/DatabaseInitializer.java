package scrms.util;

import java.sql.*;
import java.io.InputStream;
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.util.stream.Collectors;

public class DatabaseInitializer {
    
    public static void initialize() {
        try {
            createTables();
            insertSampleData();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    private static void createTables() throws SQLException {
        try (Connection conn = JDBCUtil.getConnection()) {
            // Read and execute H2 schema
            String schema = readSchemaFile();
            String[] statements = schema.split(";");
            
            for (String statement : statements) {
                statement = statement.trim();
                if (!statement.isEmpty()) {
                    try (PreparedStatement stmt = conn.prepareStatement(statement)) {
                        stmt.execute();
                    }
                }
            }
        }
    }
    
    private static String readSchemaFile() {
        try (InputStream is = DatabaseInitializer.class.getClassLoader().getResourceAsStream("db/schema-h2.sql")) {
            if (is == null) {
                // Fallback - create basic tables inline
                return createBasicTables();
            }
            return new BufferedReader(new InputStreamReader(is))
                    .lines()
                    .filter(line -> !line.trim().startsWith("--") && !line.trim().isEmpty())
                    .collect(Collectors.joining("\n"));
        } catch (Exception e) {
            e.printStackTrace();
            return createBasicTables();
        }
    }
    
    private static String createBasicTables() {
        return """
            CREATE TABLE IF NOT EXISTS users (
              id IDENTITY PRIMARY KEY,
              username VARCHAR(100) UNIQUE NOT NULL,
              password_hash VARCHAR(100) NOT NULL,
              role VARCHAR(20) CHECK (role IN ('STUDENT','FACULTY','ADMIN')) NOT NULL
            );
            
            CREATE TABLE IF NOT EXISTS students (
              id IDENTITY PRIMARY KEY,
              user_id INT NOT NULL,
              name VARCHAR(150) NOT NULL,
              department VARCHAR(100),
              FOREIGN KEY (user_id) REFERENCES users(id)
            );
            
            CREATE TABLE IF NOT EXISTS faculty (
              id IDENTITY PRIMARY KEY,
              user_id INT NOT NULL,
              name VARCHAR(150) NOT NULL,
              department VARCHAR(100),
              FOREIGN KEY (user_id) REFERENCES users(id)
            );
            
            CREATE TABLE IF NOT EXISTS attendance (
              id IDENTITY PRIMARY KEY,
              student_id INT NOT NULL,
              date DATE NOT NULL,
              status VARCHAR(1) CHECK (status IN ('P','A')) NOT NULL,
              FOREIGN KEY (student_id) REFERENCES students(id)
            );
            
            CREATE TABLE IF NOT EXISTS marks (
              id IDENTITY PRIMARY KEY,
              student_id INT NOT NULL,
              subject VARCHAR(100) NOT NULL,
              marks INT NOT NULL,
              FOREIGN KEY (student_id) REFERENCES students(id)
            );
            
            CREATE TABLE IF NOT EXISTS schedule (
              id IDENTITY PRIMARY KEY,
              course VARCHAR(100) NOT NULL,
              room VARCHAR(50) NOT NULL,
              start_time TIMESTAMP NOT NULL,
              end_time TIMESTAMP NOT NULL
            );
            
            CREATE TABLE IF NOT EXISTS labs (
              id IDENTITY PRIMARY KEY,
              name VARCHAR(100) NOT NULL,
              energy_watts INT DEFAULT 0
            );
            
            CREATE TABLE IF NOT EXISTS equipment (
              id IDENTITY PRIMARY KEY,
              lab_id INT NOT NULL,
              name VARCHAR(100) NOT NULL,
              status VARCHAR(50) DEFAULT 'OK',
              usage_hours INT DEFAULT 0,
              error_count INT DEFAULT 0,
              age_years INT DEFAULT 0,
              FOREIGN KEY (lab_id) REFERENCES labs(id)
            );
            
            CREATE TABLE IF NOT EXISTS predictions (
              id IDENTITY PRIMARY KEY,
              student_id INT,
              equipment_id INT,
              type VARCHAR(20) CHECK (type IN ('PERFORMANCE','MAINTENANCE')) NOT NULL,
              prediction_value DOUBLE NOT NULL,
              created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP(),
              FOREIGN KEY (student_id) REFERENCES students(id),
              FOREIGN KEY (equipment_id) REFERENCES equipment(id)
            );
            
            CREATE TABLE IF NOT EXISTS feedback (
              id IDENTITY PRIMARY KEY,
              user_id INT NOT NULL,
              message TEXT NOT NULL,
              created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP(),
              FOREIGN KEY (user_id) REFERENCES users(id)
            );
        """;
    }
    
    private static void insertSampleData() throws SQLException {
        try (Connection conn = JDBCUtil.getConnection()) {
            // Check if data already exists
            if (dataExists(conn)) {
                return;
            }
            
            // Use fixed password hashes for deterministic behavior
            String adminHash = "$2a$10$lVfI.ju4TDUp8qRk7bEGvO5iKq5TCGip3YcjD2R4QKlRLMSVZqAqy";  // password123
            String studentHash = "$2a$10$H1QbX.dF0yv5LHE1wLb5Bu5HcQbIqTf2TQWrESIB8rgAGYcmwTBYO";  // password123
            String facultyHash = "$2a$10$4FYWDadj.qJwKWzrXLxRzuhUewvDz6B2UOuQd7REk.FFcoY.5L.u2";  // password123
            
            // Insert users with fixed hashes
            insertUser(conn, "admin", adminHash, "ADMIN");
            insertUser(conn, "student1", studentHash, "STUDENT");
            insertUser(conn, "faculty1", facultyHash, "FACULTY");
            
            // Insert students
            insertStudent(conn, 2, "John Student", "Computer Science");
            
            // Insert faculty
            insertFaculty(conn, 3, "Dr. Jane Faculty", "Computer Science");
            
            // Insert labs
            insertLab(conn, "Computer Lab 1", 5000);
            insertLab(conn, "Physics Lab", 8000);
            
            // Insert equipment
            insertEquipment(conn, 1, "Computer #1", "OK", 100, 0, 2);
            insertEquipment(conn, 1, "Computer #2", "MAINTENANCE", 200, 5, 3);
            insertEquipment(conn, 2, "Oscilloscope", "OK", 50, 1, 1);
            
            // Insert sample attendance
            insertAttendance(conn, 1, "2024-01-15", "P");
            insertAttendance(conn, 1, "2024-01-16", "P");
            insertAttendance(conn, 1, "2024-01-17", "A");
            insertAttendance(conn, 1, "2024-01-18", "P");
            
            // Insert sample marks
            insertMarks(conn, 1, "Mathematics", 85);
            insertMarks(conn, 1, "Physics", 78);
            insertMarks(conn, 1, "Computer Science", 92);
        }
    }
    
    private static boolean dataExists(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM users";
        try (PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            return rs.next() && rs.getInt(1) > 0;
        }
    }
    
    private static void insertUser(Connection conn, String username, String passwordHash, String role) throws SQLException {
        String sql = "INSERT INTO users (username, password_hash, role) VALUES (?, ?, ?)";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, username);
            stmt.setString(2, passwordHash);
            stmt.setString(3, role);
            stmt.executeUpdate();
        }
    }
    
    private static void insertStudent(Connection conn, int userId, String name, String department) throws SQLException {
        String sql = "INSERT INTO students (user_id, name, department) VALUES (?, ?, ?)";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            stmt.setString(2, name);
            stmt.setString(3, department);
            stmt.executeUpdate();
        }
    }
    
    private static void insertFaculty(Connection conn, int userId, String name, String department) throws SQLException {
        String sql = "INSERT INTO faculty (user_id, name, department) VALUES (?, ?, ?)";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            stmt.setString(2, name);
            stmt.setString(3, department);
            stmt.executeUpdate();
        }
    }
    
    private static void insertLab(Connection conn, String name, int energyWatts) throws SQLException {
        String sql = "INSERT INTO labs (name, energy_watts) VALUES (?, ?)";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, name);
            stmt.setInt(2, energyWatts);
            stmt.executeUpdate();
        }
    }
    
    private static void insertEquipment(Connection conn, int labId, String name, String status, int usageHours, int errorCount, int ageYears) throws SQLException {
        String sql = "INSERT INTO equipment (lab_id, name, status, usage_hours, error_count, age_years) VALUES (?, ?, ?, ?, ?, ?)";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, labId);
            stmt.setString(2, name);
            stmt.setString(3, status);
            stmt.setInt(4, usageHours);
            stmt.setInt(5, errorCount);
            stmt.setInt(6, ageYears);
            stmt.executeUpdate();
        }
    }
    
    private static void insertAttendance(Connection conn, int studentId, String date, String status) throws SQLException {
        String sql = "INSERT INTO attendance (student_id, date, status) VALUES (?, ?, ?)";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, studentId);
            stmt.setDate(2, Date.valueOf(date));
            stmt.setString(3, status);
            stmt.executeUpdate();
        }
    }
    
    private static void insertMarks(Connection conn, int studentId, String subject, int marks) throws SQLException {
        String sql = "INSERT INTO marks (student_id, subject, marks) VALUES (?, ?, ?)";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, studentId);
            stmt.setString(2, subject);
            stmt.setInt(3, marks);
            stmt.executeUpdate();
        }
    }
}