import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../constants/app_constants.dart';

part 'hive_service.g.dart';

@riverpod
HiveService hiveService(HiveServiceRef ref) => HiveService._();

/// Manages all Hive boxes for offline-first data storage
class HiveService {
  HiveService._();

  static Future<void> initialize() async {
    await Hive.initFlutter();
    // Open all boxes at startup
    await Future.wait([
      Hive.openBox<String>(AppConstants.matchBox),
      Hive.openBox<String>(AppConstants.teamBox),
      Hive.openBox<String>(AppConstants.tournamentBox),
      Hive.openBox<String>(AppConstants.postBox),
      Hive.openBox<String>(AppConstants.pendingSyncBox),
      Hive.openBox<String>(AppConstants.cachedScorecardBox),
    ]);
  }

  // ── Generic helpers ────────────────────────────────────────────────────────
  Box<String> box(String name) => Hive.box<String>(name);

  Future<void> put(String boxName, String key, String json) =>
      box(boxName).put(key, json);

  String? get(String boxName, String key) => box(boxName).get(key);

  List<String> getAll(String boxName) => box(boxName).values.toList();

  Future<void> delete(String boxName, String key) =>
      box(boxName).delete(key);

  Future<void> clear(String boxName) => box(boxName).clear();

  // ── Pending sync queue ─────────────────────────────────────────────────────
  /// Enqueue an offline operation for later sync
  Future<void> enqueuePendingSync(String operationJson) async {
    final b = box(AppConstants.pendingSyncBox);
    final key = DateTime.now().microsecondsSinceEpoch.toString();
    await b.put(key, operationJson);
  }

  /// Returns all pending operations in insertion order
  List<String> getPendingSync() =>
      box(AppConstants.pendingSyncBox).values.toList();

  /// Remove a successfully synced operation
  Future<void> removePendingSync(String key) =>
      box(AppConstants.pendingSyncBox).delete(key);

  Map<String, String> getPendingSyncWithKeys() {
    final b = box(AppConstants.pendingSyncBox);
    return {for (final k in b.keys.cast<String>()) k: b.get(k)!};
  }
}
