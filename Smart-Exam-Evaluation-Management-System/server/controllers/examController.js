const { query } = require('../models/baseModel');
const examModel = require('../models/examModel');

async function list(req, res, next) {
  try {
    res.json(await examModel.listPublishedExams());
  } catch (error) {
    next(error);
  }
}

async function detail(req, res, next) {
  try {
    const data = await examModel.getExamWithQuestions(req.params.examId);
    if (!data.exam) return res.status(404).json({ message: 'Exam not found' });
    return res.json(data);
  } catch (error) {
    return next(error);
  }
}

async function start(req, res, next) {
  try {
    const attempt = await examModel.startAttempt(req.user.id, req.params.examId, req.ip);
    res.status(201).json(attempt);
  } catch (error) {
    next(error);
  }
}

async function saveResponse(req, res, next) {
  try {
    await examModel.saveResponse(req.params.attemptId, req.body.question_id, req.body.selected_option);
    await query(
      `INSERT INTO activity_log
        (actor_role, actor_id, activity_type, activity_description, exam_id, attempt_id, severity)
       VALUES ('student', ?, 'AUTO_SAVE', 'Student response auto-saved', ?, ?, 'LOW')`,
      [req.user.id, req.body.exam_id || null, req.params.attemptId]
    );
    res.json({ message: 'Response auto-saved' });
  } catch (error) {
    next(error);
  }
}

async function submit(req, res, next) {
  try {
    const rows = await examModel.submitAttempt(req.params.attemptId);
    res.json({ message: 'Attempt submitted and evaluated', result: rows[0] });
  } catch (error) {
    next(error);
  }
}

async function suspicious(req, res, next) {
  try {
    await query(
      `UPDATE attempt
          SET tab_switch_count = tab_switch_count + ?,
              suspicious_score = suspicious_score + ?
        WHERE attempt_id = ?`,
      [Number(req.body.tab_switch_count || 1), Number(req.body.suspicious_score || 5), req.params.attemptId]
    );
    await query(
      `INSERT INTO activity_log
        (actor_role, actor_id, activity_type, activity_description, exam_id, attempt_id, severity)
       VALUES ('student', ?, 'SUSPICIOUS_ACTIVITY', ?, ?, ?, 'HIGH')`,
      [
        req.user.id,
        req.body.description || 'Tab switch or window focus loss detected during exam',
        req.body.exam_id || null,
        req.params.attemptId
      ]
    );
    res.json({ message: 'Suspicious activity recorded' });
  } catch (error) {
    next(error);
  }
}

module.exports = { list, detail, start, saveResponse, submit, suspicious };
