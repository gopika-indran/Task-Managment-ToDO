import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/models/enums.dart';
import 'package:task_manager/models/task.dart';

void main() {
  group('Task model', () {
    test('toFirestoreJson/fromFirestoreJson round-trip preserves fields', () {
      final task = Task(
        id: 'abc123',
        title: 'Write tests',
        description: 'Cover the model layer',
        priority: TaskPriority.high,
        dueDate: DateTime(2026, 9, 1),
        createdDate: DateTime(2026, 8, 19),
        updatedAt: DateTime(2026, 8, 19),
        syncStatus: SyncStatus.synced,
      );

      final json = task.toFirestoreJson();
      final restored = Task.fromFirestoreJson(json, task.id);

      expect(restored.id, task.id);
      expect(restored.title, task.title);
      expect(restored.description, task.description);
      expect(restored.priority, task.priority);
      expect(restored.isCompleted, task.isCompleted);
      expect(restored.dueDate, task.dueDate);
    });

    test('copyWith only overrides provided fields', () {
      final original = Task(
        id: '1',
        title: 'Original',
        dueDate: DateTime(2026, 1, 1),
        createdDate: DateTime(2026, 1, 1),
      );
      final updated = original.copyWith(title: 'Updated');

      expect(updated.title, 'Updated');
      expect(updated.description, original.description);
      expect(updated.priority, original.priority);
      expect(updated.id, original.id);
    });

    test('TaskPriority.fromString falls back to medium for unknown values', () {
      expect(TaskPriority.fromString('bogus'), TaskPriority.medium);
      expect(TaskPriority.fromString('high'), TaskPriority.high);
    });
  });
}
