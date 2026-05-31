import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/user.dart';

part 'auth_remote_source.g.dart';

@riverpod
AuthRemoteSource authRemoteSource(AuthRemoteSourceRef ref) =>
    AuthRemoteSource(ref.watch(dioClientProvider));

class AuthRemoteSource {
  final Dio _dio;
  const AuthRemoteSource(this._dio);

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final res = await _dio.post(ApiEndpoints.login, data: {
        'email': email,
        'password': password,
      });
      return res.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String? phone,
  }) async {
    try {
      final res = await _dio.post(ApiEndpoints.register, data: {
        'username': username,
        'email': email,
        'password': password,
        if (phone != null) 'phone': phone,
      });
      return res.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> forgotPassword(String email) async {
    try {
      await _dio.post(ApiEndpoints.forgotPassword, data: {'email': email});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      await _dio.post(ApiEndpoints.resetPassword, data: {
        'token': token,
        'password': newPassword,
      });
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<User> getMe() async {
    try {
      final res = await _dio.get(ApiEndpoints.me);
      return User.fromJson(res.data['user'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post(ApiEndpoints.logout);
    } on DioException catch (_) {
      // Best-effort — always clear local state regardless
    }
  }
}
