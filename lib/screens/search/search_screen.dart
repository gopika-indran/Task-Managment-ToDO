import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/enums.dart';
import '../../models/task.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/state_views.dart';
import '../../widgets/task_tile.dart';
import '../task_detail/task_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  late TaskFilter _filter;
  late TaskSort _sort;

  @override
  void initState() {
    super.initState();
    final provider = context.read<TaskProvider>();
    _controller.text = provider.searchQuery;
    _filter = provider.filter;
    _sort = provider.sort;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    final provider = context.read<TaskProvider>();
    provider.setSearchQuery(_controller.text);
    provider.setFilter(_filter);
    provider.setSort(_sort);
    Navigator.of(context).pop();
  }

  void _clear() {
    setState(() {
      _controller.clear();
      _filter = TaskFilter.all;
      _sort = TaskSort.dueDate;
    });
    context.read<TaskProvider>().setSearchQuery('');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final results = provider.searchPreview(_controller.text, _filter);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Search & Filter'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: AppColors.textSecondary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14.5),
                      decoration: const InputDecoration(
                        hintText: 'Search tasks by title...',
                        hintStyle: TextStyle(color: AppColors.textSecondary),
                        border: InputBorder.none,
                        isCollapsed: true,
                      ),
                    ),
                  ),
                  if (_controller.text.isNotEmpty)
                    GestureDetector(
                      onTap: () => setState(_controller.clear),
                      child: const Icon(Icons.clear, color: AppColors.textSecondary, size: 18),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Filter by Status',
                style: TextStyle( fontSize: 15, color: AppColors.textPrimary)),
            const SizedBox(height: 10),
            Row(
              children: TaskFilter.values.map((f) {
                final selected = f == _filter;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _PillButton(
                      label: f.label,
                      selected: selected,
                      onTap: () => setState(() => _filter = f),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            const Text('Sort by',
                style: TextStyle( fontSize: 15, color: AppColors.textPrimary)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _PillButton(
                    label: 'Due Date',
                    icon: Icons.refresh,
                    selected: _sort == TaskSort.dueDate,
                    onTap: () => setState(() => _sort = TaskSort.dueDate),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PillButton(
                    label: 'Priority',
                    icon: Icons.flag_outlined,
                    selected: _sort != TaskSort.dueDate,
                    onTap: () => setState(() => _sort = TaskSort.priorityHighToLow),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Center(
              child: TextButton.icon(
                onPressed: _clear,
                icon: const Icon(Icons.refresh, size: 18, color: AppColors.textSecondary),
                label: const Text('Clear Filters',
                    style: TextStyle(color: AppColors.textSecondary,)),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _apply,
              child: const Text('Apply Filters'),
            ),
            const SizedBox(height: 28),
            if (_controller.text.isNotEmpty) ...[
              const Divider(),
              const SizedBox(height: 12),
              if (results.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: EmptyStateView(
                    title: 'No matching tasks',
                    message: 'Try a different search term or filter.',
                    icon: Icons.search_off,
                  ),
                )
              else
                ...results.map((task) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TaskTile(
                        task: task,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => TaskDetailScreen(taskId: task.id)),
                        ),
                        onToggleCompleted: () => provider.toggleCompleted(task.id),
                        onDelete: () => provider.deleteTask(task.id),
                      ),
                    )),
            ],
          ],
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _PillButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? AppColors.primary : AppColors.divider),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: selected ? Colors.white : AppColors.textSecondary),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.textPrimary,
                
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
