const router = require('express').Router();
const Tournament = require('../models/Tournament');
const { auth } = require('../middleware/auth');

router.get('/', auth, async (req, res, next) => {
  try {
    const tournaments = await Tournament.find().sort({ createdAt: -1 }).lean();
    res.json({ tournaments });
  } catch (err) { next(err); }
});

router.post('/', auth, async (req, res, next) => {
  try {
    const tournament = await Tournament.create({ ...req.body, createdBy: req.userId });
    res.status(201).json({ tournament });
  } catch (err) { next(err); }
});

router.get('/:id', auth, async (req, res, next) => {
  try {
    const tournament = await Tournament.findById(req.params.id).lean();
    if (!tournament) return res.status(404).json({ message: 'Not found' });
    res.json({ tournament });
  } catch (err) { next(err); }
});

router.get('/:id/points', auth, async (req, res, next) => {
  try {
    const tournament = await Tournament.findById(req.params.id).select('pointsTable').lean();
    if (!tournament) return res.status(404).json({ message: 'Not found' });
    res.json({ points: tournament.pointsTable ?? [] });
  } catch (err) { next(err); }
});

module.exports = router;
