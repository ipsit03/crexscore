const Match = require('../models/Match');
const Team = require('../models/Team');

exports.getMatches = async (req, res, next) => {
  try {
    const { status, page = 1, limit = 20 } = req.query;
    const filter = {};
    if (status) filter.status = status;

    const matches = await Match.find(filter)
      .sort({ createdAt: -1 })
      .skip((page - 1) * limit)
      .limit(Number(limit))
      .lean();

    res.json({ matches });
  } catch (err) {
    next(err);
  }
};

exports.createMatch = async (req, res, next) => {
  try {
    const { team1Id, team2Id, type, overs, venue, tournamentId, scheduledAt } = req.body;

    const [team1, team2] = await Promise.all([
      Team.findById(team1Id),
      Team.findById(team2Id),
    ]);
    if (!team1 || !team2) {
      return res.status(404).json({ message: 'One or both teams not found' });
    }

    const match = await Match.create({
      team1Id,
      team1Name: team1.name,
      team1Logo: team1.logoUrl,
      team2Id,
      team2Name: team2.name,
      team2Logo: team2.logoUrl,
      type,
      overs,
      venue,
      tournamentId,
      scheduledAt,
      createdBy: req.userId,
    });

    res.status(201).json({ match });
  } catch (err) {
    next(err);
  }
};

exports.getMatchById = async (req, res, next) => {
  try {
    const match = await Match.findById(req.params.matchId).lean();
    if (!match) return res.status(404).json({ message: 'Match not found' });
    res.json({ match });
  } catch (err) {
    next(err);
  }
};

exports.recordBall = async (req, res, next) => {
  try {
    const { matchId } = req.params;
    const ball = req.body;

    const match = await Match.findById(matchId);
    if (!match) return res.status(404).json({ message: 'Match not found' });
    if (match.status !== 'live') {
      return res.status(400).json({ message: 'Match is not live' });
    }

    const innings = match.battingTeamId?.toString() === match.team1Id?.toString()
      ? match.firstInnings
      : match.secondInnings;

    if (!innings) return res.status(400).json({ message: 'No active innings' });

    const isLegal = !ball.isWide && !ball.isNoBall;
    const totalRuns = ball.runs + (ball.isWide ? 1 : 0) + (ball.isNoBall ? 1 : 0);

    innings.balls.push(ball);
    innings.runs += totalRuns;
    if (ball.isWicket) innings.wickets += 1;
    if (isLegal) innings.ballsBowled += 1;
    if (ball.isWide) innings.wides += 1;
    if (ball.isNoBall) innings.noBalls += 1;
    if (ball.isBye) innings.byes += ball.runs;
    if (ball.isLegBye) innings.legByes += ball.runs;
    innings.extras = innings.wides + innings.noBalls + innings.byes + innings.legByes;

    await match.save();

    // Emit via Socket.IO
    req.io?.to(matchId).emit('ball_recorded', { matchId, innings, ball });

    res.json({ match });
  } catch (err) {
    next(err);
  }
};

exports.startMatch = async (req, res, next) => {
  try {
    const { matchId } = req.params;
    const { tossWinnerId, tossDecision, battingTeamId } = req.body;

    const match = await Match.findById(matchId);
    if (!match) return res.status(404).json({ message: 'Match not found' });
    if (match.createdBy.toString() !== req.userId.toString()) {
      return res.status(403).json({ message: 'Not authorized' });
    }

    match.status = 'live';
    match.tossWinnerId = tossWinnerId;
    match.tossDecision = tossDecision;
    match.battingTeamId = battingTeamId;
    match.startedAt = new Date();

    const bowlingTeamId = battingTeamId.toString() === match.team1Id.toString()
      ? match.team2Id
      : match.team1Id;

    match.firstInnings = {
      battingTeamId,
      bowlingTeamId,
      status: 'inProgress',
    };

    await match.save();
    req.io?.to(matchId).emit('match_started', { matchId });

    res.json({ match });
  } catch (err) {
    next(err);
  }
};

exports.endInnings = async (req, res, next) => {
  try {
    const { matchId } = req.params;
    const match = await Match.findById(matchId);
    if (!match) return res.status(404).json({ message: 'Match not found' });

    const isFirstInnings = match.battingTeamId?.toString() === match.team1Id?.toString();

    if (isFirstInnings) {
      if (match.firstInnings) match.firstInnings.status = 'completed';
      // Switch batting team
      match.battingTeamId = match.team2Id;
      match.secondInnings = {
        battingTeamId: match.team2Id,
        bowlingTeamId: match.team1Id,
        status: 'inProgress',
      };
    } else {
      if (match.secondInnings) match.secondInnings.status = 'completed';
      match.status = 'completed';
      match.completedAt = new Date();
      match.result = _calcResult(match);
    }

    await match.save();
    req.io?.to(matchId).emit('innings_ended', { matchId });
    res.json({ match });
  } catch (err) {
    next(err);
  }
};

exports.declareResult = async (req, res, next) => {
  try {
    const { matchId } = req.params;
    const { result, playerOfMatchId, playerOfMatchName } = req.body;

    const match = await Match.findById(matchId);
    if (!match) return res.status(404).json({ message: 'Match not found' });

    match.result = result;
    match.playerOfMatchId = playerOfMatchId;
    match.playerOfMatchName = playerOfMatchName;
    match.status = 'completed';
    match.completedAt = new Date();
    await match.save();

    req.io?.to(matchId).emit('match_completed', { matchId, result });
    res.json({ match });
  } catch (err) {
    next(err);
  }
};

function _calcResult(match) {
  const first = match.firstInnings;
  const second = match.secondInnings;
  if (!first || !second) return 'Match result unavailable';

  if (second.runs > first.runs) {
    const wicketsLeft = 10 - second.wickets;
    return `${match.team2Name} won by ${wicketsLeft} wicket${wicketsLeft !== 1 ? 's' : ''}`;
  } else if (first.runs > second.runs) {
    return `${match.team1Name} won by ${first.runs - second.runs} runs`;
  }
  return 'Match tied';
}
