const router = require('express').Router();
const controller = require('../controllers/studentController');
const { authenticate, authorize } = require('../middleware/auth');

router.use(authenticate, authorize('student'));
router.get('/exams', controller.exams);
router.get('/results', controller.results);

module.exports = router;
