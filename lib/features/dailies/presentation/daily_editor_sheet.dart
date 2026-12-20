import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tactile_pressable.dart';
import '../domain/daily_view_model.dart';

@immutable
class DailyDraftPayload {
  const DailyDraftPayload({
    required this.title,
    required this.alarmType,
    required this.includeSelfAsRecipient,
    required this.isEssential,
    required this.isPersonal,
    this.groupId,
    this.noteText,
    this.fallbackNoteText,
  });

  final String title;
  final DailyAlarmType alarmType;
  final bool includeSelfAsRecipient;
  final bool isEssential;
  final bool isPersonal;
  final String? groupId;
  final String? noteText;
  final String? fallbackNoteText;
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
    this.initialGroupId,
    this.initialNoteText = '',
    this.initialFallbackNoteText = '',
    this.initialIsEssential = false,
    this.initialIncludeSelf = false,
    required this.onSave,
  });

  final bool isCreator;
  final Map<String, String> availableGroupNames;
  final String initialTitle;
  final DailyAlarmType initialAlarmType;
  final String? initialGroupId;
  final String initialNoteText;
  final String initialFallbackNoteText;
  final bool initialIsEssential;
  final bool initialIncludeSelf;
  final Future<void> Function(DailyDraftPayload payload) onSave;

  @override
  State<DailyEditorSheet> createState() => _DailyEditorSheetState();
}

class _DailyEditorSheetState extends State<DailyEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  late final TextEditingController _fallbackController;
  final _titleFocusNode = FocusNode();
  final _titleFieldKey = GlobalKey();

  late DailyAlarmType _alarmType;
  String? _selectedGroupId;
  late bool _isEssential;
  late bool _includeSelf;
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
    _selectedGroupId = widget.initialGroupId;
    _isEssential = widget.initialIsEssential;
    _includeSelf = widget.initialIncludeSelf;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _fallbackController.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    final cleanTitle = _titleController.text.trim();
    if (widget.isCreator && cleanTitle.isEmpty) {
      setState(() => _titleError = 'Enter a Daily title.');
      _titleFocusNode.requestFocus();
      final ctx = _titleFieldKey.currentContext;
      if (ctx != null) {
        await Scrollable.ensureVisible(
          ctx,
          duration: context.appMotion.transitionDuration,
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
          groupId: _selectedGroupId,
          noteText: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
          fallbackNoteText: _fallbackController.text.trim().isEmpty
              ? null
              : _fallbackController.text.trim(),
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

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.bgCanvas,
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
              Text('Visibility', style: typography.labelBadge),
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
                          Text(
                            'Personal (Private)',
                            style: typography.labelBadge.copyWith(
                              color: _selectedGroupId == null
                                  ? colors.accentPrimaryOn
                                  : colors.textPrimary,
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
                            Text(
                              entry.value,
                              style: typography.labelBadge.copyWith(
                                color: _selectedGroupId == entry.key
                                    ? colors.accentPrimaryOn
                                    : colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              Text('Alert level', style: typography.labelBadge),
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
                          Text(
                            type.label,
                            textAlign: TextAlign.center,
                            style: typography.labelBadge.copyWith(
                              color: selected
                                  ? colors.accentPrimaryOn
                                  : colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.s3),
              SwitchListTile(
                value: _includeSelf,
                onChanged: canEditSchedule
                    ? (val) => setState(() => _includeSelf = val)
                    : null,
                title: Text('Also wake me up', style: typography.bodyBase),
              ),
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
              const SizedBox(height: AppSpacing.s3),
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
            ],
          ),
        ),
      ),
    );
  }
}
