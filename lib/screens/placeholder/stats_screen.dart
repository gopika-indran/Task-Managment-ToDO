import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/enums.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_theme.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final all = provider.tasks;
    final total = all.length;
    final completed = provider.completedCount;
    final pending = provider.pendingCount;
    final high = all.where((t) => t.priority == TaskPriority.high && !t.isCompleted).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Stats')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Expanded(child: _StatCard(label: 'Total Tasks', value: '$total', color: AppColors.primary)),
                const SizedBox(width: 12),
                Expanded(child: _StatCard(label: 'Completed', value: '$completed', color: AppColors.lowPriority)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _StatCard(label: 'Pending', value: '$pending', color: AppColors.mediumPriority)),
                const SizedBox(width: 12),
                Expanded(child: _StatCard(label: 'High Priority', value: '$high', color: AppColors.highPriority)),
              ],
            ),
            const SizedBox(height: 24),
            if (total > 0) ...[
              Text('Completion rate', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: completed / total,
                  minHeight: 12,
                  backgroundColor: AppColors.divider,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${((completed / total) * 100).round()}% of tasks completed',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: TextStyle(fontSize: 28,color: color)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ],
      ),
    );
  }
}
