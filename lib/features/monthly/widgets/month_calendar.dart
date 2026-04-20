import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../today/cubit/today_cubit.dart';
import '../../../core/router/navigation_service.dart';
import '../cubit/monthly_cubit.dart';
import '../cubit/monthly_state.dart';

class MonthCalendar extends StatelessWidget {
  const MonthCalendar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MonthlyCubit, MonthlyState>(
      builder: (context, state) {
        final cubit = context.read<MonthlyCubit>();
        final month = state.selectedMonth;
        final daysInMonth = AppDateUtils.daysInMonth(month);
        final firstWeekday = DateTime(month.year, month.month, 1).weekday % 7; // 0=Sun
        final now = DateTime.now();

        return Column(
          children: [
            // Month header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: AppTheme.textSecondary),
                    onPressed: cubit.previousMonth,
                  ),
                  Expanded(
                    child: Text(
                      AppDateUtils.toMonthYear(month),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                    onPressed: cubit.nextMonth,
                  ),
                ],
              ),
            ),

            // Day headers
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: const ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa']
                    .map(
                      (d) => Expanded(
                        child: Text(
                          d,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 8),

            // Calendar grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  childAspectRatio: 1,
                ),
                itemCount: firstWeekday + daysInMonth,
                itemBuilder: (context, index) {
                  if (index < firstWeekday) return const SizedBox.shrink();
                  final day = index - firstWeekday + 1;
                  final date = DateTime(month.year, month.month, day);
                  final dateKey = AppDateUtils.toDateKey(date);
                  final isToday = AppDateUtils.isToday(date);
                  final isFuture = date.isAfter(
                    DateTime(now.year, now.month, now.day),
                  );

                  final score = state.dailyScores[dateKey];
                  final dotColor = _dotColor(score, isFuture);

                  return GestureDetector(
                    onTap: () => _onDayTap(context, date),
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: isToday
                            ? Border.all(color: AppTheme.primary, width: 1.5)
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$day',
                            style: TextStyle(
                              color: isToday
                                  ? AppTheme.primary
                                  : AppTheme.textPrimary,
                              fontSize: 13,
                              fontWeight: isToday
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          if (dotColor != null) ...[
                            const SizedBox(height: 2),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: dotColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Color? _dotColor(double? score, bool isFuture) {
    if (isFuture) return null;
    if (score == null) return const Color(0xFF333333);
    if (score >= 80) return AppTheme.success;
    if (score >= 50) return AppTheme.warning;
    return AppTheme.error;
  }

  void _onDayTap(BuildContext context, DateTime date) {
    context.read<TodayCubit>().changeDate(date);
    NavigationService.instance.goToTab(0);
  }
}
