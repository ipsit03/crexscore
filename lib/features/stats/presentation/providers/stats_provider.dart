import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/player_stats.dart';

part 'stats_provider.g.dart';

@riverpod
Future<PlayerStats> myStats(MyStatsRef ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) throw Exception('Not authenticated');
  final dio = ref.watch(dioClientProvider);
  try {
    final res = await dio.get(ApiEndpoints.playerStats(user.id));
    return PlayerStats.fromJson(res.data['stats'] as Map<String, dynamic>);
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  }
}

@riverpod
Future<List<LeaderboardEntry>> battingLeaderboard(
    BattingLeaderboardRef ref) async {
  final dio = ref.watch(dioClientProvider);
  try {
    final res = await dio.get(
      ApiEndpoints.leaderboard,
      queryParameters: {'type': 'batting', 'limit': 20},
    );
    final list = res.data['leaderboard'] as List;
    return list
        .map((j) => LeaderboardEntry.fromJson(j as Map<String, dynamic>))
        .toList();
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  }
}

@riverpod
Future<List<LeaderboardEntry>> bowlingLeaderboard(
    BowlingLeaderboardRef ref) async {
  final dio = ref.watch(dioClientProvider);
  try {
    final res = await dio.get(
      ApiEndpoints.leaderboard,
      queryParameters: {'type': 'bowling', 'limit': 20},
    );
    final list = res.data['leaderboard'] as List;
    return list
        .map((j) => LeaderboardEntry.fromJson(j as Map<String, dynamic>))
        .toList();
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  }
}
