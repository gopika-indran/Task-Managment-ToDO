import 'package:flutter/material.dart';
import '../models/enums.dart';
import '../theme/app_theme.dart';

/// Pill-style filter chips for All / Pending / Completed, plus a trailing
/// filter (tune) icon button — matches the reference task-list header.
class FilterSegmentedBar extends StatelessWidget {
  final TaskFilter selected;
  final ValueChanged<TaskFilter> onChanged;
  final VoidCallback? onFilterTap;

  const FilterSegmentedBar({
    super.key,
    required this.selected,
    required this.onChanged,
    this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: TaskFilter.values.map((f) {
              final isSelected = f == selected;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => onChanged(f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.divider,
                      ),
                    ),
                    child: Text(
                      f.label,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                        
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        if (onFilterTap != null) SortIconButton(onTap: onFilterTap!),
      ],
    );
  }
}

/// Sort trigger button (opens the filter/sort bottom sheet from the search
/// screen). Kept here for reuse.
class SortIconButton extends StatelessWidget {
  final VoidCallback onTap;
  const SortIconButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.divider),
        ),
        child: const Icon(Icons.tune, size: 20, color: AppColors.textPrimary),
      ),
    );
  }
}
