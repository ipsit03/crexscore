import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../../../core/network/api_endpoints.dart';
import '../../domain/entities/match.dart';

part 'matches_provider.g.dart';

@riverpod
Future<List<CricketMatch>> matches(MatchesRef ref) async {
  final dio = ref.watch(dioClientProvider);
  try {
    final res = await dio.get(ApiEndpoints.matches);
    final list = res.data['matches'] as List;
    return list.map((j) => CricketMatch.fromJson(j as Map<String, dynamic>)).toList();
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  }
}

@riverpod
Future<CricketMatch> matchById(MatchByIdRef ref, String id) async {
  final dio = ref.watch(dioClientProvider);
  try {
    final res = await dio.get(ApiEndpoints.matchById(id));
    return CricketMatch.fromJson(res.data['match'] as Map<String, dynamic>);
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  }
}
