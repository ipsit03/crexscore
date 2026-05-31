const mongoose = require('mongoose');

const ballSchema = new mongoose.Schema({
  overNumber: { type: Number, required: true },
  ballNumber: { type: Number, required: true },
  runs: { type: Number, default: 0 },
  isWide: { type: Boolean, default: false },
  isNoBall: { type: Boolean, default: false },
  isBye: { type: Boolean, default: false },
  isLegBye: { type: Boolean, default: false },
  isWicket: { type: Boolean, default: false },
  dismissalType: { type: String },
  dismissedBatsmanId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
  dismissedBatsmanName: { type: String },
  fielderName: { type: String },
  bowlerId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
  batsmanId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
  isBoundary: { type: Boolean, default: false },
  isSix: { type: Boolean, default: false },
}, { _id: false });

const batterScoreSchema = new mongoose.Schema({
  playerId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  playerName: { type: String, required: true },
  runs: { type: Number, default: 0 },
  balls: { type: Number, default: 0 },
  fours: { type: Number, default: 0 },
  sixes: { type: Number, default: 0 },
  isOut: { type: Boolean, default: false },
  dismissalType: { type: String },
  bowlerName: { type: String },
  fielderName: { type: String },
}, { _id: false });

const bowlerScoreSchema = new mongoose.Schema({
  playerId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  playerName: { type: String, required: true },
  overs: { type: Number, default: 0 },
  balls: { type: Number, default: 0 },
  maidens: { type: Number, default: 0 },
  runs: { type: Number, default: 0 },
  wickets: { type: Number, default: 0 },
  wides: { type: Number, default: 0 },
  noBalls: { type: Number, default: 0 },
}, { _id: false });

const inningsSchema = new mongoose.Schema({
  battingTeamId: { type: mongoose.Schema.Types.ObjectId, ref: 'Team', required: true },
  bowlingTeamId: { type: mongoose.Schema.Types.ObjectId, ref: 'Team', required: true },
  runs: { type: Number, default: 0 },
  wickets: { type: Number, default: 0 },
  ballsBowled: { type: Number, default: 0 },
  extras: { type: Number, default: 0 },
  wides: { type: Number, default: 0 },
  noBalls: { type: Number, default: 0 },
  byes: { type: Number, default: 0 },
  legByes: { type: Number, default: 0 },
  status: { type: String, enum: ['notStarted', 'inProgress', 'completed'], default: 'notStarted' },
  currentBatsmanId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
  currentNonStrikerId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
  currentBowlerId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
  batters: [batterScoreSchema],
  bowlers: [bowlerScoreSchema],
  balls: [ballSchema],
  fallOfWickets: [{
    wicketNumber: Number,
    runs: Number,
    batsman: String,
    over: String,
    _id: false,
  }],
});

const matchSchema = new mongoose.Schema(
  {
    team1Id: { type: mongoose.Schema.Types.ObjectId, ref: 'Team', required: true },
    team1Name: { type: String, required: true },
    team2Id: { type: mongoose.Schema.Types.ObjectId, ref: 'Team', required: true },
    team2Name: { type: String, required: true },
    team1Logo: { type: String },
    team2Logo: { type: String },
    type: { type: String, enum: ['t10', 't20', 'odi', 'custom'], default: 't20' },
    overs: { type: Number, default: 20 },
    status: { type: String, enum: ['upcoming', 'live', 'completed', 'abandoned'], default: 'upcoming' },
    tossWinnerId: { type: mongoose.Schema.Types.ObjectId, ref: 'Team' },
    tossDecision: { type: String, enum: ['bat', 'field'] },
    firstInnings: { type: inningsSchema },
    secondInnings: { type: inningsSchema },
    battingTeamId: { type: mongoose.Schema.Types.ObjectId, ref: 'Team' },
    result: { type: String },
    playerOfMatchId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
    playerOfMatchName: { type: String },
    tournamentId: { type: mongoose.Schema.Types.ObjectId, ref: 'Tournament' },
    venue: { type: String },
    scheduledAt: { type: Date },
    startedAt: { type: Date },
    completedAt: { type: Date },
    createdBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  },
  { timestamps: true }
);

matchSchema.index({ status: 1, createdAt: -1 });
matchSchema.index({ createdBy: 1 });
matchSchema.index({ tournamentId: 1 });
matchSchema.index({ 'firstInnings.battingTeamId': 1 });

module.exports = mongoose.model('Match', matchSchema);
