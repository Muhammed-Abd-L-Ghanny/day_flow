import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/category_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/task_log_model.dart';
import '../../../data/models/task_model.dart';
import '../cubit/today_cubit.dart';
import 'add_task_sheet.dart';

enum _Action { markDone, skip, edit, delete }

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final TaskLogModel? log;

  const TaskCard({super.key, required this.task, required this.log});

  @override
  Widget build(BuildContext context) {
    final isDone = log?.status == 1;
    final isSkipped = log?.status == 2;
    final streak = log?.streakCount ?? 0;
    final catColor = CategoryColors.forCategory(task.category);
    final cubit = context.read<TodayCubit>();

    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: _DeleteBackground(),
      onDismissed: (_) => cubit.deleteTask(task.id),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(12),
          border: Border(left: BorderSide(color: catColor, width: 4)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Row(
            children: [
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: TextStyle(
                              color: isSkipped
                                  ? AppTheme.textSecondary
                                  : AppTheme.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              decoration: isDone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              decorationColor: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                        if (task.isRecurring && streak > 0)
                          _StreakBadge(streak: streak),
                      ],
                    ),
                    if (isSkipped)
                      const Text(
                        'Skipped',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  if (!isDone) cubit.markDone(task.id);
                },
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone ? AppTheme.success : Colors.transparent,
                    border: Border.all(
                      color: isDone ? AppTheme.success : AppTheme.textSecondary,
                      width: 2,
                    ),
                  ),
                  child: isDone
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
              ),
              _CardMenu(
                task: task,
                cubit: cubit,
                onEdit: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => BlocProvider.value(
                    value: cubit,
                    child: AddTaskSheet(existingTask: task),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StreakBadge extends StatelessWidget {
  final int streak;
  const _StreakBadge({required this.streak});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text('🔥 $streak', style: const TextStyle(fontSize: 12)),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.error,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      child: const Icon(Icons.delete_outline, color: Colors.white),
    );
  }
}

class _CardMenu extends StatelessWidget {
  final TaskModel task;
  final TodayCubit cubit;
  final VoidCallback onEdit;

  const _CardMenu({required this.task, required this.cubit, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_Action>(
      icon: const Icon(Icons.more_vert, color: AppTheme.textSecondary, size: 20),
      color: AppTheme.surface,
      onSelected: (action) {
        switch (action) {
          case _Action.markDone:
            cubit.markDone(task.id);
          case _Action.skip:
            cubit.markSkipped(task.id);
          case _Action.edit:
            onEdit();
          case _Action.delete:
            cubit.deleteTask(task.id);
        }
      },
      itemBuilder: (_) => [
        _menuItem(_Action.markDone, Icons.check_circle_outline, AppTheme.success, 'Mark Done'),
        _menuItem(_Action.skip, Icons.skip_next, AppTheme.warning, 'Skip'),
        _menuItem(_Action.edit, Icons.edit_outlined, AppTheme.primary, 'Edit'),
        _menuItem(_Action.delete, Icons.delete_outline, AppTheme.error, 'Delete'),
      ],
    );
  }

  PopupMenuItem<_Action> _menuItem(
      _Action value, IconData icon, Color color, String label) {
    return PopupMenuItem(
      value: value,
      child: Row(children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 10),
        Text(label,
            style: TextStyle(
                color: value == _Action.delete ? AppTheme.error : AppTheme.textPrimary)),
      ]),
    );
  }
}
