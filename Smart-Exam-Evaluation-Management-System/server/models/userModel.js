const crypto = require('crypto');
const bcrypt = require('bcryptjs');
const { query, transaction } = require('./baseModel');

const ROLE_TABLES = {
  student: {
    table: 'student',
    id: 'student_id',
    code: 'roll_no',
    name: 'student_name',
    email: 'email'
  },
  faculty: {
    table: 'faculty',
    id: 'faculty_id',
    code: 'employee_code',
    name: 'faculty_name',
    email: 'email'
  },
  admin: {
    table: 'admin',
    id: 'admin_id',
    code: 'admin_code',
    name: 'admin_name',
    email: 'email'
  }
};

function sha256(value) {
  return crypto.createHash('sha256').update(value).digest('hex');
}

async function verifyPassword(inputPassword, storedHash) {
  if (!storedHash) return false;
  if (storedHash.startsWith('$2a$') || storedHash.startsWith('$2b$')) {
    return bcrypt.compare(inputPassword, storedHash);
  }
  return sha256(inputPassword) === storedHash;
}

async function findUserByEmail(role, email) {
  const meta = ROLE_TABLES[role];
  if (!meta) return null;

  const rows = await query(
    `SELECT ${meta.id} AS id, ${meta.code} AS code, ${meta.name} AS name,
            ${meta.email} AS email, password_hash, department, is_active
       FROM ${meta.table}
      WHERE ${meta.email} = ?`,
    [email]
  );

  return rows[0] ? { ...rows[0], role } : null;
}

async function recordFailedLogin(role, user, email, ipAddress) {
  const actorId = user ? user.id : null;
  await query(
    `INSERT INTO activity_log
       (actor_role, actor_id, activity_type, activity_description, ip_address, severity)
     VALUES (?, ?, 'LOGIN_FAILED', ?, ?, 'MEDIUM')`,
    [role || 'student', actorId, `Failed login attempt for ${email}`, ipAddress || null]
  );
}

async function recordSuccessfulLogin(user, ipAddress) {
  await query(
    `INSERT INTO activity_log
       (actor_role, actor_id, activity_type, activity_description, ip_address, severity)
     VALUES (?, ?, 'LOGIN_SUCCESS', ?, ?, 'LOW')`,
    [user.role, user.id, `${user.name} logged in successfully`, ipAddress || null]
  );
}

async function registerStudent(payload) {
  return transaction(async (connection) => {
    const passwordHash = await bcrypt.hash(payload.password, 10);
    const [result] = await connection.execute(
      `INSERT INTO student
        (roll_no, student_name, email, phone, department, semester, city, password_hash)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        payload.roll_no,
        payload.student_name,
        payload.email,
        payload.phone,
        payload.department,
        payload.semester,
        payload.city,
        passwordHash
      ]
    );

    await connection.execute(
      `INSERT INTO activity_log
        (actor_role, actor_id, activity_type, activity_description, severity)
       VALUES ('student', ?, 'REGISTER', ?, 'LOW')`,
      [result.insertId, `${payload.student_name} registered for the examination portal`]
    );

    return { student_id: result.insertId };
  });
}

module.exports = {
  findUserByEmail,
  verifyPassword,
  recordFailedLogin,
  recordSuccessfulLogin,
  registerStudent
};
