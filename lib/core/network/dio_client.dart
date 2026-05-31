import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../constants/app_constants.dart';
import '../storage/prefs_service.dart';

part 'dio_client.g.dart';

@riverpod
Dio dioClient(DioClientRef ref) {
  final prefs = ref.watch(prefsServiceProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: AppConstants.connectTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // Auth interceptor — injects JWT on every request
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await prefs.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        // 401 → clear token, let redirect happen via authStateProvider
        if (error.response?.statusCode == 401) {
          await prefs.clearToken();
        }
        handler.next(error);
      },
    ),
  );

  // Retry interceptor for network failures (1 retry)
  dio.interceptors.add(
    InterceptorsWrapper(
      onError: (error, handler) async {
        final shouldRetry = error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout ||
            error.type == DioExceptionType.connectionError;

        if (shouldRetry && error.requestOptions.extra['retried'] != true) {
          error.requestOptions.extra['retried'] = true;
          try {
            final response = await dio.fetch(error.requestOptions);
            return handler.resolve(response);
          } catch (_) {
            // fall through to original error
          }
        }
        handler.next(error);
      },
    ),
  );

  return dio;
}

/// Centralised API error parsing
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  const ApiException({required this.message, this.statusCode, this.data});

  factory ApiException.fromDio(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    final message = (data is Map && data['message'] != null)
        ? data['message'].toString()
        : _messageForType(e.type);
    return ApiException(message: message, statusCode: statusCode, data: data);
  }

  static String _messageForType(DioExceptionType type) => switch (type) {
        DioExceptionType.connectionTimeout => 'Connection timed out. Check your internet.',
        DioExceptionType.receiveTimeout => 'Server is taking too long to respond.',
        DioExceptionType.connectionError => 'No internet connection.',
        DioExceptionType.cancel => 'Request cancelled.',
        _ => 'Something went wrong. Please try again.',
      };

  @override
  String toString() => message;
}
