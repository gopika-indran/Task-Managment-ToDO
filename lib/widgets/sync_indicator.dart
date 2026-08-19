import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Small pill shown in the app bar communicating current connectivity /
/// sync state: syncing, online (synced), or offline.
class SyncIndicator extends StatelessWidget {
  final bool isOnline;
  final bool isSyncing;

  const SyncIndicator({
    super.key,
    required this.isOnline,
    required this.isSyncing,
  });

  @override
  Widget build(BuildContext context) {
    late final IconData icon;
    late final String label;
    late final Color color;

    if (isSyncing) {
      icon = Icons.sync;
      label = 'Syncing';
      color = AppColors.lowPriority;
    } else if (isOnline) {
      icon = Icons.cloud_done_outlined;
      label = 'Synced';
      color = AppColors.lowPriority;
    } else {
      icon = Icons.cloud_off_outlined;
      label = 'Offline';
      color = AppColors.mediumPriority;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isSyncing)
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 2, color: color),
            )
          else
            Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              
            ),
          ),
        ],
      ),
    );
  }
}
