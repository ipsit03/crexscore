import 'package:freezed_annotation/freezed_annotation.dart';

part 'tournament.freezed.dart';
part 'tournament.g.dart';

enum TournamentStatus { upcoming, registration, ongoing, completed }
enum TournamentFormat { leagueKnockout, league, knockout, roundRobin }

@freezed
class Tournament with _$Tournament {
  const factory Tournament({
    required String id,
    required String name,
    @Default('League') String format,
    @Default(TournamentStatus.upcoming) TournamentStatus status,
    @Default(TournamentFormat.leagueKnockout) TournamentFormat tournamentFormat,
    @Default(0) int teamsCount,
    @Default(0) int matchesCount,
    String? venue,
    String? logoUrl,
    String? description,
    String? winnerId,
    String? winnerName,
    DateTime? startDate,
    DateTime? endDate,
    String? createdBy,
  }) = _Tournament;

  factory Tournament.fromJson(Map<String, dynamic> json) =>
      _$TournamentFromJson(json);
}

@freezed
class PointsTableEntry with _$PointsTableEntry {
  const factory PointsTableEntry({
    required String teamId,
    required String teamName,
    @Default(0) int played,
    @Default(0) int won,
    @Default(0) int lost,
    @Default(0) int tied,
    @Default(0) int noResult,
    @Default(0) int points,
    @Default(0.0) double nrr,
  }) = _PointsTableEntry;

  factory PointsTableEntry.fromJson(Map<String, dynamic> json) =>
      _$PointsTableEntryFromJson(json);
}
