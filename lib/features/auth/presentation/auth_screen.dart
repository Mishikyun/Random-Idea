import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tactile_pressable.dart';

/// Auth screen supporting Email OTP / Magic Link, Google, and Apple Sign-In.
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.onSendEmailOtp,
    required this.onVerifyEmailOtp,
    required this.onGoogleSignIn,
    required this.onAppleSignIn,
  });

  final Future<void> Function(String email) onSendEmailOtp;
  final Future<void> Function(String email, String code) onVerifyEmailOtp;
  final Future<void> Function() onGoogleSignIn;
  final Future<void> Function() onAppleSignIn;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _otpFocusNode = FocusNode();

  bool _otpSent = false;
  bool _isBusy = false;
  String? _fieldErrorText;
  String? _generalErrorText;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _emailFocusNode.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handleEmailAction() async {
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _fieldErrorText = null;
      _generalErrorText = null;
    });
    try {
      if (!_otpSent) {
        await widget.onSendEmailOtp(_emailController.text);
        if (mounted) {
          setState(() => _otpSent = true);
          _otpFocusNode.requestFocus();
        }
      } else {
        await widget.onVerifyEmailOtp(
          _emailController.text,
          _otpController.text,
        );
      }
    } catch (error) {
      if (mounted) {
        setState(() => _fieldErrorText = error.toString());
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _handleSocial(Future<void> Function() action) async {
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _fieldErrorText = null;
      _generalErrorText = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) {
        setState(() => _generalErrorText = error.toString());
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _resetEmailEntry() {
    setState(() {
      _otpSent = false;
      _otpController.clear();
      _fieldErrorText = null;
      _generalErrorText = null;
    });
    _emailFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s6),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.s4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.s3),
                      decoration: BoxDecoration(
                        color: colors.accentPrimary.withValues(alpha: 0.14),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusLg),
                        border: Border.all(
                          color: colors.accentPrimary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Icon(
                        Icons.wb_twilight_rounded,
                        size: 28,
                        color: colors.accentPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Semantics(
                    header: true,
                    child: Text('Shared Dailies', style: typography.screenTitle),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    'Warm daily timelines, personal voice alarms, and shared energy check-ins.',
                    style: typography.bodyBase.copyWith(
                      color: colors.textSecondary,
                    ),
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
                          controller: _emailController,
                          focusNode: _emailFocusNode,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.email],
                          enabled: !_otpSent && !_isBusy,
                          onSubmitted: (_) => _handleEmailAction(),
                          decoration: InputDecoration(
                            labelText: 'Email address',
                            hintText: 'you@example.com',
                            errorText: !_otpSent ? _fieldErrorText : null,
                          ),
                        ),
                        if (_otpSent) ...[
                          const SizedBox(height: AppSpacing.s2),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TactilePressable(
                              onPressed: _isBusy ? null : _resetEmailEntry,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s2,
                                vertical: AppSpacing.s2,
                              ),
                              child: Text(
                                'Change email',
                                style: typography.labelBadge.copyWith(
                                  color: colors.accentPrimary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          TextField(
                            controller: _otpController,
                            focusNode: _otpFocusNode,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            enabled: !_isBusy,
                            onSubmitted: (_) => _handleEmailAction(),
                            decoration: InputDecoration(
                              labelText: '6-digit verification code',
                              hintText: '123456',
                              errorText: _fieldErrorText,
                            ),
                          ),
                        ],
                        if (_generalErrorText != null) ...[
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
                                    _generalErrorText!,
                                    style: typography.labelBadge.copyWith(
                                      color: colors.statusDanger,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.s4),
                        TactilePressable(
                          onPressed: _isBusy ? null : _handleEmailAction,
                          backgroundColor: colors.accentPrimary,
                          semanticLabel: _isBusy
                              ? 'Working'
                              : (_otpSent
                                  ? 'Verify code'
                                  : 'Continue with email'),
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
                                  _otpSent
                                      ? 'Verify code'
                                      : 'Continue with email',
                                  style: typography.bodyBase.copyWith(
                                    color: colors.accentPrimaryOn,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s5),
                  Row(
                    children: [
                      Expanded(child: Divider(color: colors.borderHairline)),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s3,
                        ),
                        child: Text('or', style: typography.labelBadge),
                      ),
                      Expanded(child: Divider(color: colors.borderHairline)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  TactilePressable(
                    onPressed: _isBusy
                        ? null
                        : () => _handleSocial(widget.onGoogleSignIn),
                    backgroundColor: colors.bgSurface,
                    side: BorderSide(color: colors.borderControl),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.login_rounded,
                          size: 18,
                          color: colors.accentPrimary,
                        ),
                        const SizedBox(width: AppSpacing.s2),
                        Flexible(
                          child: Text(
                            'Continue with Google',
                            style: typography.bodyBase.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  TactilePressable(
                    onPressed: _isBusy
                        ? null
                        : () => _handleSocial(widget.onAppleSignIn),
                    backgroundColor: colors.bgSurface,
                    side: BorderSide(color: colors.borderControl),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.phone_iphone_rounded,
                          size: 18,
                          color: colors.textPrimary,
                        ),
                        const SizedBox(width: AppSpacing.s2),
                        Flexible(
                          child: Text(
                            'Continue with Apple',
                            style: typography.bodyBase.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
