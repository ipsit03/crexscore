const router = require('express').Router();
const ctrl = require('../controllers/statsController');
const { auth } = require('../middleware/auth');

router.get('/leaderboard', auth, ctrl.getLeaderboard);
router.get('/player/:userId', auth, ctrl.getPlayerStats);
router.get('/player/:userId/career', auth, ctrl.getPlayerStats);

module.exports = router;
