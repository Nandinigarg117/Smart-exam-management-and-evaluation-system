const router = require('express').Router();
const controller = require('../controllers/examController');
const { authenticate, authorize } = require('../middleware/auth');

router.get('/', authenticate, controller.list);
router.get('/:examId', authenticate, controller.detail);
router.post('/:examId/start', authenticate, authorize('student'), controller.start);
router.post('/attempts/:attemptId/responses', authenticate, authorize('student'), controller.saveResponse);
router.post('/attempts/:attemptId/submit', authenticate, authorize('student'), controller.submit);
router.post('/attempts/:attemptId/suspicious', authenticate, authorize('student'), controller.suspicious);

module.exports = router;
