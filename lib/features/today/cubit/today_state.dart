import 'package:equatable/equatable.dart';
import '../../../data/models/task_log_model.dart';
import '../../../data/models/task_model.dart';

class TodayState extends Equatable {
  final List<TaskModel> tasks;
  final Map<String, TaskLogModel> logs; // keyed by taskId
  final DateTime selectedDate;
  final double dailyScore;
  final bool isLoading;

  const TodayState({
    required this.tasks,
    required this.logs,
    required this.selectedDate,
    required this.dailyScore,
    required this.isLoading,
  });

  factory TodayState.initial() => TodayState(
        tasks: const [],
        logs: const {},
        selectedDate: DateTime.now(),
        dailyScore: 0,
        isLoading: true,
      );

  TodayState copyWith({
    List<TaskModel>? tasks,
    Map<String, TaskLogModel>? logs,
    DateTime? selectedDate,
    double? dailyScore,
    bool? isLoading,
  }) {
    return TodayState(
      tasks: tasks ?? this.tasks,
      logs: logs ?? this.logs,
      selectedDate: selectedDate ?? this.selectedDate,
      dailyScore: dailyScore ?? this.dailyScore,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props =>
      [tasks, logs, selectedDate, dailyScore, isLoading];
}
