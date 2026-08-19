import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'add_edit/add_edit_task_screen.dart';
import 'placeholder/settings_screen.dart';
import 'search/search_screen.dart';
import 'task_list/task_list_screen.dart';

/// Owns the bottom navigation bar (Home / Search / Add / Tasks / Profile)
/// matching the reference UI, and swaps between the top-level tabs.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  // 0 = Home/Tasks (they share the same screen), 1 = Profile.
  int _tabIndex = 0;
  int _highlighted = 0; // 0 Home, 1 Search(unused), 2 Add(unused), 3 Tasks, 4 Profile

  static const _tabs = [
    TaskListScreen(),
    SettingsScreen(),
  ];

  void _selectHome() => setState(() {
        _tabIndex = 0;
        _highlighted = 0;
      });

  void _selectTasks() => setState(() {
        _tabIndex = 0;
        _highlighted = 3;
      });

  void _selectProfile() => setState(() {
        _tabIndex = 1;
        _highlighted = 4;
      });

  Future<void> _openSearch() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );
  }

  Future<void> _openAdd() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddEditTaskScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _tabIndex, children: _tabs),
      bottomNavigationBar: SafeArea(
        child: Container(
          height: 64,
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                label: 'Home',
                selected: _highlighted == 0,
                onTap: _selectHome,
              ),
              _NavItem(
                icon: Icons.search,
                activeIcon: Icons.search,
                label: 'Search',
                selected: false,
                onTap: _openSearch,
              ),
              _AddNavButton(onTap: _openAdd),
              _NavItem(
                icon: Icons.checklist_rtl_outlined,
                activeIcon: Icons.checklist_rtl,
                label: 'Tasks',
                selected: _highlighted == 3,
                onTap: _selectTasks,
              ),
              _NavItem(
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                label: 'Profile',
                selected: _highlighted == 4,
                onTap: _selectProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(selected ? activeIcon : icon, color: color, size: 23),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 10.5, ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddNavButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddNavButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 26),
      ),
    );
  }
}
