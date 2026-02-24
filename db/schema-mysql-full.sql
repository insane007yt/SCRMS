-- SCRMS Database Schema + Minimal Seed Data
-- Compatible with MySQL 8.0+
-- Safe to run multiple times (uses IF NOT EXISTS where possible).

-- 1) Create database
CREATE DATABASE IF NOT EXISTS scrms_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE scrms_db;

-- 2) Create a dedicated DB user (optional; run as root or an admin)
-- Adjust password as needed.
CREATE USER IF NOT EXISTS 'scrms_user'@'%' IDENTIFIED BY 'ChangeMe#123';
GRANT ALL PRIVILEGES ON scrms_db.* TO 'scrms_user'@'%';
FLUSH PRIVILEGES;

-- 3) Core lookup/enum tables (for extensibility over ENUMs)

CREATE TABLE IF NOT EXISTS roles (
  role_id TINYINT PRIMARY KEY,
  role_name VARCHAR(20) UNIQUE NOT NULL
) ENGINE=InnoDB;

INSERT IGNORE INTO roles (role_id, role_name) VALUES
  (1, 'student'), (2, 'faculty'), (3, 'admin');

CREATE TABLE IF NOT EXISTS user_statuses (
  status_id TINYINT PRIMARY KEY,
  status_name VARCHAR(20) UNIQUE NOT NULL
) ENGINE=InnoDB;

INSERT IGNORE INTO user_statuses (status_id, status_name) VALUES
  (1, 'active'), (2, 'inactive');

-- 4) Users and profiles

CREATE TABLE IF NOT EXISTS users (
  user_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(120) NOT NULL,
  role_id TINYINT NOT NULL,
  status_id TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles(role_id),
  CONSTRAINT fk_users_status FOREIGN KEY (status_id) REFERENCES user_statuses(status_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS students (
  student_id BIGINT PRIMARY KEY,
  reg_no VARCHAR(30) UNIQUE NOT NULL,
  department VARCHAR(80),
  semester TINYINT,
  section VARCHAR(10),
  phone VARCHAR(20),
  CONSTRAINT fk_students_user FOREIGN KEY (student_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS faculty (
  faculty_id BIGINT PRIMARY KEY,
  employee_no VARCHAR(30) UNIQUE NOT NULL,
  department VARCHAR(80),
  phone VARCHAR(20),
  CONSTRAINT fk_faculty_user FOREIGN KEY (faculty_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 5) Academic structure

CREATE TABLE IF NOT EXISTS subjects (
  subject_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  code VARCHAR(20) UNIQUE NOT NULL,
  name VARCHAR(120) NOT NULL,
  credits TINYINT NOT NULL,
  department VARCHAR(80) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS enrollments (
  enrollment_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  student_id BIGINT NOT NULL,
  subject_id BIGINT NOT NULL,
  academic_year VARCHAR(9) NOT NULL,     -- e.g., "2025-26"
  term VARCHAR(20) NOT NULL,             -- e.g., "Odd", "Even"
  UNIQUE KEY uq_enrollment (student_id, subject_id, academic_year, term),
  CONSTRAINT fk_enr_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
  CONSTRAINT fk_enr_subject FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 6) Attendance

CREATE TABLE IF NOT EXISTS attendance (
  attendance_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  student_id BIGINT NOT NULL,
  subject_id BIGINT NOT NULL,
  class_date DATE NOT NULL,
  status ENUM('present','absent') NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_att (student_id, subject_id, class_date),
  KEY idx_att_student (student_id),
  KEY idx_att_subject (subject_id),
  CONSTRAINT fk_att_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
  CONSTRAINT fk_att_subject FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 7) Marks/Assessments

CREATE TABLE IF NOT EXISTS marks (
  mark_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  student_id BIGINT NOT NULL,
  subject_id BIGINT NOT NULL,
  assessment_type ENUM('mid1','mid2','assignment','final') NOT NULL,
  score DECIMAL(5,2) NOT NULL,
  max_score DECIMAL(5,2) NOT NULL,
  assessed_on DATE NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_mark (student_id, subject_id, assessment_type, assessed_on),
  KEY idx_mark_student (student_id),
  KEY idx_mark_subject (subject_id),
  CONSTRAINT fk_marks_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
  CONSTRAINT fk_marks_subject FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 8) Resources

CREATE TABLE IF NOT EXISTS resources (
  resource_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(200) NOT NULL,
  description TEXT,
  resource_type ENUM('notes','assignment','lab_manual','reference') NOT NULL,
  subject_id BIGINT,
  file_url VARCHAR(500),
  uploaded_by BIGINT NOT NULL,         -- faculty_id (users table FK is fine)
  uploaded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_res_subject FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE SET NULL,
  CONSTRAINT fk_res_uploader FOREIGN KEY (uploaded_by) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- 9) Labs & Maintenance

CREATE TABLE IF NOT EXISTS labs (
  lab_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(120) NOT NULL UNIQUE,
  capacity INT NOT NULL,
  equipment JSON NULL,
  status ENUM('available','occupied','maintenance') NOT NULL DEFAULT 'available'
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS maintenance_requests (
  request_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  lab_id BIGINT NOT NULL,
  requested_by BIGINT NOT NULL,        -- user_id (student/faculty/admin)
  issue_type ENUM('hardware','software','electrical','other') NOT NULL,
  priority ENUM('low','medium','high','urgent') NOT NULL DEFAULT 'medium',
  status ENUM('pending','in_progress','resolved','cancelled') NOT NULL DEFAULT 'pending',
  description TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_mr_lab FOREIGN KEY (lab_id) REFERENCES labs(lab_id) ON DELETE CASCADE,
  CONSTRAINT fk_mr_user FOREIGN KEY (requested_by) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- 10) Announcements

CREATE TABLE IF NOT EXISTS announcements (
  announcement_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(200) NOT NULL,
  message TEXT NOT NULL,
  priority ENUM('low','medium','high') NOT NULL DEFAULT 'low',
  audience ENUM('all','students','faculty') NOT NULL DEFAULT 'all',
  published_by BIGINT NOT NULL,      -- admin user_id
  published_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_ann_user FOREIGN KEY (published_by) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- 11) AI Predictions

CREATE TABLE IF NOT EXISTS ai_predictions (
  prediction_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  student_id BIGINT NOT NULL,
  expected_grade ENUM('A+','A','B+','B','C') NOT NULL,
  probability TINYINT NOT NULL,         -- 0-100
  pass_percentage TINYINT NOT NULL,     -- 0-100
  risk_level ENUM('low','medium','high') NOT NULL,
  notes TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_ai_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 12) Sustainability Metrics

CREATE TABLE IF NOT EXISTS sustainability_metrics (
  metric_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  metric_date DATE NOT NULL,
  energy_saved_kwh DECIMAL(10,2) DEFAULT 0,
  paperless_count INT DEFAULT 0,
  carbon_reduced_kg DECIMAL(10,2) DEFAULT 0,
  water_saved_liters DECIMAL(12,2) DEFAULT 0,
  recycling_rate DECIMAL(5,2) DEFAULT 0, -- percent
  green_score TINYINT DEFAULT 0,
  UNIQUE KEY uq_metric_date (metric_date)
) ENGINE=InnoDB;

-- 13) Timetable

CREATE TABLE IF NOT EXISTS timetable (
  slot_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  day_of_week ENUM('Mon','Tue','Wed','Thu','Fri','Sat') NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  subject_id BIGINT NOT NULL,
  room VARCHAR(30) NOT NULL,
  faculty_id BIGINT,
  class_group VARCHAR(40),   -- e.g., "B3P20"
  CONSTRAINT fk_tt_subject FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE,
  CONSTRAINT fk_tt_faculty FOREIGN KEY (faculty_id) REFERENCES faculty(faculty_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- 14) Helpful views for dashboards

CREATE OR REPLACE VIEW vw_student_overview AS
SELECT
  s.student_id,
  u.full_name,
  u.email,
  s.reg_no,
  s.section,
  ROUND(
    (SELECT (SUM(status='present')/NULLIF(COUNT(*),0))*100
     FROM attendance a
     WHERE a.student_id = s.student_id),2
  ) AS avg_attendance_pct,
  ROUND(
    (SELECT (SUM(score)/NULLIF(SUM(max_score),0))*100
     FROM marks m
     WHERE m.student_id = s.student_id),2
  ) AS avg_marks_pct,
  (SELECT COUNT(*) FROM enrollments e WHERE e.student_id = s.student_id) AS subjects_enrolled
FROM students s
JOIN users u ON u.user_id = s.student_id;

CREATE OR REPLACE VIEW vw_lab_status AS
SELECT
  lab_id, name, capacity, status,
  JSON_LENGTH(equipment) AS equipment_count
FROM labs;

-- 15) Minimal seed data (demo)

-- Admin user
INSERT INTO users (email, password_hash, full_name, role_id, status_id)
VALUES ('admin@scrms.edu', '$2y$10$changemehashed', 'System Admin', 3, 1)
ON DUPLICATE KEY UPDATE email = email;

-- One faculty + one student
INSERT INTO users (email, password_hash, full_name, role_id, status_id)
VALUES ('dr.smith@scrms.edu', '$2y$10$changemehashed', 'Dr. Smith', 2, 1)
ON DUPLICATE KEY UPDATE email = email;

INSERT INTO users (email, password_hash, full_name, role_id, status_id)
VALUES ('alex.johnson@scrms.edu', '$2y$10$changemehashed', 'Alex Johnson', 1, 1)
ON DUPLICATE KEY UPDATE email = email;

-- Map to faculty/students
INSERT IGNORE INTO faculty (faculty_id, employee_no, department, phone)
SELECT user_id, 'FAC1001', 'CSE', '9999999999' FROM users WHERE email='dr.smith@scrms.edu';

INSERT IGNORE INTO students (student_id, reg_no, department, semester, section, phone)
SELECT user_id, 'RA2411003011482', 'CSE', 3, 'B3P20', '8888888888' FROM users WHERE email='alex.johnson@scrms.edu';

-- Subjects
INSERT IGNORE INTO subjects (code, name, credits, department) VALUES
 ('CS201','Data Structures',4,'CSE'),
 ('CS202','Algorithms',4,'CSE'),
 ('MA201','Discrete Math',3,'CSE');

-- Enrollment
INSERT IGNORE INTO enrollments (student_id, subject_id, academic_year, term)
SELECT s.student_id, sub.subject_id, '2025-26', 'Odd'
FROM students s
JOIN subjects sub ON sub.code IN ('CS201','CS202','MA201')
WHERE s.reg_no='RA2411003011482';

-- Attendance samples
INSERT IGNORE INTO attendance (student_id, subject_id, class_date, status)
SELECT s.student_id, sub.subject_id, DATE_SUB(CURDATE(), INTERVAL 3 DAY), 'present'
FROM students s JOIN subjects sub ON sub.code='CS201'
WHERE s.reg_no='RA2411003011482';

INSERT IGNORE INTO attendance (student_id, subject_id, class_date, status)
SELECT s.student_id, sub.subject_id, DATE_SUB(CURDATE(), INTERVAL 2 DAY), 'absent'
FROM students s JOIN subjects sub ON sub.code='CS201'
WHERE s.reg_no='RA2411003011482';

-- Marks samples
INSERT IGNORE INTO marks (student_id, subject_id, assessment_type, score, max_score, assessed_on)
SELECT s.student_id, sub.subject_id, 'mid1', 42, 50, DATE_SUB(CURDATE(), INTERVAL 15 DAY)
FROM students s JOIN subjects sub ON sub.code='CS201'
WHERE s.reg_no='RA2411003011482';

-- Labs and maintenance
INSERT IGNORE INTO labs (name, capacity, equipment, status) VALUES
 ('IoT Lab', 30, JSON_ARRAY('Arduino','Raspberry Pi','Sensors'), 'available'),
 ('AI Lab', 25, JSON_ARRAY('GPUs','Workstations'), 'maintenance');

INSERT IGNORE INTO maintenance_requests (lab_id, requested_by, issue_type, priority, status, description)
SELECT l.lab_id, u.user_id, 'hardware', 'high', 'pending', 'GPU overheating'
FROM labs l, users u
WHERE l.name='AI Lab' AND u.email='dr.smith@scrms.edu'
LIMIT 1;

-- Resources
INSERT IGNORE INTO resources (title, description, resource_type, subject_id, file_url, uploaded_by)
SELECT 'DS Notes - Unit 1','Stacks, Queues, Linked Lists','notes', sub.subject_id,
       '/files/ds_unit1.pdf', u.user_id
FROM subjects sub, users u
WHERE sub.code='CS201' AND u.email='dr.smith@scrms.edu'
LIMIT 1;

-- Announcements
INSERT IGNORE INTO announcements (title, message, priority, audience, published_by)
SELECT 'Welcome to SCRMS', 'The portal is live for demo.', 'low', 'all', u.user_id
FROM users u WHERE u.email='admin@scrms.edu' LIMIT 1;

-- AI Predictions (demo)
INSERT IGNORE INTO ai_predictions (student_id, expected_grade, probability, pass_percentage, risk_level, notes)
SELECT s.student_id, 'A', 90, 97, 'low', 'Strong performance predicted.'
FROM students s WHERE s.reg_no='RA2411003011482';

-- Sustainability
INSERT IGNORE INTO sustainability_metrics (metric_date, energy_saved_kwh, paperless_count, carbon_reduced_kg, water_saved_liters, recycling_rate, green_score)
VALUES (CURDATE(), 12.5, 40, 8.2, 150.0, 35.0, 72);

-- Timetable
INSERT IGNORE INTO timetable (day_of_week, start_time, end_time, subject_id, room, faculty_id, class_group)
SELECT 'Mon','09:00:00','10:00:00', sub.subject_id, 'C-204', f.faculty_id, 'B3P20'
FROM subjects sub, faculty f WHERE sub.code='CS201' AND f.employee_no='FAC1001' LIMIT 1;

-- 16) Useful sample queries

-- Student dashboard overview (replace X with a student_id)
-- SELECT * FROM vw_student_overview WHERE student_id = X;

-- Attendance by subject for a student
-- SELECT sub.code, sub.name,
--        SUM(a.status='present') AS attended,
--        COUNT(*) AS total,
--        ROUND((SUM(a.status='present')/COUNT(*))*100,2) AS percentage
-- FROM attendance a
-- JOIN subjects sub ON sub.subject_id=a.subject_id
-- WHERE a.student_id = X
-- GROUP BY sub.subject_id;

-- Marks breakdown for a student
-- SELECT sub.code, sub.name, assessment_type,
--        SUM(score) AS total_score, SUM(max_score) AS total_max,
--        ROUND((SUM(score)/SUM(max_score))*100,2) AS percent
-- FROM marks m
-- JOIN subjects sub ON sub.subject_id=m.subject_id
-- WHERE m.student_id = X
-- GROUP BY sub.subject_id, assessment_type;
