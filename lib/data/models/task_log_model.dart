import 'package:hive_flutter/hive_flutter.dart';

part 'task_log_model.g.dart';

@HiveType(typeId: 1)
class TaskLogModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String taskId;

  @HiveField(2)
  String date; // "yyyy-MM-dd"

  @HiveField(3)
  int status; // 0=Pending 1=Done 2=Skipped

  @HiveField(4)
  double currentValue; // for progress tasks

  @HiveField(5)
  List<bool>? subTasksDone; // for detailed tasks

  @HiveField(6)
  int streakCount; // streak at time of completion

  TaskLogModel({
    required this.id,
    required this.taskId,
    required this.date,
    required this.status,
    required this.currentValue,
    this.subTasksDone,
    required this.streakCount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'taskId': taskId,
      'date': date,
      'status': status,
      'currentValue': currentValue,
      'subTasksDone': subTasksDone,
      'streakCount': streakCount,
    };
  }

  factory TaskLogModel.fromMap(Map<String, dynamic> map) {
    return TaskLogModel(
      id: map['id'] as String,
      taskId: map['taskId'] as String,
      date: map['date'] as String,
      status: map['status'] as int,
      currentValue: (map['currentValue'] as num).toDouble(),
      subTasksDone: (map['subTasksDone'] as List?)?.cast<bool>(),
      streakCount: map['streakCount'] as int? ?? 0,
    );
  }
}
