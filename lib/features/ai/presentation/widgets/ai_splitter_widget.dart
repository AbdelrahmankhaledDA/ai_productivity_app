import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../tasks/domain/entities/task_entity.dart';
import '../../../tasks/presentation/controllers/tasks_controller.dart';
import '../../domain/entities/sub_task_entity.dart';
import '../controllers/task_splitter_controller.dart';

class AiSplitterWidget extends ConsumerStatefulWidget {
  const AiSplitterWidget({
    super.key,
    required this.taskTitle,
    required this.taskDescription,
    required this.taskCategory,
  });

  final String taskTitle;
  final String taskDescription;
  final String taskCategory;

  @override
  ConsumerState<AiSplitterWidget> createState() => _AiSplitterWidgetState();
}

class _AiSplitterWidgetState extends ConsumerState<AiSplitterWidget> {
  final Set<int> _checked = {};
  final Set<int> _added = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final splitterState = ref.watch(taskSplitterProvider);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.graphite : AppColors.snow,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SplitterHeader(
            isDark: isDark,
            splitterState: splitterState,
            onSplit: _triggerSplit,
            onReset: _reset,
          ),
          splitterState.when(
            data: (subTasks) => subTasks.isEmpty
                ? const SizedBox.shrink()
                : _SubTaskList(
                    subTasks: subTasks,
                    checked: _checked,
                    added: _added,
                    onToggle: _toggleCheck,
                    onAddAll: () => _addSelected(subTasks),
                    taskCategory: widget.taskCategory,
                  ),
            loading: () => const _ShimmerList(),
            error: (error, _) => _ErrorBanner(message: error.toString()),
          ),
        ],
      ),
    );
  }

  void _triggerSplit() {
    setState(() {
      _checked.clear();
      _added.clear();
    });
    ref
        .read(taskSplitterProvider.notifier)
        .split(
          taskTitle: widget.taskTitle,
          taskDescription: widget.taskDescription,
        );
  }

  void _reset() {
    setState(() {
      _checked.clear();
      _added.clear();
    });
    ref.read(taskSplitterProvider.notifier).reset();
  }

  void _toggleCheck(int index) {
    setState(() {
      if (_checked.contains(index)) {
        _checked.remove(index);
      } else {
        _checked.add(index);
      }
    });
  }

  Future<void> _addSelected(List<SubTaskEntity> subTasks) async {
    final toAdd = _checked
        .where((i) => !_added.contains(i))
        .map((i) => subTasks[i])
        .toList();

    if (toAdd.isEmpty) return;

    final controller = ref.read(tasksProvider.notifier);

    for (final subTask in toAdd) {
      await controller.createNewTask(
        title: subTask.title,
        description:
            'Sub-task (est. ${subTask.estimatedMinutes} min) from: ${widget.taskTitle}',
        category: widget.taskCategory,
        priority: TaskPriority.medium,
      );
    }

    setState(() => _added.addAll(_checked));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${toAdd.length} sub-task${toAdd.length == 1 ? '' : 's'} added',
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
        ),
      );
    }
  }
}

class _SplitterHeader extends StatelessWidget {
  const _SplitterHeader({
    required this.isDark,
    required this.splitterState,
    required this.onSplit,
    required this.onReset,
  });

  final bool isDark;
  final AsyncValue<List<SubTaskEntity>> splitterState;
  final VoidCallback onSplit;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasResults = splitterState.value?.isNotEmpty ?? false;
    final isLoading = splitterState.isLoading;

    return Padding(
      padding: const EdgeInsets.all(AppSizes.spacingMd),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppColors.electricBlue, AppColors.neonAccent],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.electricBlue.withValues(alpha: 0.35),
                  blurRadius: 8,
                ),
              ],
            ),
            child: const Icon(
              Icons.account_tree_rounded,
              size: 16,
              color: AppColors.snow,
            ),
          ),
          const SizedBox(width: AppSizes.spacingSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AI Task Splitter', style: theme.textTheme.titleSmall),
                Text(
                  'Break this task into executable steps',
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (hasResults)
            IconButton(
              icon: const Icon(Icons.refresh_rounded, size: AppSizes.iconSm),
              onPressed: onReset,
              color: theme.colorScheme.onSurfaceVariant,
              tooltip: 'Reset',
            ),
          const SizedBox(width: 4),
          _SplitButton(isLoading: isLoading, onTap: onSplit),
        ],
      ),
    );
  }
}

class _SplitButton extends StatelessWidget {
  const _SplitButton({required this.isLoading, required this.onTap});

  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: isLoading ? null : onTap,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.electricBlue,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spacingMd,
          vertical: AppSizes.spacingXs + 2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
      ),
      icon: isLoading
          ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.snow,
              ),
            )
          : const Icon(Icons.auto_awesome_rounded, size: 14),
      label: Text(
        isLoading ? 'Splitting…' : 'Split with AI',
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _SubTaskList extends StatelessWidget {
  const _SubTaskList({
    required this.subTasks,
    required this.checked,
    required this.added,
    required this.onToggle,
    required this.onAddAll,
    required this.taskCategory,
  });

  final List<SubTaskEntity> subTasks;
  final Set<int> checked;
  final Set<int> added;
  final ValueChanged<int> onToggle;
  final VoidCallback onAddAll;
  final String taskCategory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasUnadded = checked.any((i) => !added.contains(i));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(
          height: 1,
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
        ...subTasks.asMap().entries.map((entry) {
          final index = entry.key;
          final subTask = entry.value;
          final isChecked = checked.contains(index);
          final isAdded = added.contains(index);

          return _SubTaskRow(
            subTask: subTask,
            isChecked: isChecked,
            isAdded: isAdded,
            animationIndex: index,
            isDark: isDark,
            onToggle: () => onToggle(index),
          );
        }),
        if (checked.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.spacingMd,
              AppSizes.spacingSm,
              AppSizes.spacingMd,
              AppSizes.spacingMd,
            ),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: hasUnadded ? onAddAll : null,
                style: FilledButton.styleFrom(
                  backgroundColor: hasUnadded
                      ? AppColors.success
                      : AppColors.slateMuted,
                ),
                icon: const Icon(Icons.add_task_rounded, size: 16),
                label: Text(
                  hasUnadded
                      ? 'Add ${checked.where((i) => !added.contains(i)).length} to Tasks'
                      : 'All selected added',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1),
      ],
    );
  }
}

class _SubTaskRow extends StatelessWidget {
  const _SubTaskRow({
    required this.subTask,
    required this.isChecked,
    required this.isAdded,
    required this.animationIndex,
    required this.isDark,
    required this.onToggle,
  });

  final SubTaskEntity subTask;
  final bool isChecked;
  final bool isAdded;
  final int animationIndex;
  final bool isDark;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
          onTap: isAdded ? null : onToggle,
          child: AnimatedContainer(
            duration: 180.ms,
            color: isChecked
                ? AppColors.electricBlue.withValues(alpha: 0.07)
                : Colors.transparent,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spacingMd,
              vertical: AppSizes.spacingMd - 4,
            ),
            child: Row(
              children: [
                _OrderBadge(order: subTask.sequenceOrder),
                const SizedBox(width: AppSizes.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subTask.title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          decoration: isAdded
                              ? TextDecoration.lineThrough
                              : null,
                          color: isAdded
                              ? theme.colorScheme.onSurfaceVariant
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 11,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${subTask.estimatedMinutes} min',
                            style: TextStyle(
                              fontSize: 11,
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.spacingSm),
                if (isAdded)
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 20,
                    color: AppColors.success,
                  )
                else
                  AnimatedContainer(
                    duration: 180.ms,
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isChecked
                          ? AppColors.electricBlue
                          : Colors.transparent,
                      border: Border.all(
                        color: isChecked
                            ? AppColors.electricBlue
                            : isDark
                            ? AppColors.borderDark
                            : AppColors.borderLight,
                        width: 1.5,
                      ),
                    ),
                    child: isChecked
                        ? const Icon(
                            Icons.check_rounded,
                            size: 13,
                            color: AppColors.snow,
                          )
                        : null,
                  ),
              ],
            ),
          ),
        )
        .animate()
        .fadeIn(
          delay: Duration(milliseconds: animationIndex * 70),
          duration: 350.ms,
        )
        .slideX(begin: -0.06, end: 0, curve: Curves.easeOut);
  }
}

class _OrderBadge extends StatelessWidget {
  const _OrderBadge({required this.order});

  final int order;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.electricBlue.withValues(alpha: 0.12),
        border: Border.all(
          color: AppColors.electricBlue.withValues(alpha: 0.3),
        ),
      ),
      child: Center(
        child: Text(
          '$order',
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.electricBlue,
          ),
        ),
      ),
    );
  }
}

class _ShimmerList extends StatelessWidget {
  const _ShimmerList();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: List.generate(4, (index) {
        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spacingMd,
            vertical: AppSizes.spacingSm,
          ),
          child: Row(
            children: [
              _ShimmerBox(
                width: 24,
                height: 24,
                isDark: isDark,
                isCircle: true,
                delay: index * 80,
              ),
              const SizedBox(width: AppSizes.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ShimmerBox(
                      width: double.infinity,
                      height: 14,
                      isDark: isDark,
                      delay: index * 80 + 40,
                    ),
                    const SizedBox(height: 6),
                    _ShimmerBox(
                      width: 80,
                      height: 10,
                      isDark: isDark,
                      delay: index * 80 + 80,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({
    required this.width,
    required this.height,
    required this.isDark,
    required this.delay,
    this.isCircle = false,
  });

  final double width;
  final double height;
  final bool isDark;
  final int delay;
  final bool isCircle;

  @override
  Widget build(BuildContext context) {
    return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: isDark ? AppColors.slateMuted : AppColors.cloud,
            borderRadius: isCircle
                ? null
                : BorderRadius.circular(AppSizes.radiusSm),
            shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
          ),
        )
        .animate(onPlay: (c) => c.repeat())
        .shimmer(
          delay: Duration(milliseconds: delay),
          duration: 1200.ms,
          color: isDark
              ? AppColors.borderDark.withValues(alpha: 0.6)
              : AppColors.snow.withValues(alpha: 0.8),
        );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.spacingMd,
        0,
        AppSizes.spacingMd,
        AppSizes.spacingMd,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSizes.spacingMd),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppColors.error,
              size: 18,
            ),
            const SizedBox(width: AppSizes.spacingSm),
            Expanded(
              child: Text(
                message.replaceAll('AiException: ', ''),
                style: const TextStyle(fontSize: 12, color: AppColors.error),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}
