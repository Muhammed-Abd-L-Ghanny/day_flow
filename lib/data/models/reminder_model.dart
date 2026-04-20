import 'package:hive_flutter/hive_flutter.dart';

part 'reminder_model.g.dart';

@HiveType(typeId: 3)
class ReminderModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  bool isDone;

  @HiveField(3)
  DateTime createdAt;

  ReminderModel({
    required this.id,
    required this.title,
    this.isDone = false,
    required this.createdAt,
  });
}
