import 'package:aiproductivityapp/features/tasks/data/providers/task_repository_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/task_entity.dart';
import '../controllers/tasks_controller.dart';

class TaskDetailsScreen extends ConsumerStatefulWidget {
  const TaskDetailsScreen({super.key, required this.task});

  final TaskEntity task;

  @override
  ConsumerState<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends ConsumerState<TaskDetailsScreen> {
  late TaskEntity _task;

  @override
  void initState() {
    super.initState();
    _task = widget.task;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final priorityColor = _priorityColor(_task.priority);

    return Scaffold(
      backgroundColor: isDark ? AppColors.obsidian : AppColors.pearl,
      body: CustomScrollView(
        slivers: [
          _DetailAppBar(
            task: _task,
            priorityColor: priorityColor,
            onDelete: () => _confirmDelete(context),
            onEdit: () => _openEdit(context),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.spacingLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StatusRow(task: _task, priorityColor: priorityColor)
                      .animate()
                      .fadeIn(delay: 100.ms, duration: 350.ms)
                      .slideY(begin: 0.1),
                  const SizedBox(height: AppSizes.spacingLg),
                  if (_task.description.isNotEmpty) ...[
                    _DetailSection(
                          label: 'Description',
                          icon: Icons.notes_rounded,
                          child: Text(
                            _task.description,
                            style: theme.textTheme.bodyLarge,
                          ),
                        )
                        .animate()
                        .fadeIn(delay: 160.ms, duration: 350.ms)
                        .slideY(begin: 0.1),
                    const SizedBox(height: AppSizes.spacingLg),
                  ],
                  _DetailSection(
                        label: 'Category',
                        icon: Icons.folder_outlined,
                        child: _CategoryPill(category: _task.category),
                      )
                      .animate()
                      .fadeIn(delay: 220.ms, duration: 350.ms)
                      .slideY(begin: 0.1),
                  const SizedBox(height: AppSizes.spacingLg),
                  if (_task.dueDate != null) ...[
                    _DetailSection(
                          label: 'Due Date',
                          icon: Icons.schedule_rounded,
                          child: _DueDateDisplay(
                            dueDate: _task.dueDate!,
                            isCompleted: _task.isCompleted,
                          ),
                        )
                        .animate()
                        .fadeIn(delay: 280.ms, duration: 350.ms)
                        .slideY(begin: 0.1),
                    const SizedBox(height: AppSizes.spacingLg),
                  ],
                  _DetailSection(
                        label: 'Sync Status',
                        icon: Icons.cloud_sync_rounded,
                        child: _SyncStatusChip(isSynced: _task.isSynced),
                      )
                      .animate()
                      .fadeIn(delay: 320.ms, duration: 350.ms)
                      .slideY(begin: 0.1),
                  const SizedBox(
                    height: AppSizes.spacingXl + AppSizes.spacingLg,
                  ),
                  _ToggleButton(task: _task, onToggle: _toggleCompletion)
                      .animate()
                      .fadeIn(delay: 380.ms, duration: 350.ms)
                      .slideY(begin: 0.1),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _priorityColor(TaskPriority p) {
    return switch (p) {
      TaskPriority.high => AppColors.error,
      TaskPriority.medium => AppColors.warning,
      TaskPriority.low => AppColors.success,
    };
  }

  Future<void> _toggleCompletion() async {
    try {
      final repository = ref.read(taskRepositoryProvider);

      final updatedTask = _task.copyWith(isCompleted: !_task.isCompleted);
      await repository.saveTask(updatedTask);

      if (mounted) {
        setState(() {
          _task = updatedTask;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to update task: $e')));
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(taskRepositoryProvider).deleteTask(_task.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  void _openEdit(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditTaskSheet(
        task: _task,
        onSaved: (updated) => setState(() => _task = updated),
      ),
    );
  }
}

class _DetailAppBar extends StatelessWidget {
  const _DetailAppBar({
    required this.task,
    required this.priorityColor,
    required this.onDelete,
    required this.onEdit,
  });

  final TaskEntity task;
  final Color priorityColor;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        IconButton(icon: const Icon(Icons.edit_rounded), onPressed: onEdit),
        IconButton(
          icon: const Icon(
            Icons.delete_outline_rounded,
            color: AppColors.error,
          ),
          onPressed: onDelete,
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(
          AppSizes.spacingLg,
          0,
          AppSizes.spacingLg,
          AppSizes.spacingMd,
        ),
        title: Text(
          task.title,
          style: theme.textTheme.titleLarge?.copyWith(
            color: AppColors.snow,
            shadows: [Shadow(color: Colors.black38, blurRadius: 8)],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                priorityColor.withValues(alpha: 0.85),
                isDark ? AppColors.obsidianDeep : AppColors.graphiteRich,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.task, required this.priorityColor});

  final TaskEntity task;
  final Color priorityColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spacingMd,
            vertical: AppSizes.spacingXs,
          ),
          decoration: BoxDecoration(
            color: priorityColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            border: Border.all(color: priorityColor.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _priorityIcon(task.priority),
                size: 14,
                color: priorityColor,
              ),
              const SizedBox(width: 5),
              Text(
                task.priority.name.toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: priorityColor,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSizes.spacingSm),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spacingMd,
            vertical: AppSizes.spacingXs,
          ),
          decoration: BoxDecoration(
            color: task.isCompleted
                ? AppColors.success.withValues(alpha: 0.14)
                : theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          ),
          child: Text(
            task.isCompleted ? 'Completed' : 'Pending',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: task.isCompleted
                  ? AppColors.success
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  IconData _priorityIcon(TaskPriority p) {
    return switch (p) {
      TaskPriority.high => Icons.keyboard_double_arrow_up_rounded,
      TaskPriority.medium => Icons.drag_handle_rounded,
      TaskPriority.low => Icons.keyboard_double_arrow_down_rounded,
    };
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.label,
    required this.icon,
    required this.child,
  });

  final String label;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppSizes.spacingMd),
      decoration: BoxDecoration(
        color: isDark ? AppColors.graphite : AppColors.snow,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Text(label, style: theme.textTheme.labelMedium),
            ],
          ),
          const SizedBox(height: AppSizes.spacingSm),
          child,
        ],
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spacingMd,
        vertical: AppSizes.spacingXs,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.electricBlue, AppColors.neonAccent],
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      ),
      child: Text(
        category,
        style: const TextStyle(
          color: AppColors.snow,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _DueDateDisplay extends StatelessWidget {
  const _DueDateDisplay({required this.dueDate, required this.isCompleted});

  final DateTime dueDate;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isOverdue = dueDate.isBefore(now) && !isCompleted;
    final color = isOverdue ? AppColors.error : AppColors.success;
    final formattedFull = DateFormat('EEEE, MMMM d, yyyy').format(dueDate);
    final daysLeft = dueDate.difference(now).inDays;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          formattedFull,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          isOverdue
              ? 'Overdue by ${-daysLeft} day(s)'
              : daysLeft == 0
              ? 'Due today'
              : 'In $daysLeft day(s)',
          style: TextStyle(fontSize: 12, color: color),
        ),
      ],
    );
  }
}

class _SyncStatusChip extends StatelessWidget {
  const _SyncStatusChip({required this.isSynced});

  final bool isSynced;

  @override
  Widget build(BuildContext context) {
    final color = isSynced ? AppColors.success : AppColors.warning;
    final label = isSynced ? 'Synced with cloud' : 'Pending sync';

    return Row(
      children: [
        Icon(
          isSynced ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
          size: 18,
          color: color,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _ToggleButton extends StatelessWidget {
  const _ToggleButton({required this.task, required this.onToggle});

  final TaskEntity task;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: task.isCompleted
          ? OutlinedButton.icon(
              onPressed: onToggle,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Mark as Pending'),
            )
          : FilledButton.icon(
              onPressed: onToggle,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Mark as Completed'),
            ),
    );
  }
}

class _EditTaskSheet extends ConsumerStatefulWidget {
  const _EditTaskSheet({required this.task, required this.onSaved});

  final TaskEntity task;
  final ValueChanged<TaskEntity> onSaved;

  @override
  ConsumerState<_EditTaskSheet> createState() => _EditTaskSheetState();
}

class _EditTaskSheetState extends ConsumerState<_EditTaskSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late TaskPriority _priority;
  late String _category;
  DateTime? _dueDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descriptionController = TextEditingController(
      text: widget.task.description,
    );
    _priority = widget.task.priority;
    _category = widget.task.category;
    _dueDate = widget.task.dueDate;
  }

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
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.slateMuted : AppColors.cloud,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.spacingMd),
              Text('Edit Task', style: theme.textTheme.headlineSmall),
              const SizedBox(height: AppSizes.spacingLg),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  hintText: 'Task title',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppSizes.spacingMd),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Description',
                ),
              ),
              const SizedBox(height: AppSizes.spacingLg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.snow,
                          ),
                        )
                      : const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final updated = widget.task.copyWith(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      priority: _priority,
      category: _category,
      dueDate: _dueDate,
      isSynced: false,
      updatedAt: DateTime.now(),
    );

    try {
      await ref.read(taskRepositoryProvider).saveTask(updated);

      if (mounted) {
        widget.onSaved(updated);
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving task: $e')));
        setState(() => _isSaving = false);
      }
    }
  }
}
