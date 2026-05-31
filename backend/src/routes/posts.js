const router = require('express').Router();
const ctrl = require('../controllers/postController');
const { auth } = require('../middleware/auth');

router.get('/feed', auth, ctrl.getFeed);
router.post('/', auth, ctrl.createPost);
router.post('/:postId/like', auth, ctrl.likePost);
router.delete('/:postId/unlike', auth, ctrl.unlikePost);
router.get('/:postId/comments', auth, ctrl.getComments);
router.post('/:postId/comments', auth, ctrl.addComment);

module.exports = router;
