const router = require('express').Router();
const controller = require('../controllers/resultController');
const { authenticate } = require('../middleware/auth');

router.get('/attempts/:attemptId', authenticate, controller.byAttempt);

module.exports = router;
