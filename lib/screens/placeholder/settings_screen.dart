import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SettingsTile(
              icon: provider.isOnline ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
              iconColor: provider.isOnline ? AppColors.lowPriority : AppColors.textSecondary,
              title: 'Connection',
              subtitle: provider.isOnline ? 'Online' : 'Offline — changes will sync later',
            ),
            const SizedBox(height: 10),
            _SettingsTile(
              icon: Icons.checklist_rtl_outlined,
              iconColor: AppColors.primary,
              title: 'Tasks',
              subtitle:
                  '${provider.pendingCount} pending · ${provider.completedCount} completed',
            ),
            const SizedBox(height: 10),
            _SettingsTile(
              icon: Icons.info_outline,
              iconColor: AppColors.primary,
              title: 'About',
              subtitle: 'Task Manager v1.0.0',
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
