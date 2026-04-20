import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/di/injection.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/idea_model.dart';
import '../../data/models/task_log_model.dart';
import '../../data/models/task_model.dart';
import '../../data/repositories/idea_repository.dart';
import '../../data/repositories/task_log_repository.dart';
import '../../data/repositories/task_repository.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _notificationsEnabled;

  @override
  void initState() {
    super.initState();
    final box = Hive.box<dynamic>('settings');
    _notificationsEnabled = box.get('notificationsEnabled', defaultValue: true) as bool;
  }

  void _toggleNotifications(bool value) async {
    setState(() => _notificationsEnabled = value);
    await Hive.box<dynamic>('settings').put('notificationsEnabled', value);
    if (!value) {
      await NotificationService.instance.cancelAll();
    }
  }

  Future<void> _exportData() async {
    try {
      final taskRepo = getIt<TaskRepository>();
      final logRepo = getIt<TaskLogRepository>();
      final ideaRepo = getIt<IdeaRepository>();

      final export = {
        'exportedAt': DateTime.now().toIso8601String(),
        'tasks': taskRepo.getAllTasks().map((t) => t.toMap()).toList(),
        'logs': logRepo.getAllLogs().map((l) => l.toMap()).toList(),
        'ideas': ideaRepo.getAllIdeas().map((i) => i.toMap()).toList(),
      };

      final json = const JsonEncoder.withIndent('  ').convert(export);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/dayflow_export.json');
      await file.writeAsString(json);

      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'DayFlow Export',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  Future<void> _importData() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.single.path == null) return;

      final file = File(result.files.single.path!);
      final content = await file.readAsString();
      final data = jsonDecode(content) as Map<String, dynamic>;

      final taskRepo = getIt<TaskRepository>();
      final logRepo = getIt<TaskLogRepository>();
      final ideaRepo = getIt<IdeaRepository>();

      if (data['tasks'] != null) {
        for (final t in data['tasks'] as List) {
          await taskRepo.save(TaskModel.fromMap(t as Map<String, dynamic>));
        }
      }
      if (data['logs'] != null) {
        for (final l in data['logs'] as List) {
          await logRepo.save(TaskLogModel.fromMap(l as Map<String, dynamic>));
        }
      }
      if (data['ideas'] != null) {
        for (final i in data['ideas'] as List) {
          await ideaRepo.save(IdeaModel.fromMap(i as Map<String, dynamic>));
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Import successful!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textSecondary),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        children: [
          _SectionHeader('Notifications'),
          _SettingsTile(
            leading: Icons.notifications_outlined,
            title: 'Enable Reminders',
            subtitle: 'Receive task reminder notifications',
            trailing: Switch(
              value: _notificationsEnabled,
              onChanged: _toggleNotifications,
            ),
          ),

          _SectionHeader('Data'),
          _SettingsTile(
            leading: Icons.upload_outlined,
            title: 'Export JSON',
            subtitle: 'Share all tasks, logs and ideas',
            onTap: _exportData,
          ),
          _SettingsTile(
            leading: Icons.download_outlined,
            title: 'Import JSON',
            subtitle: 'Merge data from a backup file',
            onTap: _importData,
          ),

          _SectionHeader('About'),
          const _SettingsTile(
            leading: Icons.info_outline,
            title: 'DayFlow',
            subtitle: 'Version 1.0.0',
          ),
          const _SettingsTile(
            leading: Icons.code,
            title: 'Built with Flutter',
            subtitle: 'Personal life management — fully local',
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: AppTheme.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(leading, color: AppTheme.primary, size: 20),
      ),
      title: Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15)),
      subtitle: subtitle != null
          ? Text(subtitle!, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13))
          : null,
      trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right, color: AppTheme.textSecondary) : null),
      onTap: onTap,
    );
  }
}
