import 'package:freezed_annotation/freezed_annotation.dart';

part 'player_stats.freezed.dart';
part 'player_stats.g.dart';

@freezed
class PlayerStats with _$PlayerStats {
  const factory PlayerStats({
    required String userId,
    // Batting
    @Default(0) int matchesPlayed,
    @Default(0) int innings,
    @Default(0) int totalRuns,
    @Default(0) int highestScore,
    @Default(0.0) double battingAverage,
    @Default(0.0) double strikeRate,
    @Default(0) int centuries,
    @Default(0) int halfCenturies,
    @Default(0) int fours,
    @Default(0) int sixes,
    @Default(0) int ducks,
    @Default(0) int notOuts,
    // Bowling
    @Default(0) int wickets,
    @Default(0) int overs,
    @Default(0.0) double economy,
    @Default(0.0) double bowlingAverage,
    @Default(0.0) double bowlingStrikeRate,
    @Default('0/0') String bestBowling,
    @Default(0) int fiveWicketHauls,
    @Default(0) int maidens,
    // Fielding
    @Default(0) int catches,
    @Default(0) int runOuts,
    @Default(0) int stumpings,
    // Team
    @Default(0) int wins,
    @Default(0) int losses,
    @Default(0) int draws,
    @Default(0) int playerOfMatchAwards,
  }) = _PlayerStats;

  factory PlayerStats.fromJson(Map<String, dynamic> json) =>
      _$PlayerStatsFromJson(json);
}

@freezed
class LeaderboardEntry with _$LeaderboardEntry {
  const factory LeaderboardEntry({
    required String userId,
    required String username,
    String? profilePicture,
    required double value,
    required int rank,
    @Default(0) int change,
  }) = _LeaderboardEntry;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      _$LeaderboardEntryFromJson(json);
}
