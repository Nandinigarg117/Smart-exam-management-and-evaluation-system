const { query } = require('../models/baseModel');

async function create(req, res, next) {
  try {
    await query(
      `INSERT INTO activity_log
        (actor_role, actor_id, activity_type, activity_description, exam_id, attempt_id, ip_address, severity)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        req.user.role,
        req.user.id,
        req.body.activity_type,
        req.body.activity_description,
        req.body.exam_id || null,
        req.body.attempt_id || null,
        req.ip,
        req.body.severity || 'LOW'
      ]
    );
    res.status(201).json({ message: 'Activity logged' });
  } catch (error) {
    next(error);
  }
}

module.exports = { create };
