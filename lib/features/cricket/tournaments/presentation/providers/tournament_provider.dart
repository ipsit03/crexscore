import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/network/api_endpoints.dart';
import '../../domain/entities/tournament.dart';

part 'tournament_provider.g.dart';

@riverpod
Future<List<Tournament>> tournaments(TournamentsRef ref) async {
  final dio = ref.watch(dioClientProvider);
  try {
    final res = await dio.get(ApiEndpoints.tournaments);
    final list = res.data['tournaments'] as List;
    return list.map((j) => Tournament.fromJson(j as Map<String, dynamic>)).toList();
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  }
}

@riverpod
Future<Tournament> tournamentById(TournamentByIdRef ref, String id) async {
  final dio = ref.watch(dioClientProvider);
  try {
    final res = await dio.get(ApiEndpoints.tournamentById(id));
    return Tournament.fromJson(res.data['tournament'] as Map<String, dynamic>);
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  }
}

@riverpod
Future<List<PointsTableEntry>> tournamentPoints(
    TournamentPointsRef ref, String id) async {
  final dio = ref.watch(dioClientProvider);
  try {
    final res = await dio.get(ApiEndpoints.tournamentPoints(id));
    final list = res.data['points'] as List;
    return list
        .map((j) => PointsTableEntry.fromJson(j as Map<String, dynamic>))
        .toList();
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  }
}
