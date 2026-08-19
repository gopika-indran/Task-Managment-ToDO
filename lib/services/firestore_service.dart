import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

/// Thin wrapper around the Cloud Firestore `tasks` collection.
///
/// Every method can throw — callers (SyncService / TaskProvider) are
/// responsible for catching and turning failures into graceful UI states
/// rather than crashing, since network/Firestore errors are expected
/// whenever the device is offline or Firestore rules reject a write.
class FirestoreService {
  final CollectionReference<Map<String, dynamic>> _tasksRef =
      FirebaseFirestore.instance.collection('tasks');

  /// One-off fetch of all tasks, used for the initial pull/merge on startup.
  Future<List<Task>> fetchAllTasks() async {
    final snapshot = await _tasksRef.get();
    return snapshot.docs
        .map((doc) => Task.fromFirestoreJson(doc.data(), doc.id))
        .toList();
  }

  /// Live stream of the collection, used to keep local storage in sync with
  /// changes made from other devices while this device is online.
  Stream<List<Task>> watchTasks() {
    return _tasksRef.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Task.fromFirestoreJson(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> upsertTask(Task task) async {
    await _tasksRef.doc(task.id).set(task.toFirestoreJson());
  }

  Future<void> deleteTask(String id) async {
    await _tasksRef.doc(id).delete();
  }
}
