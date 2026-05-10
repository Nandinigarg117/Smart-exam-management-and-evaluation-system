-- 08_complex_queries.sql
-- Complex MySQL queries for DBMS viva: joins, nested queries, correlated subqueries,
-- aggregates, GROUP BY, HAVING, ranking, top scorers and faculty performance.

USE smart_exam_db;

-- 1. Multi-table join: student result dashboard with exam and faculty details.
SELECT
  s.roll_no,
  s.student_name,
  s.department,
  e.exam_code,
  e.title,
  f.faculty_name,
  r.score_obtained,
  r.percentage,
  r.grade,
  r.rank_position
FROM student s
JOIN attempt a ON a.student_id = s.student_id
JOIN exam e ON e.exam_id = a.exam_id
JOIN faculty f ON f.faculty_id = e.faculty_id
JOIN result r ON r.attempt_id = a.attempt_id
ORDER BY e.exam_code, r.rank_position;

-- 2. Nested subquery: students who scored above the average marks of DBMS exam.
SELECT s.roll_no, s.student_name, r.score_obtained
FROM student s
JOIN attempt a ON a.student_id = s.student_id
JOIN result r ON r.attempt_id = a.attempt_id
WHERE a.exam_id = 1
  AND r.score_obtained > (
    SELECT AVG(r2.score_obtained)
    FROM result r2
    JOIN attempt a2 ON a2.attempt_id = r2.attempt_id
    WHERE a2.exam_id = 1
  );

-- 3. Correlated subquery: each student's highest percentage.
SELECT
  s.roll_no,
  s.student_name,
  (
    SELECT MAX(r.percentage)
    FROM attempt a
    JOIN result r ON r.attempt_id = a.attempt_id
    WHERE a.student_id = s.student_id
  ) AS best_percentage
FROM student s
ORDER BY best_percentage DESC;

-- 4. Aggregate with GROUP BY and HAVING: exams with at least two submitted attempts.
SELECT
  e.exam_code,
  e.title,
  COUNT(a.attempt_id) AS submitted_attempts,
  ROUND(AVG(r.percentage), 2) AS average_percentage
FROM exam e
JOIN attempt a ON a.exam_id = e.exam_id
JOIN result r ON r.attempt_id = a.attempt_id
GROUP BY e.exam_id, e.exam_code, e.title
HAVING submitted_attempts >= 2;

-- 5. Ranking query using DENSE_RANK window function.
SELECT
  e.exam_code,
  s.roll_no,
  s.student_name,
  r.score_obtained,
  r.percentage,
  DENSE_RANK() OVER (PARTITION BY e.exam_id ORDER BY r.percentage DESC, a.submitted_at ASC) AS calculated_rank
FROM result r
JOIN attempt a ON a.attempt_id = r.attempt_id
JOIN student s ON s.student_id = a.student_id
JOIN exam e ON e.exam_id = a.exam_id;

-- 6. Top scorers across the institute.
SELECT
  s.roll_no,
  s.student_name,
  s.city,
  ROUND(AVG(r.percentage), 2) AS institute_average,
  COUNT(r.result_id) AS exams_completed
FROM student s
JOIN attempt a ON a.student_id = s.student_id
JOIN result r ON r.attempt_id = a.attempt_id
GROUP BY s.student_id, s.roll_no, s.student_name, s.city
ORDER BY institute_average DESC
LIMIT 5;

-- 7. Faculty performance report.
SELECT
  f.employee_code,
  f.faculty_name,
  f.department,
  COUNT(DISTINCT e.exam_id) AS exams_created,
  COUNT(DISTINCT q.question_id) AS questions_added,
  COUNT(DISTINCT a.attempt_id) AS attempts_received,
  ROUND(AVG(r.percentage), 2) AS average_result_percentage
FROM faculty f
LEFT JOIN exam e ON e.faculty_id = f.faculty_id
LEFT JOIN question q ON q.exam_id = e.exam_id
LEFT JOIN attempt a ON a.exam_id = e.exam_id
LEFT JOIN result r ON r.attempt_id = a.attempt_id
GROUP BY f.faculty_id, f.employee_code, f.faculty_name, f.department
ORDER BY exams_created DESC, average_result_percentage DESC;

-- 8. Anti-cheating report: high-risk attempts with audit trail counts.
SELECT
  s.roll_no,
  s.student_name,
  e.exam_code,
  a.tab_switch_count,
  a.suspicious_score,
  COUNT(l.log_id) AS security_logs
FROM attempt a
JOIN student s ON s.student_id = a.student_id
JOIN exam e ON e.exam_id = a.exam_id
LEFT JOIN activity_log l ON l.attempt_id = a.attempt_id
WHERE a.suspicious_score >= 10 OR a.tab_switch_count >= 2
GROUP BY s.roll_no, s.student_name, e.exam_code, a.tab_switch_count, a.suspicious_score
ORDER BY a.suspicious_score DESC;

-- 9. Function usage: score and average marks from stored functions.
SELECT
  s.roll_no,
  s.student_name,
  get_student_score(s.student_id, 1) AS dbms_score,
  calculate_average_marks(1) AS dbms_average
FROM student s
WHERE s.department = 'CSE';

-- 10. View usage: security summary for administrative monitoring.
SELECT *
FROM vw_exam_security_summary
WHERE high_risk_attempts > 0;
