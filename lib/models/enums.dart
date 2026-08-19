import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Priority levels for a task.
/// Stored as the enum index in Hive/Firestore, so DO NOT reorder existing
/// values — only append new ones at the end.
enum TaskPriority {
  low,
  medium,
  high;

  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }

  Color get color {
    switch (this) {
      case TaskPriority.low:
        return AppColors.lowPriority;
      case TaskPriority.medium:
        return AppColors.mediumPriority;
      case TaskPriority.high:
        return AppColors.highPriority;
    }
  }

  Color get softColor {
    switch (this) {
      case TaskPriority.low:
        return AppColors.lowPrioritySoft;
      case TaskPriority.medium:
        return AppColors.mediumPrioritySoft;
      case TaskPriority.high:
        return AppColors.highPrioritySoft;
    }
  }

  IconData get icon {
    switch (this) {
      case TaskPriority.low:
        return Icons.flag_outlined;
      case TaskPriority.medium:
        return Icons.flag_outlined;
      case TaskPriority.high:
        return Icons.flag;
    }
  }

  static TaskPriority fromIndex(int? index) {
    if (index == null || index < 0 || index >= TaskPriority.values.length) {
      return TaskPriority.medium;
    }
    return TaskPriority.values[index];
  }

  static TaskPriority fromString(String? value) {
    return TaskPriority.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TaskPriority.medium,
    );
  }
}

/// Filter options for the task list.
enum TaskFilter {
  all,
  completed,
  pending;

  String get label {
    switch (this) {
      case TaskFilter.all:
        return 'All';
      case TaskFilter.completed:
        return 'Completed';
      case TaskFilter.pending:
        return 'Pending';
    }
  }
}

/// Sort options for the task list.
enum TaskSort {
  dueDate,
  priorityHighToLow,
  priorityLowToHigh;

  String get label {
    switch (this) {
      case TaskSort.dueDate:
        return 'Due Date';
      case TaskSort.priorityHighToLow:
        return 'Priority (High to Low)';
      case TaskSort.priorityLowToHigh:
        return 'Priority (Low to High)';
    }
  }
}

/// Local sync status of a task record, used to drive the sync indicator
/// and decide what needs to be pushed to Firestore.
enum SyncStatus {
  synced,
  pendingCreate,
  pendingUpdate,
  pendingDelete,
  error;
}
