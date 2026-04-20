import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import 'cubit/today_cubit.dart';
import 'cubit/today_state.dart';
import 'widgets/add_task_sheet.dart';
import 'widgets/score_header.dart';
import 'widgets/timeline_view.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodayCubit, TodayState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            title: const Text(
              'DayFlow',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: AppTheme.textSecondary),
                onPressed: () => context.push('/settings'),
              ),
            ],
          ),
          body: Column(
            children: [
              const ScoreHeader(),
              const Divider(height: 1, color: Color(0xFF1A1A1A)),
              const Expanded(child: TimelineView()),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => BlocProvider.value(
                value: context.read<TodayCubit>(),
                child: const AddTaskSheet(),
              ),
            ),
            backgroundColor: AppTheme.primary,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }
}
