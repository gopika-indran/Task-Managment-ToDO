import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';
import '../models/enums.dart';

/// Wraps all local persistence (Hive) so the rest of the app never touches
/// Hive APIs directly. This is the app's single source of truth for what's
/// shown on screen — the UI always reads from here, and Firestore only
/// updates the UI indirectly by writing back into this store.
class LocalStorageService {
  static const String _boxName = 'tasks_box';
  static const String _settingsBoxName = 'settings_box';
  late Box<Task> _box;
  late Box _settingsBox;
  bool _initialized = false;

  static Future<void> registerAdapters() async {
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TaskAdapter());
    }
  }

  Future<void> init() async {
    await Hive.initFlutter();
    await registerAdapters();
    _box = await Hive.openBox<Task>(_boxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);
    _initialized = true;
  }

  bool get hasSeenOnboarding =>
      _initialized ? (_settingsBox.get('hasSeenOnboarding', defaultValue: false) as bool) : false;

  Future<void> setHasSeenOnboarding(bool value) async {
    if (!_initialized) return;
    await _settingsBox.put('hasSeenOnboarding', value);
  }

  List<Task> getAllTasks() => _box.values.toList();

  Future<void> upsertTask(Task task) async {
    await _box.put(task.id, task);
  }

  Future<void> deleteTaskLocally(String id) async {
    await _box.delete(id);
  }

  Task? getTask(String id) => _box.get(id);

  /// Tasks that still need to be pushed to Firestore (created/edited/deleted
  /// while offline, or that failed to sync last time).
  List<Task> getUnsyncedTasks() {
    return _box.values
        .where((t) =>
            t.syncStatus == SyncStatus.pendingCreate ||
            t.syncStatus == SyncStatus.pendingUpdate ||
            t.syncStatus == SyncStatus.pendingDelete ||
            t.syncStatus == SyncStatus.error)
        .toList();
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}
