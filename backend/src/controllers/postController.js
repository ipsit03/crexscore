const Post = require('../models/Post');
const User = require('../models/User');
const Notification = require('../models/Notification');

exports.getFeed = async (req, res, next) => {
  try {
    const { page = 1, limit = 10 } = req.query;
    const user = await User.findById(req.userId);

    // Feed = own posts + following posts
    const feedAuthors = [req.userId, ...(user.following ?? [])];

    const posts = await Post.find({ authorId: { $in: feedAuthors }, isPublic: true })
      .sort({ createdAt: -1 })
      .skip((page - 1) * limit)
      .limit(Number(limit))
      .lean();

    const enriched = posts.map((p) => ({
      ...p,
      isLiked: p.likes?.some((id) => id.toString() === req.userId.toString()) ?? false,
      likesCount: p.likes?.length ?? 0,
      commentsCount: p.comments?.length ?? 0,
    }));

    res.json({ posts: enriched });
  } catch (err) {
    next(err);
  }
};

exports.createPost = async (req, res, next) => {
  try {
    const { content, type, imageUrls, matchId, tournamentId, achievementId } = req.body;
    const user = req.user;

    const post = await Post.create({
      authorId: req.userId,
      authorUsername: user.username,
      authorProfilePicture: user.profilePicture,
      content,
      type,
      imageUrls,
      matchId,
      tournamentId,
      achievementId,
    });

    res.status(201).json({ post });
  } catch (err) {
    next(err);
  }
};

exports.likePost = async (req, res, next) => {
  try {
    const { postId } = req.params;
    const post = await Post.findById(postId);
    if (!post) return res.status(404).json({ message: 'Post not found' });

    const alreadyLiked = post.likes.some((id) => id.toString() === req.userId.toString());
    if (alreadyLiked) {
      return res.status(400).json({ message: 'Already liked' });
    }

    post.likes.push(req.userId);
    await post.save();

    // Notify author (not self)
    if (post.authorId.toString() !== req.userId.toString()) {
      await Notification.create({
        recipientId: post.authorId,
        senderId: req.userId,
        senderUsername: req.user.username,
        senderProfilePicture: req.user.profilePicture,
        type: 'like',
        title: 'New Like',
        body: `${req.user.username} liked your post`,
        data: { postId },
      });
      req.io?.to(post.authorId.toString()).emit('notification', { type: 'like' });
    }

    res.json({ message: 'Liked', likesCount: post.likes.length });
  } catch (err) {
    next(err);
  }
};

exports.unlikePost = async (req, res, next) => {
  try {
    const { postId } = req.params;
    await Post.findByIdAndUpdate(postId, { $pull: { likes: req.userId } });
    res.json({ message: 'Unliked' });
  } catch (err) {
    next(err);
  }
};

exports.getComments = async (req, res, next) => {
  try {
    const post = await Post.findById(req.params.postId).select('comments').lean();
    if (!post) return res.status(404).json({ message: 'Post not found' });
    res.json({ comments: post.comments ?? [] });
  } catch (err) {
    next(err);
  }
};

exports.addComment = async (req, res, next) => {
  try {
    const { postId } = req.params;
    const { content } = req.body;
    const user = req.user;

    const post = await Post.findById(postId);
    if (!post) return res.status(404).json({ message: 'Post not found' });

    const comment = {
      authorId: req.userId,
      authorUsername: user.username,
      authorProfilePicture: user.profilePicture,
      content,
    };
    post.comments.push(comment);
    await post.save();

    const saved = post.comments[post.comments.length - 1];

    if (post.authorId.toString() !== req.userId.toString()) {
      await Notification.create({
        recipientId: post.authorId,
        senderId: req.userId,
        senderUsername: user.username,
        type: 'comment',
        title: 'New Comment',
        body: `${user.username} commented: "${content.slice(0, 50)}"`,
        data: { postId },
      });
      req.io?.to(post.authorId.toString()).emit('notification', { type: 'comment' });
    }

    res.status(201).json({ comment: saved });
  } catch (err) {
    next(err);
  }
};
