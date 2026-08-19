import 'package:hive/hive.dart';
import 'enums.dart';

/// Core Task model shared by Firestore, Hive, and the UI layer.
///
/// [id] is a client-generated UUID so it can be created offline and later
/// pushed to Firestore using the same document id (no server round-trip
/// needed before the task can be shown/edited locally).
///
/// [syncStatus] and [updatedAt] are local-only bookkeeping fields used by
/// [SyncService] to decide what to push and to resolve conflicts with a
/// simple last-write-wins strategy. They are intentionally excluded from
/// [toFirestoreJson] since Firestore doesn't need to know about them.
class Task {
  final String id;
  String title;
  String description;
  TaskPriority priority;
  DateTime dueDate;
  bool isCompleted;
  final DateTime createdDate;
  DateTime updatedAt;
  SyncStatus syncStatus;
  DateTime? reminderTime;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.priority = TaskPriority.medium,
    required this.dueDate,
    this.isCompleted = false,
    required this.createdDate,
    DateTime? updatedAt,
    this.syncStatus = SyncStatus.pendingCreate,
    this.reminderTime,
  }) : updatedAt = updatedAt ?? DateTime.now();

  Task copyWith({
    String? title,
    String? description,
    TaskPriority? priority,
    DateTime? dueDate,
    bool? isCompleted,
    DateTime? updatedAt,
    SyncStatus? syncStatus,
    DateTime? reminderTime,
    bool clearReminder = false,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      createdDate: createdDate,
      updatedAt: updatedAt ?? DateTime.now(),
      syncStatus: syncStatus ?? this.syncStatus,
      reminderTime: clearReminder ? null : (reminderTime ?? this.reminderTime),
    );
  }

  /// Used when writing to Firestore. Local-only fields are omitted.
  Map<String, dynamic> toFirestoreJson() {
    return {
      'title': title,
      'description': description,
      'priority': priority.name,
      'dueDate': dueDate.toIso8601String(),
      'isCompleted': isCompleted,
      'createdDate': createdDate.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      if (reminderTime != null) 'reminderTime': reminderTime!.toIso8601String(),
    };
  }

  /// Builds a Task from a Firestore document snapshot's data + id.
  factory Task.fromFirestoreJson(Map<String, dynamic> json, String id) {
    return Task(
      id: id,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      priority: TaskPriority.fromString(json['priority'] as String?),
      dueDate: DateTime.tryParse(json['dueDate'] as String? ?? '') ??
          DateTime.now(),
      isCompleted: json['isCompleted'] as bool? ?? false,
      createdDate: DateTime.tryParse(json['createdDate'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      syncStatus: SyncStatus.synced,
      reminderTime: json['reminderTime'] != null
          ? DateTime.tryParse(json['reminderTime'] as String)
          : null,
    );
  }

  /// Generic JSON round-trip (used for debugging / potential export).
  Map<String, dynamic> toJson() => {
        'id': id,
        ...toFirestoreJson(),
        'syncStatus': syncStatus.name,
      };

  factory Task.fromJson(Map<String, dynamic> json) {
    final task = Task.fromFirestoreJson(json, json['id'] as String);
    task.syncStatus = SyncStatus.values.firstWhere(
      (e) => e.name == json['syncStatus'],
      orElse: () => SyncStatus.synced,
    );
    return task;
  }
}

/// Hand-written Hive adapter (avoids needing build_runner/code generation).
/// typeId 0 is reserved for [Task] — keep it stable across app versions.
class TaskAdapter extends TypeAdapter<Task> {
  @override
  final int typeId = 0;

  @override
  Task read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Task(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      priority: TaskPriority.fromIndex(fields[3] as int?),
      dueDate: DateTime.parse(fields[4] as String),
      isCompleted: fields[5] as bool,
      createdDate: DateTime.parse(fields[6] as String),
      updatedAt: DateTime.parse(fields[7] as String),
      syncStatus: SyncStatus.values[fields[8] as int? ?? 0],
      reminderTime: fields[9] != null ? DateTime.tryParse(fields[9] as String) : null,
    );
  }

  @override
  void write(BinaryWriter writer, Task obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.priority.index)
      ..writeByte(4)
      ..write(obj.dueDate.toIso8601String())
      ..writeByte(5)
      ..write(obj.isCompleted)
      ..writeByte(6)
      ..write(obj.createdDate.toIso8601String())
      ..writeByte(7)
      ..write(obj.updatedAt.toIso8601String())
      ..writeByte(8)
      ..write(obj.syncStatus.index)
      ..writeByte(9)
      ..write(obj.reminderTime?.toIso8601String());
  }
}
