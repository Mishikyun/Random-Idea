import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/onboarding_step_header.dart';
import '../../../core/widgets/tactile_pressable.dart';

/// Create a Group, join via `XXXX-XXXX` invite code, or skip to Personal Dailies.
class GroupOnboardingScreen extends StatefulWidget {
  const GroupOnboardingScreen({
    super.key,
    required this.onCreateGroup,
    required this.onJoinGroup,
    required this.onSkipToPersonal,
  });

  final Future<void> Function(String groupName) onCreateGroup;
  final Future<void> Function(String inviteCode) onJoinGroup;
  final VoidCallback onSkipToPersonal;

  @override
  State<GroupOnboardingScreen> createState() => _GroupOnboardingScreenState();
}

class _GroupOnboardingScreenState extends State<GroupOnboardingScreen> {
  final _groupNameController = TextEditingController();
  final _inviteCodeController = TextEditingController();

  bool _isBusy = false;
  String? _createErrorText;
  String? _joinErrorText;

  @override
  void dispose() {
    _groupNameController.dispose();
    _inviteCodeController.dispose();
    super.dispose();
  }

  Future<void> _runCreate() async {
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _createErrorText = null;
      _joinErrorText = null;
    });
    try {
      await widget.onCreateGroup(_groupNameController.text);
    } catch (error) {
      if (mounted) setState(() => _createErrorText = error.toString());
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _runJoin() async {
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _createErrorText = null;
      _joinErrorText = null;
    });
    try {
      await widget.onJoinGroup(_inviteCodeController.text);
    } catch (error) {
      if (mounted) setState(() => _joinErrorText = error.toString());
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return Scaffold(
      appBar: AppBar(
        title: Text('Your circle', style: typography.cardTitle),
        backgroundColor: colors.bgCanvas,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const OnboardingStepHeader(currentStep: 2),
              const SizedBox(height: AppSpacing.s5),
              Semantics(
                header: true,
                child: Text(
                  'Create or join a Group',
                  style: typography.screenTitle,
                ),
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(
                'Share Dailies and voice alarms with up to 10 Members.',
                style: typography.bodyBase.copyWith(color: colors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.s5),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s4),
                decoration: BoxDecoration(
                  color: colors.bgSurface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: colors.borderHairline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _groupNameController,
                      maxLength: 60,
                      enabled: !_isBusy,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _runCreate(),
                      decoration: InputDecoration(
                        labelText: 'New Group name',
                        hintText: 'Home & Us',
                        errorText: _createErrorText,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    TactilePressable(
                      onPressed: _isBusy ? null : _runCreate,
                      backgroundColor: colors.accentPrimary,
                      semanticLabel:
                          _isBusy ? 'Creating Group' : 'Create Group',
                      child: _isBusy
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colors.accentPrimaryOn,
                              ),
                            )
                          : Text(
                              'Create Group',
                              style: typography.bodyBase.copyWith(
                                color: colors.accentPrimaryOn,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s4),
                decoration: BoxDecoration(
                  color: colors.bgSurface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: colors.borderHairline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _inviteCodeController,
                      enabled: !_isBusy,
                      textCapitalization: TextCapitalization.characters,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _runJoin(),
                      decoration: InputDecoration(
                        labelText: 'Invite code (XXXX-XXXX)',
                        hintText: 'ABCD-2345',
                        errorText: _joinErrorText,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    TactilePressable(
                      onPressed: _isBusy ? null : _runJoin,
                      backgroundColor: colors.bgSurfaceElevated,
                      side: BorderSide(color: colors.borderControl),
                      child: Text(
                        'Join Group',
                        style: typography.bodyBase.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_createErrorText != null || _joinErrorText != null)
                Semantics(
                  container: true,
                  liveRegion: true,
                  child: const SizedBox.shrink(),
                ),
              const SizedBox(height: AppSpacing.s5),
              TactilePressable(
                onPressed: _isBusy ? null : widget.onSkipToPersonal,
                child: Text(
                  'Skip for now (Personal Dailies only)',
                  style: typography.bodyBase.copyWith(
                    color: colors.textSecondary,
                    decoration: TextDecoration.underline,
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
