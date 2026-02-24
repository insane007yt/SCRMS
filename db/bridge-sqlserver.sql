-- SCRMS SQL Server compatibility bridge for existing Java DAOs
-- Run this AFTER your main SQL Server schema/script.
-- Purpose: provide columns and views that current DAOs expect for READS.
-- NOTE: Write operations to attendance/marks require DAO refactor (subject mapping),
-- so we only support reads via *_app views for now.

USE SCRMS;
GO

-- 1) Add app-style columns on users and backfill
IF COL_LENGTH('dbo.users', 'username') IS NULL
BEGIN
  ALTER TABLE dbo.users ADD username VARCHAR(255) NULL;
  UPDATE dbo.users SET username = email WHERE username IS NULL;
  ALTER TABLE dbo.users ALTER COLUMN username VARCHAR(255) NOT NULL;
END
GO

IF COL_LENGTH('dbo.users', 'role') IS NULL
BEGIN
  ALTER TABLE dbo.users ADD role VARCHAR(20) NULL;
  UPDATE u SET role = UPPER(r.role_name)
  FROM dbo.users u JOIN dbo.roles r ON u.role_id = r.role_id
  WHERE u.role IS NULL;
  ALTER TABLE dbo.users ALTER COLUMN role VARCHAR(20) NOT NULL;
END
GO

-- 2) Add name columns in students/faculty and backfill from users.full_name
IF COL_LENGTH('dbo.students', 'name') IS NULL
BEGIN
  ALTER TABLE dbo.students ADD name VARCHAR(150) NULL;
  UPDATE s SET name = u.full_name
  FROM dbo.students s JOIN dbo.users u ON u.user_id = s.student_id
  WHERE s.name IS NULL;
  -- ALTER TABLE dbo.students ALTER COLUMN name VARCHAR(150) NOT NULL; -- optional strict
END
GO

IF COL_LENGTH('dbo.faculty', 'name') IS NULL
BEGIN
  ALTER TABLE dbo.faculty ADD name VARCHAR(150) NULL;
  UPDATE f SET name = u.full_name
  FROM dbo.faculty f JOIN dbo.users u ON u.user_id = f.faculty_id
  WHERE f.name IS NULL;
  -- ALTER TABLE dbo.faculty ALTER COLUMN name VARCHAR(150) NOT NULL; -- optional strict
END
GO

-- 3) Attendance read view expected by AttendanceDAOImpl
-- Maps present/absent -> P/A and flattens per day (ignoring subject granularity)
IF OBJECT_ID('dbo.attendance_app', 'V') IS NOT NULL
  DROP VIEW dbo.attendance_app;
GO
CREATE VIEW dbo.attendance_app AS
SELECT
  a.attendance_id AS id,
  a.student_id,
  a.class_date AS date,
  CASE WHEN a.status = 'present' THEN 'P' ELSE 'A' END AS status
FROM dbo.attendance a;
GO

-- 4) Marks read view expected by MarksDAOImpl
-- Converts normalized marks into subject code + percent int as marks
IF OBJECT_ID('dbo.marks_app', 'V') IS NOT NULL
  DROP VIEW dbo.marks_app;
GO
CREATE VIEW dbo.marks_app AS
SELECT
  m.mark_id AS id,
  m.student_id,
  COALESCE(sub.code, 'GEN') AS subject,
  CAST(ROUND((m.score / NULLIF(m.max_score,0)) * 100.0, 0) AS INT) AS marks
FROM dbo.marks m
LEFT JOIN dbo.subjects sub ON sub.subject_id = m.subject_id;
GO

-- 5) Helpful indexes for the views
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ix_attendance_student_date' AND object_id = OBJECT_ID('dbo.attendance'))
  CREATE INDEX ix_attendance_student_date ON dbo.attendance(student_id, class_date);
GO
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'ix_marks_student' AND object_id = OBJECT_ID('dbo.marks'))
  CREATE INDEX ix_marks_student ON dbo.marks(student_id);
GO

PRINT 'Bridge applied: users.username/role added; students/faculty name backfilled; attendance_app and marks_app views created.';

-- 6) Users read view matching DAO expectations (id, username, password_hash, role)
IF OBJECT_ID('dbo.users_app', 'V') IS NOT NULL
  DROP VIEW dbo.users_app;
GO
CREATE VIEW dbo.users_app AS
SELECT
  u.user_id AS id,
  u.username,
  u.password_hash,
  u.role
FROM dbo.users u;
GO
