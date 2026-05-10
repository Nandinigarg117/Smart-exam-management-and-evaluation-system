-- 05_procedures.sql
-- Stored procedures for automated evaluation, ranking, exam creation and attempt logging.

USE smart_exam_db;

DELIMITER $$

DROP PROCEDURE IF EXISTS calculate_result $$
CREATE PROCEDURE calculate_result(IN p_attempt_id INT)
BEGIN
  DECLARE v_total_marks DECIMAL(6,2);
  DECLARE v_score DECIMAL(6,2);
  DECLARE v_percentage DECIMAL(5,2);
  DECLARE v_grade VARCHAR(5);
  DECLARE v_exam_id INT;

  SELECT e.exam_id, e.total_marks
    INTO v_exam_id, v_total_marks
    FROM attempt a
    JOIN exam e ON e.exam_id = a.exam_id
   WHERE a.attempt_id = p_attempt_id;

  UPDATE response r
  JOIN question q ON q.question_id = r.question_id
     SET r.is_correct = (r.selected_option = q.correct_option),
         r.marks_awarded = CASE WHEN r.selected_option = q.correct_option THEN q.marks ELSE 0 END
   WHERE r.attempt_id = p_attempt_id;

  SELECT COALESCE(SUM(marks_awarded), 0)
    INTO v_score
    FROM response
   WHERE attempt_id = p_attempt_id;

  SET v_percentage = ROUND((v_score / v_total_marks) * 100, 2);
  SET v_grade = CASE
    WHEN v_percentage >= 90 THEN 'A+'
    WHEN v_percentage >= 80 THEN 'A'
    WHEN v_percentage >= 70 THEN 'B+'
    WHEN v_percentage >= 60 THEN 'B'
    WHEN v_percentage >= 50 THEN 'C'
    ELSE 'F'
  END;

  INSERT INTO result (attempt_id, score_obtained, percentage, grade, evaluated_at)
  VALUES (p_attempt_id, v_score, v_percentage, v_grade, CURRENT_TIMESTAMP)
  ON DUPLICATE KEY UPDATE
    score_obtained = VALUES(score_obtained),
    percentage = VALUES(percentage),
    grade = VALUES(grade),
    evaluated_at = CURRENT_TIMESTAMP;

  UPDATE attempt
     SET status = 'EVALUATED',
         submitted_at = COALESCE(submitted_at, CURRENT_TIMESTAMP)
   WHERE attempt_id = p_attempt_id;

  INSERT INTO activity_log
    (actor_role, actor_id, activity_type, activity_description, exam_id, attempt_id, severity)
  VALUES
    ('system', NULL, 'RESULT_GENERATED', 'Result calculated automatically after answer submission', v_exam_id, p_attempt_id, 'LOW');
END $$

DROP PROCEDURE IF EXISTS generate_rankings $$
CREATE PROCEDURE generate_rankings(IN p_exam_id INT)
BEGIN
  UPDATE result r
  JOIN (
    SELECT
      r2.result_id,
      DENSE_RANK() OVER (ORDER BY r2.percentage DESC, r2.score_obtained DESC, a2.submitted_at ASC) AS new_rank
    FROM result r2
    JOIN attempt a2 ON a2.attempt_id = r2.attempt_id
    WHERE a2.exam_id = p_exam_id
  ) ranked ON ranked.result_id = r.result_id
     SET r.rank_position = ranked.new_rank;

  SELECT s.roll_no, s.student_name, e.exam_code, r.score_obtained, r.percentage, r.grade, r.rank_position
    FROM result r
    JOIN attempt a ON a.attempt_id = r.attempt_id
    JOIN student s ON s.student_id = a.student_id
    JOIN exam e ON e.exam_id = a.exam_id
   WHERE e.exam_id = p_exam_id
   ORDER BY r.rank_position, s.student_name;
END $$

DROP PROCEDURE IF EXISTS create_exam $$
CREATE PROCEDURE create_exam(
  IN p_faculty_id INT,
  IN p_exam_code VARCHAR(30),
  IN p_title VARCHAR(150),
  IN p_department VARCHAR(10),
  IN p_semester TINYINT,
  IN p_subject_code VARCHAR(20),
  IN p_subject_name VARCHAR(100),
  IN p_duration_minutes SMALLINT,
  IN p_total_marks DECIMAL(6,2),
  OUT p_exam_id INT
)
BEGIN
  INSERT INTO exam
    (exam_code, faculty_id, title, department, semester, subject_code, subject_name,
     duration_minutes, total_marks, start_time, end_time, status)
  VALUES
    (p_exam_code, p_faculty_id, p_title, p_department, p_semester, p_subject_code, p_subject_name,
     p_duration_minutes, p_total_marks, DATE_ADD(NOW(), INTERVAL 1 DAY),
     DATE_ADD(DATE_ADD(NOW(), INTERVAL 1 DAY), INTERVAL p_duration_minutes MINUTE), 'SCHEDULED');

  SET p_exam_id = LAST_INSERT_ID();

  INSERT INTO activity_log
    (actor_role, actor_id, activity_type, activity_description, exam_id, severity)
  VALUES
    ('faculty', p_faculty_id, 'EXAM_CREATED', CONCAT('Exam created: ', p_title), p_exam_id, 'LOW');
END $$

DROP PROCEDURE IF EXISTS student_attempt_log $$
CREATE PROCEDURE student_attempt_log(IN p_student_id INT, IN p_exam_id INT, IN p_ip_address VARCHAR(45))
BEGIN
  INSERT INTO activity_log
    (actor_role, actor_id, activity_type, activity_description, exam_id, ip_address, severity)
  VALUES
    ('student', p_student_id, 'EXAM_START', 'Student started an online exam session', p_exam_id, p_ip_address, 'LOW');
END $$

DELIMITER ;
