const router = require('express').Router();
const controller = require('../controllers/logController');
const { authenticate } = require('../middleware/auth');

router.post('/', authenticate, controller.create);

module.exports = router;
