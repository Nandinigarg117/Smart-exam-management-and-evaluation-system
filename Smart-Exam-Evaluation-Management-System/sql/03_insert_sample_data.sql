-- 03_insert_sample_data.sql
-- Punjab and Indian academic sample data.
-- Demo password for every seeded user is: Password@123
-- Passwords are SHA2 hashes for portable SQL seeding; the Node app also supports bcrypt for newly registered users.

USE smart_exam_db;

INSERT INTO student
(roll_no, student_name, email, phone, department, semester, city, password_hash) VALUES
('102303001', 'Harpreet Singh', 'harpreet.singh@thapar.edu', '9876501001', 'CSE', 5, 'Patiala', SHA2('Password@123', 256)),
('102303002', 'Gurleen Kaur', 'gurleen.kaur@thapar.edu', '9876501002', 'CSE', 5, 'Ludhiana', SHA2('Password@123', 256)),
('102303003', 'Jaspreet Kaur', 'jaspreet.kaur@thapar.edu', '9876501003', 'COE', 5, 'Amritsar', SHA2('Password@123', 256)),
('102303004', 'Manpreet Singh', 'manpreet.singh@thapar.edu', '9876501004', 'ENC', 5, 'Jalandhar', SHA2('Password@123', 256)),
('102303005', 'Navjot Kaur', 'navjot.kaur@thapar.edu', '9876501005', 'ECE', 5, 'Chandigarh', SHA2('Password@123', 256)),
('102303006', 'Sukhdeep Singh', 'sukhdeep.singh@thapar.edu', '9876501006', 'CSE', 5, 'Mohali', SHA2('Password@123', 256));

INSERT INTO faculty
(employee_code, faculty_name, email, phone, department, designation, city, password_hash) VALUES
('TIF-CSE-101', 'Dr. Simranjit Kaur', 'simranjit.kaur@thapar.edu', '9876502001', 'CSE', 'Associate Professor', 'Patiala', SHA2('Password@123', 256)),
('TIF-COE-102', 'Prof. Rajveer Singh', 'rajveer.singh@thapar.edu', '9876502002', 'COE', 'Assistant Professor', 'Ludhiana', SHA2('Password@123', 256)),
('TIF-ENC-103', 'Dr. Amandeep Singh', 'amandeep.singh@thapar.edu', '9876502003', 'ENC', 'Professor', 'Amritsar', SHA2('Password@123', 256)),
('TIF-ECE-104', 'Prof. Kirandeep Kaur', 'kirandeep.kaur@thapar.edu', '9876502004', 'ECE', 'Assistant Professor', 'Chandigarh', SHA2('Password@123', 256));

INSERT INTO admin
(admin_code, admin_name, email, phone, department, city, password_hash) VALUES
('ADM-TIET-01', 'Amanpreet Kaur', 'amanpreet.kaur@thapar.edu', '9876503001', 'CSE', 'Patiala', SHA2('Password@123', 256));

INSERT INTO exam
(exam_code, faculty_id, title, department, semester, subject_code, subject_name, duration_minutes, total_marks, start_time, end_time, status) VALUES
('CSE-DBMS-MST-2026', 1, 'DBMS Mid Semester Test', 'CSE', 5, 'UCS503', 'Database Management Systems', 60, 20, '2026-05-10 10:00:00', '2026-05-10 11:00:00', 'SCHEDULED'),
('COE-OS-EST-2026', 2, 'Operating Systems End Semester Practice', 'COE', 5, 'UCS502', 'Operating Systems', 75, 25, '2026-05-11 14:00:00', '2026-05-11 15:15:00', 'SCHEDULED'),
('ENC-NW-MST-2026', 3, 'Computer Networks Secure Quiz', 'ENC', 5, 'UEC501', 'Computer Networks', 45, 15, '2026-05-12 09:30:00', '2026-05-12 10:15:00', 'LIVE');

INSERT INTO question
(exam_id, question_text, option_a, option_b, option_c, option_d, correct_option, marks, difficulty_level) VALUES
(1, 'Which normal form removes transitive dependency?', '1NF', '2NF', '3NF', 'BCNF only', 'C', 4, 'EASY'),
(1, 'Which SQL constraint uniquely identifies every record in a table?', 'CHECK', 'PRIMARY KEY', 'DEFAULT', 'VIEW', 'B', 4, 'EASY'),
(1, 'Which property of ACID ensures all operations of a transaction complete or none do?', 'Atomicity', 'Isolation', 'Durability', 'Consistency', 'A', 4, 'MEDIUM'),
(1, 'In MySQL, which engine is commonly used for foreign key support?', 'CSV', 'MEMORY', 'InnoDB', 'ARCHIVE', 'C', 4, 'MEDIUM'),
(1, 'Which dependency should not exist in a 3NF relation?', 'Full functional dependency', 'Partial dependency', 'Transitive dependency', 'Candidate dependency', 'C', 4, 'HARD'),
(2, 'Which component schedules processes for CPU execution?', 'Loader', 'Compiler', 'Scheduler', 'Assembler', 'C', 5, 'EASY'),
(2, 'Deadlock requires which condition?', 'Mutual exclusion', 'Open recursion', 'Lossless join', 'Tokenization', 'A', 5, 'MEDIUM'),
(2, 'Paging is mainly used for:', 'Memory management', 'File compression', 'Network routing', 'Compiler parsing', 'A', 5, 'EASY'),
(2, 'Semaphore wait operation is also known as:', 'P operation', 'V operation', 'Join operation', 'Commit operation', 'A', 5, 'MEDIUM'),
(2, 'Which algorithm replaces the page unused for longest future time?', 'FIFO', 'LRU', 'Optimal', 'Round Robin', 'C', 5, 'HARD'),
(3, 'Which layer of OSI model handles routing?', 'Application', 'Network', 'Session', 'Physical', 'B', 3, 'EASY'),
(3, 'TCP is a:', 'Connection-oriented protocol', 'Connectionless protocol', 'Markup language', 'Database engine', 'A', 3, 'EASY'),
(3, 'Which device connects different networks?', 'Switch', 'Hub', 'Router', 'Repeater', 'C', 3, 'MEDIUM'),
(3, 'Which protocol resolves IP address to MAC address?', 'DNS', 'ARP', 'SMTP', 'HTTP', 'B', 3, 'MEDIUM'),
(3, 'Which security mechanism protects data in transit?', 'Indexing', 'Encryption', 'Normalization', 'Sharding', 'B', 3, 'HARD');

INSERT INTO attempt
(student_id, exam_id, started_at, submitted_at, status, ip_address, tab_switch_count, suspicious_score, browser_fingerprint) VALUES
(1, 1, '2026-05-10 10:01:00', '2026-05-10 10:42:00', 'EVALUATED', '103.82.45.10', 0, 0, 'Chrome-Win-Patiala'),
(2, 1, '2026-05-10 10:02:00', '2026-05-10 10:48:00', 'EVALUATED', '103.82.45.11', 2, 10, 'Edge-Win-Ludhiana'),
(3, 1, '2026-05-10 10:03:00', '2026-05-10 10:55:00', 'EVALUATED', '103.82.45.12', 1, 5, 'Chrome-Win-Amritsar'),
(4, 3, '2026-05-12 09:31:00', NULL, 'IN_PROGRESS', '103.82.45.13', 3, 15, 'Firefox-Win-Jalandhar');

INSERT INTO response (attempt_id, question_id, selected_option, is_correct, marks_awarded, auto_saved_at) VALUES
(1, 1, 'C', TRUE, 4, '2026-05-10 10:05:00'),
(1, 2, 'B', TRUE, 4, '2026-05-10 10:09:00'),
(1, 3, 'A', TRUE, 4, '2026-05-10 10:17:00'),
(1, 4, 'C', TRUE, 4, '2026-05-10 10:25:00'),
(1, 5, 'C', TRUE, 4, '2026-05-10 10:38:00'),
(2, 1, 'C', TRUE, 4, '2026-05-10 10:05:00'),
(2, 2, 'B', TRUE, 4, '2026-05-10 10:12:00'),
(2, 3, 'B', FALSE, 0, '2026-05-10 10:23:00'),
(2, 4, 'C', TRUE, 4, '2026-05-10 10:31:00'),
(2, 5, 'B', FALSE, 0, '2026-05-10 10:44:00'),
(3, 1, 'A', FALSE, 0, '2026-05-10 10:07:00'),
(3, 2, 'B', TRUE, 4, '2026-05-10 10:11:00'),
(3, 3, 'A', TRUE, 4, '2026-05-10 10:20:00'),
(3, 4, 'D', FALSE, 0, '2026-05-10 10:30:00'),
(3, 5, 'C', TRUE, 4, '2026-05-10 10:49:00');

INSERT INTO result
(attempt_id, score_obtained, percentage, grade, rank_position, evaluated_at) VALUES
(1, 20, 100.00, 'A+', 1, '2026-05-10 10:42:05'),
(2, 12, 60.00, 'B', 2, '2026-05-10 10:48:06'),
(3, 12, 60.00, 'B', 2, '2026-05-10 10:55:05');

INSERT INTO activity_log
(actor_role, actor_id, activity_type, activity_description, exam_id, attempt_id, ip_address, severity, created_at) VALUES
('admin', 1, 'LOGIN_SUCCESS', 'Amanpreet Kaur logged in for monitoring', NULL, NULL, '103.82.45.2', 'LOW', '2026-05-10 09:45:00'),
('faculty', 1, 'EXAM_CREATED', 'Dr. Simranjit Kaur created DBMS MST exam', 1, NULL, '103.82.45.3', 'LOW', '2026-05-09 16:30:00'),
('student', 1, 'EXAM_START', 'Harpreet Singh started DBMS exam', 1, 1, '103.82.45.10', 'LOW', '2026-05-10 10:01:00'),
('student', 2, 'TAB_SWITCH', 'Tab switch detected twice during DBMS exam', 1, 2, '103.82.45.11', 'HIGH', '2026-05-10 10:35:00'),
('student', 4, 'SUSPICIOUS_ACTIVITY', 'Repeated window focus loss in live network quiz', 3, 4, '103.82.45.13', 'HIGH', '2026-05-12 09:45:00'),
('system', NULL, 'RESULT_GENERATED', 'DBMS result generated automatically', 1, 1, NULL, 'LOW', '2026-05-10 10:42:05');
