import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/reminder_model.dart';
import '../../../data/repositories/reminder_repository.dart';
import 'reminders_state.dart';

class RemindersCubit extends Cubit<RemindersState> {
  final ReminderRepository _repo;

  RemindersCubit(this._repo) : super(RemindersState.initial()) {
    load();
  }

  void load() {
    emit(state.copyWith(reminders: _repo.getAll(), isLoading: false));
  }

  Future<void> add(String title) async {
    if (title.trim().isEmpty) return;
    final reminder = ReminderModel(
      id: const Uuid().v4(),
      title: title.trim(),
      isDone: false,
      createdAt: DateTime.now(),
    );
    await _repo.save(reminder);
    load();
  }

  Future<void> update(ReminderModel reminder, String newTitle) async {
    reminder.title = newTitle.trim().isEmpty ? reminder.title : newTitle.trim();
    await _repo.save(reminder);
    load();
  }

  Future<void> toggleDone(String id) async {
    final reminder = _repo.getById(id);
    if (reminder == null) return;
    reminder.isDone = !reminder.isDone;
    await _repo.save(reminder);
    load();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    load();
  }
}
