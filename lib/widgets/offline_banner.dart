import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// "You're Offline" banner shown at the top of the task list while
/// the device has no connectivity — light amber card with a dismiss (x).
class OfflineBanner extends StatelessWidget {
  final VoidCallback? onDismiss;

  const OfflineBanner({super.key, this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1DC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFCE0AE)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off_outlined, color: AppColors.mediumPriority, size: 20),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              "You're offline. Tasks will sync when you're back online.",
              style: TextStyle(
                color: AppColors.textPrimary,
                
                fontSize: 12.5,
                height: 1.3,
              ),
            ),
          ),
          GestureDetector(
            onTap: onDismiss,
            child: const Padding(
              padding: EdgeInsets.only(left: 8),
              child: Icon(Icons.close, size: 18, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Green "Syncing..." banner shown while pending changes are being pushed.
class SyncingBanner extends StatelessWidget {
  final int synced;
  final int total;

  const SyncingBanner({super.key, required this.synced, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.lowPrioritySoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.lowPriority.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.lowPriority),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Syncing... $synced of $total tasks synced',
              style: const TextStyle(
                color: AppColors.lowPriority,
                
                fontSize: 12.5,
              ),
            ),
          ),
          const Icon(Icons.refresh, size: 16, color: AppColors.lowPriority),
        ],
      ),
    );
  }
}

/// Thin footer strip shown when there are local changes waiting to sync.
class SyncPendingFooter extends StatelessWidget {
  const SyncPendingFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.primarySoft,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.cloud_sync_outlined, size: 15, color: AppColors.primary),
          SizedBox(width: 6),
          Text(
            'Changes will sync when online',
            style: TextStyle(
              color: AppColors.primaryDark,
              
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}
