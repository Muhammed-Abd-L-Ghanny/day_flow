import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/score_utils.dart';
import '../../../data/models/task_log_model.dart';
import '../../../data/models/task_model.dart';
import '../../../data/repositories/task_log_repository.dart';
import '../../../data/repositories/task_repository.dart';
import 'today_state.dart';

class TodayCubit extends Cubit<TodayState> {
  final TaskRepository _taskRepo;
  final TaskLogRepository _logRepo;

  TodayCubit(this._taskRepo, this._logRepo) : super(TodayState.initial()) {
    init();
  }

  Future<void> init() => loadForDate(DateTime.now());

  Future<void> changeDate(DateTime date) => loadForDate(date);

  Future<void> loadForDate(DateTime date) async {
    emit(state.copyWith(isLoading: true, selectedDate: date));

    final allTasks = _taskRepo.getAllTasks();
    final dateKey = AppDateUtils.toDateKey(date);
    final today = AppDateUtils.startOfDay(DateTime.now());
    final selected = AppDateUtils.startOfDay(date);

    // Ensure recurring tasks have logs for selected date (today or future)
    if (!selected.isBefore(today)) {
      for (final task in allTasks.where((t) => t.isRecurring)) {
        await _logRepo.ensureLogExists(task.id, dateKey, task);
      }
    }

    // Determine which tasks appear on this date:
    // - Recurring tasks: always
    // - Non-recurring: created on this date, or has a log for this date
    final tasks = allTasks.where((t) {
      if (t.isRecurring) return true;
      if (AppDateUtils.isSameDay(t.createdAt, date)) return true;
      return _logRepo.getLog(t.id, dateKey) != null;
    }).toList();

    // Sort by time
    tasks.sort((a, b) {
      if (a.taskTime == null && b.taskTime == null) return 0;
      if (a.taskTime == null) return -1;
      if (b.taskTime == null) return 1;
      return a.taskTime!.compareTo(b.taskTime!);
    });

    final logs = <String, TaskLogModel>{};
    for (final task in tasks) {
      final log = _logRepo.getLog(task.id, dateKey);
      if (log != null) logs[task.id] = log;
    }

    final score = ScoreUtils.dailyScore(tasks, logs);

    emit(state.copyWith(
      tasks: tasks,
      logs: logs,
      selectedDate: date,
      dailyScore: score,
      isLoading: false,
    ));
  }

  Future<void> addTask(TaskModel task) async {
    await _taskRepo.save(task);
    final dateKey = AppDateUtils.toDateKey(state.selectedDate);
    await _logRepo.ensureLogExists(task.id, dateKey, task);

    if (task.reminderEnabled && task.taskTime != null) {
      await NotificationService.instance.scheduleTaskReminder(
        id: NotificationService.instance.notifId(task.id),
        title: task.title,
        taskTime: task.taskTime!,
        isRecurring: task.isRecurring,
      );
    }
    await _reload();
  }

  Future<void> updateTask(TaskModel task) async {
    await _taskRepo.save(task);
    final notifId = NotificationService.instance.notifId(task.id);
    await NotificationService.instance.cancelNotification(notifId);
    if (task.reminderEnabled && task.taskTime != null) {
      await NotificationService.instance.scheduleTaskReminder(
        id: notifId,
        title: task.title,
        taskTime: task.taskTime!,
        isRecurring: task.isRecurring,
      );
    }
    await _reload();
  }

  Future<void> deleteTask(String taskId) async {
    final task = _findTask(taskId);
    try {
      await _taskRepo.delete(taskId);
      await _logRepo.deleteLogsForTask(taskId);
      if (task != null && task.reminderEnabled && task.taskTime != null) {
        try {
          await NotificationService.instance.cancelNotification(
            NotificationService.instance.notifId(taskId),
          );
        } catch (_) {}
      }
    } finally {
      await _reload();
    }
  }

  Future<void> markDone(String taskId) async {
    final task = _findTask(taskId);
    if (task == null) return;
    final dateKey = AppDateUtils.toDateKey(state.selectedDate);
    final previousDateKey = AppDateUtils.toDateKey(
      AppDateUtils.previousDay(state.selectedDate),
    );

    var log = state.logs[taskId] ??
        TaskLogModel(
          id: const Uuid().v4(),
          taskId: taskId,
          date: dateKey,
          status: 0,
          currentValue: 0,
          subTasksDone: task.taskType == 2
              ? List.filled(task.subTaskTitles?.length ?? 0, false)
              : null,
          streakCount: 0,
        );

    final streak = task.isRecurring
        ? _logRepo.computeStreak(taskId, dateKey, previousDateKey)
        : 1;

    log
      ..status = 1
      ..streakCount = streak;

    if (task.taskType == 1) log.currentValue = task.goalValue ?? 0;
    if (task.taskType == 2) {
      log.subTasksDone =
          List.filled(task.subTaskTitles?.length ?? 0, true);
    }

    await _logRepo.save(log);

    if (task.reminderEnabled && task.taskTime != null) {
      await NotificationService.instance.cancelNotification(
        NotificationService.instance.notifId(taskId),
      );
    }
    await _reload();
  }

  Future<void> markSkipped(String taskId) async {
    final task = _findTask(taskId);
    if (task == null) return;
    final dateKey = AppDateUtils.toDateKey(state.selectedDate);

    var log = state.logs[taskId] ??
        TaskLogModel(
          id: const Uuid().v4(),
          taskId: taskId,
          date: dateKey,
          status: 0,
          currentValue: 0,
          subTasksDone: null,
          streakCount: 0,
        );

    log
      ..status = 2
      ..streakCount = 0;

    await _logRepo.save(log);
    await _reload();
  }

  Future<void> updateProgress(String taskId, double value) async {
    final task = _findTask(taskId);
    if (task == null) return;
    final dateKey = AppDateUtils.toDateKey(state.selectedDate);
    final previousDateKey = AppDateUtils.toDateKey(
      AppDateUtils.previousDay(state.selectedDate),
    );

    var log = state.logs[taskId] ??
        TaskLogModel(
          id: const Uuid().v4(),
          taskId: taskId,
          date: dateKey,
          status: 0,
          currentValue: 0,
          subTasksDone: null,
          streakCount: 0,
        );

    log.currentValue = value;

    final goal = task.goalValue ?? 0;
    if (goal > 0 && value >= goal) {
      log.status = 1;
      log.streakCount = task.isRecurring
          ? _logRepo.computeStreak(taskId, dateKey, previousDateKey)
          : 1;
    } else {
      log.status = 0;
    }

    await _logRepo.save(log);
    await _reload();
  }

  Future<void> toggleSubTask(String taskId, int index) async {
    final task = _findTask(taskId);
    if (task == null) return;
    final dateKey = AppDateUtils.toDateKey(state.selectedDate);
    final previousDateKey = AppDateUtils.toDateKey(
      AppDateUtils.previousDay(state.selectedDate),
    );

    var log = state.logs[taskId] ??
        TaskLogModel(
          id: const Uuid().v4(),
          taskId: taskId,
          date: dateKey,
          status: 0,
          currentValue: 0,
          subTasksDone:
              List.filled(task.subTaskTitles?.length ?? 0, false),
          streakCount: 0,
        );

    final done = List<bool>.from(
      log.subTasksDone ?? List.filled(task.subTaskTitles?.length ?? 0, false),
    );
    if (index < done.length) done[index] = !done[index];
    log.subTasksDone = done;

    if (done.isNotEmpty && done.every((d) => d)) {
      log.status = 1;
      log.streakCount = task.isRecurring
          ? _logRepo.computeStreak(taskId, dateKey, previousDateKey)
          : 1;
    } else {
      log.status = 0;
    }

    await _logRepo.save(log);
    await _reload();
  }

  // ── helpers ──────────────────────────────────────────────────────────────

  TaskModel? _findTask(String taskId) {
    try {
      return state.tasks.firstWhere((t) => t.id == taskId);
    } catch (_) {
      return _taskRepo.getById(taskId);
    }
  }

  Future<void> _reload() async {
    final date = state.selectedDate;
    final allTasks = _taskRepo.getAllTasks();
    final dateKey = AppDateUtils.toDateKey(date);
    final today = AppDateUtils.startOfDay(DateTime.now());
    final selected = AppDateUtils.startOfDay(date);

    if (!selected.isBefore(today)) {
      for (final task in allTasks.where((t) => t.isRecurring)) {
        await _logRepo.ensureLogExists(task.id, dateKey, task);
      }
    }

    final tasks = allTasks.where((t) {
      if (t.isRecurring) return true;
      if (AppDateUtils.isSameDay(t.createdAt, date)) return true;
      return _logRepo.getLog(t.id, dateKey) != null;
    }).toList();

    tasks.sort((a, b) {
      if (a.taskTime == null && b.taskTime == null) return 0;
      if (a.taskTime == null) return -1;
      if (b.taskTime == null) return 1;
      return a.taskTime!.compareTo(b.taskTime!);
    });

    final logs = <String, TaskLogModel>{};
    for (final task in tasks) {
      final log = _logRepo.getLog(task.id, dateKey);
      if (log != null) logs[task.id] = log;
    }

    final score = ScoreUtils.dailyScore(tasks, logs);

    emit(state.copyWith(
      tasks: tasks,
      logs: logs,
      dailyScore: score,
      isLoading: false,
    ));
  }
}
