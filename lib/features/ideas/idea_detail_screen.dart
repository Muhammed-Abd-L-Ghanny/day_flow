import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/di/injection.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/idea_model.dart';
import '../../data/repositories/idea_repository.dart';

class IdeaDetailScreen extends StatefulWidget {
  final String id; // "new" or existing idea ID

  const IdeaDetailScreen({super.key, required this.id});

  @override
  State<IdeaDetailScreen> createState() => _IdeaDetailScreenState();
}

class _IdeaDetailScreenState extends State<IdeaDetailScreen> {
  late final IdeaRepository _repo;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  late final TextEditingController _labelCtrl;

  IdeaModel? _idea;
  Timer? _debounce;
  bool _saving = false;

  bool get _isNew => widget.id == 'new';

  @override
  void initState() {
    super.initState();
    _repo = getIt<IdeaRepository>();
    _titleCtrl = TextEditingController();
    _bodyCtrl = TextEditingController();
    _labelCtrl = TextEditingController();

    if (!_isNew) {
      _idea = _repo.getById(widget.id);
      if (_idea != null) {
        _titleCtrl.text = _idea!.title;
        _bodyCtrl.text = _idea!.body;
        _labelCtrl.text = _idea!.label ?? '';
      }
    }

    _titleCtrl.addListener(_onChanged);
    _bodyCtrl.addListener(_onChanged);
    _labelCtrl.addListener(_onChanged);
  }

  void _onChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _save);
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;

    setState(() => _saving = true);

    final now = DateTime.now();
    final label = _labelCtrl.text.trim();

    if (_idea == null) {
      _idea = IdeaModel(
        id: const Uuid().v4(),
        title: title,
        body: _bodyCtrl.text,
        label: label.isEmpty ? null : label,
        createdAt: now,
        updatedAt: now,
      );
    } else {
      _idea!
        ..title = title
        ..body = _bodyCtrl.text
        ..label = label.isEmpty ? null : label
        ..updatedAt = now;
    }

    await _repo.save(_idea!);
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _delete() async {
    if (_idea == null) {
      if (mounted) context.pop();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Delete Idea', style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text(
          'This cannot be undone.',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _repo.delete(_idea!.id);
      if (mounted) context.pop();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    _labelCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textSecondary),
          onPressed: () async {
            _debounce?.cancel();
            await _save();
            if (mounted) context.pop();
          },
        ),
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppTheme.textSecondary,
                ),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.all(16),
              child: Icon(Icons.check, color: AppTheme.success, size: 20),
            ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppTheme.error),
            onPressed: _delete,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            TextField(
              controller: _titleCtrl,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              decoration: const InputDecoration(
                hintText: 'Idea title',
                hintStyle: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
              autofocus: _isNew,
              maxLines: null,
            ),
            const SizedBox(height: 4),

            // Label chip
            TextField(
              controller: _labelCtrl,
              style: const TextStyle(color: AppTheme.primary, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Add label…',
                hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
                prefixIcon: _labelCtrl.text.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(right: 4, top: 2, bottom: 2),
                        child: Chip(
                          label: Text(
                            _labelCtrl.text,
                            style: const TextStyle(
                                color: AppTheme.primary, fontSize: 12),
                          ),
                          backgroundColor: AppTheme.primary.withOpacity(0.15),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            const Divider(color: Color(0xFF1A1A1A)),
            const SizedBox(height: 12),

            // Body
            TextField(
              controller: _bodyCtrl,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 16,
                height: 1.6,
              ),
              decoration: const InputDecoration(
                hintText: 'Write your idea here…',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
              maxLines: null,
              minLines: 10,
              keyboardType: TextInputType.multiline,
            ),
          ],
        ),
      ),
    );
  }
}
