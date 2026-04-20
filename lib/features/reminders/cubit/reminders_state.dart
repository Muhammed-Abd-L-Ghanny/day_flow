import 'package:equatable/equatable.dart';
import '../../../data/models/reminder_model.dart';

class RemindersState extends Equatable {
  final List<ReminderModel> reminders;
  final bool isLoading;

  const RemindersState({required this.reminders, required this.isLoading});

  factory RemindersState.initial() =>
      const RemindersState(reminders: [], isLoading: true);

  RemindersState copyWith({List<ReminderModel>? reminders, bool? isLoading}) {
    return RemindersState(
      reminders: reminders ?? this.reminders,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [reminders, isLoading];
}
