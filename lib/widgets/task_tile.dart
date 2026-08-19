import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/enums.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onToggleCompleted;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggleCompleted,
    required this.onDelete,
  });

  bool get _isOverdue =>
      !task.isCompleted && task.dueDate.isBefore(DateTime.now());

  Color get _dotColor =>
      task.isCompleted ? AppColors.textSecondary.withValues(alpha: 0.4) : task.priority.color;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: AppColors.highPriority,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        onDelete();
        return true;
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 5, right: 8),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _dotColor,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 15.5,
                          
                          decoration:
                              task.isCompleted ? TextDecoration.lineThrough : null,
                          color: task.isCompleted
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: onToggleCompleted,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: task.isCompleted ? AppColors.primary : Colors.transparent,
                          border: Border.all(
                            color: task.isCompleted ? AppColors.primary : AppColors.divider,
                            width: 2,
                          ),
                        ),
                        child: task.isCompleted
                            ? const Icon(Icons.check, size: 15, color: Colors.white)
                            : null,
                      ),
                    ),
                  ],
                ),
                if (task.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Text(
                      task.description,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          size: 13,
                          color: _isOverdue ? AppColors.highPriority : AppColors.textSecondary),
                      const SizedBox(width: 5),
                      Text(
                        '${DateFormat('d MMM').format(task.dueDate)}, ${DateFormat('h:mm a').format(task.dueDate)}',
                        style: TextStyle(
                          color: _isOverdue
                              ? AppColors.highPriority
                              : AppColors.textSecondary,
                        
                          fontSize: 11.5,
                        ),
                      ),
                      const Spacer(),
                      if (task.syncStatus != SyncStatus.synced) ...[
                        const Icon(Icons.sync, size: 13, color: AppColors.textSecondary),
                        const SizedBox(width: 6),
                      ],
                      _PriorityLabel(priority: task.priority),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PriorityLabel extends StatelessWidget {
  final TaskPriority priority;
  const _PriorityLabel({required this.priority});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(priority.icon, size: 12, color: priority.color),
        const SizedBox(width: 4),
        Text(
          priority.label,
          style: TextStyle(
            fontSize: 11.5,
            
            color: priority.color,
          ),
        ),
      ],
    );
  }
}
