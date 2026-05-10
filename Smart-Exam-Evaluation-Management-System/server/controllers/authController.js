const jwt = require('jsonwebtoken');
const {
  findUserByEmail,
  verifyPassword,
  recordFailedLogin,
  recordSuccessfulLogin,
  registerStudent
} = require('../models/userModel');

function issueToken(user) {
  return jwt.sign(
    {
      id: user.id,
      role: user.role,
      name: user.name,
      email: user.email,
      department: user.department
    },
    process.env.JWT_SECRET || 'smart-exam-dev-secret',
    { expiresIn: '8h' }
  );
}

async function login(req, res, next) {
  try {
    const { role, email, password } = req.body;
    if (!role || !email || !password) {
      return res.status(400).json({ message: 'Role, email and password are required' });
    }

    const user = await findUserByEmail(role, email);
    const isValid = user && user.is_active && (await verifyPassword(password, user.password_hash));

    if (!isValid) {
      await recordFailedLogin(role, user, email, req.ip);
      return res.status(401).json({ message: 'Invalid credentials or inactive account' });
    }

    await recordSuccessfulLogin(user, req.ip);

    delete user.password_hash;
    return res.json({ token: issueToken(user), user });
  } catch (error) {
    return next(error);
  }
}

async function register(req, res, next) {
  try {
    const required = ['roll_no', 'student_name', 'email', 'phone', 'department', 'semester', 'city', 'password'];
    const missing = required.filter((field) => !req.body[field]);
    if (missing.length) {
      return res.status(400).json({ message: `Missing fields: ${missing.join(', ')}` });
    }

    const result = await registerStudent(req.body);
    return res.status(201).json({ message: 'Student registered successfully', ...result });
  } catch (error) {
    if (error.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({ message: 'Roll number or email already exists' });
    }
    return next(error);
  }
}

async function me(req, res) {
  res.json({ user: req.user });
}

module.exports = { login, register, me };
