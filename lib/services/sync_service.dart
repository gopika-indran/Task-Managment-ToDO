import 'dart:async';
import '../models/enums.dart';
import '../models/task.dart';
import 'connectivity_service.dart';
import 'firestore_service.dart';
import 'local_storage_service.dart';

/// Coordinates offline-first sync between [LocalStorageService] (source of
/// truth for the UI) and [FirestoreService] (remote source of truth).
///
/// Strategy:
/// - Every local write is applied to Hive immediately and marked
///   pending* so the UI updates instantly and works offline.
/// - When online, [pushPendingChanges] flushes any pending local writes to
///   Firestore.
/// - A live Firestore listener ([_remoteSubscription]) merges incoming
///   remote changes into Hive using last-write-wins on `updatedAt`, so a
///   remote edit never clobbers a newer, still-unsynced local edit.
class SyncService {
  final LocalStorageService localStorage;
  final FirestoreService firestoreService;
  final ConnectivityService connectivityService;

  StreamSubscription<List<Task>>? _remoteSubscription;
  StreamSubscription<bool>? _connectivitySubscription;
  final StreamController<bool> _isSyncingController =
      StreamController<bool>.broadcast();
  final StreamController<String?> _syncErrorController =
      StreamController<String?>.broadcast();

  bool _isSyncing = false;

  SyncService({
    required this.localStorage,
    required this.firestoreService,
    required this.connectivityService,
  });

  Stream<bool> get isSyncingStream => _isSyncingController.stream;
  Stream<String?> get syncErrorStream => _syncErrorController.stream;

  /// Called once at startup after local storage is ready.
  Future<void> start({required void Function() onLocalChange}) async {
    _connectivitySubscription =
        connectivityService.onStatusChange.listen((online) async {
      if (online) {
        await syncNow(onLocalChange: onLocalChange);
        _listenToRemote(onLocalChange: onLocalChange);
      } else {
        _remoteSubscription?.cancel();
        _remoteSubscription = null;
      }
    });

    if (connectivityService.isOnline) {
      await syncNow(onLocalChange: onLocalChange);
      _listenToRemote(onLocalChange: onLocalChange);
    }
  }

  void _listenToRemote({required void Function() onLocalChange}) {
    _remoteSubscription?.cancel();
    _remoteSubscription = firestoreService.watchTasks().listen(
      (remoteTasks) async {
        await _mergeRemoteIntoLocal(remoteTasks);
        onLocalChange();
      },
      onError: (_) {
        _syncErrorController.add(
          'Lost connection to Firestore. Showing your last saved tasks.',
        );
      },
    );
  }

  Future<void> _mergeRemoteIntoLocal(List<Task> remoteTasks) async {
    final remoteIds = remoteTasks.map((t) => t.id).toSet();
    for (final remote in remoteTasks) {
      final local = localStorage.getTask(remote.id);
      // Don't let a remote snapshot overwrite a local edit that hasn't
      // been pushed yet (last-write-wins on updatedAt, local pending wins
      // ties since it hasn't synced yet).
      if (local == null) {
        await localStorage.upsertTask(remote);
      } else if (local.syncStatus == SyncStatus.synced &&
          remote.updatedAt.isAfter(local.updatedAt)) {
        await localStorage.upsertTask(remote);
      }
    }
    // Remove local tasks that were deleted remotely (and have no pending
    // local edits of their own).
    for (final local in localStorage.getAllTasks()) {
      if (!remoteIds.contains(local.id) &&
          local.syncStatus == SyncStatus.synced) {
        await localStorage.deleteTaskLocally(local.id);
      }
    }
  }

  /// Pushes every locally pending change to Firestore. Safe to call
  /// repeatedly; a task is only touched again on its next local edit.
  Future<void> pushPendingChanges({void Function()? onLocalChange}) async {
    if (!connectivityService.isOnline) return;
    final pending = localStorage.getUnsyncedTasks();
    if (pending.isEmpty) return;

    _setSyncing(true);
    for (final task in pending) {
      try {
        if (task.syncStatus == SyncStatus.pendingDelete) {
          await firestoreService.deleteTask(task.id);
          await localStorage.deleteTaskLocally(task.id);
        } else {
          await firestoreService.upsertTask(task);
          task.syncStatus = SyncStatus.synced;
          await localStorage.upsertTask(task);
        }
      } catch (_) {
        task.syncStatus = SyncStatus.error;
        await localStorage.upsertTask(task);
        _syncErrorController.add(
          'Some changes could not be synced. They\'ll retry automatically.',
        );
      }
    }
    _setSyncing(false);
    onLocalChange?.call();
  }

  Future<void> syncNow({void Function()? onLocalChange}) async {
    if (!connectivityService.isOnline) return;
    _setSyncing(true);
    try {
      await pushPendingChanges(onLocalChange: onLocalChange);
      final remoteTasks = await firestoreService.fetchAllTasks();
      await _mergeRemoteIntoLocal(remoteTasks);
      onLocalChange?.call();
      _syncErrorController.add(null);
    } catch (_) {
      _syncErrorController.add(
        'Couldn\'t reach Firestore. You\'re working offline.',
      );
    } finally {
      _setSyncing(false);
    }
  }

  void _setSyncing(bool value) {
    _isSyncing = value;
    _isSyncingController.add(_isSyncing);
  }

  void dispose() {
    _remoteSubscription?.cancel();
    _connectivitySubscription?.cancel();
    _isSyncingController.close();
    _syncErrorController.close();
  }
}
