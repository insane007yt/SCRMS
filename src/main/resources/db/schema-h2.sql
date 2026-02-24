-- SCRMS H2 schema for development
CREATE SCHEMA IF NOT EXISTS scrms;
USE scrms;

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

-- Insert sample data for testing (idempotent using MERGE)
MERGE INTO users (username, password_hash, role) KEY(username) VALUES
('admin', '$2a$10$i3Tj0SL1mOWPK05oEIqWwOQsXhNoL/CfGNFAv3vW5ajMQ6V3NHr3S', 'ADMIN');
MERGE INTO users (username, password_hash, role) KEY(username) VALUES
('student1', '$2a$10$i3Tj0SL1mOWPK05oEIqWwOQsXhNoL/CfGNFAv3vW5ajMQ6V3NHr3S', 'STUDENT');
MERGE INTO users (username, password_hash, role) KEY(username) VALUES
('faculty1', '$2a$10$i3Tj0SL1mOWPK05oEIqWwOQsXhNoL/CfGNFAv3vW5ajMQ6V3NHr3S', 'FACULTY');

MERGE INTO students (user_id, name, department) KEY(user_id) VALUES (2, 'John Student', 'Computer Science');

MERGE INTO faculty (user_id, name, department) KEY(user_id) VALUES (3, 'Dr. Jane Faculty', 'Computer Science');

MERGE INTO labs (name, energy_watts) KEY(name) VALUES ('Computer Lab 1', 5000);
MERGE INTO labs (name, energy_watts) KEY(name) VALUES ('Physics Lab', 8000);

MERGE INTO equipment (lab_id, name, status, usage_hours, error_count, age_years) KEY(name) VALUES (1, 'Computer #1', 'OK', 100, 0, 2);
MERGE INTO equipment (lab_id, name, status, usage_hours, error_count, age_years) KEY(name) VALUES (1, 'Computer #2', 'MAINTENANCE', 200, 5, 3);
MERGE INTO equipment (lab_id, name, status, usage_hours, error_count, age_years) KEY(name) VALUES (2, 'Oscilloscope', 'OK', 50, 1, 1);