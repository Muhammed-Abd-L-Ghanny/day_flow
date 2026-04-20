import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/task_log_model.dart';
import '../models/task_model.dart';

class TaskLogRepository {
  Box<TaskLogModel> get _box => Hive.box<TaskLogModel>('task_logs');

  String _key(String taskId, String dateKey) => '${taskId}_$dateKey';

  TaskLogModel? getLog(String taskId, String dateKey) =>
      _box.get(_key(taskId, dateKey));

  List<TaskLogModel> getLogsForDate(String dateKey) =>
      _box.values.where((l) => l.date == dateKey).toList();

  List<TaskLogModel> getLogsForTask(String taskId) =>
      _box.values.where((l) => l.taskId == taskId).toList();

  List<TaskLogModel> getAllLogs() => _box.values.toList();

  Future<void> save(TaskLogModel log) async {
    await _box.put(_key(log.taskId, log.date), log);
  }

  Future<void> ensureLogExists(
    String taskId,
    String dateKey,
    TaskModel task,
  ) async {
    final key = _key(taskId, dateKey);
    if (_box.get(key) == null) {
      final log = TaskLogModel(
        id: const Uuid().v4(),
        taskId: taskId,
        date: dateKey,
        status: 0,
        currentValue: 0.0,
        subTasksDone: task.taskType == 2
            ? List.filled(task.subTaskTitles?.length ?? 0, false)
            : null,
        streakCount: 0,
      );
      await _box.put(key, log);
    }
  }

  Future<void> deleteLogsForTask(String taskId) async {
    final keys = _box.keys
        .whereType<String>()
        .where((k) => k.startsWith('${taskId}_'))
        .toList();
    await _box.deleteAll(keys);
  }

  Future<void> deleteAll() async {
    await _box.clear();
  }

  /// Compute streak for a task up to (and including) a given dateKey.
  int computeStreak(String taskId, String dateKey, String previousDateKey) {
    final prevLog = getLog(taskId, previousDateKey);
    if (prevLog != null && prevLog.status == 1) {
      return prevLog.streakCount + 1;
    }
    return 1;
  }
}
