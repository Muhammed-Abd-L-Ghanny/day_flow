import 'package:get_it/get_it.dart';
import '../../data/repositories/idea_repository.dart';
import '../../data/repositories/reminder_repository.dart';
import '../../data/repositories/task_log_repository.dart';
import '../../data/repositories/task_repository.dart';
import '../../features/ideas/cubit/ideas_cubit.dart';
import '../../features/monthly/cubit/monthly_cubit.dart';
import '../../features/reminders/cubit/reminders_cubit.dart';
import '../../features/today/cubit/today_cubit.dart';

final getIt = GetIt.instance;

void setupDi() {
  // Repositories — singletons
  getIt.registerLazySingleton<TaskRepository>(() => TaskRepository());
  getIt.registerLazySingleton<TaskLogRepository>(() => TaskLogRepository());
  getIt.registerLazySingleton<IdeaRepository>(() => IdeaRepository());
  getIt.registerLazySingleton<ReminderRepository>(() => ReminderRepository());

  // Cubits — lazy singletons so they survive tab switches
  getIt.registerLazySingleton<TodayCubit>(
    () => TodayCubit(getIt<TaskRepository>(), getIt<TaskLogRepository>()),
  );
  getIt.registerLazySingleton<MonthlyCubit>(
    () => MonthlyCubit(getIt<TaskRepository>(), getIt<TaskLogRepository>()),
  );
  getIt.registerLazySingleton<IdeasCubit>(
    () => IdeasCubit(getIt<IdeaRepository>()),
  );
  getIt.registerLazySingleton<RemindersCubit>(
    () => RemindersCubit(getIt<ReminderRepository>()),
  );
}
