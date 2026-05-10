-- 06_functions.sql
-- MySQL scalar functions used in viva to explain reusable DB logic.

USE smart_exam_db;

DELIMITER $$

DROP FUNCTION IF EXISTS get_student_score $$
CREATE FUNCTION get_student_score(p_student_id INT, p_exam_id INT)
RETURNS DECIMAL(6,2)
DETERMINISTIC
READS SQL DATA
BEGIN
  DECLARE v_score DECIMAL(6,2);

  SELECT COALESCE(r.score_obtained, 0)
    INTO v_score
    FROM attempt a
    JOIN result r ON r.attempt_id = a.attempt_id
   WHERE a.student_id = p_student_id
     AND a.exam_id = p_exam_id
   LIMIT 1;

  RETURN COALESCE(v_score, 0);
END $$

DROP FUNCTION IF EXISTS calculate_average_marks $$
CREATE FUNCTION calculate_average_marks(p_exam_id INT)
RETURNS DECIMAL(6,2)
DETERMINISTIC
READS SQL DATA
BEGIN
  DECLARE v_average DECIMAL(6,2);

  SELECT ROUND(AVG(r.score_obtained), 2)
    INTO v_average
    FROM result r
    JOIN attempt a ON a.attempt_id = r.attempt_id
   WHERE a.exam_id = p_exam_id;

  RETURN COALESCE(v_average, 0);
END $$

DROP FUNCTION IF EXISTS check_exam_status $$
CREATE FUNCTION check_exam_status(p_exam_id INT)
RETURNS VARCHAR(20)
DETERMINISTIC
READS SQL DATA
BEGIN
  DECLARE v_start DATETIME;
  DECLARE v_end DATETIME;
  DECLARE v_status VARCHAR(20);

  SELECT start_time, end_time
    INTO v_start, v_end
    FROM exam
   WHERE exam_id = p_exam_id;

  IF NOW() < v_start THEN
    SET v_status = 'SCHEDULED';
  ELSEIF NOW() BETWEEN v_start AND v_end THEN
    SET v_status = 'LIVE';
  ELSE
    SET v_status = 'COMPLETED';
  END IF;

  RETURN v_status;
END $$

DELIMITER ;
