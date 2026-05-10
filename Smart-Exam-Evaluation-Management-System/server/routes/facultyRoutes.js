const router = require('express').Router();
const controller = require('../controllers/facultyController');
const { authenticate, authorize } = require('../middleware/auth');

router.use(authenticate, authorize('faculty'));
router.post('/exams', controller.createExam);
router.post('/exams/:examId/questions', controller.addQuestion);
router.get('/attempts', controller.attempts);
router.get('/exams/:examId/rankings', controller.rankings);

module.exports = router;
