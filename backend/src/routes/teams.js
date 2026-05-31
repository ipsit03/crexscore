const router = require('express').Router();
const Team = require('../models/Team');
const { auth } = require('../middleware/auth');

router.get('/', auth, async (req, res, next) => {
  try {
    const teams = await Team.find().sort({ createdAt: -1 }).lean();
    res.json({ teams });
  } catch (err) { next(err); }
});

router.post('/', auth, async (req, res, next) => {
  try {
    const team = await Team.create({ ...req.body, createdBy: req.userId });
    res.status(201).json({ team });
  } catch (err) { next(err); }
});

router.get('/:id', auth, async (req, res, next) => {
  try {
    const team = await Team.findById(req.params.id).lean();
    if (!team) return res.status(404).json({ message: 'Team not found' });
    res.json({ team });
  } catch (err) { next(err); }
});

router.post('/:id/players', auth, async (req, res, next) => {
  try {
    const team = await Team.findByIdAndUpdate(
      req.params.id,
      { $push: { players: req.body } },
      { new: true }
    );
    res.json({ team });
  } catch (err) { next(err); }
});

module.exports = router;
