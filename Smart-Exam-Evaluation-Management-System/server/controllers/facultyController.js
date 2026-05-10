const examModel = require('../models/examModel');
const reportModel = require('../models/reportModel');

async function createExam(req, res, next) {
  try {
    await examModel.createExam(req.user.id, req.body);
    res.status(201).json({ message: 'Exam created successfully' });
  } catch (error) {
    next(error);
  }
}

async function addQuestion(req, res, next) {
  try {
    const result = await examModel.addQuestion(req.params.examId, req.body);
    res.status(201).json({ message: 'Question added successfully', question_id: result.insertId });
  } catch (error) {
    next(error);
  }
}

async function attempts(req, res, next) {
  try {
    res.json(await examModel.getFacultyAttempts(req.user.id));
  } catch (error) {
    next(error);
  }
}

async function rankings(req, res, next) {
  try {
    const rows = await reportModel.rankings(req.params.examId);
    res.json(rows[0] || []);
  } catch (error) {
    next(error);
  }
}

module.exports = { createExam, addQuestion, attempts, rankings };
