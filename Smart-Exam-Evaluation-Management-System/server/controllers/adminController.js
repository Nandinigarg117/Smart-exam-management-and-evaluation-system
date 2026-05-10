const { query } = require('../models/baseModel');
const { dashboardSummary, activityLogs, facultyPerformance } = require('../models/reportModel');

async function summary(req, res, next) {
  try {
    res.json(await dashboardSummary());
  } catch (error) {
    next(error);
  }
}

async function listStudents(req, res, next) {
  try {
    const rows = await query(
      `SELECT student_id, roll_no, student_name, email, phone, department, semester, city, is_active, created_at
         FROM student
        ORDER BY department, semester, student_name`
    );
    res.json(rows);
  } catch (error) {
    next(error);
  }
}

async function listFaculty(req, res, next) {
  try {
    const rows = await query(
      `SELECT faculty_id, employee_code, faculty_name, email, phone, department, designation, city, is_active, created_at
         FROM faculty
        ORDER BY department, faculty_name`
    );
    res.json(rows);
  } catch (error) {
    next(error);
  }
}

async function logs(req, res, next) {
  try {
    res.json(await activityLogs(req.query.limit || 100));
  } catch (error) {
    next(error);
  }
}

async function reports(req, res, next) {
  try {
    const performance = await facultyPerformance();
    const topStudents = await query(
      `SELECT s.roll_no, s.student_name, s.department, ROUND(AVG(r.percentage), 2) AS average_percentage,
              COUNT(r.result_id) AS exams_completed
         FROM student s
         JOIN attempt a ON a.student_id = s.student_id
         JOIN result r ON r.attempt_id = a.attempt_id
        GROUP BY s.student_id, s.roll_no, s.student_name, s.department
       HAVING exams_completed > 0
        ORDER BY average_percentage DESC
        LIMIT 10`
    );

    res.json({ performance, topStudents });
  } catch (error) {
    next(error);
  }
}

module.exports = { summary, listStudents, listFaculty, logs, reports };
