import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
class User with _$User {
  const factory User({
    required String id,
    required String username,
    required String email,
    String? phone,
    String? profilePicture,
    String? bio,
    @Default('Batsman') String role,
    String? teamId,
    String? teamName,
    @Default(0) int followersCount,
    @Default(0) int followingCount,
    @Default(false) bool isFollowing,
    @Default(false) bool isVerified,
    @Default([]) List<String> achievements,
    DateTime? createdAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

@freezed
class AuthTokens with _$AuthTokens {
  const factory AuthTokens({
    required String accessToken,
    required String refreshToken,
  }) = _AuthTokens;

  factory AuthTokens.fromJson(Map<String, dynamic> json) =>
      _$AuthTokensFromJson(json);
}

@freezed
class AuthState with _$AuthState {
  const factory AuthState({
    required bool isAuthenticated,
    User? user,
    @Default(false) bool isLoading,
    String? error,
  }) = _AuthState;

  factory AuthState.initial() => const AuthState(isAuthenticated: false);
  factory AuthState.loading() =>
      const AuthState(isAuthenticated: false, isLoading: true);
  factory AuthState.authenticated(User user) =>
      AuthState(isAuthenticated: true, user: user);
  factory AuthState.unauthenticated([String? error]) =>
      AuthState(isAuthenticated: false, error: error);
}
