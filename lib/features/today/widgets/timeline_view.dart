import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/task_model.dart';
import '../cubit/today_cubit.dart';
import '../cubit/today_state.dart';
import 'detailed_task_card.dart';
import 'progress_task_card.dart';
import 'task_card.dart';

class TimelineView extends StatefulWidget {
  const TimelineView({super.key});

  @override
  State<TimelineView> createState() => _TimelineViewState();
}

class _TimelineViewState extends State<TimelineView> {
  bool _anytimeExpanded = true;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodayCubit, TodayState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primary),
          );
        }

        final anytimeTasks =
            state.tasks.where((t) => t.taskTime == null).toList();
        final timedTasks =
            state.tasks.where((t) => t.taskTime != null).toList();

        final now = DateTime.now();
        final isToday = AppDateUtils.isToday(state.selectedDate);

        return ListView(
          padding: const EdgeInsets.only(bottom: 100),
          children: [
            // Anytime section
            if (anytimeTasks.isNotEmpty) ...[
              _AnytimeHeader(
                count: anytimeTasks.length,
                expanded: _anytimeExpanded,
                onToggle: () =>
                    setState(() => _anytimeExpanded = !_anytimeExpanded),
              ),
              if (_anytimeExpanded)
                ...anytimeTasks
                    .map((t) => _buildCard(context, t, state)),
              const SizedBox(height: 8),
            ],

            // Hour rows 06:00 – 23:00
            for (int hour = 6; hour <= 23; hour++) ...[
              // NOW line before this hour
              if (isToday &&
                  now.hour == hour &&
                  now.minute < 30)
                _NowLine(time: now),

              _HourRow(
                hour: hour,
                tasks: timedTasks
                    .where((t) {
                      final (h, _) = AppDateUtils.parseTaskTime(t.taskTime!);
                      return h == hour;
                    })
                    .toList(),
                state: state,
              ),

              // NOW line after this hour (past the half-hour mark)
              if (isToday &&
                  now.hour == hour &&
                  now.minute >= 30)
                _NowLine(time: now),
            ],
          ],
        );
      },
    );
  }

  Widget _buildCard(BuildContext context, TaskModel task, TodayState state) {
    final log = state.logs[task.id];
    return switch (task.taskType) {
      1 => ProgressTaskCard(task: task, log: log),
      2 => DetailedTaskCard(task: task, log: log),
      _ => TaskCard(task: task, log: log),
    };
  }
}

class _AnytimeHeader extends StatelessWidget {
  final int count;
  final bool expanded;
  final VoidCallback onToggle;

  const _AnytimeHeader({
    required this.count,
    required this.expanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            const Text(
              'Anytime',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                ),
              ),
            ),
            const Spacer(),
            Icon(
              expanded ? Icons.expand_less : Icons.expand_more,
              color: AppTheme.textSecondary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _HourRow extends StatelessWidget {
  final int hour;
  final List<TaskModel> tasks;
  final TodayState state;

  const _HourRow({
    required this.hour,
    required this.tasks,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 52,
          child: Padding(
            padding: const EdgeInsets.only(top: 12, left: 8),
            child: Text(
              AppDateUtils.formatHour(hour),
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              if (tasks.isEmpty)
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
                  color: const Color(0xFF1A1A1A),
                )
              else
                ...tasks.map((t) => _buildCard(context, t)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCard(BuildContext context, TaskModel task) {
    final log = state.logs[task.id];
    return switch (task.taskType) {
      1 => ProgressTaskCard(task: task, log: log),
      2 => DetailedTaskCard(task: task, log: log),
      _ => TaskCard(task: task, log: log),
    };
  }
}

class _NowLine extends StatelessWidget {
  final DateTime time;
  const _NowLine({required this.time});

  @override
  Widget build(BuildContext context) {
    final timeStr =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          const SizedBox(width: 52),
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppTheme.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 1.5,
                    color: AppTheme.secondary,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    timeStr,
                    style: const TextStyle(
                      color: AppTheme.secondary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
