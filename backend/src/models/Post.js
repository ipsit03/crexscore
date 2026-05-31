const mongoose = require('mongoose');

const commentSchema = new mongoose.Schema(
  {
    authorId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    authorUsername: { type: String, required: true },
    authorProfilePicture: { type: String },
    content: { type: String, required: true, maxlength: 500 },
  },
  { timestamps: true }
);

const postSchema = new mongoose.Schema(
  {
    authorId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    authorUsername: { type: String, required: true },
    authorProfilePicture: { type: String },
    content: { type: String, required: true, maxlength: 1000 },
    type: {
      type: String,
      enum: ['achievement', 'matchResult', 'photo', 'tournamentWin', 'update'],
      default: 'update',
    },
    imageUrls: [{ type: String }],
    matchId: { type: mongoose.Schema.Types.ObjectId, ref: 'Match' },
    tournamentId: { type: mongoose.Schema.Types.ObjectId, ref: 'Tournament' },
    achievementId: { type: String },
    likes: [{ type: mongoose.Schema.Types.ObjectId, ref: 'User' }],
    comments: [commentSchema],
    isPublic: { type: Boolean, default: true },
  },
  {
    timestamps: true,
    toJSON: { virtuals: true },
  }
);

postSchema.virtual('likesCount').get(function () {
  return this.likes?.length ?? 0;
});
postSchema.virtual('commentsCount').get(function () {
  return this.comments?.length ?? 0;
});

postSchema.index({ authorId: 1, createdAt: -1 });
postSchema.index({ createdAt: -1 });

module.exports = mongoose.model('Post', postSchema);
