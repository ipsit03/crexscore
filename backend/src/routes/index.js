const express = require('express');
const router = express.Router();

router.use('/auth', require('./auth'));
router.use('/users', require('./users'));
router.use('/matches', require('./matches'));
router.use('/tournaments', require('./tournaments'));
router.use('/teams', require('./teams'));
router.use('/posts', require('./posts'));
router.use('/stats', require('./stats'));
router.use('/notifications', require('./notifications'));

module.exports = router;
