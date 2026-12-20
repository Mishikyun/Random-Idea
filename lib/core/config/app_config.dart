/// Project-wide runtime configuration and v1 protocol constants.
class AppConfig {
  const AppConfig._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
  static const String googleIosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  // Audio & alarm constants (docs/TECHNICAL_REQUIREMENTS.md)
  static const int minVoiceDurationMs = 5000;
  static const int maxVoiceDurationMs = 15000;
  static const int maxVoiceBytes = 1572864; // 1.5 MB
  static const int ringTimeoutSeconds = 60;
  static const int snoozeDurationSeconds = 600; // 10 minutes
  static const int maxSnoozes = 3;
  static const int voiceClipRetentionDays = 7;
  static const int maxGroupMembers = 10;
  static const int signedUrlTtlSeconds = 900; // 15 minutes
  static const int maxQuickReplyChars = 140;

  static const String voiceClipsBucket = 'voice-clips';
  static const String alarmKitChannel = 'com.shareddailies.alarmkit';
}
