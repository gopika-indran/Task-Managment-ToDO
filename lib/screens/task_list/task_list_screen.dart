import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/enums.dart';
import '../../models/task.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/filter_sort_bar.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/state_views.dart';
import '../../widgets/sync_indicator.dart';
import '../../widgets/task_tile.dart';
import '../add_edit/add_edit_task_screen.dart';
import '../search/search_screen.dart';
import '../task_detail/task_detail_screen.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.primarySoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person, color: AppColors.primary, size: 22),
                  ),
                  const Spacer(),
                  SyncIndicator(isOnline: provider.isOnline, isSyncing: provider.isSyncing),
                  const SizedBox(width: 8),
                  _IconCircleButton(
                    icon: Icons.notifications_none_rounded,
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Tasks',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SearchScreen()),
                ),
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                      SizedBox(width: 10),
                      Text(
                        'Search tasks by title...',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 14.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: FilterSegmentedBar(
                selected: provider.filter,
                onChanged: provider.setFilter,
                onFilterTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SearchScreen()),
                ),
              ),
            ),
            if (!provider.isOnline) OfflineBanner(onDismiss: () {}),
            if (provider.isOnline && provider.isSyncing)
              SyncingBanner(synced: provider.syncedCount, total: provider.totalCount),
            if (provider.syncBanner != null) _SyncErrorBanner(provider: provider),
            Expanded(child: _buildBody(context, provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, TaskProvider provider) {
    switch (provider.screenState) {
      case ScreenState.loading:
        return const LoadingStateView();
      case ScreenState.error:
        return ErrorStateView(
          message: provider.errorMessage ?? 'We couldn\'t load your tasks. Please try again.',
          onRetry: provider.init,
        );
      case ScreenState.empty:
      case ScreenState.loaded:
        final visibleTasks = provider.tasks;
        if (visibleTasks.isEmpty) {
          final hasFilters = provider.searchQuery.isNotEmpty || provider.filter != TaskFilter.all;
          return EmptyStateView(
            title: hasFilters ? 'No matching tasks' : 'No tasks found',
            message: hasFilters
                ? 'Try a different search term or filter.'
                : "You don't have any tasks yet.\nCreate your first task to get started.",
            icon: hasFilters ? Icons.search_off : Icons.assignment_outlined,
            actionLabel: hasFilters ? null : 'Add Task',
            onAction: hasFilters
                ? null
                : () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AddEditTaskScreen()),
                    ),
          );
        }
        final groups = _groupByDate(visibleTasks);
        return RefreshIndicator(
          onRefresh: provider.retrySync,
          color: AppColors.primary,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
            itemCount: groups.length,
            itemBuilder: (context, groupIndex) {
              final group = groups[groupIndex];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: groupIndex == 0 ? 8 : 20, bottom: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          group.label,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${group.tasks.length} task${group.tasks.length == 1 ? '' : 's'}',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  ...group.tasks.map(
                    (task) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TaskTile(
                        task: task,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => TaskDetailScreen(taskId: task.id),
                          ),
                        ),
                        onToggleCompleted: () => provider.toggleCompleted(task.id),
                        onDelete: () => _confirmDelete(context, provider, task),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
    }
  }

  List<_TaskGroup> _groupByDate(List<Task> tasks) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    final overdue = <Task>[];
    final todayTasks = <Task>[];
    final tomorrowTasks = <Task>[];
    final laterTasks = <Task>[];

    for (final task in tasks) {
      final due = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);
      if (due.isBefore(today) && !task.isCompleted) {
        overdue.add(task);
      } else if (due == today) {
        todayTasks.add(task);
      } else if (due == tomorrow) {
        tomorrowTasks.add(task);
      } else {
        laterTasks.add(task);
      }
    }

    final groups = <_TaskGroup>[];
    if (overdue.isNotEmpty) groups.add(_TaskGroup('Overdue', overdue));
    if (todayTasks.isNotEmpty) groups.add(_TaskGroup('Today', todayTasks));
    if (tomorrowTasks.isNotEmpty) groups.add(_TaskGroup('Tomorrow', tomorrowTasks));
    if (laterTasks.isNotEmpty) groups.add(_TaskGroup('Upcoming', laterTasks));
    return groups;
  }

  Future<void> _confirmDelete(
      BuildContext context, TaskProvider provider, Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('"${task.title}" will be permanently deleted.'),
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
      await provider.deleteTask(task.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task deleted')),
        );
      }
    }
  }
}

class _TaskGroup {
  final String label;
  final List<Task> tasks;
  _TaskGroup(this.label, this.tasks);
}

class _IconCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconCircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.divider),
        ),
        child: Icon(icon, color: AppColors.textPrimary, size: 22),
      ),
    );
  }
}

class _SyncErrorBanner extends StatelessWidget {
  final TaskProvider provider;
  const _SyncErrorBanner({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.highPrioritySoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.highPriority),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              provider.syncBanner!,
              style: const TextStyle(color: AppColors.highPriority, fontSize: 13),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: AppColors.highPriority),
            onPressed: provider.dismissSyncBanner,
          ),
        ],
      ),
    );
  }
}
