const { query, transaction } = require('./baseModel');

async function listPublishedExams() {
  return query(
    `SELECT e.exam_id, e.exam_code, e.title, e.department, e.semester,
            e.subject_code, e.subject_name, e.duration_minutes, e.total_marks,
            e.start_time, e.end_time, e.status, f.faculty_name
       FROM exam e
       JOIN faculty f ON f.faculty_id = e.faculty_id
      WHERE e.status IN ('SCHEDULED', 'LIVE')
      ORDER BY e.start_time DESC`
  );
}

async function getExamWithQuestions(examId) {
  const exams = await query(
    `SELECT e.*, f.faculty_name
       FROM exam e
       JOIN faculty f ON f.faculty_id = e.faculty_id
      WHERE e.exam_id = ?`,
    [examId]
  );
  const questions = await query(
    `SELECT question_id, question_text, option_a, option_b, option_c, option_d, marks
       FROM question
      WHERE exam_id = ?
      ORDER BY question_id`,
    [examId]
  );

  return { exam: exams[0] || null, questions };
}

async function createExam(facultyId, payload) {
  const rows = await query(
    `CALL create_exam(?, ?, ?, ?, ?, ?, ?, ?, ?, @new_exam_id)`,
    [
      facultyId,
      payload.exam_code,
      payload.title,
      payload.department,
      payload.semester,
      payload.subject_code,
      payload.subject_name,
      payload.duration_minutes,
      payload.total_marks
    ]
  );
  return rows;
}

async function addQuestion(examId, payload) {
  const rows = await query(
    `INSERT INTO question
       (exam_id, question_text, option_a, option_b, option_c, option_d, correct_option, marks, difficulty_level)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      examId,
      payload.question_text,
      payload.option_a,
      payload.option_b,
      payload.option_c,
      payload.option_d,
      payload.correct_option,
      payload.marks,
      payload.difficulty_level || 'MEDIUM'
    ]
  );
  return rows;
}

async function startAttempt(studentId, examId, ipAddress) {
  return transaction(async (connection) => {
    const [attemptRows] = await connection.execute(
      `SELECT attempt_id, status
         FROM attempt
        WHERE student_id = ? AND exam_id = ?
        LIMIT 1`,
      [studentId, examId]
    );

    if (attemptRows[0]) {
      return attemptRows[0];
    }

    const [result] = await connection.execute(
      `INSERT INTO attempt (student_id, exam_id, ip_address, status)
       VALUES (?, ?, ?, 'IN_PROGRESS')`,
      [studentId, examId, ipAddress || null]
    );

    await connection.execute('CALL student_attempt_log(?, ?, ?)', [
      studentId,
      examId,
      ipAddress || null
    ]);

    return { attempt_id: result.insertId, status: 'IN_PROGRESS' };
  });
}

async function saveResponse(attemptId, questionId, selectedOption) {
  const rows = await query(
    `INSERT INTO response (attempt_id, question_id, selected_option, auto_saved_at)
     VALUES (?, ?, ?, CURRENT_TIMESTAMP)
     ON DUPLICATE KEY UPDATE selected_option = VALUES(selected_option),
                             auto_saved_at = CURRENT_TIMESTAMP`,
    [attemptId, questionId, selectedOption]
  );
  return rows;
}

async function submitAttempt(attemptId) {
  await query(`UPDATE attempt SET status = 'SUBMITTED', submitted_at = CURRENT_TIMESTAMP WHERE attempt_id = ?`, [
    attemptId
  ]);
  await query(`CALL calculate_result(?)`, [attemptId]);
  return query(`SELECT * FROM result WHERE attempt_id = ?`, [attemptId]);
}

async function getFacultyAttempts(facultyId) {
  return query(
    `SELECT a.attempt_id, s.roll_no, s.student_name, e.exam_code, e.title,
            a.started_at, a.submitted_at, a.status, a.tab_switch_count,
            a.suspicious_score, r.score_obtained, r.rank_position
       FROM attempt a
       JOIN student s ON s.student_id = a.student_id
       JOIN exam e ON e.exam_id = a.exam_id
       LEFT JOIN result r ON r.attempt_id = a.attempt_id
      WHERE e.faculty_id = ?
      ORDER BY a.started_at DESC`,
    [facultyId]
  );
}

module.exports = {
  listPublishedExams,
  getExamWithQuestions,
  createExam,
  addQuestion,
  startAttempt,
  saveResponse,
  submitAttempt,
  getFacultyAttempts
};
