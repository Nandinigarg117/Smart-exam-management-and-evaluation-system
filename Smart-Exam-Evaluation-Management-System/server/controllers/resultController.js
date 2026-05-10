const { query } = require('../models/baseModel');

async function byAttempt(req, res, next) {
  try {
    const rows = await query(
      `SELECT r.*, e.title, e.subject_name, s.student_name, s.roll_no
         FROM result r
         JOIN attempt a ON a.attempt_id = r.attempt_id
         JOIN exam e ON e.exam_id = a.exam_id
         JOIN student s ON s.student_id = a.student_id
        WHERE r.attempt_id = ?`,
      [req.params.attemptId]
    );
    res.json(rows[0] || null);
  } catch (error) {
    next(error);
  }
}

module.exports = { byAttempt };
