import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/category_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/task_model.dart';
import '../cubit/today_cubit.dart';

class AddTaskSheet extends StatefulWidget {
  final TaskModel? existingTask;
  const AddTaskSheet({super.key, this.existingTask});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _titleCtrl = TextEditingController();
  final _goalValueCtrl = TextEditingController();
  final _goalUnitCtrl = TextEditingController();
  final _newSubTaskCtrl = TextEditingController();

  int _taskType = 0; // 0=Standard 1=Progress 2=Detailed
  int _category = 0;
  TimeOfDay? _selectedTime;
  bool _isRecurring = false;
  bool _reminderEnabled = false;
  List<String> _subTaskTitles = [];

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTask;
    if (t != null) {
      _titleCtrl.text = t.title;
      _taskType = t.taskType;
      _category = t.category;
      _isRecurring = t.isRecurring;
      _reminderEnabled = t.reminderEnabled;
      _goalValueCtrl.text = t.goalValue?.toString() ?? '';
      _goalUnitCtrl.text = t.goalUnit ?? 'units';
      _subTaskTitles = List<String>.from(t.subTaskTitles ?? []);
      if (t.taskTime != null) {
        final (h, m) = _parseTime(t.taskTime!);
        _selectedTime = TimeOfDay(hour: h, minute: m);
      }
    } else {
      _goalUnitCtrl.text = 'units';
    }
  }

  (int, int) _parseTime(String s) {
    final p = s.split(':');
    return (int.parse(p[0]), int.parse(p[1]));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _goalValueCtrl.dispose();
    _goalUnitCtrl.dispose();
    _newSubTaskCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.textSecondary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Title bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    _isEditing ? 'Edit Task' : 'New Task',
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _save,
                    child: const Text(
                      'Save',
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFF1A1A1A)),
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.all(16),
                children: [
                  // Title
                  TextField(
                    controller: _titleCtrl,
                    style: const TextStyle(color: AppTheme.textPrimary),
                    decoration: const InputDecoration(
                      labelText: 'Task title *',
                      hintText: 'What do you want to do?',
                    ),
                    autofocus: !_isEditing,
                  ),
                  const SizedBox(height: 20),

                  // Task type
                  const _SectionLabel('Task Type'),
                  const SizedBox(height: 8),
                  _TypeToggle(
                    selected: _taskType,
                    onChanged: (v) => setState(() => _taskType = v),
                  ),
                  const SizedBox(height: 20),

                  // Category
                  const _SectionLabel('Category'),
                  const SizedBox(height: 8),
                  _CategoryPicker(
                    selected: _category,
                    onChanged: (v) => setState(() => _category = v),
                  ),
                  const SizedBox(height: 20),

                  // Time
                  const _SectionLabel('Time'),
                  const SizedBox(height: 8),
                  _TimePicker(
                    selectedTime: _selectedTime,
                    onTap: _pickTime,
                    onClear: () => setState(() {
                      _selectedTime = null;
                      _reminderEnabled = false;
                    }),
                  ),
                  const SizedBox(height: 16),

                  // Recurring
                  _SwitchRow(
                    label: 'Recurring (daily)',
                    value: _isRecurring,
                    onChanged: (v) => setState(() => _isRecurring = v),
                  ),

                  // Reminder (only when time is set)
                  if (_selectedTime != null) ...[
                    const SizedBox(height: 4),
                    _SwitchRow(
                      label: 'Reminder',
                      value: _reminderEnabled,
                      onChanged: (v) => setState(() => _reminderEnabled = v),
                    ),
                  ],

                  // Progress fields
                  if (_taskType == 1) ...[
                    const SizedBox(height: 20),
                    const _SectionLabel('Goal'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _goalValueCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.]'),
                              ),
                            ],
                            style: const TextStyle(color: AppTheme.textPrimary),
                            decoration: const InputDecoration(
                              labelText: 'Goal value',
                              hintText: '3',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _goalUnitCtrl,
                            style: const TextStyle(color: AppTheme.textPrimary),
                            decoration: const InputDecoration(
                              labelText: 'Unit',
                              hintText: 'units, km, L…',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  // Detailed fields
                  if (_taskType == 2) ...[
                    const SizedBox(height: 20),
                    const _SectionLabel('Sub-tasks'),
                    const SizedBox(height: 8),
                    ..._subTaskTitles.asMap().entries.map((e) => _SubTaskItem(
                          title: e.value,
                          onDelete: () => setState(
                            () => _subTaskTitles.removeAt(e.key),
                          ),
                        )),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _newSubTaskCtrl,
                            style:
                                const TextStyle(color: AppTheme.textPrimary),
                            decoration: const InputDecoration(
                              hintText: 'Add sub-task…',
                            ),
                            onSubmitted: (_) => _addSubTask(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.add_circle,
                              color: AppTheme.primary),
                          onPressed: _addSubTask,
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addSubTask() {
    final t = _newSubTaskCtrl.text.trim();
    if (t.isNotEmpty) {
      setState(() {
        _subTaskTitles.add(t);
        _newSubTaskCtrl.clear();
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          timePickerTheme: const TimePickerThemeData(
            backgroundColor: AppTheme.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title is required')),
      );
      return;
    }

    final taskTime = _selectedTime != null
        ? '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}'
        : null;

    final existing = widget.existingTask;
    final task = TaskModel(
      id: existing?.id ?? const Uuid().v4(),
      title: title,
      category: _category,
      taskType: _taskType,
      taskTime: taskTime,
      isRecurring: _isRecurring,
      createdAt: existing?.createdAt ?? DateTime.now(),
      goalValue: _taskType == 1 ? double.tryParse(_goalValueCtrl.text) : null,
      goalUnit: _taskType == 1 ? (_goalUnitCtrl.text.trim().isEmpty ? 'units' : _goalUnitCtrl.text.trim()) : null,
      subTaskIds: _taskType == 2
          ? List.generate(_subTaskTitles.length, (_) => const Uuid().v4())
          : null,
      subTaskTitles: _taskType == 2 ? _subTaskTitles : null,
      reminderEnabled: _reminderEnabled && taskTime != null,
    );

    final cubit = context.read<TodayCubit>();
    if (_isEditing) {
      cubit.updateTask(task);
    } else {
      cubit.addTask(task);
    }

    Navigator.pop(context);
  }
}

// ── Sub-widgets ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppTheme.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _TypeToggle extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;
  const _TypeToggle({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const labels = ['Standard', 'Progress', 'Detailed'];
    return Row(
      children: List.generate(3, (i) {
        final isSelected = selected == i;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(i),
            child: Container(
              margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.primary.withOpacity(0.2)
                    : AppTheme.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected
                      ? AppTheme.primary
                      : const Color(0xFF222222),
                ),
              ),
              child: Text(
                labels[i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected
                      ? AppTheme.primary
                      : AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _CategoryPicker extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;
  const _CategoryPicker({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(CategoryColors.labels.length, (i) {
          final isSelected = selected == i;
          final color = CategoryColors.forCategory(i);
          return GestureDetector(
            onTap: () => onChanged(i),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? color.withOpacity(0.2) : AppTheme.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? color : const Color(0xFF222222),
                ),
              ),
              child: Text(
                CategoryColors.labelFor(i),
                style: TextStyle(
                  color: isSelected ? color : AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _TimePicker extends StatelessWidget {
  final TimeOfDay? selectedTime;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const _TimePicker({
    required this.selectedTime,
    required this.onTap,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(12),
          border: const Border(
            top: BorderSide(color: Color(0xFF222222)),
            left: BorderSide(color: Color(0xFF222222)),
            right: BorderSide(color: Color(0xFF222222)),
            bottom: BorderSide(color: Color(0xFF222222)),
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time, color: AppTheme.textSecondary, size: 18),
            const SizedBox(width: 10),
            Text(
              selectedTime != null
                  ? selectedTime!.format(context)
                  : 'No time set',
              style: TextStyle(
                color: selectedTime != null
                    ? AppTheme.textPrimary
                    : AppTheme.textSecondary,
              ),
            ),
            const Spacer(),
            if (selectedTime != null)
              GestureDetector(
                onTap: onClear,
                child: const Icon(Icons.close, color: AppTheme.textSecondary, size: 18),
              ),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textPrimary)),
        const Spacer(),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}

class _SubTaskItem extends StatelessWidget {
  final String title;
  final VoidCallback onDelete;

  const _SubTaskItem({required this.title, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.drag_handle, color: AppTheme.textSecondary, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: AppTheme.textSecondary, size: 18),
            onPressed: onDelete,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
