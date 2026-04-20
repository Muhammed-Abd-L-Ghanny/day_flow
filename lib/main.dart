import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/di/injection.dart';
import 'core/notifications/notification_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/models/idea_model.dart';
import 'data/models/reminder_model.dart';
import 'data/models/task_log_model.dart';
import 'data/models/task_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(TaskModelAdapter());
  Hive.registerAdapter(TaskLogModelAdapter());
  Hive.registerAdapter(IdeaModelAdapter());
  Hive.registerAdapter(ReminderModelAdapter());
  await Hive.openBox<TaskModel>('tasks');
  await Hive.openBox<TaskLogModel>('task_logs');
  await Hive.openBox<IdeaModel>('ideas');
  await Hive.openBox<ReminderModel>('reminders');
  await Hive.openBox<dynamic>('settings');

  await NotificationService.instance.init();
  setupDi();

  runApp(const DayFlowApp());
}

class DayFlowApp extends StatelessWidget {
  const DayFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'DayFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: appRouter,
    );
  }
}


