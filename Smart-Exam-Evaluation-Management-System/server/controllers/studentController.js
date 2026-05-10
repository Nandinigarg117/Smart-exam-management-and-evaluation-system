const examModel = require('../models/examModel');
const reportModel = require('../models/reportModel');

async function exams(req, res, next) {
  try {
    res.json(await examModel.listPublishedExams());
  } catch (error) {
    next(error);
  }
}

async function results(req, res, next) {
  try {
    res.json(await reportModel.studentResults(req.user.id));
  } catch (error) {
    next(error);
  }
}

module.exports = { exams, results };
