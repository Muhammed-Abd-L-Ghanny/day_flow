// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_log_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TaskLogModelAdapter extends TypeAdapter<TaskLogModel> {
  @override
  final int typeId = 1;

  @override
  TaskLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskLogModel(
      id: fields[0] as String,
      taskId: fields[1] as String,
      date: fields[2] as String,
      status: fields[3] as int,
      currentValue: fields[4] as double,
      subTasksDone: (fields[5] as List?)?.cast<bool>(),
      streakCount: fields[6] as int,
    );
  }

  @override
  void write(BinaryWriter writer, TaskLogModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.taskId)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.status)
      ..writeByte(4)
      ..write(obj.currentValue)
      ..writeByte(5)
      ..write(obj.subTasksDone)
      ..writeByte(6)
      ..write(obj.streakCount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskLogModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
