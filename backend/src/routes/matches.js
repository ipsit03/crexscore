const router = require('express').Router();
const ctrl = require('../controllers/matchController');
const { auth } = require('../middleware/auth');

router.get('/', auth, ctrl.getMatches);
router.post('/', auth, ctrl.createMatch);
router.get('/:matchId', auth, ctrl.getMatchById);
router.post('/:matchId/start', auth, ctrl.startMatch);
router.post('/:matchId/ball', auth, ctrl.recordBall);
router.post('/:matchId/innings/end', auth, ctrl.endInnings);
router.post('/:matchId/result', auth, ctrl.declareResult);

module.exports = router;
