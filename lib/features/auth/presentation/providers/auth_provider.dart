import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/user.dart';
import '../../data/repositories/auth_repository_impl.dart';

part 'auth_provider.g.dart';

/// Global auth state — drives GoRouter redirect + UI gating
@riverpod
class AuthStateNotifier extends _$AuthStateNotifier {
  @override
  Future<AuthState> build() async {
    final repo = ref.watch(authRepositoryProvider);
    final isLoggedIn = await repo.isLoggedIn();
    if (!isLoggedIn) return AuthState.unauthenticated();

    try {
      final user = await repo.getMe();
      return AuthState.authenticated(user);
    } catch (_) {
      // Token is stale — fall back to cached user while offline
      final cached = await repo.getCachedUser();
      if (cached != null) return AuthState.authenticated(cached);
      return AuthState.unauthenticated();
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.login(email, password);
      return AuthState.authenticated(user);
    });
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
    String? phone,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.register(
        username: username,
        email: email,
        password: password,
        phone: phone,
      );
      return AuthState.authenticated(user);
    });
  }

  Future<void> logout() async {
    final repo = ref.read(authRepositoryProvider);
    await repo.logout();
    state = AsyncData(AuthState.unauthenticated());
  }

  Future<void> forgotPassword(String email) async {
    final repo = ref.read(authRepositoryProvider);
    await repo.forgotPassword(email);
  }

  void updateUser(User user) {
    state = AsyncData(AuthState.authenticated(user));
  }
}

// Convenience selector — avoids null checks throughout the UI
@riverpod
User? currentUser(CurrentUserRef ref) {
  return ref.watch(authStateNotifierProvider).valueOrNull?.user;
}
