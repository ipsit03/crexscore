const router = require('express').Router();
const ctrl = require('../controllers/userController');
const { auth } = require('../middleware/auth');

router.get('/', auth, ctrl.getNotifications);
router.patch('/:notifId/read', auth, ctrl.markNotificationRead);
router.patch('/read-all', auth, ctrl.markAllRead);

module.exports = router;
