import 'package:equatable/equatable.dart';

class MonthlyState extends Equatable {
  final DateTime selectedMonth;
  final Map<String, double> dailyScores; // dateKey -> score%
  final double monthlyAverage;
  final String? bestDay; // dateKey
  final double bestDayScore;
  final int currentStreak; // consecutive days >= 80%
  final Map<int, double> categoryCompletion; // category index -> %
  final int totalCompleted;
  final int totalScheduled;
  final bool isLoading;

  const MonthlyState({
    required this.selectedMonth,
    required this.dailyScores,
    required this.monthlyAverage,
    this.bestDay,
    required this.bestDayScore,
    required this.currentStreak,
    required this.categoryCompletion,
    required this.totalCompleted,
    required this.totalScheduled,
    required this.isLoading,
  });

  factory MonthlyState.initial() => MonthlyState(
        selectedMonth: DateTime.now(),
        dailyScores: const {},
        monthlyAverage: 0,
        bestDayScore: 0,
        currentStreak: 0,
        categoryCompletion: const {},
        totalCompleted: 0,
        totalScheduled: 0,
        isLoading: true,
      );

  MonthlyState copyWith({
    DateTime? selectedMonth,
    Map<String, double>? dailyScores,
    double? monthlyAverage,
    String? bestDay,
    double? bestDayScore,
    int? currentStreak,
    Map<int, double>? categoryCompletion,
    int? totalCompleted,
    int? totalScheduled,
    bool? isLoading,
  }) {
    return MonthlyState(
      selectedMonth: selectedMonth ?? this.selectedMonth,
      dailyScores: dailyScores ?? this.dailyScores,
      monthlyAverage: monthlyAverage ?? this.monthlyAverage,
      bestDay: bestDay ?? this.bestDay,
      bestDayScore: bestDayScore ?? this.bestDayScore,
      currentStreak: currentStreak ?? this.currentStreak,
      categoryCompletion: categoryCompletion ?? this.categoryCompletion,
      totalCompleted: totalCompleted ?? this.totalCompleted,
      totalScheduled: totalScheduled ?? this.totalScheduled,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        selectedMonth,
        dailyScores,
        monthlyAverage,
        bestDay,
        bestDayScore,
        currentStreak,
        categoryCompletion,
        totalCompleted,
        totalScheduled,
        isLoading,
      ];
}
