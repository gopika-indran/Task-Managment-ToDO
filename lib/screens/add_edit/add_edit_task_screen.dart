import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/enums.dart';
import '../../models/task.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_theme.dart';

/// Handles both create and edit flows. Pass [existingTask] to edit.
class AddEditTaskScreen extends StatefulWidget {
  final Task? existingTask;

  const AddEditTaskScreen({super.key, this.existingTask});

  bool get isEditing => existingTask != null;

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late TaskPriority _priority;
  DateTime? _dueDate;
  TimeOfDay? _reminderTime;
  late bool _isCompleted;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final task = widget.existingTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController = TextEditingController(text: task?.description ?? '');
    _priority = task?.priority ?? TaskPriority.medium;
    _dueDate = task?.dueDate;
    _reminderTime = task?.reminderTime != null
        ? TimeOfDay.fromDateTime(task!.reminderTime!)
        : null;
    _isCompleted = task?.isCompleted ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        final base = _dueDate ?? picked;
        _dueDate = DateTime(picked.year, picked.month, picked.day, base.hour, base.minute);
      });
    }
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a due date')),
      );
      return;
    }
    setState(() => _isSaving = true);

    final provider = context.read<TaskProvider>();
    final dueDate = _dueDate!;
    DateTime? reminderDateTime;
    if (_reminderTime != null) {
      reminderDateTime = DateTime(
        dueDate.year,
        dueDate.month,
        dueDate.day,
        _reminderTime!.hour,
        _reminderTime!.minute,
      );
    }

    try {
      if (widget.isEditing) {
        await provider.updateTask(
          widget.existingTask!.id,
          title: _titleController.text,
          description: _descriptionController.text,
          priority: _priority,
          dueDate: dueDate,
          reminderTime: reminderDateTime,
          clearReminder: reminderDateTime == null,
          isCompleted: _isCompleted,
        );
      } else {
        await provider.createTask(
          title: _titleController.text,
          description: _descriptionController.text,
          priority: _priority,
          dueDate: dueDate,
          reminderTime: reminderDateTime,
          isCompleted: _isCompleted,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Task' : 'Add Task'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                  )
                : const Text('Save',
                    style: TextStyle(color: AppColors.primary, fontSize: 16)),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _FieldLabel('Title'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(hintText: 'Enter task title'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title is required';
                  }
                  if (value.trim().length > 100) {
                    return 'Title must be under 100 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              _FieldLabel('Description'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(hintText: 'Enter task description'),
                validator: (value) {
                  if (value != null && value.length > 1000) {
                    return 'Description must be under 1000 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              _FieldLabel('Priority'),
              const SizedBox(height: 8),
              Row(
                children: TaskPriority.values.map((p) {
                  final selected = p == _priority;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _priority = p),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected ? p.color.withValues(alpha: 0.16) : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? p.color : AppColors.divider,
                              width: selected ? 1.4 : 1,
                            ),
                          ),
                          child: Text(
                            p.label,
                            style: TextStyle(
                              color: selected ? p.color : AppColors.textSecondary,
                             
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              _FieldLabel('Due Date'),
              const SizedBox(height: 6),
              InkWell(
                onTap: _pickDueDate,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: const InputDecoration(),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.textSecondary),
                      const SizedBox(width: 10),
                      Text(
                        _dueDate == null
                            ? 'Select due date'
                            : DateFormat('EEEE, MMM d, yyyy').format(_dueDate!),
                        style: TextStyle(
                          color: _dueDate == null ? AppColors.textSecondary : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _FieldLabel('Remind Me', optional: true),
              const SizedBox(height: 6),
              InkWell(
                onTap: _pickReminderTime,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: InputDecoration(
                    suffixIcon: _reminderTime != null
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () => setState(() => _reminderTime = null),
                          )
                        : null,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time, size: 18, color: AppColors.textSecondary),
                      const SizedBox(width: 10),
                      Text(
                        _reminderTime == null
                            ? 'Select time (optional)'
                            : _reminderTime!.format(context),
                        style: TextStyle(
                          color: _reminderTime == null ? AppColors.textSecondary : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _FieldLabel('Status'),
              const SizedBox(height: 6),
              DropdownButtonFormField<bool>(
                value: _isCompleted,
                icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary),
                decoration: const InputDecoration(),
                items: const [
                  DropdownMenuItem(value: false, child: Text('Pending')),
                  DropdownMenuItem(value: true, child: Text('Completed')),
                ],
                onChanged: (v) => setState(() => _isCompleted = v ?? false),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(widget.isEditing ? 'Save Changes' : 'Create Task'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  final bool optional;
  const _FieldLabel(this.text, {this.optional = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(text,
            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        if (optional) ...[
          const SizedBox(width: 6),
          const Text('(optional)',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ],
      ],
    );
  }
}
