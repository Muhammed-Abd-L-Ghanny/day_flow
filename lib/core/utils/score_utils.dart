import '../../data/models/task_model.dart';
import '../../data/models/task_log_model.dart';

class ScoreUtils {
  /// Score for a single task: 0.0 – 1.0
  static double taskScore(TaskModel task, TaskLogModel? log) {
    if (log == null) return 0.0; // Pending — no log yet
    switch (task.taskType) {
      case 0: // Standard
        return log.status == 1 ? 1.0 : 0.0;
      case 1: // Progress
        if (task.goalValue == null || task.goalValue! <= 0) return 0.0;
        return (log.currentValue / task.goalValue!).clamp(0.0, 1.0);
      case 2: // Detailed
        final done = log.subTasksDone;
        if (done == null || done.isEmpty) return 0.0;
        return done.where((d) => d).length / done.length;
      default:
        return 0.0;
    }
  }

  /// Daily score as percentage 0–100
  static double dailyScore(
    List<TaskModel> tasks,
    Map<String, TaskLogModel> logs,
  ) {
    if (tasks.isEmpty) return 0.0;
    final total = tasks.fold<double>(
      0.0,
      (sum, task) => sum + taskScore(task, logs[task.id]),
    );
    return (total / tasks.length * 100).clamp(0.0, 100.0);
  }

  /// Color bucket for a score percentage
  static ScoreLevel scoreLevel(double score) {
    if (score >= 80) return ScoreLevel.green;
    if (score >= 50) return ScoreLevel.yellow;
    return ScoreLevel.red;
  }
}

enum ScoreLevel { green, yellow, red, grey }
