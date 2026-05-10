-- 04_views.sql
-- Views simplify report generation and demonstrate abstraction over normalized tables.

USE smart_exam_db;

CREATE OR REPLACE VIEW vw_student_exam_result AS
SELECT
  s.student_id,
  s.roll_no,
  s.student_name,
  s.department,
  s.semester,
  e.exam_id,
  e.exam_code,
  e.title,
  e.subject_name,
  e.total_marks,
  a.attempt_id,
  a.status AS attempt_status,
  a.tab_switch_count,
  a.suspicious_score,
  r.score_obtained,
  r.percentage,
  r.grade,
  r.rank_position,
  r.evaluated_at
FROM student s
JOIN attempt a ON a.student_id = s.student_id
JOIN exam e ON e.exam_id = a.exam_id
LEFT JOIN result r ON r.attempt_id = a.attempt_id;

CREATE OR REPLACE VIEW vw_exam_security_summary AS
SELECT
  e.exam_id,
  e.exam_code,
  e.title,
  f.faculty_name,
  COUNT(a.attempt_id) AS total_attempts,
  SUM(CASE WHEN a.tab_switch_count > 0 THEN 1 ELSE 0 END) AS attempts_with_tab_switch,
  SUM(CASE WHEN a.suspicious_score >= 10 THEN 1 ELSE 0 END) AS high_risk_attempts,
  ROUND(AVG(a.suspicious_score), 2) AS average_suspicious_score
FROM exam e
JOIN faculty f ON f.faculty_id = e.faculty_id
LEFT JOIN attempt a ON a.exam_id = e.exam_id
GROUP BY e.exam_id, e.exam_code, e.title, f.faculty_name;

CREATE OR REPLACE VIEW vw_faculty_exam_report AS
SELECT
  f.faculty_id,
  f.employee_code,
  f.faculty_name,
  f.department,
  e.exam_id,
  e.exam_code,
  e.title,
  COUNT(DISTINCT q.question_id) AS question_count,
  COUNT(DISTINCT a.attempt_id) AS attempt_count,
  ROUND(AVG(r.percentage), 2) AS average_percentage
FROM faculty f
JOIN exam e ON e.faculty_id = f.faculty_id
LEFT JOIN question q ON q.exam_id = e.exam_id
LEFT JOIN attempt a ON a.exam_id = e.exam_id
LEFT JOIN result r ON r.attempt_id = a.attempt_id
GROUP BY f.faculty_id, f.employee_code, f.faculty_name, f.department, e.exam_id, e.exam_code, e.title;
