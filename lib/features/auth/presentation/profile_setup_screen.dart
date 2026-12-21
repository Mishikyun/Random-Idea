import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/onboarding_step_header.dart';
import '../../../core/widgets/tactile_pressable.dart';

/// Captures display name and designates this phone as the Member's Active Alarm Device.
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({
    super.key,
    required this.detectedTimezone,
    required this.deviceName,
    required this.onSubmit,
  });

  final String detectedTimezone;
  final String deviceName;
  final Future<void> Function(String displayName) onSubmit;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nameController = TextEditingController();
  bool _isSaving = false;
  String? _fieldErrorText;
  String? _submitErrorText;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    final clean = _nameController.text.trim();
    if (clean.isEmpty) {
      setState(() {
        _fieldErrorText = 'Please enter your name.';
        _submitErrorText = null;
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _fieldErrorText = null;
      _submitErrorText = null;
    });
    try {
      await widget.onSubmit(clean);
    } catch (error) {
      if (mounted) {
        setState(() => _submitErrorText = error.toString());
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return Scaffold(
      appBar: AppBar(
        title: Text('Your profile', style: typography.cardTitle),
        backgroundColor: colors.bgCanvas,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.s6),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - AppSpacing.s6 * 2)
                      .clamp(0.0, double.infinity),
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const OnboardingStepHeader(currentStep: 1),
                      const SizedBox(height: AppSpacing.s5),
                      Semantics(
                        header: true,
                        child: Text(
                          'What should your Group call you?',
                          style: typography.screenTitle,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.s4),
                        decoration: BoxDecoration(
                          color: colors.bgSurface,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusLg),
                          border: Border.all(color: colors.borderHairline),
                        ),
                        child: TextField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          maxLength: 50,
                          enabled: !_isSaving,
                          onSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: 'Display name',
                            hintText: 'Alex',
                            errorText: _fieldErrorText,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s3),
                      MergeSemantics(
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.s4),
                          decoration: BoxDecoration(
                            color: colors.bgSurface,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusLg),
                            border: Border.all(color: colors.borderHairline),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.smartphone_rounded,
                                size: 20,
                                color: colors.accentPrimary,
                              ),
                              const SizedBox(width: AppSpacing.s3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Active Alarm Device',
                                      style: typography.labelBadge.copyWith(
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.s1),
                                    Text(
                                      '${widget.deviceName} • Timezone: ${widget.detectedTimezone}',
                                      style: typography.bodyBase.copyWith(
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_submitErrorText != null) ...[
                        const SizedBox(height: AppSpacing.s3),
                        Semantics(
                          container: true,
                          liveRegion: true,
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 18,
                                color: colors.statusDanger,
                              ),
                              const SizedBox(width: AppSpacing.s2),
                              Expanded(
                                child: Text(
                                  _submitErrorText!,
                                  style: typography.labelBadge.copyWith(
                                    color: colors.statusDanger,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const Spacer(),
                      const SizedBox(height: AppSpacing.s5),
                      TactilePressable(
                        onPressed: _isSaving ? null : _submit,
                        backgroundColor: colors.accentPrimary,
                        semanticLabel: _isSaving ? 'Saving profile' : 'Continue',
                        child: _isSaving
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colors.accentPrimaryOn,
                                ),
                              )
                            : Text(
                                'Continue',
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
          },
        ),
      ),
    );
  }
}
