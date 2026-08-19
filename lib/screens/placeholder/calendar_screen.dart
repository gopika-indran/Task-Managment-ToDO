import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/task.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/task_tile.dart';
import '../task_detail/task_detail_screen.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final tasks = [...provider.tasks]
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    final Map<String, List<Task>> grouped = {};
    for (final t in tasks) {
      final key = DateFormat('EEEE, MMM d, yyyy').format(t.dueDate);
      grouped.putIfAbsent(key, () => []).add(t);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: SafeArea(
        child: grouped.isEmpty
            ? Center(
                child: Text(
                  'No upcoming tasks',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: grouped.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.key,
                          style: const TextStyle(
                           
                            color: AppColors.textPrimary,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...entry.value.map((task) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: TaskTile(
                                task: task,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => TaskDetailScreen(taskId: task.id),
                                  ),
                                ),
                                onToggleCompleted: () =>
                                    provider.toggleCompleted(task.id),
                                onDelete: () => provider.deleteTask(task.id),
                              ),
                            )),
                      ],
                    ),
                  );
                }).toList(),
              ),
      ),
    );
  }
}
