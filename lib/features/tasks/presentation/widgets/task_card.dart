import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/task_entity.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onTap,
    this.animationIndex = 0,
  });

  final TaskEntity task;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final int animationIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSizes.spacingMd),
        decoration: BoxDecoration(
          color: isDark ? AppColors.graphite : AppColors.snow,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(
            color: isDark
                ? AppColors.borderDark.withValues(alpha: 0.6)
                : AppColors.borderLight,
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: AppColors.electricBlue.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.spacingMd),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PremiumCheckbox(
                isCompleted: task.isCompleted,
                priority: task.priority,
                onTap: onToggle,
              ),
              const SizedBox(width: AppSizes.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.isCompleted
                                  ? theme.colorScheme.onSurfaceVariant
                                  : theme.colorScheme.onSurface,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSizes.spacingSm),
                        _PriorityBadge(priority: task.priority),
                      ],
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: AppSizes.spacingXs),
                      Text(
                        task.description,
                        style: theme.textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: AppSizes.spacingSm),
                    Row(
                      children: [
                        _CategoryChip(category: task.category, isDark: isDark),
                        const Spacer(),
                        if (task.dueDate != null)
                          _DueDateLabel(
                            dueDate: task.dueDate!,
                            isCompleted: task.isCompleted,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      )
          .animate()
          .fadeIn(delay: (animationIndex * 60).ms, duration: 350.ms)
          .slideY(begin: 0.12, end: 0, curve: Curves.easeOut),
    );
  }
}

class _PremiumCheckbox extends StatelessWidget {
  const _PremiumCheckbox({
    required this.isCompleted,
    required this.priority,
    required this.onTap,
  });

  final bool isCompleted;
  final TaskPriority priority;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _priorityColor(priority);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 220.ms,
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isCompleted ? color : Colors.transparent,
          border: Border.all(color: color, width: 2),
        ),
        child: isCompleted
            ? const Icon(Icons.check_rounded, size: 16, color: AppColors.snow)
            : null,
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
}

class _PriorityBadge extends StatelessWidget {
  const _PriorityBadge({required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    final (label, color, bg) = _data(priority);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spacingSm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  (String, Color, Color) _data(TaskPriority p) {
    return switch (p) {
      TaskPriority.high => (
          'HIGH',
          AppColors.error,
          AppColors.error.withValues(alpha: 0.14)
        ),
      TaskPriority.medium => (
          'MED',
          AppColors.warning,
          AppColors.warning.withValues(alpha: 0.14)
        ),
      TaskPriority.low => (
          'LOW',
          AppColors.success,
          AppColors.success.withValues(alpha: 0.14)
        ),
    };
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category, required this.isDark});

  final String category;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spacingSm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.slateMuted.withValues(alpha: 0.5)
            : AppColors.mist,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Text(
        category,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
        ),
      ),
    );
  }
}

class _DueDateLabel extends StatelessWidget {
  const _DueDateLabel({required this.dueDate, required this.isCompleted});

  final DateTime dueDate;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isOverdue = dueDate.isBefore(now) && !isCompleted;
    final color = isOverdue ? AppColors.error : AppColors.stone;
    final formatted = DateFormat('MMM d').format(dueDate);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.schedule_rounded, size: 13, color: color),
        const SizedBox(width: 3),
        Text(
          formatted,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}
