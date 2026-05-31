import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/post.dart';

part 'home_remote_source.g.dart';

@riverpod
HomeRemoteSource homeRemoteSource(HomeRemoteSourceRef ref) =>
    HomeRemoteSource(ref.watch(dioClientProvider));

class HomeRemoteSource {
  final Dio _dio;
  const HomeRemoteSource(this._dio);

  Future<List<Post>> getFeed({int page = 1}) async {
    try {
      final res = await _dio.get(
        ApiEndpoints.feed,
        queryParameters: {
          'page': page,
          'limit': AppConstants.feedPageSize,
        },
      );
      final list = res.data['posts'] as List;
      return list.map((j) => Post.fromJson(j as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<QuickStats> getMyStats() async {
    try {
      final res = await _dio.get(ApiEndpoints.globalStats);
      return QuickStats.fromJson(res.data['stats'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Post> createPost({
    required String content,
    required PostType type,
    List<String>? imageUrls,
    String? matchId,
    String? tournamentId,
    String? achievementId,
  }) async {
    try {
      final res = await _dio.post(ApiEndpoints.createPost, data: {
        'content': content,
        'type': type.name,
        if (imageUrls != null) 'imageUrls': imageUrls,
        if (matchId != null) 'matchId': matchId,
        if (tournamentId != null) 'tournamentId': tournamentId,
        if (achievementId != null) 'achievementId': achievementId,
      });
      return Post.fromJson(res.data['post'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> likePost(String postId) async {
    try {
      await _dio.post(ApiEndpoints.likePost(postId));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> unlikePost(String postId) async {
    try {
      await _dio.delete(ApiEndpoints.unlikePost(postId));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<Comment>> getComments(String postId) async {
    try {
      final res = await _dio.get(ApiEndpoints.postComments(postId));
      final list = res.data['comments'] as List;
      return list.map((j) => Comment.fromJson(j as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
