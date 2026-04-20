import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_theme.dart';
import 'cubit/monthly_cubit.dart';
import 'cubit/monthly_state.dart';
import 'widgets/month_calendar.dart';
import 'widgets/monthly_stats.dart';

class MonthlyScreen extends StatelessWidget {
  const MonthlyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MonthlyCubit, MonthlyState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            title: const Text(
              'Monthly',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
          body: const Column(
            children: [
              MonthCalendar(),
              Divider(height: 1, color: Color(0xFF1A1A1A)),
              Expanded(child: MonthlyStats()),
            ],
          ),
        );
      },
    );
  }
}
