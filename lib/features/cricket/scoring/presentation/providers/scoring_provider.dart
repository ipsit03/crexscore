import 'dart:convert';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:uuid/uuid.dart';
import '../../../matches/domain/entities/match.dart';
import '../../../../core/storage/hive_service.dart';
import '../../../../core/constants/app_constants.dart';

part 'scoring_provider.g.dart';

/// The live scoring engine — runs entirely offline, syncs when online
@riverpod
class ScoringNotifier extends _$ScoringNotifier {
  static const _uuid = Uuid();

  @override
  CricketMatch? build() => null;

  // ── Load Match ─────────────────────────────────────────────────────────────
  void loadMatch(CricketMatch match) => state = match;

  // ── Record a Ball ──────────────────────────────────────────────────────────
  Future<void> recordBall({
    required int runs,
    bool isWide = false,
    bool isNoBall = false,
    bool isBye = false,
    bool isLegBye = false,
    bool isWicket = false,
    String? dismissalType,
    String? dismissedBatsmanId,
    String? dismissedBatsmanName,
    String? fielderName,
  }) async {
    if (state == null) return;
    final match = state!;
    final innings = _currentInnings(match);
    if (innings == null) return;

    final isFreeHit = isNoBall; // simplified — track properly in prod
    final isLegalDelivery = !isWide && !isNoBall;
    final totalRuns = runs + (isWide ? 1 : 0) + (isNoBall ? 1 : 0);

    final ball = Ball(
      id: _uuid.v4(),
      overNumber: innings.ballsBowled ~/ 6,
      ballNumber: innings.ballsBowled % 6,
      runs: runs,
      isWide: isWide,
      isNoBall: isNoBall,
      isBye: isBye,
      isLegBye: isLegBye,
      isWicket: isWicket,
      dismissalType: dismissalType,
      dismissedBatsmanId: dismissedBatsmanId,
      dismissedBatsmanName: dismissedBatsmanName,
      fielderName: fielderName,
      bowlerId: innings.currentBowlerId,
      batsmanId: innings.currentBatsmanId,
      isBoundary: runs == 4 && !isWide,
      isSix: runs == 6 && !isWide,
    );

    // Update innings
    final updatedInnings = _applyBall(innings, ball, totalRuns, isLegalDelivery);

    // Update match state
    state = _replaceInnings(match, updatedInnings);

    // Persist offline
    await _persistLocally(state!);

    // Queue for sync
    await _enqueueSyncOp(matchId: match.id, ball: ball);
  }

  // ── Undo Last Ball ─────────────────────────────────────────────────────────
  void undoLastBall() {
    if (state == null) return;
    final match = state!;
    final innings = _currentInnings(match);
    if (innings == null || innings.balls.isEmpty) return;

    final ballsCopy = [...innings.balls];
    final removedBall = ballsCopy.removeLast();

    // Rebuild innings from scratch for correctness
    final freshInnings = innings.copyWith(
      balls: [],
      runs: 0,
      wickets: 0,
      ballsBowled: 0,
      extras: 0,
      wides: 0,
      noBalls: 0,
      byes: 0,
      legByes: 0,
      batters: _resetBatters(innings.batters),
      bowlers: _resetBowlers(innings.bowlers),
    );

    // Replay all balls except the removed one
    var replayedInnings = freshInnings;
    for (final b in ballsCopy) {
      final isLegal = !b.isWide && !b.isNoBall;
      final total = b.runs + (b.isWide ? 1 : 0) + (b.isNoBall ? 1 : 0);
      replayedInnings = _applyBall(replayedInnings, b, total, isLegal);
    }

    state = _replaceInnings(match, replayedInnings);
    _persistLocally(state!);
  }

  // ── Strike Rotation ────────────────────────────────────────────────────────
  void rotateStrike() {
    if (state == null) return;
    final innings = _currentInnings(state!);
    if (innings == null) return;

    final updated = innings.copyWith(
      currentBatsmanId: innings.currentNonStrikerId,
      currentNonStrikerId: innings.currentBatsmanId,
    );
    state = _replaceInnings(state!, updated);
  }

  // ── Select Batsman ─────────────────────────────────────────────────────────
  void selectNewBatsman(String playerId, String playerName) {
    if (state == null) return;
    final innings = _currentInnings(state!);
    if (innings == null) return;

    final batters = [...innings.batters];
    if (!batters.any((b) => b.playerId == playerId)) {
      batters.add(BatterScore(playerId: playerId, playerName: playerName));
    }
    final updated = innings.copyWith(
      currentBatsmanId: playerId,
      batters: batters,
    );
    state = _replaceInnings(state!, updated);
  }

  // ── Select Bowler ──────────────────────────────────────────────────────────
  void selectBowler(String playerId, String playerName) {
    if (state == null) return;
    final innings = _currentInnings(state!);
    if (innings == null) return;

    final bowlers = [...innings.bowlers];
    if (!bowlers.any((b) => b.playerId == playerId)) {
      bowlers.add(BowlerScore(playerId: playerId, playerName: playerName));
    }
    final updatedBowlers = bowlers.map((b) => b.copyWith(
          isBowling: b.playerId == playerId,
        )).toList();

    final updated = innings.copyWith(
      currentBowlerId: playerId,
      bowlers: updatedBowlers,
    );
    state = _replaceInnings(state!, updated);
  }

  // ── Computed Properties ────────────────────────────────────────────────────
  double get currentRunRate {
    final innings = _currentInnings(state);
    if (innings == null || innings.ballsBowled == 0) return 0;
    return innings.runs / (innings.ballsBowled / 6);
  }

  double get requiredRunRate {
    if (state == null) return 0;
    final match = state!;
    final first = match.firstInnings;
    final second = match.secondInnings;
    if (first == null || second == null) return 0;

    final target = first.runs + 1;
    final runsNeeded = target - second.runs;
    final maxBalls = match.overs * 6;
    final ballsBowled = second.ballsBowled;
    final ballsLeft = maxBalls - ballsBowled;
    if (ballsLeft <= 0) return 0;
    return (runsNeeded / (ballsLeft / 6)).clamp(0, 99.9);
  }

  String get oversDisplay {
    final innings = _currentInnings(state);
    if (innings == null) return '0.0';
    final completedOvers = innings.ballsBowled ~/ 6;
    final balls = innings.ballsBowled % 6;
    return '$completedOvers.$balls';
  }

  // ── Private helpers ────────────────────────────────────────────────────────
  Innings? _currentInnings(CricketMatch? match) {
    if (match == null) return null;
    if (match.battingTeamId == match.team1Id) return match.firstInnings;
    return match.secondInnings;
  }

  Innings _applyBall(
    Innings innings,
    Ball ball,
    int totalRuns,
    bool isLegalDelivery,
  ) {
    var runs = innings.runs + totalRuns;
    var wickets = innings.wickets + (ball.isWicket ? 1 : 0);
    var ballsBowled = innings.ballsBowled + (isLegalDelivery ? 1 : 0);
    var wides = innings.wides + (ball.isWide ? 1 : 0);
    var noBalls = innings.noBalls + (ball.isNoBall ? 1 : 0);
    var byes = innings.byes + (ball.isBye ? ball.runs : 0);
    var legByes = innings.legByes + (ball.isLegBye ? ball.runs : 0);
    var extras = wides + noBalls + byes + legByes;

    // Update batter
    var batters = innings.batters.toList();
    final bIdx = batters.indexWhere((b) => b.playerId == ball.batsmanId);
    if (bIdx >= 0) {
      final batter = batters[bIdx];
      final batterRuns = ball.isBye || ball.isLegBye ? 0 : ball.runs;
      batters[bIdx] = batter.copyWith(
        runs: batter.runs + batterRuns,
        balls: batter.balls + (isLegalDelivery ? 1 : 0),
        fours: batter.fours + (ball.isBoundary ? 1 : 0),
        sixes: batter.sixes + (ball.isSix ? 1 : 0),
        isOut: ball.isWicket && ball.dismissedBatsmanId == ball.batsmanId,
      );
    }

    // Strike rotation on odd runs
    var strikerId = innings.currentBatsmanId;
    var nonStrikerId = innings.currentNonStrikerId;
    if (!ball.isWide && totalRuns.isOdd) {
      final temp = strikerId;
      strikerId = nonStrikerId;
      nonStrikerId = temp;
    }

    // Update bowler
    var bowlers = innings.bowlers.toList();
    final bowIdx = bowlers.indexWhere((b) => b.playerId == ball.bowlerId);
    if (bowIdx >= 0) {
      final bowler = bowlers[bowIdx];
      bowlers[bowIdx] = bowler.copyWith(
        balls: bowler.balls + (isLegalDelivery ? 1 : 0),
        overs: (bowler.balls + (isLegalDelivery ? 1 : 0)) ~/ 6,
        runs: bowler.runs + totalRuns,
        wickets: bowler.wickets + (ball.isWicket ? 1 : 0),
        wides: bowler.wides + (ball.isWide ? 1 : 0),
        noBalls: bowler.noBalls + (ball.isNoBall ? 1 : 0),
      );
    }

    // Fall of wicket
    var fow = innings.fallOfWickets.toList();
    if (ball.isWicket) {
      fow.add(FallOfWicket(
        wicketNumber: wickets,
        runs: runs,
        batsman: ball.dismissedBatsmanName ?? '',
        over: '${ballsBowled ~/ 6}.${ballsBowled % 6}',
      ));
    }

    return innings.copyWith(
      runs: runs,
      wickets: wickets,
      ballsBowled: ballsBowled,
      extras: extras,
      wides: wides,
      noBalls: noBalls,
      byes: byes,
      legByes: legByes,
      currentBatsmanId: strikerId,
      currentNonStrikerId: nonStrikerId,
      batters: batters,
      bowlers: bowlers,
      balls: [...innings.balls, ball],
      fallOfWickets: fow,
    );
  }

  CricketMatch _replaceInnings(CricketMatch match, Innings updated) {
    if (match.battingTeamId == match.team1Id) {
      return match.copyWith(firstInnings: updated);
    }
    return match.copyWith(secondInnings: updated);
  }

  Future<void> _persistLocally(CricketMatch match) async {
    final hive = ref.read(hiveServiceProvider);
    await hive.put(AppConstants.matchBox, match.id, jsonEncode(match.toJson()));
  }

  Future<void> _enqueueSyncOp({
    required String matchId,
    required Ball ball,
  }) async {
    final hive = ref.read(hiveServiceProvider);
    final op = jsonEncode({
      'type': 'record_ball',
      'matchId': matchId,
      'ball': ball.toJson(),
      'timestamp': DateTime.now().toIso8601String(),
    });
    await hive.enqueuePendingSync(op);

    // Attempt immediate sync if online
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity != ConnectivityResult.none) {
      await _syncPending();
    }
  }

  Future<void> _syncPending() async {
    // TODO: wire up to match remote source for server sync
    // Reads from pendingSyncBox and POSTs each operation
  }

  List<BatterScore> _resetBatters(List<BatterScore> batters) =>
      batters.map((b) => b.copyWith(runs: 0, balls: 0, fours: 0, sixes: 0)).toList();

  List<BowlerScore> _resetBowlers(List<BowlerScore> bowlers) =>
      bowlers.map((b) => b.copyWith(overs: 0, balls: 0, runs: 0, wickets: 0)).toList();
}

// Convenience computed providers
@riverpod
String currentOverDisplay(CurrentOverDisplayRef ref) {
  return ref.watch(scoringNotifierProvider.notifier).oversDisplay;
}

@riverpod
double crr(CrrRef ref) {
  return ref.watch(scoringNotifierProvider.notifier).currentRunRate;
}

@riverpod
double rrr(RrrRef ref) {
  return ref.watch(scoringNotifierProvider.notifier).requiredRunRate;
}
