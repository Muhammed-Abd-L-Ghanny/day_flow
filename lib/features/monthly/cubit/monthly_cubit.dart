import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/score_utils.dart';
import '../../../data/models/task_log_model.dart';
import '../../../data/repositories/task_log_repository.dart';
import '../../../data/repositories/task_repository.dart';
import 'monthly_state.dart';

class MonthlyCubit extends Cubit<MonthlyState> {
  final TaskRepository _taskRepo;
  final TaskLogRepository _logRepo;

  MonthlyCubit(this._taskRepo, this._logRepo) : super(MonthlyState.initial()) {
    init();
  }

  Future<void> init() => loadMonth(DateTime.now());

  Future<void> previousMonth() async {
    final m = state.selectedMonth;
    await loadMonth(DateTime(m.year, m.month - 1));
  }

  Future<void> nextMonth() async {
    final m = state.selectedMonth;
    await loadMonth(DateTime(m.year, m.month + 1));
  }

  Future<void> loadMonth(DateTime month) async {
    emit(state.copyWith(isLoading: true, selectedMonth: month));

    final allTasks = _taskRepo.getAllTasks();
    final now = DateTime.now();
    final totalDays = AppDateUtils.daysInMonth(month);

    final dailyScores = <String, double>{};
    int totalCompleted = 0;
    int totalScheduled = 0;
    final catDone = <int, int>{0: 0, 1: 0, 2: 0, 3: 0, 4: 0};
    final catTotal = <int, int>{0: 0, 1: 0, 2: 0, 3: 0, 4: 0};

    for (int day = 1; day <= totalDays; day++) {
      final date = DateTime(month.year, month.month, day);
      // Skip future days
      if (date.isAfter(DateTime(now.year, now.month, now.day))) break;

      final dateKey = AppDateUtils.toDateKey(date);

      // Tasks for this day: recurring + non-recurring with a log
      final tasksForDay = allTasks.where((t) {
        if (t.isRecurring) return true;
        return _logRepo.getLog(t.id, dateKey) != null;
      }).toList();

      if (tasksForDay.isEmpty) continue;

      final logs = <String, TaskLogModel>{};
      for (final task in tasksForDay) {
        final log = _logRepo.getLog(task.id, dateKey);
        if (log != null) logs[task.id] = log;
      }

      final score = ScoreUtils.dailyScore(tasksForDay, logs);
      dailyScores[dateKey] = score;

      for (final task in tasksForDay) {
        catTotal[task.category] = (catTotal[task.category] ?? 0) + 1;
        totalScheduled++;
        final log = logs[task.id];
        if (log?.status == 1) {
          catDone[task.category] = (catDone[task.category] ?? 0) + 1;
          totalCompleted++;
        }
      }
    }

    // Monthly average
    final monthlyAvg = dailyScores.isEmpty
        ? 0.0
        : dailyScores.values.reduce((a, b) => a + b) / dailyScores.length;

    // Best day
    String? bestDay;
    double bestScore = 0;
    dailyScores.forEach((key, score) {
      if (score > bestScore) {
        bestScore = score;
        bestDay = key;
      }
    });

    // Streak: consecutive days with score >= 80% going back from today
    int streak = 0;
    var checkDate = DateTime(now.year, now.month, now.day);
    while (true) {
      final key = AppDateUtils.toDateKey(checkDate);
      final score = dailyScores[key];
      if (score == null || score < 80) break;
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    // Category completion
    final catCompletion = <int, double>{};
    for (int i = 0; i < 5; i++) {
      final total = catTotal[i] ?? 0;
      catCompletion[i] = total > 0 ? (catDone[i] ?? 0) / total * 100 : 0;
    }

    emit(state.copyWith(
      isLoading: false,
      selectedMonth: month,
      dailyScores: dailyScores,
      monthlyAverage: monthlyAvg,
      bestDay: bestDay,
      bestDayScore: bestScore,
      currentStreak: streak,
      categoryCompletion: catCompletion,
      totalCompleted: totalCompleted,
      totalScheduled: totalScheduled,
    ));
  }
}
