-- 02_create_tables.sql
-- Normalized 3NF schema for the exact synopsis entities:
-- student, faculty, admin, exam, question, attempt, response, result, activity_log.

USE smart_exam_db;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS activity_log;
DROP TABLE IF EXISTS result;
DROP TABLE IF EXISTS response;
DROP TABLE IF EXISTS attempt;
DROP TABLE IF EXISTS question;
DROP TABLE IF EXISTS exam;
DROP TABLE IF EXISTS admin;
DROP TABLE IF EXISTS faculty;
DROP TABLE IF EXISTS student;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE student (
  student_id INT AUTO_INCREMENT PRIMARY KEY,
  roll_no VARCHAR(20) NOT NULL UNIQUE,
  student_name VARCHAR(100) NOT NULL,
  email VARCHAR(120) NOT NULL UNIQUE,
  phone VARCHAR(15) NOT NULL UNIQUE,
  department ENUM('CSE','COE','ENC','ECE') NOT NULL,
  semester TINYINT NOT NULL,
  city VARCHAR(60) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CHECK (semester BETWEEN 1 AND 8),
  CHECK (phone REGEXP '^[6-9][0-9]{9}$')
) ENGINE=InnoDB;

CREATE TABLE faculty (
  faculty_id INT AUTO_INCREMENT PRIMARY KEY,
  employee_code VARCHAR(20) NOT NULL UNIQUE,
  faculty_name VARCHAR(100) NOT NULL,
  email VARCHAR(120) NOT NULL UNIQUE,
  phone VARCHAR(15) NOT NULL UNIQUE,
  department ENUM('CSE','COE','ENC','ECE') NOT NULL,
  designation VARCHAR(60) NOT NULL,
  city VARCHAR(60) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CHECK (phone REGEXP '^[6-9][0-9]{9}$')
) ENGINE=InnoDB;

CREATE TABLE admin (
  admin_id INT AUTO_INCREMENT PRIMARY KEY,
  admin_code VARCHAR(20) NOT NULL UNIQUE,
  admin_name VARCHAR(100) NOT NULL,
  email VARCHAR(120) NOT NULL UNIQUE,
  phone VARCHAR(15) NOT NULL UNIQUE,
  department ENUM('CSE','COE','ENC','ECE') NOT NULL,
  city VARCHAR(60) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CHECK (phone REGEXP '^[6-9][0-9]{9}$')
) ENGINE=InnoDB;

CREATE TABLE exam (
  exam_id INT AUTO_INCREMENT PRIMARY KEY,
  exam_code VARCHAR(30) NOT NULL UNIQUE,
  faculty_id INT NOT NULL,
  title VARCHAR(150) NOT NULL,
  department ENUM('CSE','COE','ENC','ECE') NOT NULL,
  semester TINYINT NOT NULL,
  subject_code VARCHAR(20) NOT NULL,
  subject_name VARCHAR(100) NOT NULL,
  duration_minutes SMALLINT NOT NULL,
  total_marks DECIMAL(6,2) NOT NULL,
  start_time DATETIME NOT NULL,
  end_time DATETIME NOT NULL,
  status ENUM('DRAFT','SCHEDULED','LIVE','COMPLETED','CANCELLED') NOT NULL DEFAULT 'DRAFT',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_exam_faculty
    FOREIGN KEY (faculty_id) REFERENCES faculty(faculty_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CHECK (semester BETWEEN 1 AND 8),
  CHECK (duration_minutes BETWEEN 10 AND 240),
  CHECK (total_marks > 0),
  CHECK (end_time > start_time)
) ENGINE=InnoDB;

CREATE TABLE question (
  question_id INT AUTO_INCREMENT PRIMARY KEY,
  exam_id INT NOT NULL,
  question_text TEXT NOT NULL,
  option_a VARCHAR(255) NOT NULL,
  option_b VARCHAR(255) NOT NULL,
  option_c VARCHAR(255) NOT NULL,
  option_d VARCHAR(255) NOT NULL,
  correct_option ENUM('A','B','C','D') NOT NULL,
  marks DECIMAL(5,2) NOT NULL,
  difficulty_level ENUM('EASY','MEDIUM','HARD') NOT NULL DEFAULT 'MEDIUM',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_question_exam
    FOREIGN KEY (exam_id) REFERENCES exam(exam_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CHECK (marks > 0)
) ENGINE=InnoDB;

CREATE TABLE attempt (
  attempt_id INT AUTO_INCREMENT PRIMARY KEY,
  student_id INT NOT NULL,
  exam_id INT NOT NULL,
  started_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  submitted_at DATETIME NULL,
  status ENUM('IN_PROGRESS','SUBMITTED','AUTO_SUBMITTED','EVALUATED','BLOCKED') NOT NULL DEFAULT 'IN_PROGRESS',
  ip_address VARCHAR(45),
  tab_switch_count INT NOT NULL DEFAULT 0,
  suspicious_score INT NOT NULL DEFAULT 0,
  browser_fingerprint VARCHAR(255),
  UNIQUE KEY uq_attempt_student_exam (student_id, exam_id),
  CONSTRAINT fk_attempt_student
    FOREIGN KEY (student_id) REFERENCES student(student_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_attempt_exam
    FOREIGN KEY (exam_id) REFERENCES exam(exam_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CHECK (tab_switch_count >= 0),
  CHECK (suspicious_score >= 0),
  CHECK (submitted_at IS NULL OR submitted_at >= started_at)
) ENGINE=InnoDB;

CREATE TABLE response (
  response_id INT AUTO_INCREMENT PRIMARY KEY,
  attempt_id INT NOT NULL,
  question_id INT NOT NULL,
  selected_option ENUM('A','B','C','D') NULL,
  is_correct BOOLEAN NULL,
  marks_awarded DECIMAL(5,2) NOT NULL DEFAULT 0,
  auto_saved_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_response_attempt_question (attempt_id, question_id),
  CONSTRAINT fk_response_attempt
    FOREIGN KEY (attempt_id) REFERENCES attempt(attempt_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_response_question
    FOREIGN KEY (question_id) REFERENCES question(question_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CHECK (marks_awarded >= 0)
) ENGINE=InnoDB;

CREATE TABLE result (
  result_id INT AUTO_INCREMENT PRIMARY KEY,
  attempt_id INT NOT NULL UNIQUE,
  score_obtained DECIMAL(6,2) NOT NULL DEFAULT 0,
  percentage DECIMAL(5,2) NOT NULL DEFAULT 0,
  grade VARCHAR(5) NOT NULL,
  rank_position INT NULL,
  evaluated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_result_attempt
    FOREIGN KEY (attempt_id) REFERENCES attempt(attempt_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CHECK (score_obtained >= 0),
  CHECK (percentage BETWEEN 0 AND 100),
  CHECK (rank_position IS NULL OR rank_position > 0)
) ENGINE=InnoDB;

CREATE TABLE activity_log (
  log_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  actor_role ENUM('student','faculty','admin','system') NOT NULL,
  actor_id INT NULL,
  activity_type ENUM(
    'REGISTER','LOGIN_SUCCESS','LOGIN_FAILED','EXAM_CREATED','QUESTION_ADDED',
    'EXAM_START','EXAM_SUBMIT','AUTO_SAVE','TAB_SWITCH','SUSPICIOUS_ACTIVITY',
    'RESULT_GENERATED','REPORT_GENERATED','DATA_CHANGE'
  ) NOT NULL,
  activity_description VARCHAR(500) NOT NULL,
  exam_id INT NULL,
  attempt_id INT NULL,
  ip_address VARCHAR(45),
  severity ENUM('LOW','MEDIUM','HIGH','CRITICAL') NOT NULL DEFAULT 'LOW',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_log_exam
    FOREIGN KEY (exam_id) REFERENCES exam(exam_id)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT fk_log_attempt
    FOREIGN KEY (attempt_id) REFERENCES attempt(attempt_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE INDEX idx_exam_status_time ON exam(status, start_time, end_time);
CREATE INDEX idx_attempt_exam_status ON attempt(exam_id, status);
CREATE INDEX idx_log_severity_time ON activity_log(severity, created_at);
