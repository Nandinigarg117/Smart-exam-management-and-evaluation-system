-- 09_transactions.sql
-- Transaction management examples with COMMIT, ROLLBACK and SAVEPOINT.
-- These examples explain ACID properties in viva:
-- Atomicity: all related statements succeed together or rollback together.
-- Consistency: constraints keep the database valid before and after the transaction.
-- Isolation: concurrent users do not see partial changes before COMMIT.
-- Durability: committed changes remain stored in MySQL.

USE smart_exam_db;

-- Example 1: Atomic exam creation with questions. COMMIT only after all inserts succeed.
START TRANSACTION;

INSERT INTO exam
  (exam_code, faculty_id, title, department, semester, subject_code, subject_name,
   duration_minutes, total_marks, start_time, end_time, status)
VALUES
  ('CSE-AI-QUIZ-2026', 1, 'AI Fundamentals Quiz', 'CSE', 5, 'UCS531',
   'Artificial Intelligence', 30, 10, '2026-05-15 12:00:00', '2026-05-15 12:30:00', 'SCHEDULED');

SET @new_exam_id = LAST_INSERT_ID();

INSERT INTO question
  (exam_id, question_text, option_a, option_b, option_c, option_d, correct_option, marks, difficulty_level)
VALUES
  (@new_exam_id, 'Which search strategy uses a queue?', 'DFS', 'BFS', 'A star only', 'Hill climbing', 'B', 5, 'EASY'),
  (@new_exam_id, 'Which AI approach uses rules and facts?', 'Symbolic AI', 'Rasterization', 'Hashing', 'Paging', 'A', 5, 'MEDIUM');

INSERT INTO activity_log
  (actor_role, actor_id, activity_type, activity_description, exam_id, severity)
VALUES
  ('faculty', 1, 'EXAM_CREATED', 'Transaction committed for AI Fundamentals Quiz', @new_exam_id, 'LOW');

COMMIT;

-- Example 2: SAVEPOINT while registering an answer. If optional log fails, rollback only that part.
START TRANSACTION;

INSERT INTO response (attempt_id, question_id, selected_option)
VALUES (4, 11, 'B')
ON DUPLICATE KEY UPDATE selected_option = VALUES(selected_option), auto_saved_at = CURRENT_TIMESTAMP;

SAVEPOINT after_response_save;

INSERT INTO activity_log
  (actor_role, actor_id, activity_type, activity_description, exam_id, attempt_id, severity)
VALUES
  ('student', 4, 'AUTO_SAVE', 'Response saved inside transaction with savepoint', 3, 4, 'LOW');

-- If the optional log insert had failed, the next statement would preserve the answer:
-- ROLLBACK TO SAVEPOINT after_response_save;

COMMIT;

-- Example 3: ROLLBACK demonstration for an invalid or cancelled exam update.
START TRANSACTION;

UPDATE exam
   SET status = 'CANCELLED'
 WHERE exam_code = 'ENC-NW-MST-2026';

INSERT INTO activity_log
  (actor_role, actor_id, activity_type, activity_description, exam_id, severity)
SELECT 'admin', 1, 'DATA_CHANGE', 'Admin reviewed cancellation but rolled it back', exam_id, 'MEDIUM'
  FROM exam
 WHERE exam_code = 'ENC-NW-MST-2026';

-- The viva examiner can run SELECT here to observe uncommitted state in the same session.
ROLLBACK;

-- Example 4: Isolation level for secure evaluation session.
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;

UPDATE attempt
   SET status = 'AUTO_SUBMITTED',
       submitted_at = CURRENT_TIMESTAMP
 WHERE attempt_id = 4
   AND status = 'IN_PROGRESS';

-- Trigger trg_auto_result_after_submission creates the result automatically.
COMMIT;
