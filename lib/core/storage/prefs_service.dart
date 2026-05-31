import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

part 'prefs_service.g.dart';

@riverpod
PrefsService prefsService(PrefsServiceRef ref) => PrefsService._();

/// Thin wrapper around SharedPreferences for auth tokens + user prefs
class PrefsService {
  PrefsService._();

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  // ── Token ─────────────────────────────────────────────────────────────────
  Future<void> saveToken(String token) async {
    final p = await _prefs;
    await p.setString(AppConstants.tokenKey, token);
  }

  Future<String?> getToken() async {
    final p = await _prefs;
    return p.getString(AppConstants.tokenKey);
  }

  Future<void> saveRefreshToken(String token) async {
    final p = await _prefs;
    await p.setString(AppConstants.refreshTokenKey, token);
  }

  Future<String?> getRefreshToken() async {
    final p = await _prefs;
    return p.getString(AppConstants.refreshTokenKey);
  }

  Future<void> clearToken() async {
    final p = await _prefs;
    await p.remove(AppConstants.tokenKey);
    await p.remove(AppConstants.refreshTokenKey);
  }

  // ── User Cache ────────────────────────────────────────────────────────────
  Future<void> saveUserJson(String json) async {
    final p = await _prefs;
    await p.setString(AppConstants.userKey, json);
  }

  Future<String?> getUserJson() async {
    final p = await _prefs;
    return p.getString(AppConstants.userKey);
  }

  Future<void> clearUser() async {
    final p = await _prefs;
    await p.remove(AppConstants.userKey);
  }

  // ── Full logout ────────────────────────────────────────────────────────────
  Future<void> clearAll() async {
    final p = await _prefs;
    await p.clear();
  }

  // ── Preferences ───────────────────────────────────────────────────────────
  Future<bool> isDarkMode() async {
    final p = await _prefs;
    return p.getBool('dark_mode') ?? true;
  }

  Future<void> setDarkMode(bool value) async {
    final p = await _prefs;
    await p.setBool('dark_mode', value);
  }

  Future<bool> hasSeenOnboarding() async {
    final p = await _prefs;
    return p.getBool('onboarding_seen') ?? false;
  }

  Future<void> setOnboardingSeen() async {
    final p = await _prefs;
    await p.setBool('onboarding_seen', true);
  }
}
