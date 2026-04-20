import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';

class TaskRepository {
  Box<TaskModel> get _box => Hive.box<TaskModel>('tasks');

  List<TaskModel> getAllTasks() => _box.values.toList();

  TaskModel? getById(String id) => _box.get(id);

  Future<void> save(TaskModel task) async {
    await _box.put(task.id, task);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> deleteAll() async {
    await _box.clear();
  }
}
