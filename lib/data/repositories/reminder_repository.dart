import 'package:hive_flutter/hive_flutter.dart';
import '../models/reminder_model.dart';

class ReminderRepository {
  Box<ReminderModel> get _box => Hive.box<ReminderModel>('reminders');

  List<ReminderModel> getAll() {
    final items = _box.values.toList();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  ReminderModel? getById(String id) => _box.get(id);

  Future<void> save(ReminderModel reminder) async {
    await _box.put(reminder.id, reminder);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> deleteAll() async {
    await _box.clear();
  }
}
