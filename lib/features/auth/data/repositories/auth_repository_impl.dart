import 'dart:convert';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../sources/auth_remote_source.dart';
import '../../../../core/storage/prefs_service.dart';

part 'auth_repository_impl.g.dart';

@riverpod
AuthRepository authRepository(AuthRepositoryRef ref) => AuthRepositoryImpl(
      ref.watch(authRemoteSourceProvider),
      ref.watch(prefsServiceProvider),
    );

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteSource _remote;
  final PrefsService _prefs;

  const AuthRepositoryImpl(this._remote, this._prefs);

  @override
  Future<User> login(String email, String password) async {
    final data = await _remote.login(email, password);
    final tokens = AuthTokens.fromJson(data['tokens'] as Map<String, dynamic>);
    final user = User.fromJson(data['user'] as Map<String, dynamic>);

    await _prefs.saveToken(tokens.accessToken);
    await _prefs.saveRefreshToken(tokens.refreshToken);
    await _prefs.saveUserJson(jsonEncode(user.toJson()));
    return user;
  }

  @override
  Future<User> register({
    required String username,
    required String email,
    required String password,
    String? phone,
  }) async {
    final data = await _remote.register(
      username: username,
      email: email,
      password: password,
      phone: phone,
    );
    final tokens = AuthTokens.fromJson(data['tokens'] as Map<String, dynamic>);
    final user = User.fromJson(data['user'] as Map<String, dynamic>);

    await _prefs.saveToken(tokens.accessToken);
    await _prefs.saveRefreshToken(tokens.refreshToken);
    await _prefs.saveUserJson(jsonEncode(user.toJson()));
    return user;
  }

  @override
  Future<void> forgotPassword(String email) => _remote.forgotPassword(email);

  @override
  Future<void> logout() async {
    await _remote.logout();
    await _prefs.clearToken();
    await _prefs.clearUser();
  }

  @override
  Future<User?> getCachedUser() async {
    final json = await _prefs.getUserJson();
    if (json == null) return null;
    try {
      return User.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = await _prefs.getToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<User> getMe() => _remote.getMe();
}
