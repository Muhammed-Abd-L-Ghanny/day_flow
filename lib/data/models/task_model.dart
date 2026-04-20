import 'package:hive_flutter/hive_flutter.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  int category; // 0=Health 1=Work 2=Personal 3=Learning 4=Other

  @HiveField(3)
  int taskType; // 0=Standard 1=Progress 2=Detailed

  @HiveField(4)
  String? taskTime; // "HH:mm" nullable

  @HiveField(5)
  bool isRecurring;

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  double? goalValue;

  @HiveField(8)
  String? goalUnit;

  @HiveField(9)
  List<String>? subTaskIds;

  @HiveField(10)
  List<String>? subTaskTitles;

  @HiveField(11)
  bool reminderEnabled;

  TaskModel({
    required this.id,
    required this.title,
    required this.category,
    required this.taskType,
    this.taskTime,
    required this.isRecurring,
    required this.createdAt,
    this.goalValue,
    this.goalUnit,
    this.subTaskIds,
    this.subTaskTitles,
    this.reminderEnabled = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'taskType': taskType,
      'taskTime': taskTime,
      'isRecurring': isRecurring,
      'createdAt': createdAt.toIso8601String(),
      'goalValue': goalValue,
      'goalUnit': goalUnit,
      'subTaskIds': subTaskIds,
      'subTaskTitles': subTaskTitles,
      'reminderEnabled': reminderEnabled,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'] as String,
      title: map['title'] as String,
      category: map['category'] as int,
      taskType: map['taskType'] as int,
      taskTime: map['taskTime'] as String?,
      isRecurring: map['isRecurring'] as bool,
      createdAt: DateTime.parse(map['createdAt'] as String),
      goalValue: (map['goalValue'] as num?)?.toDouble(),
      goalUnit: map['goalUnit'] as String?,
      subTaskIds: (map['subTaskIds'] as List?)?.cast<String>(),
      subTaskTitles: (map['subTaskTitles'] as List?)?.cast<String>(),
      reminderEnabled: map['reminderEnabled'] as bool? ?? false,
    );
  }
}
