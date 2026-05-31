import '../entities/user.dart';

abstract interface class AuthRepository {
  Future<User> login(String email, String password);
  Future<User> register({
    required String username,
    required String email,
    required String password,
    String? phone,
  });
  Future<void> forgotPassword(String email);
  Future<void> logout();
  Future<User?> getCachedUser();
  Future<bool> isLoggedIn();
  Future<User> getMe();
}
