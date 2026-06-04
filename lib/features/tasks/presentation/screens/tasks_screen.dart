import 'package:aiproductivityapp/features/tasks/data/providers/task_repository_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/injection.dart';
import '../../../../core/utils/connectivity_service.dart';
import '../../domain/entities/task_entity.dart';
import '../controllers/tasks_controller.dart';
import '../providers/tasks_providers.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';
import 'task_details_screen.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  DateTime _selectedDate = DateTime.now();
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _listenConnectivity();
  }

  void _listenConnectivity() {
    sl<ConnectivityService>().onStatusChanged.listen((results) {
      final online =
          results.isNotEmpty &&
          !results.every((r) => r == ConnectivityResult.none);
      if (mounted) setState(() => _isOnline = online);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.obsidian : AppColors.pearl,
      body: SafeArea(
        child: Column(
          children: [
            _Header(isOnline: _isOnline).animate().fadeIn(duration: 400.ms),
            const SizedBox(height: AppSizes.spacingMd),
            _DatePicker(
              selectedDate: _selectedDate,
              onDateSelected: (date) => setState(() => _selectedDate = date),
            ).animate().fadeIn(delay: 80.ms, duration: 400.ms),
            const SizedBox(height: AppSizes.spacingMd),
            _TabBar(
              controller: _tabController,
            ).animate().fadeIn(delay: 140.ms, duration: 400.ms),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _TaskList(
                    key: const ValueKey('pending'),
                    filterCompleted: false,
                    selectedDate: _selectedDate,
                  ),
                  _TaskList(
                    key: const ValueKey('completed'),
                    filterCompleted: true,
                    selectedDate: _selectedDate,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton:
          FloatingActionButton.extended(
            onPressed: () => _openAddTask(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New Task'),
          ).animate().scale(
            delay: 300.ms,
            duration: 350.ms,
            curve: Curves.elasticOut,
          ),
    );
  }

  void _openAddTask(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddTaskScreen(),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.isOnline});

  final bool isOnline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.spacingMd,
        AppSizes.spacingMd,
        AppSizes.spacingMd,
        0,
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.electricBlue, AppColors.neonAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppColors.snow,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSizes.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_greeting(), style: theme.textTheme.bodySmall),
                Text('My Tasks', style: theme.textTheme.titleLarge),
              ],
            ),
          ),
          _SyncIndicator(isOnline: isOnline),
        ],
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

class _SyncIndicator extends StatelessWidget {
  const _SyncIndicator({required this.isOnline});

  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    final color = isOnline ? AppColors.success : AppColors.warning;
    final label = isOnline ? 'Synced' : 'Offline';

    return AnimatedContainer(
      duration: 400.ms,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spacingMd,
        vertical: AppSizes.spacingXs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: 400.ms,
            width: 7,
            height: 7,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DatePicker extends StatelessWidget {
  const _DatePicker({required this.selectedDate, required this.onDateSelected});

  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final today = DateTime.now();
    final days = List.generate(14, (i) => today.add(Duration(days: i - 3)));

    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.spacingMd),
        itemCount: days.length,
        itemBuilder: (context, index) {
          final date = days[index];
          final isSelected = _isSameDay(date, selectedDate);
          final isToday = _isSameDay(date, today);

          return GestureDetector(
            onTap: () => onDateSelected(date),
            child: AnimatedContainer(
              duration: 200.ms,
              margin: const EdgeInsets.only(right: AppSizes.spacingSm),
              width: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [AppColors.electricBlue, AppColors.neonAccent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isSelected
                    ? null
                    : isDark
                    ? AppColors.graphiteRich
                    : AppColors.snow,
                border: isSelected
                    ? null
                    : Border.all(
                        color: isToday
                            ? AppColors.electricBlue.withValues(alpha: 0.6)
                            : isDark
                            ? AppColors.borderDark
                            : AppColors.borderLight,
                      ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('EEE').format(date).substring(0, 1),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? AppColors.snow
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? AppColors.snow
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSizes.spacingMd),
      decoration: BoxDecoration(
        color: isDark ? AppColors.graphiteRich : AppColors.mist,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: TabBar(
        controller: controller,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd - 2),
          gradient: const LinearGradient(
            colors: [AppColors.electricBlue, AppColors.neonAccent],
          ),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: AppColors.snow,
        unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        tabs: const [
          Tab(text: 'Pending'),
          Tab(text: 'Completed'),
        ],
      ),
    );
  }
}

class _TaskList extends ConsumerWidget {
  const _TaskList({
    super.key,
    required this.filterCompleted,
    required this.selectedDate,
  });

  final bool filterCompleted;
  final DateTime selectedDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksStreamProvider);
    final repository = ref.read(taskRepositoryProvider);

    return tasksAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Text(
          'Something went wrong',
          style: TextStyle(color: AppColors.error),
        ),
      ),
      data: (tasks) {
        final filtered = tasks
            .where((t) => t.isCompleted == filterCompleted)
            .toList();

        if (filtered.isEmpty) {
          return _EmptyState(isCompleted: filterCompleted);
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.spacingMd,
            AppSizes.spacingMd,
            AppSizes.spacingMd,
            100,
          ),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final task = filtered[index];
            return Dismissible(
              key: ValueKey(task.id),
              direction: DismissDirection.endToStart,
              background: _DismissBackground(),
              onDismissed: (_) async {
                await repository.deleteTask(task.id);
              },
              child: TaskCard(
                task: task,
                animationIndex: index,
                onToggle: () async {
                  final updatedTask = task.copyWith(
                    isCompleted: !task.isCompleted,
                  );
                  await repository.saveTask(updatedTask);
                },
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TaskDetailsScreen(task: task),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _DismissBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSizes.spacingLg),
      child: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isCompleted});

  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCompleted
                ? Icons.check_circle_outline_rounded
                : Icons.task_alt_rounded,
            size: 56,
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
          ),
          const SizedBox(height: AppSizes.spacingMd),
          Text(
            isCompleted ? 'No completed tasks' : 'All tasks done!',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.9, 0.9));
  }
}
