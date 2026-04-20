// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 0;

  @override
  TaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskModel(
      id: fields[0] as String,
      title: fields[1] as String,
      category: fields[2] as int,
      taskType: fields[3] as int,
      taskTime: fields[4] as String?,
      isRecurring: fields[5] as bool,
      createdAt: fields[6] as DateTime,
      goalValue: fields[7] as double?,
      goalUnit: fields[8] as String?,
      subTaskIds: (fields[9] as List?)?.cast<String>(),
      subTaskTitles: (fields[10] as List?)?.cast<String>(),
      reminderEnabled: fields[11] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.taskType)
      ..writeByte(4)
      ..write(obj.taskTime)
      ..writeByte(5)
      ..write(obj.isRecurring)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.goalValue)
      ..writeByte(8)
      ..write(obj.goalUnit)
      ..writeByte(9)
      ..write(obj.subTaskIds)
      ..writeByte(10)
      ..write(obj.subTaskTitles)
      ..writeByte(11)
      ..write(obj.reminderEnabled);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
