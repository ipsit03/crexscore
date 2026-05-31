const Match = require('../models/Match');
const User = require('../models/User');

exports.getPlayerStats = async (req, res, next) => {
  try {
    const userId = req.params.userId;

    const matches = await Match.find({
      status: 'completed',
      $or: [
        { 'firstInnings.batters.playerId': userId },
        { 'firstInnings.bowlers.playerId': userId },
        { 'secondInnings.batters.playerId': userId },
        { 'secondInnings.bowlers.playerId': userId },
      ],
    }).lean();

    const stats = _computeStats(userId, matches);
    res.json({ stats: { userId, ...stats } });
  } catch (err) {
    next(err);
  }
};

exports.getLeaderboard = async (req, res, next) => {
  try {
    const { type = 'batting', limit = 20 } = req.query;

    const matches = await Match.find({ status: 'completed' }).lean();
    const userMap = new Map();

    for (const match of matches) {
      for (const innings of [match.firstInnings, match.secondInnings]) {
        if (!innings) continue;

        if (type === 'batting') {
          for (const b of innings.batters ?? []) {
            const id = b.playerId?.toString();
            if (!id) continue;
            if (!userMap.has(id)) userMap.set(id, { runs: 0, innings: 0 });
            const entry = userMap.get(id);
            entry.runs += b.runs;
            entry.innings += 1;
          }
        } else {
          for (const b of innings.bowlers ?? []) {
            const id = b.playerId?.toString();
            if (!id) continue;
            if (!userMap.has(id)) userMap.set(id, { wickets: 0 });
            const entry = userMap.get(id);
            entry.wickets += b.wickets;
          }
        }
      }
    }

    const entries = [...userMap.entries()]
      .map(([userId, data]) => ({
        userId,
        value: type === 'batting'
          ? (data.innings > 0 ? data.runs / data.innings : 0)
          : data.wickets,
      }))
      .sort((a, b) => b.value - a.value)
      .slice(0, Number(limit));

    const userIds = entries.map((e) => e.userId);
    const users = await User.find({ _id: { $in: userIds } })
      .select('username profilePicture')
      .lean();
    const userInfo = Object.fromEntries(users.map((u) => [u._id.toString(), u]));

    const leaderboard = entries.map((e, i) => ({
      userId: e.userId,
      username: userInfo[e.userId]?.username ?? 'Unknown',
      profilePicture: userInfo[e.userId]?.profilePicture ?? null,
      value: Number(e.value.toFixed(2)),
      rank: i + 1,
      change: 0,
    }));

    res.json({ leaderboard });
  } catch (err) {
    next(err);
  }
};

function _computeStats(userId, matches) {
  let matchesPlayed = 0, innings = 0, totalRuns = 0, highestScore = 0;
  let notOuts = 0, ducks = 0, centuries = 0, halfCenturies = 0, fours = 0, sixes = 0;
  let wickets = 0, totalBallsBowled = 0, totalRunsConceded = 0, fiveWickets = 0, maidens = 0;
  let catches = 0, runOuts = 0;

  for (const match of matches) {
    let playedInMatch = false;

    for (const inn of [match.firstInnings, match.secondInnings]) {
      if (!inn) continue;

      // Batting
      const batter = inn.batters?.find((b) => b.playerId?.toString() === userId);
      if (batter) {
        playedInMatch = true;
        innings++;
        totalRuns += batter.runs;
        fours += batter.fours;
        sixes += batter.sixes;
        if (batter.runs > highestScore) highestScore = batter.runs;
        if (batter.runs >= 100) centuries++;
        else if (batter.runs >= 50) halfCenturies++;
        if (!batter.isOut) notOuts++;
        if (batter.runs === 0 && batter.isOut) ducks++;
      }

      // Bowling
      const bowler = inn.bowlers?.find((b) => b.playerId?.toString() === userId);
      if (bowler) {
        playedInMatch = true;
        wickets += bowler.wickets;
        totalBallsBowled += bowler.balls + bowler.overs * 6;
        totalRunsConceded += bowler.runs;
        maidens += bowler.maidens;
        if (bowler.wickets >= 5) fiveWickets++;
      }

      // Fielding — count dismissals where fielderName matches
      const dismissals = inn.balls?.filter(
        (b) => b.isWicket && b.dismissalType === 'Caught' &&
               b.dismissedBatsmanId?.toString() !== userId &&
               b.bowlerId?.toString() !== userId
      ) ?? [];
      catches += dismissals.length;
    }

    if (playedInMatch) matchesPlayed++;
  }

  const dismissals = innings - notOuts;
  const battingAverage = dismissals > 0 ? totalRuns / dismissals : totalRuns;
  const totalBallsFaced = matches.reduce((sum, m) => {
    for (const inn of [m.firstInnings, m.secondInnings]) {
      const b = inn?.batters?.find((b) => b.playerId?.toString() === userId);
      if (b) sum += b.balls;
    }
    return sum;
  }, 0);
  const strikeRate = totalBallsFaced > 0 ? (totalRuns / totalBallsFaced) * 100 : 0;
  const economy = totalBallsBowled > 0 ? (totalRunsConceded / (totalBallsBowled / 6)) : 0;
  const bowlingAverage = wickets > 0 ? totalRunsConceded / wickets : 0;
  const bowlingStrikeRate = wickets > 0 ? totalBallsBowled / wickets : 0;

  return {
    matchesPlayed,
    innings,
    totalRuns,
    highestScore,
    battingAverage: Number(battingAverage.toFixed(2)),
    strikeRate: Number(strikeRate.toFixed(2)),
    centuries,
    halfCenturies,
    fours,
    sixes,
    ducks,
    notOuts,
    wickets,
    overs: Math.floor(totalBallsBowled / 6),
    economy: Number(economy.toFixed(2)),
    bowlingAverage: Number(bowlingAverage.toFixed(2)),
    bowlingStrikeRate: Number(bowlingStrikeRate.toFixed(2)),
    fiveWicketHauls: fiveWickets,
    maidens,
    catches,
    runOuts,
  };
}
