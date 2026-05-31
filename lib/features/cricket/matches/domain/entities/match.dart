import 'package:freezed_annotation/freezed_annotation.dart';

part 'match.freezed.dart';
part 'match.g.dart';

enum MatchStatus { upcoming, live, completed, abandoned }
enum MatchType { t10, t20, odi, custom }
enum InningsStatus { notStarted, inProgress, completed }
enum TossDecision { bat, field }

@freezed
class CricketMatch with _$CricketMatch {
  const factory CricketMatch({
    required String id,
    required String team1Id,
    required String team1Name,
    required String team2Id,
    required String team2Name,
    String? team1Logo,
    String? team2Logo,
    @Default(MatchType.t20) MatchType type,
    @Default(20) int overs,
    @Default(MatchStatus.upcoming) MatchStatus status,
    String? tossWinnerId,
    TossDecision? tossDecision,
    Innings? firstInnings,
    Innings? secondInnings,
    String? currentInningsId,
    String? battingTeamId,
    String? result,
    String? playerOfMatchId,
    String? playerOfMatchName,
    String? tournamentId,
    String? venue,
    DateTime? scheduledAt,
    DateTime? startedAt,
    DateTime? completedAt,
    String? createdBy,
  }) = _CricketMatch;

  factory CricketMatch.fromJson(Map<String, dynamic> json) =>
      _$CricketMatchFromJson(json);
}

@freezed
class Innings with _$Innings {
  const factory Innings({
    required String id,
    required String battingTeamId,
    required String bowlingTeamId,
    @Default(0) int runs,
    @Default(0) int wickets,
    @Default(0) int ballsBowled,
    @Default(0) int extras,
    @Default(0) int wides,
    @Default(0) int noBalls,
    @Default(0) int byes,
    @Default(0) int legByes,
    @Default(InningsStatus.notStarted) InningsStatus status,
    String? currentBatsmanId,
    String? currentNonStrikerId,
    String? currentBowlerId,
    @Default([]) List<BatterScore> batters,
    @Default([]) List<BowlerScore> bowlers,
    @Default([]) List<Ball> balls,
    @Default([]) List<Partnership> partnerships,
    @Default([]) List<FallOfWicket> fallOfWickets,
  }) = _Innings;

  factory Innings.fromJson(Map<String, dynamic> json) =>
      _$InningsFromJson(json);
}

@freezed
class Ball with _$Ball {
  const factory Ball({
    required String id,
    required int overNumber,
    required int ballNumber,
    required int runs,
    @Default(false) bool isWide,
    @Default(false) bool isNoBall,
    @Default(false) bool isBye,
    @Default(false) bool isLegBye,
    @Default(false) bool isWicket,
    String? dismissalType,
    String? dismissedBatsmanId,
    String? dismissedBatsmanName,
    String? fielderName,
    String? bowlerId,
    String? batsmanId,
    @Default(false) bool isBoundary,
    @Default(false) bool isSix,
  }) = _Ball;

  factory Ball.fromJson(Map<String, dynamic> json) => _$BallFromJson(json);
}

@freezed
class BatterScore with _$BatterScore {
  const factory BatterScore({
    required String playerId,
    required String playerName,
    @Default(0) int runs,
    @Default(0) int balls,
    @Default(0) int fours,
    @Default(0) int sixes,
    @Default(false) bool isOut,
    String? dismissalType,
    String? bowlerName,
    String? fielderName,
    @Default(false) bool isOnStrike,
  }) = _BatterScore;

  factory BatterScore.fromJson(Map<String, dynamic> json) =>
      _$BatterScoreFromJson(json);
}

@freezed
class BowlerScore with _$BowlerScore {
  const factory BowlerScore({
    required String playerId,
    required String playerName,
    @Default(0) int overs,
    @Default(0) int balls,
    @Default(0) int maidens,
    @Default(0) int runs,
    @Default(0) int wickets,
    @Default(0) int wides,
    @Default(0) int noBalls,
    @Default(false) bool isBowling,
  }) = _BowlerScore;

  factory BowlerScore.fromJson(Map<String, dynamic> json) =>
      _$BowlerScoreFromJson(json);
}

@freezed
class Partnership with _$Partnership {
  const factory Partnership({
    required String batter1Id,
    required String batter1Name,
    required String batter2Id,
    required String batter2Name,
    @Default(0) int runs,
    @Default(0) int balls,
    @Default(0) int wicketNumber,
  }) = _Partnership;

  factory Partnership.fromJson(Map<String, dynamic> json) =>
      _$PartnershipFromJson(json);
}

@freezed
class FallOfWicket with _$FallOfWicket {
  const factory FallOfWicket({
    required int wicketNumber,
    required int runs,
    required String batsman,
    required String over,
  }) = _FallOfWicket;

  factory FallOfWicket.fromJson(Map<String, dynamic> json) =>
      _$FallOfWicketFromJson(json);
}
