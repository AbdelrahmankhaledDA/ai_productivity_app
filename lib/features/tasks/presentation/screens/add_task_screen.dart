import 'package:aiproductivityapp/features/tasks/data/providers/task_repository_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:aiproductivityapp/features/tasks/presentation/providers/tasks_providers.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/task_entity.dart';
import '../controllers/tasks_controller.dart';
import 'package:uuid/uuid.dart';

const List<String> _defaultCategories = [
  'Work',
  'Personal',
  'Health',
  'Finance',
  'Learning',
  'Other',
];

class AddTaskScreen extends ConsumerStatefulWidget {
  const AddTaskScreen({super.key});

  @override
  ConsumerState<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends ConsumerState<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  TaskPriority _priority = TaskPriority.medium;
  String _category = 'Work';
  DateTime? _dueDate;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.graphite : AppColors.snow,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusLg + 4),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSizes.spacingLg,
        AppSizes.spacingMd,
        AppSizes.spacingLg,
        bottomInset + AppSizes.spacingLg,
      ),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DragHandle().animate().fadeIn(duration: 300.ms),
              const SizedBox(height: AppSizes.spacingMd),
              _SheetTitle(title: 'New Task')
                  .animate()
                  .fadeIn(delay: 60.ms, duration: 300.ms)
                  .slideY(begin: 0.1),
              const SizedBox(height: AppSizes.spacingLg),
              _PremiumTextField(
                controller: _titleController,
                label: 'Task Title',
                hint: 'What needs to be done?',
                autofocus: true,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Title is required'
                    : null,
              ).animate().fadeIn(delay: 100.ms, duration: 300.ms),
              const SizedBox(height: AppSizes.spacingMd),
              _PremiumTextField(
                controller: _descriptionController,
                label: 'Description',
                hint: 'Add details (optional)',
                maxLines: 3,
              ).animate().fadeIn(delay: 140.ms, duration: 300.ms),
              const SizedBox(height: AppSizes.spacingLg),
              _SectionLabel(
                label: 'Priority',
              ).animate().fadeIn(delay: 180.ms, duration: 300.ms),
              const SizedBox(height: AppSizes.spacingSm),
              _PrioritySelector(
                selected: _priority,
                onSelected: (p) => setState(() => _priority = p),
              ).animate().fadeIn(delay: 200.ms, duration: 300.ms),
              const SizedBox(height: AppSizes.spacingLg),
              _SectionLabel(
                label: 'Category',
              ).animate().fadeIn(delay: 220.ms, duration: 300.ms),
              const SizedBox(height: AppSizes.spacingSm),
              _CategorySelector(
                selected: _category,
                onSelected: (c) => setState(() => _category = c),
              ).animate().fadeIn(delay: 240.ms, duration: 300.ms),
              const SizedBox(height: AppSizes.spacingLg),
              _DateButton(
                dueDate: _dueDate,
                onTap: () => _pickDate(context),
              ).animate().fadeIn(delay: 260.ms, duration: 300.ms),
              const SizedBox(height: AppSizes.spacingLg),
              _SaveButton(
                isSaving: _isSaving,
                onTap: _saveTask,
              ).animate().fadeIn(delay: 300.ms, duration: 300.ms),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null && mounted) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final repository = ref.read(taskRepositoryProvider);

      final newTask = TaskEntity(
        id: const Uuid().v4(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
        priority: _priority,
        dueDate: _dueDate,
        isCompleted: false,
        isSynced: false,
        updatedAt: DateTime.now(),
      );

      await repository.saveTask(newTask);

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

class _DragHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: isDark ? AppColors.slateMuted : AppColors.cloud,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.headlineSmall);
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _PremiumTextField extends StatelessWidget {
  const _PremiumTextField({
    required this.controller,
    required this.label,
    required this.hint,
    this.maxLines = 1,
    this.autofocus = false,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final int maxLines;
  final bool autofocus;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(labelText: label, hintText: hint),
    );
  }
}

class _PrioritySelector extends StatelessWidget {
  const _PrioritySelector({required this.selected, required this.onSelected});

  final TaskPriority selected;
  final ValueChanged<TaskPriority> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: TaskPriority.values.map((p) {
        final isSelected = selected == p;
        final (label, color) = _data(p);
        return Expanded(
          child: GestureDetector(
            onTap: () => onSelected(p),
            child: AnimatedContainer(
              duration: 200.ms,
              margin: const EdgeInsets.only(right: AppSizes.spacingSm),
              padding: const EdgeInsets.symmetric(vertical: AppSizes.spacingSm),
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withValues(alpha: 0.18)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(
                  color: isSelected
                      ? color
                      : Theme.of(context).colorScheme.outline,
                  width: isSelected ? 1.8 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _icon(p),
                    color: isSelected
                        ? color
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? color
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  (String, Color) _data(TaskPriority p) {
    return switch (p) {
      TaskPriority.high => ('High', AppColors.error),
      TaskPriority.medium => ('Medium', AppColors.warning),
      TaskPriority.low => ('Low', AppColors.success),
    };
  }

  IconData _icon(TaskPriority p) {
    return switch (p) {
      TaskPriority.high => Icons.keyboard_double_arrow_up_rounded,
      TaskPriority.medium => Icons.drag_handle_rounded,
      TaskPriority.low => Icons.keyboard_double_arrow_down_rounded,
    };
  }
}

class _CategorySelector extends StatelessWidget {
  const _CategorySelector({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: AppSizes.spacingSm,
      runSpacing: AppSizes.spacingSm,
      children: _defaultCategories.map((cat) {
        final isSelected = cat == selected;
        return GestureDetector(
          onTap: () => onSelected(cat),
          child: AnimatedContainer(
            duration: 180.ms,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spacingMd,
              vertical: AppSizes.spacingXs + 2,
            ),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? const LinearGradient(
                      colors: [AppColors.electricBlue, AppColors.neonAccent],
                    )
                  : null,
              color: isSelected
                  ? null
                  : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
              border: isSelected
                  ? null
                  : Border.all(color: theme.colorScheme.outline),
            ),
            child: Text(
              cat,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? AppColors.snow
                    : theme.colorScheme.onSurface,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({required this.dueDate, required this.onTap});

  final DateTime? dueDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final label = dueDate != null
        ? DateFormat('EEE, MMM d, yyyy').format(dueDate!)
        : 'Set due date (optional)';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spacingMd,
          vertical: AppSizes.spacingMd - 2,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.graphiteRich : AppColors.mist,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
            color: dueDate != null
                ? AppColors.electricBlue.withValues(alpha: 0.7)
                : theme.colorScheme.outline.withValues(alpha: 0.8),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 18,
              color: dueDate != null
                  ? AppColors.electricBlue
                  : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSizes.spacingSm),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: dueDate != null
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            if (dueDate != null)
              Icon(
                Icons.check_circle_rounded,
                size: 18,
                color: AppColors.success,
              ),
          ],
        ),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.isSaving, required this.onTap});

  final bool isSaving;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: isSaving ? null : onTap,
        child: isSaving
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.snow,
                ),
              )
            : const Text('Create Task'),
      ),
    );
  }
}
