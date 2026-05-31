const User = require('../models/User');
const Notification = require('../models/Notification');

exports.getMe = async (req, res, next) => {
  try {
    const user = await User.findById(req.userId);
    if (!user) return res.status(404).json({ message: 'User not found' });
    res.json({ user: user.toSafeObject(req.userId) });
  } catch (err) {
    next(err);
  }
};

exports.updateMe = async (req, res, next) => {
  try {
    const allowed = ['username', 'phone', 'bio', 'role'];
    const updates = {};
    allowed.forEach((field) => {
      if (req.body[field] !== undefined) updates[field] = req.body[field];
    });

    const user = await User.findByIdAndUpdate(req.userId, updates, {
      new: true,
      runValidators: true,
    });
    res.json({ user: user.toSafeObject(req.userId) });
  } catch (err) {
    next(err);
  }
};

exports.getUserById = async (req, res, next) => {
  try {
    const user = await User.findById(req.params.userId);
    if (!user || !user.isActive) {
      return res.status(404).json({ message: 'User not found' });
    }
    res.json({ user: user.toSafeObject(req.userId) });
  } catch (err) {
    next(err);
  }
};

exports.followUser = async (req, res, next) => {
  try {
    const targetId = req.params.userId;
    if (targetId === req.userId.toString()) {
      return res.status(400).json({ message: 'Cannot follow yourself' });
    }

    const [me, target] = await Promise.all([
      User.findById(req.userId),
      User.findById(targetId),
    ]);
    if (!target) return res.status(404).json({ message: 'User not found' });

    const alreadyFollowing = me.following.some((id) => id.toString() === targetId);
    if (alreadyFollowing) {
      return res.status(400).json({ message: 'Already following' });
    }

    await Promise.all([
      User.findByIdAndUpdate(req.userId, { $push: { following: targetId } }),
      User.findByIdAndUpdate(targetId, { $push: { followers: req.userId } }),
    ]);

    await Notification.create({
      recipientId: targetId,
      senderId: req.userId,
      senderUsername: me.username,
      senderProfilePicture: me.profilePicture,
      type: 'follow',
      title: 'New Follower',
      body: `${me.username} started following you`,
    });

    req.io?.to(targetId).emit('notification', { type: 'follow' });
    res.json({ message: 'Followed successfully' });
  } catch (err) {
    next(err);
  }
};

exports.unfollowUser = async (req, res, next) => {
  try {
    const targetId = req.params.userId;
    await Promise.all([
      User.findByIdAndUpdate(req.userId, { $pull: { following: targetId } }),
      User.findByIdAndUpdate(targetId, { $pull: { followers: req.userId } }),
    ]);
    res.json({ message: 'Unfollowed successfully' });
  } catch (err) {
    next(err);
  }
};

exports.getNotifications = async (req, res, next) => {
  try {
    const notifications = await Notification.find({ recipientId: req.userId })
      .sort({ createdAt: -1 })
      .limit(50)
      .lean();
    res.json({ notifications });
  } catch (err) {
    next(err);
  }
};

exports.markNotificationRead = async (req, res, next) => {
  try {
    await Notification.findOneAndUpdate(
      { _id: req.params.notifId, recipientId: req.userId },
      { isRead: true }
    );
    res.json({ message: 'Marked as read' });
  } catch (err) {
    next(err);
  }
};

exports.markAllRead = async (req, res, next) => {
  try {
    await Notification.updateMany({ recipientId: req.userId }, { isRead: true });
    res.json({ message: 'All notifications marked as read' });
  } catch (err) {
    next(err);
  }
};
