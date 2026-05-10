const { query } = require('./baseModel');

async function dashboardSummary() {
  const rows = await query(
    `SELECT
       (SELECT COUNT(*) FROM student) AS students,
       (SELECT COUNT(*) FROM faculty) AS faculty,
       (SELECT COUNT(*) FROM exam) AS exams,
       (SELECT COUNT(*) FROM activity_log WHERE severity IN ('HIGH','CRITICAL')) AS serious_logs`
    );
  return rows[0];
}

async function activityLogs(limit = 100) {
  return query(
    `SELECT log_id, actor_role, actor_id, activity_type, activity_description,
            exam_id, attempt_id, ip_address, severity, created_at
       FROM activity_log
      ORDER BY created_at DESC
      LIMIT ?`,
    [Number(limit)]
  );
}

async function studentResults(studentId) {
  return query(
    `SELECT r.result_id, e.exam_code, e.title, e.subject_name, e.total_marks,
            r.score_obtained, r.percentage, r.grade, r.rank_position,
            r.evaluated_at, a.tab_switch_count, a.suspicious_score
       FROM result r
       JOIN attempt a ON a.attempt_id = r.attempt_id
       JOIN exam e ON e.exam_id = a.exam_id
      WHERE a.student_id = ?
      ORDER BY r.evaluated_at DESC`,
    [studentId]
  );
}

async function rankings(examId) {
  return query(`CALL generate_rankings(?)`, [examId]);
}

async function facultyPerformance() {
  return query(
    `SELECT f.faculty_id, f.faculty_name, f.department,
            COUNT(DISTINCT e.exam_id) AS exams_created,
            COUNT(DISTINCT a.attempt_id) AS attempts_received,
            ROUND(AVG(r.percentage), 2) AS average_percentage
       FROM faculty f
       LEFT JOIN exam e ON e.faculty_id = f.faculty_id
       LEFT JOIN attempt a ON a.exam_id = e.exam_id
       LEFT JOIN result r ON r.attempt_id = a.attempt_id
      GROUP BY f.faculty_id, f.faculty_name, f.department
      ORDER BY exams_created DESC, attempts_received DESC`
  );
}

module.exports = {
  dashboardSummary,
  activityLogs,
  studentResults,
  rankings,
  facultyPerformance
};
