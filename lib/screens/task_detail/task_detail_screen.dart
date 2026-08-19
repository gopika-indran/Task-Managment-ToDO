import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/enums.dart';
import '../../models/task.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_theme.dart';
import '../add_edit/add_edit_task_screen.dart';

class TaskDetailScreen extends StatelessWidget {
  final String taskId;
  const TaskDetailScreen({super.key, required this.taskId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final task = provider.getTaskById(taskId);

    if (task == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Task')),
        body: const Center(child: Text('This task no longer exists.')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () => _openActionsSheet(context, provider, task),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 7, right: 10),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: task.priority.color,
                  ),
                ),
                Expanded(
                  child: Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 21,
                      
                      color: AppColors.textPrimary,
                      decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: task.priority.softColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${task.priority.label} Priority',
                style: TextStyle(color: task.priority.color,  fontSize: 12.5),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              task.description.isEmpty ? 'No description provided.' : task.description,
              style: TextStyle(
                color: task.description.isEmpty ? AppColors.textSecondary : AppColors.textPrimary,
                height: 1.5,
                fontSize: 14.5,
              ),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Due Date',
                    value: DateFormat('d MMM yyyy').format(task.dueDate),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _DetailRow(
                    icon: Icons.access_time,
                    label: 'Due Time',
                    value: DateFormat('h:mm a').format(task.dueDate),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _DetailRow(
                    icon: Icons.person_outline,
                    label: 'Created At',
                    value: DateFormat('d MMM yyyy, h:mm a').format(task.createdDate),
                  ),
                  if (task.reminderTime != null) ...[
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    _DetailRow(
                      icon: Icons.notifications_outlined,
                      label: 'Reminder',
                      value: DateFormat('h:mm a').format(task.reminderTime!),
                    ),
                  ],
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _DetailRow(
                    icon: Icons.radio_button_checked_outlined,
                    label: 'Status',
                    valueWidget: _StatusBadge(isCompleted: task.isCompleted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider),
              ),
              child: _DetailRow(
                icon: Icons.sync,
                label: 'Sync Status',
                value: switch (task.syncStatus) {
                  SyncStatus.synced => 'Synced with cloud',
                  SyncStatus.pendingCreate => 'Waiting to upload',
                  SyncStatus.pendingUpdate => 'Waiting to sync changes',
                  SyncStatus.pendingDelete => 'Waiting to delete',
                  SyncStatus.error => 'Sync failed — will retry',
                },
              ),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.primarySoft,
                      side: BorderSide.none,
                      foregroundColor: AppColors.primary,
                    ),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => AddEditTaskScreen(existingTask: task)),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.highPrioritySoft,
                      side: BorderSide.none,
                      foregroundColor: AppColors.highPriority,
                    ),
                    onPressed: () => _confirmDelete(context, provider, task.id, task.title),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openActionsSheet(
      BuildContext context, TaskProvider provider, Task task) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.check_circle_outline, color: AppColors.textPrimary),
                title: const Text('Mark as Completed', style: TextStyle()),
                onTap: () {
                  provider.toggleCompleted(task.id);
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.copy_outlined, color: AppColors.textPrimary),
                title: const Text('Duplicate Task', style: TextStyle()),
                onTap: () async {
                  Navigator.pop(ctx);
                  await provider.createTask(
                    title: '${task.title} (Copy)',
                    description: task.description,
                    priority: task.priority,
                    dueDate: task.dueDate,
                    reminderTime: task.reminderTime,
                    isCompleted: false,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Task duplicated')),
                    );
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.ios_share_outlined, color: AppColors.textPrimary),
                title: const Text('Share Task', style: TextStyle()),
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sharing is not available yet')),
                  );
                },
              ),
              const Divider(height: 8),
              ListTile(
                title: const Text('Cancel',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.highPriority, )),
                onTap: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, TaskProvider provider, String taskId, String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('"$title" will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.highPriority),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await provider.deleteTask(taskId);
      if (context.mounted) Navigator.of(context).pop();
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isCompleted;
  const _StatusBadge({required this.isCompleted});

  @override
  Widget build(BuildContext context) {
    final color = isCompleted ? AppColors.lowPriority : AppColors.mediumPriority;
    final soft = isCompleted ? AppColors.lowPrioritySoft : AppColors.mediumPrioritySoft;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isCompleted ? 'Completed' : 'Pending',
        style: TextStyle(color: color,  fontSize: 12),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final Widget? valueWidget;

  const _DetailRow({
    required this.icon,
    required this.label,
    this.value,
    this.valueWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const Spacer(),
          valueWidget ??
              Text(value ?? '',
                  style: const TextStyle( color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
