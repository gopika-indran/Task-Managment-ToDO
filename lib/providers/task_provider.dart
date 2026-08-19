import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/enums.dart';
import '../models/task.dart';
import '../services/connectivity_service.dart';
import '../services/firestore_service.dart';
import '../services/local_storage_service.dart';
import '../services/sync_service.dart';

enum ScreenState { loading, loaded, empty, error }

/// Single source of truth for the UI. Owns all business logic — filtering,
/// sorting, searching, CRUD, and sync orchestration — so screens only ever
/// read state and call methods here, never touch Hive/Firestore directly.
class TaskProvider extends ChangeNotifier {
  final LocalStorageService _localStorage;
  final FirestoreService _firestoreService;
  final ConnectivityService _connectivityService;
  late final SyncService _syncService;
  final _uuid = const Uuid();

  List<Task> _tasks = [];
  ScreenState _screenState = ScreenState.loading;
  String? _errorMessage;
  String _searchQuery = '';
  TaskFilter _filter = TaskFilter.all;
  TaskSort _sort = TaskSort.dueDate;
  bool _isOnline = true;
  bool _isSyncing = false;
  String? _syncBanner;

  TaskProvider({
    required LocalStorageService localStorage,
    required FirestoreService firestoreService,
    required ConnectivityService connectivityService,
  })  : _localStorage = localStorage,
        _firestoreService = firestoreService,
        _connectivityService = connectivityService {
    _syncService = SyncService(
      localStorage: _localStorage,
      firestoreService: _firestoreService,
      connectivityService: _connectivityService,
    );
  }

  // ---- Getters consumed by the UI ----
  ScreenState get screenState => _screenState;
  String? get errorMessage => _errorMessage;
  TaskFilter get filter => _filter;
  TaskSort get sort => _sort;
  String get searchQuery => _searchQuery;
  bool get isOnline => _isOnline;
  bool get isSyncing => _isSyncing;
  String? get syncBanner => _syncBanner;

  List<Task> get tasks => _applyFilterSortSearch(_tasks);

  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get pendingCount => _tasks.where((t) => !t.isCompleted).length;

  int get totalCount => _tasks.length;
  int get syncedCount => _tasks.where((t) => t.syncStatus == SyncStatus.synced).length;

  bool get hasSeenOnboarding => _localStorage.hasSeenOnboarding;
  Future<void> completeOnboarding() => _localStorage.setHasSeenOnboarding(true);

  Future<void> init() async {
    _screenState = ScreenState.loading;
    notifyListeners();
    try {
      await _localStorage.init();
      await _connectivityService.init();
      _isOnline = _connectivityService.isOnline;

      _connectivityService.onStatusChange.listen((online) {
        _isOnline = online;
        notifyListeners();
      });
      _syncService.isSyncingStream.listen((syncing) {
        _isSyncing = syncing;
        notifyListeners();
      });
      _syncService.syncErrorStream.listen((message) {
        _syncBanner = message;
        notifyListeners();
      });

      _refreshFromLocal();
      await _syncService.start(onLocalChange: _refreshFromLocal);
    } catch (e) {
      _screenState = ScreenState.error;
      _errorMessage = 'Failed to load tasks: ${e.toString()}';
    }
    notifyListeners();
  }

  void _refreshFromLocal() {
    _tasks = _localStorage.getAllTasks()
      ..sort((a, b) => b.createdDate.compareTo(a.createdDate));
    _screenState = _tasks.isEmpty ? ScreenState.empty : ScreenState.loaded;
    notifyListeners();
  }

  // ---- CRUD ----

  Future<void> createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime dueDate,
    DateTime? reminderTime,
    bool isCompleted = false,
  }) async {
    final now = DateTime.now();
    final task = Task(
      id: _uuid.v4(),
      title: title.trim(),
      description: description.trim(),
      priority: priority,
      dueDate: dueDate,
      isCompleted: isCompleted,
      createdDate: now,
      updatedAt: now,
      syncStatus: SyncStatus.pendingCreate,
      reminderTime: reminderTime,
    );
    await _localStorage.upsertTask(task);
    _refreshFromLocal();
    unawaited(_syncService.pushPendingChanges(onLocalChange: _refreshFromLocal));
  }

  Future<void> updateTask(
    String id, {
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime dueDate,
    DateTime? reminderTime,
    bool clearReminder = false,
    bool? isCompleted,
  }) async {
    final existing = _localStorage.getTask(id);
    if (existing == null) return;
    final updated = existing.copyWith(
      title: title.trim(),
      description: description.trim(),
      priority: priority,
      dueDate: dueDate,
      isCompleted: isCompleted,
      updatedAt: DateTime.now(),
      syncStatus: existing.syncStatus == SyncStatus.pendingCreate
          ? SyncStatus.pendingCreate
          : SyncStatus.pendingUpdate,
      reminderTime: reminderTime,
      clearReminder: clearReminder,
    );
    await _localStorage.upsertTask(updated);
    _refreshFromLocal();
    unawaited(_syncService.pushPendingChanges(onLocalChange: _refreshFromLocal));
  }

  Future<void> toggleCompleted(String id) async {
    final existing = _localStorage.getTask(id);
    if (existing == null) return;
    final updated = existing.copyWith(
      isCompleted: !existing.isCompleted,
      updatedAt: DateTime.now(),
      syncStatus: existing.syncStatus == SyncStatus.pendingCreate
          ? SyncStatus.pendingCreate
          : SyncStatus.pendingUpdate,
    );
    await _localStorage.upsertTask(updated);
    _refreshFromLocal();
    unawaited(_syncService.pushPendingChanges(onLocalChange: _refreshFromLocal));
  }

  Future<void> deleteTask(String id) async {
    final existing = _localStorage.getTask(id);
    if (existing == null) return;
    if (existing.syncStatus == SyncStatus.pendingCreate) {
      // Never made it to Firestore — safe to just drop it locally.
      await _localStorage.deleteTaskLocally(id);
    } else {
      final tombstone = existing.copyWith(syncStatus: SyncStatus.pendingDelete);
      await _localStorage.upsertTask(tombstone);
    }
    _refreshFromLocal();
    unawaited(_syncService.pushPendingChanges(onLocalChange: _refreshFromLocal));
  }

  Task? getTaskById(String id) => _localStorage.getTask(id);

  // ---- Search / filter / sort (all local, no Firestore calls) ----

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(TaskFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  void setSort(TaskSort sort) {
    _sort = sort;
    notifyListeners();
  }

  List<Task> _applyFilterSortSearch(List<Task> source) {
    Iterable<Task> result = source.where((t) => t.syncStatus != SyncStatus.pendingDelete);

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      result = result.where((t) => t.title.toLowerCase().contains(q));
    }

    switch (_filter) {
      case TaskFilter.completed:
        result = result.where((t) => t.isCompleted);
        break;
      case TaskFilter.pending:
        result = result.where((t) => !t.isCompleted);
        break;
      case TaskFilter.all:
        break;
    }

    final list = result.toList();
    switch (_sort) {
      case TaskSort.dueDate:
        list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
        break;
      case TaskSort.priorityHighToLow:
        list.sort((a, b) => b.priority.index.compareTo(a.priority.index));
        break;
      case TaskSort.priorityLowToHigh:
        list.sort((a, b) => a.priority.index.compareTo(b.priority.index));
        break;
    }
    return list;
  }

  /// Non-mutating preview used by the search screen while the user is
  /// still typing / picking filters, before they hit "Apply".
  List<Task> searchPreview(String query, TaskFilter filter) {
    Iterable<Task> result = _tasks.where((t) => t.syncStatus != SyncStatus.pendingDelete);

    if (query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      result = result.where((t) => t.title.toLowerCase().contains(q));
    }

    switch (filter) {
      case TaskFilter.completed:
        result = result.where((t) => t.isCompleted);
        break;
      case TaskFilter.pending:
        result = result.where((t) => !t.isCompleted);
        break;
      case TaskFilter.all:
        break;
    }

    final list = result.toList()..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  Future<void> retrySync() => _syncService.syncNow(onLocalChange: _refreshFromLocal);

  void dismissSyncBanner() {
    _syncBanner = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _syncService.dispose();
    _connectivityService.dispose();
    super.dispose();
  }
}

void unawaited(Future<void> future) {}
