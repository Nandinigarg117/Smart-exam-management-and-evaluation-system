const router = require('express').Router();
const controller = require('../controllers/adminController');
const { authenticate, authorize } = require('../middleware/auth');

router.use(authenticate, authorize('admin'));
router.get('/summary', controller.summary);
router.get('/students', controller.listStudents);
router.get('/faculty', controller.listFaculty);
router.get('/logs', controller.logs);
router.get('/reports', controller.reports);

module.exports = router;
