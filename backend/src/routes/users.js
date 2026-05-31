const router = require('express').Router();
const ctrl = require('../controllers/userController');
const { auth } = require('../middleware/auth');

router.get('/me', auth, ctrl.getMe);
router.patch('/me', auth, ctrl.updateMe);
router.get('/:userId', auth, ctrl.getUserById);
router.post('/:userId/follow', auth, ctrl.followUser);
router.delete('/:userId/unfollow', auth, ctrl.unfollowUser);

module.exports = router;
