import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tactile_pressable.dart';
import '../../alarms/data/native_alarm_and_audio_service.dart';
import '../domain/daily_view_model.dart';
import 'widgets/voice_recorder_control.dart';

@immutable
class DailyDraftPayload {
  const DailyDraftPayload({
    required this.title,
    required this.alarmType,
    required this.includeSelfAsRecipient,
    required this.isEssential,
    required this.isPersonal,
    this.scheduledAt,
    this.groupId,
    this.noteText,
    this.fallbackNoteText,
    this.checklistItems,
    this.voiceClipLocalPath,
    this.voiceClipDurationMs,
  });

  final String title;
  final DailyAlarmType alarmType;
  final bool includeSelfAsRecipient;
  final bool isEssential;
  final bool isPersonal;
  final DateTime? scheduledAt;
  final String? groupId;
  final String? noteText;
  final String? fallbackNoteText;
  final List<DailyChecklistEntry>? checklistItems;
  final String? voiceClipLocalPath;
  final int? voiceClipDurationMs;
}

@immutable
class _DailyTemplate {
  const _DailyTemplate({
    required this.label,
    required this.title,
    required this.alarmType,
    required this.isEssential,
    required this.note,
    required this.checklist,
  });

  final String label;
  final String title;
  final DailyAlarmType alarmType;
  final bool isEssential;
  final String note;
  final List<String> checklist;
}

/// Create / Edit Daily Modal (/dailies/new, /dailies/:id/edit).
/// Locks schedule/alert/voice controls when opened by a non-creator co-member.
class DailyEditorSheet extends StatefulWidget {
  const DailyEditorSheet({
    super.key,
    required this.isCreator,
    required this.availableGroupNames,
    this.initialTitle = '',
    this.initialAlarmType = DailyAlarmType.ping,
    this.initialScheduledAt,
    this.initialGroupId,
    this.initialNoteText = '',
    this.initialFallbackNoteText = '',
    this.initialIsEssential = false,
    this.initialIncludeSelf = false,
    this.initialChecklistItems = const <DailyChecklistEntry>[],
    this.initialVoiceClipPath,
    this.initialVoiceClipDurationMs,
    this.voiceAudioService = const MethodChannelNativeVoiceAudioService(),
    required this.onSave,
    this.onDelete,
  });

  final bool isCreator;
  final Map<String, String> availableGroupNames;
  final String initialTitle;
  final DailyAlarmType initialAlarmType;
  final DateTime? initialScheduledAt;
  final String? initialGroupId;
  final String initialNoteText;
  final String initialFallbackNoteText;
  final bool initialIsEssential;
  final bool initialIncludeSelf;
  final List<DailyChecklistEntry> initialChecklistItems;
  final String? initialVoiceClipPath;
  final int? initialVoiceClipDurationMs;
  final NativeVoiceAudioService voiceAudioService;
  final Future<void> Function(DailyDraftPayload payload) onSave;
  final Future<void> Function()? onDelete;

  @override
  State<DailyEditorSheet> createState() => _DailyEditorSheetState();
}

class _DailyEditorSheetState extends State<DailyEditorSheet> {
  static const Uuid _uuid = Uuid();

  static const List<_DailyTemplate> _templates = <_DailyTemplate>[
    _DailyTemplate(
      label: 'Morning Routine',
      title: 'Morning hydration & sunlight',
      alarmType: DailyAlarmType.ping,
      isEssential: true,
      note: 'Ease into the day calmly.',
      checklist: ['Glass of water', '5m stretch'],
    ),
    _DailyTemplate(
      label: 'Medication',
      title: 'Daily vitamins / meds',
      alarmType: DailyAlarmType.voiceAlarm,
      isEssential: true,
      note: 'Take with a light snack.',
      checklist: ['Take dose', 'Refill water'],
    ),
    _DailyTemplate(
      label: 'Check-In',
      title: 'Afternoon energy check-in',
      alarmType: DailyAlarmType.ping,
      isEssential: false,
      note: 'Update Battery Status if needed.',
      checklist: [],
    ),
    _DailyTemplate(
      label: 'Wind-Down',
      title: 'Screens off & wind down',
      alarmType: DailyAlarmType.silent,
      isEssential: false,
      note: 'Prep clothes & alarm before bed.',
      checklist: ['Plug in phone', 'Turn down lights'],
    ),
  ];

  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  late final TextEditingController _fallbackController;
  final _checklistInputController = TextEditingController();
  final _titleFocusNode = FocusNode();
  final _titleFieldKey = GlobalKey();

  late DailyAlarmType _alarmType;
  late DateTime _scheduledAt;
  String? _selectedGroupId;
  late bool _isEssential;
  late bool _includeSelf;
  late List<DailyChecklistEntry> _checklistItems;
  String? _voiceClipPath;
  int? _voiceClipDurationMs;
  bool _isSaving = false;
  String? _titleError;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _noteController = TextEditingController(text: widget.initialNoteText);
    _fallbackController =
        TextEditingController(text: widget.initialFallbackNoteText);
    _alarmType = widget.initialAlarmType;
    _scheduledAt =
        (widget.initialScheduledAt ?? DateTime.now().add(const Duration(hours: 1)))
            .toLocal();
    _selectedGroupId = widget.initialGroupId;
    _isEssential = widget.initialIsEssential;
    _includeSelf = widget.initialIncludeSelf;
    _checklistItems = List<DailyChecklistEntry>.from(widget.initialChecklistItems);
    _voiceClipPath = widget.initialVoiceClipPath;
    _voiceClipDurationMs = widget.initialVoiceClipDurationMs;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _fallbackController.dispose();
    _checklistInputController.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  void _applyTemplate(_DailyTemplate template) {
    setState(() {
      _titleController.text = template.title;
      _noteController.text = template.note;
      _alarmType = template.alarmType;
      _isEssential = template.isEssential;
      _titleError = null;
      _checklistItems = template.checklist
          .map(
            (label) => DailyChecklistEntry(
              id: _uuid.v4(),
              label: label,
              isCompleted: false,
            ),
          )
          .toList();
    });
  }

  void _addChecklistItem() {
    final text = _checklistInputController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _checklistItems.add(
        DailyChecklistEntry(
          id: _uuid.v4(),
          label: text,
          isCompleted: false,
        ),
      );
      _checklistInputController.clear();
    });
  }

  String _formatDateLabel(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = DateTime(dt.year, dt.month, dt.day);
    if (picked == today) return 'Today';
    if (picked == today.add(const Duration(days: 1))) return 'Tomorrow';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}';
  }

  String _formatTimeLabel(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _scheduledAt,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() {
        _scheduledAt = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _scheduledAt.hour,
          _scheduledAt.minute,
        );
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledAt),
    );
    if (picked != null && mounted) {
      setState(() {
        _scheduledAt = DateTime(
          _scheduledAt.year,
          _scheduledAt.month,
          _scheduledAt.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  Future<void> _confirmDelete() async {
    final onDelete = widget.onDelete;
    if (onDelete == null || _isSaving) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        actionsOverflowButtonSpacing: AppSpacing.s2,
        title: Semantics(
          header: true,
          child: const Text('Delete Daily?'),
        ),
        content: const SingleChildScrollView(
          child: Text(
            'This removes the Daily and cancels any armed alarm on this device.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() => _isSaving = true);
      try {
        await onDelete();
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    final cleanTitle = _titleController.text.trim();
    if (widget.isCreator && cleanTitle.isEmpty) {
      setState(() => _titleError = 'Enter a Daily title.');
      _titleFocusNode.requestFocus();
      final ctx = _titleFieldKey.currentContext;
      if (ctx != null) {
        final disableAnimations = MediaQuery.disableAnimationsOf(context);
        await Scrollable.ensureVisible(
          ctx,
          duration: disableAnimations
              ? Duration.zero
              : context.appMotion.transitionDuration,
        );
      }
      return;
    }

    setState(() {
      _isSaving = true;
      _titleError = null;
    });
    try {
      await widget.onSave(
        DailyDraftPayload(
          title: cleanTitle,
          alarmType: _alarmType,
          includeSelfAsRecipient: _includeSelf,
          isEssential: _isEssential,
          isPersonal: _selectedGroupId == null,
          scheduledAt: _scheduledAt.toUtc(),
          groupId: _selectedGroupId,
          noteText: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
          fallbackNoteText: _fallbackController.text.trim().isEmpty
              ? null
              : _fallbackController.text.trim(),
          checklistItems: List<DailyChecklistEntry>.from(_checklistItems),
          voiceClipLocalPath: _voiceClipPath,
          voiceClipDurationMs: _voiceClipDurationMs,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final canEditSchedule = widget.isCreator && !_isSaving;
    final showTemplates =
        widget.isCreator && widget.initialTitle.trim().isEmpty;

    final scaledToolbarHeight =
        MediaQuery.textScalerOf(context).scale(56).clamp(56.0, 120.0);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.bgCanvas,
        toolbarHeight: scaledToolbarHeight,
        title: Semantics(
          header: true,
          child: Text(
            widget.isCreator ? 'Daily details' : 'Edit Shared Notes',
            style: typography.cardTitle,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!widget.isCreator) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s3),
                  decoration: BoxDecoration(
                    color: colors.bgSurfaceElevated,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Text(
                    'Only the creator can change the schedule or alarm. You can update notes and checklists.',
                    style: typography.labelBadge.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
              ],
              if (showTemplates) ...[
                Semantics(
                  header: true,
                  child: Text('Quick templates', style: typography.labelBadge),
                ),
                const SizedBox(height: AppSpacing.s2),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < _templates.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.s2),
                        TactilePressable(
                          onPressed: _isSaving
                              ? null
                              : () => _applyTemplate(_templates[i]),
                          backgroundColor: colors.bgSurface,
                          side: BorderSide(color: colors.borderControl),
                          borderRadius: 999,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s3,
                            vertical: AppSpacing.s2,
                          ),
                          child: Text(
                            _templates[i].label,
                            style: typography.labelBadge.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
              ],
              TextField(
                key: _titleFieldKey,
                controller: _titleController,
                focusNode: _titleFocusNode,
                enabled: canEditSchedule,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: 'Title',
                  hintText: 'Morning coffee & walk',
                  errorText: _titleError,
                ),
              ),
              const SizedBox(height: AppSpacing.s3),
              Semantics(
                header: true,
                child: Text('When', style: typography.labelBadge),
              ),
              const SizedBox(height: AppSpacing.s2),
              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s2,
                children: [
                  TactilePressable(
                    onPressed: canEditSchedule ? _pickDate : null,
                    backgroundColor: colors.bgSurface,
                    side: BorderSide(color: colors.borderControl),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s3,
                      vertical: AppSpacing.s2,
                    ),
                    semanticLabel:
                        'Select scheduled date: ${_formatDateLabel(_scheduledAt)}',
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: colors.accentPrimary,
                        ),
                        const SizedBox(width: AppSpacing.s2),
                        Text(
                          _formatDateLabel(_scheduledAt),
                          style: typography.bodyBase,
                        ),
                      ],
                    ),
                  ),
                  TactilePressable(
                    onPressed: canEditSchedule ? _pickTime : null,
                    backgroundColor: colors.bgSurface,
                    side: BorderSide(color: colors.borderControl),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s3,
                      vertical: AppSpacing.s2,
                    ),
                    semanticLabel:
                        'Select scheduled time: ${_formatTimeLabel(_scheduledAt)}',
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.schedule_outlined,
                          size: 16,
                          color: colors.accentPrimary,
                        ),
                        const SizedBox(width: AppSpacing.s2),
                        Text(
                          _formatTimeLabel(_scheduledAt),
                          style: typography.timeTabular,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              Semantics(
                header: true,
                child: Text('Visibility', style: typography.labelBadge),
              ),
              const SizedBox(height: AppSpacing.s2),
              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s2,
                children: [
                  Semantics(
                    selected: _selectedGroupId == null,
                    child: TactilePressable(
                      onPressed: canEditSchedule
                          ? () => setState(() => _selectedGroupId = null)
                          : null,
                      backgroundColor: _selectedGroupId == null
                          ? colors.accentPrimary
                          : colors.bgSurface,
                      side: _selectedGroupId == null
                          ? null
                          : BorderSide(color: colors.borderControl),
                      borderRadius: 999,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_selectedGroupId == null) ...[
                            Icon(
                              Icons.check,
                              size: 16,
                              color: colors.accentPrimaryOn,
                            ),
                            const SizedBox(width: AppSpacing.s1),
                          ],
                          Flexible(
                            child: Text(
                              'Personal (Private)',
                              softWrap: true,
                              style: typography.labelBadge.copyWith(
                                color: _selectedGroupId == null
                                    ? colors.accentPrimaryOn
                                    : colors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  for (final entry in widget.availableGroupNames.entries)
                    Semantics(
                      selected: _selectedGroupId == entry.key,
                      child: TactilePressable(
                        onPressed: canEditSchedule
                            ? () => setState(() => _selectedGroupId = entry.key)
                            : null,
                        backgroundColor: _selectedGroupId == entry.key
                            ? colors.accentPrimary
                            : colors.bgSurface,
                        side: _selectedGroupId == entry.key
                            ? null
                            : BorderSide(color: colors.borderControl),
                        borderRadius: 999,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_selectedGroupId == entry.key) ...[
                              Icon(
                                Icons.check,
                                size: 16,
                                color: colors.accentPrimaryOn,
                              ),
                              const SizedBox(width: AppSpacing.s1),
                            ],
                            Flexible(
                              child: Text(
                                entry.value,
                                softWrap: true,
                                style: typography.labelBadge.copyWith(
                                  color: _selectedGroupId == entry.key
                                      ? colors.accentPrimaryOn
                                      : colors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              Semantics(
                header: true,
                child: Text('Alert level', style: typography.labelBadge),
              ),
              const SizedBox(height: AppSpacing.s2),
              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s2,
                children: DailyAlarmType.values.map((type) {
                  final selected = _alarmType == type;
                  return Semantics(
                    selected: selected,
                    child: TactilePressable(
                      onPressed: canEditSchedule
                          ? () => setState(() => _alarmType = type)
                          : null,
                      backgroundColor:
                          selected ? colors.accentPrimary : colors.bgSurface,
                      side: selected
                          ? null
                          : BorderSide(color: colors.borderControl),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s3,
                        vertical: AppSpacing.s2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (selected) ...[
                            Icon(
                              Icons.check,
                              size: 16,
                              color: colors.accentPrimaryOn,
                            ),
                            const SizedBox(width: AppSpacing.s1),
                          ],
                          Flexible(
                            child: Text(
                              type.label,
                              softWrap: true,
                              textAlign: TextAlign.center,
                              style: typography.labelBadge.copyWith(
                                color: selected
                                    ? colors.accentPrimaryOn
                                    : colors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (_alarmType == DailyAlarmType.voiceAlarm &&
                  widget.isCreator) ...[
                const SizedBox(height: AppSpacing.s4),
                VoiceRecorderControl(
                  recordedDurationMs: _voiceClipDurationMs,
                  onStartRecording: () async {
                    await widget.voiceAudioService.startRecording();
                  },
                  onStopRecording: () async {
                    final clip = await widget.voiceAudioService.stopRecording();
                    if (clip != null && mounted) {
                      setState(() {
                        _voiceClipPath = clip.filePath;
                        _voiceClipDurationMs = clip.durationMs;
                      });
                      return clip.durationMs;
                    }
                    return null;
                  },
                  onCancelRecording: () async {
                    await widget.voiceAudioService
                        .cancelRecording(_voiceClipPath);
                    if (mounted) {
                      setState(() {
                        _voiceClipPath = null;
                        _voiceClipDurationMs = null;
                      });
                    }
                  },
                  onPreviewRecording: () async {
                    if (_voiceClipPath != null) {
                      await widget.voiceAudioService.playFile(_voiceClipPath!);
                    }
                  },
                ),
              ],
              const SizedBox(height: AppSpacing.s4),
              Material(
                color: colors.bgSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  side: BorderSide(color: colors.borderHairline),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      value: _includeSelf,
                      onChanged: canEditSchedule
                          ? (val) => setState(() => _includeSelf = val)
                          : null,
                      title: Text('Also wake me up', style: typography.bodyBase),
                    ),
                    Divider(height: 1, color: colors.borderHairline),
                    SwitchListTile(
                      value: _isEssential,
                      onChanged: canEditSchedule
                          ? (val) => setState(() => _isEssential = val)
                          : null,
                      title: Text(
                        'Essential in Survival Mode',
                        style: typography.bodyBase,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              TextField(
                controller: _noteController,
                enabled: !_isSaving,
                maxLines: 3,
                maxLength: 2000,
                decoration: const InputDecoration(
                  labelText: 'Little note',
                  hintText: 'Bring reusable bags',
                ),
              ),
              const SizedBox(height: AppSpacing.s3),
              TextField(
                controller: _fallbackController,
                enabled: !_isSaving,
                maxLines: 2,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Survival Mode fallback note (optional)',
                  hintText: 'Too tired? Order takeout instead',
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              Material(
                color: colors.bgSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  side: BorderSide(color: colors.borderHairline),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text('Checklist', style: typography.cardTitle),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      for (var i = 0; i < _checklistItems.length; i++)
                        Row(
                          children: [
                            Semantics(
                              label: _checklistItems[i].label,
                              child: Checkbox(
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                                value: _checklistItems[i].isCompleted,
                                onChanged: _isSaving
                                    ? null
                                    : (checked) {
                                        setState(() {
                                          _checklistItems[i] =
                                              _checklistItems[i].copyWith(
                                            isCompleted: checked ?? false,
                                          );
                                        });
                                      },
                              ),
                            ),
                            Expanded(
                              child: Text(
                                _checklistItems[i].label,
                                style: typography.bodyBase,
                              ),
                            ),
                            IconButton(
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              tooltip: 'Remove ${_checklistItems[i].label}',
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: _isSaving
                                  ? null
                                  : () => setState(
                                        () => _checklistItems.removeAt(i),
                                      ),
                            ),
                          ],
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _checklistInputController,
                              enabled: !_isSaving,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _addChecklistItem(),
                              decoration: const InputDecoration(
                                labelText: 'Add checklist item',
                                hintText: 'Keys, wallet, water bottle',
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s2),
                          TactilePressable(
                            onPressed: _isSaving ? null : _addChecklistItem,
                            backgroundColor: colors.bgSurfaceElevated,
                            side: BorderSide(color: colors.borderControl),
                            semanticLabel: 'Add checklist item',
                            child: Icon(
                              Icons.add_rounded,
                              color: colors.accentPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s5),
              TactilePressable(
                onPressed: _isSaving ? null : _submit,
                backgroundColor: colors.accentPrimary,
                child: Text(
                  'Save Daily',
                  textAlign: TextAlign.center,
                  style: typography.bodyBase.copyWith(
                    color: colors.accentPrimaryOn,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (widget.onDelete != null && widget.isCreator) ...[
                const SizedBox(height: AppSpacing.s3),
                TactilePressable(
                  onPressed: _isSaving ? null : _confirmDelete,
                  backgroundColor: colors.bgSurface,
                  side: BorderSide(color: colors.statusDanger),
                  child: Text(
                    'Delete Daily',
                    textAlign: TextAlign.center,
                    style: typography.bodyBase.copyWith(
                      color: colors.statusDanger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
