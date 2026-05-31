const mongoose = require('mongoose');

const pointsEntrySchema = new mongoose.Schema({
  teamId: { type: mongoose.Schema.Types.ObjectId, ref: 'Team', required: true },
  teamName: { type: String, required: true },
  played: { type: Number, default: 0 },
  won: { type: Number, default: 0 },
  lost: { type: Number, default: 0 },
  tied: { type: Number, default: 0 },
  noResult: { type: Number, default: 0 },
  points: { type: Number, default: 0 },
  nrr: { type: Number, default: 0 },
}, { _id: false });

const tournamentSchema = new mongoose.Schema(
  {
    name: { type: String, required: true, trim: true },
    format: { type: String, default: 'League + Knockout' },
    tournamentFormat: {
      type: String,
      enum: ['leagueKnockout', 'league', 'knockout', 'roundRobin'],
      default: 'leagueKnockout',
    },
    status: {
      type: String,
      enum: ['upcoming', 'registration', 'ongoing', 'completed'],
      default: 'upcoming',
    },
    teams: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Team' }],
    matches: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Match' }],
    pointsTable: [pointsEntrySchema],
    venue: { type: String },
    logoUrl: { type: String },
    description: { type: String },
    winnerId: { type: mongoose.Schema.Types.ObjectId, ref: 'Team' },
    winnerName: { type: String },
    startDate: { type: Date },
    endDate: { type: Date },
    createdBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    isPublic: { type: Boolean, default: true },
  },
  {
    timestamps: true,
    toJSON: { virtuals: true },
  }
);

tournamentSchema.virtual('teamsCount').get(function () {
  return this.teams?.length ?? 0;
});
tournamentSchema.virtual('matchesCount').get(function () {
  return this.matches?.length ?? 0;
});

tournamentSchema.index({ status: 1 });
tournamentSchema.index({ createdBy: 1 });

module.exports = mongoose.model('Tournament', tournamentSchema);
