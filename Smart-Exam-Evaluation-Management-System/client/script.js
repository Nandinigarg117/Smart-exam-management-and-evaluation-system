const API_BASE = '/api';

const state = {
  token: localStorage.getItem('smartExamToken'),
  user: JSON.parse(localStorage.getItem('smartExamUser') || 'null'),
  currentAttempt: null,
  currentExam: null,
  timer: null,
  remainingSeconds: 0
};

const pages = document.querySelectorAll('.page');
const navLinks = document.querySelectorAll('[data-page]');
const toast = document.getElementById('toast');

function showToast(message, type = 'info') {
  toast.textContent = message;
  toast.className = `toast ${type}`;
  setTimeout(() => toast.classList.add('hidden'), 3200);
}

function authHeaders() {
  return {
    'Content-Type': 'application/json',
    Authorization: `Bearer ${state.token}`
  };
}

async function api(path, options = {}) {
  const response = await fetch(`${API_BASE}${path}`, {
    ...options,
    headers: {
      'Content-Type': 'application/json',
      ...(state.token ? { Authorization: `Bearer ${state.token}` } : {}),
      ...(options.headers || {})
    }
  });

  const payload = await response.json().catch(() => ({}));
  if (!response.ok) {
    throw new Error(payload.message || 'Request failed');
  }
  return payload;
}

function navigate(pageId) {
  pages.forEach((page) => page.classList.toggle('active-page', page.id === pageId));
  document.querySelectorAll('.nav-link').forEach((link) => {
    link.classList.toggle('active', link.dataset.page === pageId);
  });

  if (pageId === 'student') loadStudentDashboard();
  if (pageId === 'faculty') loadFacultyDashboard();
  if (pageId === 'admin') loadAdminDashboard();
  if (pageId === 'results') loadResults();
  if (pageId === 'logs') loadLogs();
}

function updateSessionUI() {
  const isLoggedIn = Boolean(state.token && state.user);
  document.getElementById('sessionRole').textContent = isLoggedIn ? `${state.user.role} session` : 'Guest session';
  document.getElementById('sessionName').textContent = isLoggedIn ? state.user.name : 'Login required';
  document.getElementById('logoutBtn').classList.toggle('hidden', !isLoggedIn);

  document.querySelectorAll('.protected').forEach((el) => el.classList.toggle('hidden', !isLoggedIn));
  document.querySelectorAll('.student-only').forEach((el) => el.classList.toggle('hidden', !isLoggedIn || state.user.role !== 'student'));
  document.querySelectorAll('.faculty-only').forEach((el) => el.classList.toggle('hidden', !isLoggedIn || state.user.role !== 'faculty'));
  document.querySelectorAll('.admin-only').forEach((el) => el.classList.toggle('hidden', !isLoggedIn || state.user.role !== 'admin'));
}

function formToJson(form) {
  return Object.fromEntries(new FormData(form).entries());
}

function renderTable(table, columns, rows) {
  table.innerHTML = `
    <thead><tr>${columns.map((col) => `<th>${col.label}</th>`).join('')}</tr></thead>
    <tbody>
      ${rows.map((row) => `
        <tr>
          ${columns.map((col) => `<td>${col.render ? col.render(row) : row[col.key] ?? ''}</td>`).join('')}
        </tr>
      `).join('')}
    </tbody>
  `;
}

document.getElementById('loginForm').addEventListener('submit', async (event) => {
  event.preventDefault();
  try {
    const payload = formToJson(event.currentTarget);
    const result = await api('/auth/login', {
      method: 'POST',
      body: JSON.stringify(payload)
    });

    state.token = result.token;
    state.user = result.user;
    localStorage.setItem('smartExamToken', state.token);
    localStorage.setItem('smartExamUser', JSON.stringify(state.user));
    updateSessionUI();
    showToast(`Welcome, ${state.user.name}`);
    navigate(state.user.role);
  } catch (error) {
    showToast(error.message, 'danger');
  }
});

document.getElementById('registerForm').addEventListener('submit', async (event) => {
  event.preventDefault();
  try {
    const payload = formToJson(event.currentTarget);
    payload.semester = Number(payload.semester);
    await api('/auth/register', {
      method: 'POST',
      body: JSON.stringify(payload)
    });
    showToast('Student registration completed');
  } catch (error) {
    showToast(error.message, 'danger');
  }
});

document.getElementById('logoutBtn').addEventListener('click', () => {
  state.token = null;
  state.user = null;
  state.currentAttempt = null;
  state.currentExam = null;
  localStorage.removeItem('smartExamToken');
  localStorage.removeItem('smartExamUser');
  updateSessionUI();
  navigate('home');
});

navLinks.forEach((link) => {
  link.addEventListener('click', () => navigate(link.dataset.page));
});

async function loadStudentDashboard() {
  if (!state.token || state.user.role !== 'student') return;
  const target = document.getElementById('studentExamList');
  target.innerHTML = '<p class="helper">Loading exams...</p>';
  try {
    const exams = await api('/student/exams');
    target.innerHTML = exams.map((exam) => `
      <article class="exam-card">
        <span class="pill">${exam.status}</span>
        <h3>${exam.title}</h3>
        <p class="helper">${exam.subject_code} | ${exam.subject_name} | ${exam.department} Semester ${exam.semester}</p>
        <p>${new Date(exam.start_time).toLocaleString()} | ${exam.duration_minutes} minutes | ${exam.total_marks} marks</p>
        <button class="primary start-exam" data-exam-id="${exam.exam_id}">Attempt Exam</button>
      </article>
    `).join('') || '<p class="helper">No scheduled exams found.</p>';

    document.querySelectorAll('.start-exam').forEach((button) => {
      button.addEventListener('click', () => startExam(button.dataset.examId));
    });
  } catch (error) {
    target.innerHTML = `<p class="danger-text">${error.message}</p>`;
  }
}

async function startExam(examId) {
  try {
    const [detail, attempt] = await Promise.all([
      api(`/exams/${examId}`),
      api(`/exams/${examId}/start`, { method: 'POST', body: '{}' })
    ]);

    state.currentExam = detail;
    state.currentAttempt = attempt;
    renderExam(detail);
    navigate('exam');
    showToast('Exam started. Anti-cheating monitoring is active.');
  } catch (error) {
    showToast(error.message, 'danger');
  }
}

function renderExam(detail) {
  document.getElementById('examTitle').textContent = detail.exam.title;
  document.getElementById('submitAttemptBtn').disabled = false;
  document.getElementById('examQuestions').innerHTML = detail.questions.map((question, index) => `
    <article class="question-card">
      <strong>Q${index + 1}. ${question.question_text}</strong>
      <div class="option-row">
        ${['A', 'B', 'C', 'D'].map((option) => `
          <label>
            <input type="radio" name="q${question.question_id}" value="${option}" data-question-id="${question.question_id}">
            ${option}. ${question[`option_${option.toLowerCase()}`]}
          </label>
        `).join('')}
      </div>
    </article>
  `).join('');

  document.querySelectorAll('#examQuestions input[type="radio"]').forEach((input) => {
    input.addEventListener('change', () => autoSaveResponse(input.dataset.questionId, input.value));
  });

  startTimer(Number(detail.exam.duration_minutes) * 60);
}

function startTimer(seconds) {
  clearInterval(state.timer);
  state.remainingSeconds = seconds;
  state.timer = setInterval(() => {
    state.remainingSeconds -= 1;
    const minutes = Math.floor(state.remainingSeconds / 60).toString().padStart(2, '0');
    const secs = (state.remainingSeconds % 60).toString().padStart(2, '0');
    document.getElementById('timer').textContent = `${minutes}:${secs}`;
    if (state.remainingSeconds <= 0) {
      clearInterval(state.timer);
      submitAttempt(true);
    }
  }, 1000);
}

async function autoSaveResponse(questionId, selectedOption) {
  if (!state.currentAttempt) return;
  try {
    await api(`/exams/attempts/${state.currentAttempt.attempt_id}/responses`, {
      method: 'POST',
      body: JSON.stringify({
        question_id: Number(questionId),
        selected_option: selectedOption,
        exam_id: state.currentExam.exam.exam_id
      })
    });
    document.getElementById('autosaveStatus').textContent = `Autosaved at ${new Date().toLocaleTimeString()}`;
  } catch (error) {
    document.getElementById('autosaveStatus').textContent = error.message;
  }
}

async function submitAttempt(auto = false) {
  if (!state.currentAttempt) return;
  try {
    const result = await api(`/exams/attempts/${state.currentAttempt.attempt_id}/submit`, {
      method: 'POST',
      body: '{}'
    });
    clearInterval(state.timer);
    showToast(auto ? 'Time ended. Attempt auto-submitted.' : 'Attempt submitted and evaluated.');
    await loadResults();
    navigate('results');
    state.currentAttempt = null;
    state.currentExam = null;
    console.info(result);
  } catch (error) {
    showToast(error.message, 'danger');
  }
}

document.getElementById('submitAttemptBtn').addEventListener('click', () => submitAttempt(false));

document.addEventListener('visibilitychange', async () => {
  if (!document.hidden || !state.currentAttempt || !state.currentExam || state.user?.role !== 'student') return;
  try {
    await api(`/exams/attempts/${state.currentAttempt.attempt_id}/suspicious`, {
      method: 'POST',
      body: JSON.stringify({
        exam_id: state.currentExam.exam.exam_id,
        tab_switch_count: 1,
        suspicious_score: 5,
        description: 'Tab switch detected by browser visibility API'
      })
    });
    showToast('Tab switch logged for audit review', 'danger');
  } catch (error) {
    console.warn(error.message);
  }
});

async function loadFacultyDashboard() {
  if (!state.token || state.user.role !== 'faculty') return;
  try {
    const attempts = await api('/faculty/attempts');
    renderTable(document.getElementById('facultyAttemptsTable'), [
      { label: 'Roll No', key: 'roll_no' },
      { label: 'Student', key: 'student_name' },
      { label: 'Exam', key: 'exam_code' },
      { label: 'Status', key: 'status' },
      { label: 'Score', key: 'score_obtained' },
      { label: 'Rank', key: 'rank_position' },
      { label: 'Alerts', render: (row) => `${row.tab_switch_count} tabs | ${row.suspicious_score} risk` }
    ], attempts);
  } catch (error) {
    showToast(error.message, 'danger');
  }
}

document.getElementById('createExamForm').addEventListener('submit', async (event) => {
  event.preventDefault();
  try {
    const payload = formToJson(event.currentTarget);
    payload.semester = Number(payload.semester);
    payload.duration_minutes = Number(payload.duration_minutes);
    payload.total_marks = Number(payload.total_marks);
    await api('/faculty/exams', { method: 'POST', body: JSON.stringify(payload) });
    showToast('Exam created successfully');
    loadFacultyDashboard();
  } catch (error) {
    showToast(error.message, 'danger');
  }
});

async function loadAdminDashboard() {
  if (!state.token || state.user.role !== 'admin') return;
  try {
    const [summary, students, faculty, reports] = await Promise.all([
      api('/admin/summary'),
      api('/admin/students'),
      api('/admin/faculty'),
      api('/admin/reports')
    ]);

    document.getElementById('adminSummary').innerHTML = `
      <article><span>${summary.students}</span><strong>Students</strong></article>
      <article><span>${summary.faculty}</span><strong>Faculty</strong></article>
      <article><span>${summary.exams}</span><strong>Exams</strong></article>
      <article><span>${summary.serious_logs}</span><strong>Serious Logs</strong></article>
    `;

    renderTable(document.getElementById('studentsTable'), [
      { label: 'Roll No', key: 'roll_no' },
      { label: 'Name', key: 'student_name' },
      { label: 'Department', key: 'department' },
      { label: 'Semester', key: 'semester' },
      { label: 'City', key: 'city' }
    ], students);

    renderTable(document.getElementById('facultyTable'), [
      { label: 'Code', key: 'employee_code' },
      { label: 'Name', key: 'faculty_name' },
      { label: 'Department', key: 'department' },
      { label: 'Designation', key: 'designation' },
      { label: 'City', key: 'city' }
    ], faculty);

    renderTable(document.getElementById('topStudentsTable'), [
      { label: 'Roll No', key: 'roll_no' },
      { label: 'Name', key: 'student_name' },
      { label: 'Department', key: 'department' },
      { label: 'Average', render: (row) => `${row.average_percentage}%` },
      { label: 'Completed', key: 'exams_completed' }
    ], reports.topStudents);

    renderTable(document.getElementById('facultyPerformanceTable'), [
      { label: 'Faculty', key: 'faculty_name' },
      { label: 'Department', key: 'department' },
      { label: 'Exams', key: 'exams_created' },
      { label: 'Attempts', key: 'attempts_received' },
      { label: 'Avg %', render: (row) => row.average_percentage ? `${row.average_percentage}%` : 'No results' }
    ], reports.performance);
  } catch (error) {
    showToast(error.message, 'danger');
  }
}

async function loadResults() {
  if (!state.token) return;
  try {
    const rows = state.user.role === 'student' ? await api('/student/results') : [];
    renderTable(document.getElementById('resultsTable'), [
      { label: 'Exam', key: 'exam_code' },
      { label: 'Subject', key: 'subject_name' },
      { label: 'Score', render: (row) => `${row.score_obtained}/${row.total_marks}` },
      { label: 'Percentage', render: (row) => `${row.percentage}%` },
      { label: 'Grade', key: 'grade' },
      { label: 'Rank', key: 'rank_position' },
      { label: 'Security', render: (row) => `${row.tab_switch_count} tabs | ${row.suspicious_score} risk` }
    ], rows);
  } catch (error) {
    showToast(error.message, 'danger');
  }
}

async function loadLogs() {
  if (!state.token || state.user.role !== 'admin') return;
  try {
    const logs = await api('/admin/logs?limit=150');
    renderTable(document.getElementById('logsTable'), [
      { label: 'Time', render: (row) => new Date(row.created_at).toLocaleString() },
      { label: 'Role', key: 'actor_role' },
      { label: 'Type', key: 'activity_type' },
      { label: 'Description', key: 'activity_description' },
      { label: 'Severity', render: (row) => `<span class="${row.severity === 'HIGH' || row.severity === 'CRITICAL' ? 'danger-text' : 'success-text'}">${row.severity}</span>` }
    ], logs);
  } catch (error) {
    showToast(error.message, 'danger');
  }
}

updateSessionUI();
