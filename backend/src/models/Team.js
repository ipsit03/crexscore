const mongoose = require('mongoose');

const teamSchema = new mongoose.Schema(
  {
    name: { type: String, required: true, trim: true },
    logoUrl: { type: String },
    captainId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    players: [{
      userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
      name: { type: String },
      role: { type: String },
      battingOrder: { type: Number },
      jerseyNumber: { type: Number },
    }],
    homeGround: { type: String },
    wins: { type: Number, default: 0 },
    losses: { type: Number, default: 0 },
    draws: { type: Number, default: 0 },
    createdBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  },
  { timestamps: true, toJSON: { virtuals: true } }
);

teamSchema.virtual('playersCount').get(function () {
  return this.players?.length ?? 0;
});

teamSchema.index({ name: 1 });
teamSchema.index({ createdBy: 1 });

module.exports = mongoose.model('Team', teamSchema);
