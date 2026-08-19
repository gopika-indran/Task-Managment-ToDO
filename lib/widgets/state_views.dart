import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class EmptyStateView extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateView({
    super.key,
    this.title = 'No tasks found',
    this.message = "You don't have any tasks yet.\nCreate your first task to get started.",
    this.icon = Icons.assignment_outlined,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 132,
              height: 132,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 54, color: AppColors.primary),
            ),
            const SizedBox(height: 24),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  
                  fontSize: 19,
                  color: AppColors.textPrimary,
                )),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
            ),
            if (actionLabel != null && onAction != null) ...[
  const SizedBox(height: 28),

  SizedBox(
    width: 150,
    height: 46,
    child: ElevatedButton.icon(
      onPressed: onAction,
      icon: const Icon(
        Icons.add,
        size: 20,
      ),
      label: Text(
        actionLabel!,
        style: const TextStyle(
          fontSize: 15,
          
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  ),
],
          ],
        ),
      ),
    );
  }
}

class ErrorStateView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorStateView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 132,
              height: 132,
              decoration: const BoxDecoration(
                color: AppColors.highPrioritySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.bolt_outlined, size: 54, color: AppColors.highPriority),
            ),
            const SizedBox(height: 24),
            const Text('Oops! Something went wrong.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  
                  fontSize: 19,
                  color: AppColors.textPrimary,
                )),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class LoadingStateView extends StatelessWidget {
  final String title;
  final String message;

  const LoadingStateView({
    super.key,
    this.title = 'Loading tasks...',
    this.message = 'Please wait while we fetch your tasks.',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3.5),
          ),
          const SizedBox(height: 20),
          Text(title,
              style: const TextStyle(
                
                fontSize: 16,
                color: AppColors.textPrimary,
              )),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
