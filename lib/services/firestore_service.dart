import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

class FirestoreService {
  final CollectionReference<Map<String, dynamic>> _tasksRef =
      FirebaseFirestore.instance.collection('tasks');

  Future<List<Task>> fetchAllTasks() async {
    final snapshot = await _tasksRef.get();
    return snapshot.docs
        .map((doc) => Task.fromFirestoreJson(doc.data(), doc.id))
        .toList();
  }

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
