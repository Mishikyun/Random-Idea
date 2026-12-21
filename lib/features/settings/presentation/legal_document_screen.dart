import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';

enum LegalDocumentType {
  terms,
  privacy,
}

@immutable
class _LegalSection {
  const _LegalSection({required this.heading, required this.body});

  final String heading;
  final String body;
}

/// Scrollable reader for Terms & Conditions and Privacy Policy.
class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({
    super.key,
    required this.type,
  });

  final LegalDocumentType type;

  static const _termsSections = <_LegalSection>[
    _LegalSection(
      heading: '1. About Shared Dailies',
      body:
          'Shared Dailies provides personal and shared daily schedules, Battery Status energy indicators, reminders, and short voice alarm clips among invited Group Members (up to 10 Members per Group).',
    ),
    _LegalSection(
      heading: '2. Alarm Delivery & Non-Emergency Disclaimer',
      body:
          'Alarm delivery depends on your device operating system, Active Alarm Device designation, OS notification/exact-alarm permissions, battery optimization settings, and network availability. Shared Dailies is designed for everyday routines and reminders and must NOT be relied upon for medical, life-safety, emergency, or mission-critical alerts.',
    ),
    _LegalSection(
      heading: '3. Shared Alarm Etiquette & Guardrails',
      body:
          'Quiet Hours and per-sender Alarm Permissions are enforced on the recipient device. Only one device per account may be designated as the Active Alarm Device. You agree to use shared schedules and voice clips respectfully and only with consented Group Members.',
    ),
    _LegalSection(
      heading: '4. Voice Clips & 7-Day Expiry',
      body:
          'Voice clips (5–15 seconds) are stored solely to deliver and replay scheduled Voice Alarms. Voice clip audio automatically expires and is permanently deleted from cloud storage and local device cache 7 days after the Daily\'s scheduled time.',
    ),
    _LegalSection(
      heading: '5. Groups, Ownership & Account Deletion',
      body:
          'You may leave any Group at any time; leaving immediately cancels locally scheduled alarms and purges cached audio for that Group. If you delete your account in Settings, your profile, personal Dailies, and uploaded voice clips are purged, future shared Dailies you created are cancelled, and past shared contributions are anonymized as "Former Member".',
    ),
    _LegalSection(
      heading: '6. Acceptable Use',
      body:
          'You must not abuse invite codes, harass Members, upload unlawful or abusive audio, attempt to bypass rate limits or security controls, or disrupt service availability.',
    ),
  ];

  static const _privacySections = <_LegalSection>[
    _LegalSection(
      heading: '1. Information We Store',
      body:
          'When you use Shared Dailies, the app stores your display name, timezone, Active Alarm Device metadata, Battery Status, Quiet Hours preferences, Group memberships, Dailies (titles, times, notes, checklists, Quick Replies), and optional voice clips.',
    ),
    _LegalSection(
      heading: '2. Local Offline-First Storage',
      body:
          'Your schedules and settings are stored locally on your device in an encrypted-token + local database architecture so your Timeline and armed alarms continue working offline.',
    ),
    _LegalSection(
      heading: '3. Cloud Sync & Authentication',
      body:
          'When connected to a configured Supabase backend, authentication uses Email OTP/Magic Link, Google Sign-In, or Sign in with Apple, and syncs data strictly within Groups where you are an active Member.',
    ),
    _LegalSection(
      heading: '4. Automatic 7-Day Voice Clip Purge',
      body:
          'Audio recordings are automatically removed 7 days after the scheduled Daily timestamp—both on your device cache and on cloud storage—unless cleared earlier when leaving a Group or deleting your account.',
    ),
    _LegalSection(
      heading: '5. No Ad Tracking or Data Sale',
      body:
          'Shared Dailies never sells personal data, never embeds third-party advertising SDKs, and does not profile users across unrelated apps.',
    ),
    _LegalSection(
      heading: '6. Your Controls',
      body:
          'You can update your display name, toggle Quiet Hours, manage per-sender permissions, revoke OS notification/alarm permissions, leave Groups, or permanently delete your account from Settings.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final isTerms = type == LegalDocumentType.terms;
    final title = isTerms ? 'Terms & Conditions' : 'Privacy Policy';
    final sections = isTerms ? _termsSections : _privacySections;
    final scaledToolbarHeight =
        MediaQuery.textScalerOf(context).scale(56).clamp(56.0, 120.0);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: scaledToolbarHeight,
        title: Semantics(
          header: true,
          child: Text(title, style: typography.cardTitle),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Effective Date: December 21, 2026 • Shared Dailies v1.0.0',
                style: typography.labelBadge.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              for (final section in sections) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s3),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    decoration: BoxDecoration(
                      color: colors.bgSurface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(color: colors.borderHairline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            section.heading,
                            style: typography.cardTitle,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          section.body,
                          style: typography.bodyBase.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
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
