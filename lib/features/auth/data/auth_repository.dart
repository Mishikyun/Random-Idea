import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/security/secure_token_storage.dart';
import '../domain/user_profile.dart';

/// Abstraction over remote auth & user profile persistence for testability.
abstract interface class AuthRemoteGateway {
  String? get currentUserId;
  Future<void> sendEmailOtp({required String email});
  Future<void> verifyEmailOtp({required String email, required String token});
  Future<void> signInWithGoogleIdToken({
    required String idToken,
    String? accessToken,
  });
  Future<void> signInWithAppleIdToken({
    required String idToken,
    required String rawNonce,
  });
  Future<UserProfile?> fetchProfile(String userId);
  Future<UserProfile> upsertProfile(UserProfile profile);
  Future<void> updateTimezone({
    required String userId,
    required String timezone,
  });
  Future<void> signOut();
}

class SupabaseAuthRemoteGateway implements AuthRemoteGateway {
  SupabaseAuthRemoteGateway(this._client);

  final SupabaseClient _client;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Future<void> sendEmailOtp({required String email}) async {
    await _client.auth.signInWithOtp(email: email.trim());
  }

  @override
  Future<void> verifyEmailOtp({
    required String email,
    required String token,
  }) async {
    await _client.auth.verifyOTP(
      email: email.trim(),
      token: token.trim(),
      type: OtpType.email,
    );
  }

  @override
  Future<void> signInWithGoogleIdToken({
    required String idToken,
    String? accessToken,
  }) async {
    await _client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: accessToken,
    );
  }

  @override
  Future<void> signInWithAppleIdToken({
    required String idToken,
    required String rawNonce,
  }) async {
    await _client.auth.signInWithIdToken(
      provider: OAuthProvider.apple,
      idToken: idToken,
      nonce: rawNonce,
    );
  }

  @override
  Future<UserProfile?> fetchProfile(String userId) async {
    final data = await _client
        .from('users')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (data == null) return null;
    return UserProfile.fromJson(data);
  }

  @override
  Future<UserProfile> upsertProfile(UserProfile profile) async {
    final data = await _client
        .from('users')
        .upsert(profile.toUpsertPayload())
        .select()
        .single();
    return UserProfile.fromJson(data);
  }

  @override
  Future<void> updateTimezone({
    required String userId,
    required String timezone,
  }) async {
    await _client
        .from('users')
        .update(<String, dynamic>{'timezone': timezone})
        .eq('id', userId);
  }

  @override
  Future<void> signOut() => _client.auth.signOut();
}

typedef TimezoneReader = Future<String> Function();

class AuthRepository {
  AuthRepository({
    required AuthRemoteGateway remote,
    required SecureTokenStorage tokenStorage,
    required TimezoneReader readOsTimezone,
  })  : _remote = remote,
        _tokenStorage = tokenStorage,
        _readOsTimezone = readOsTimezone;

  final AuthRemoteGateway _remote;
  final SecureTokenStorage _tokenStorage;
  final TimezoneReader _readOsTimezone;

  String? get currentUserId => _remote.currentUserId;

  Future<void> sendEmailOtp(String email) {
    final normalized = email.trim();
    if (normalized.isEmpty || !normalized.contains('@')) {
      throw const FormatException('Enter a valid email address.');
    }
    return _remote.sendEmailOtp(email: normalized);
  }

  Future<void> verifyEmailOtp({required String email, required String token}) {
    final cleanToken = token.trim();
    if (cleanToken.length < 6) {
      throw const FormatException('Enter the 6-digit verification code.');
    }
    return _remote.verifyEmailOtp(email: email.trim(), token: cleanToken);
  }

  Future<void> signInWithGoogle({
    required String idToken,
    String? accessToken,
  }) {
    return _remote.signInWithGoogleIdToken(
      idToken: idToken,
      accessToken: accessToken,
    );
  }

  Future<void> signInWithApple({
    required String idToken,
    required String rawNonce,
  }) {
    return _remote.signInWithAppleIdToken(
      idToken: idToken,
      rawNonce: rawNonce,
    );
  }

  Future<UserProfile> completeProfileSetup({
    required String displayName,
    required String activeDeviceName,
    required String platform,
    required int osMajorVersion,
    String? fcmToken,
  }) async {
    final uid = _remote.currentUserId;
    if (uid == null) {
      throw StateError('User must be authenticated before profile setup.');
    }
    final cleanName = displayName.trim();
    if (cleanName.isEmpty || cleanName.length > 50) {
      throw const FormatException('Display name must be 1 to 50 characters.');
    }

    final deviceId = await _tokenStorage.getOrCreateDeviceId();
    final timezone = await _readOsTimezone();

    final profile = UserProfile(
      id: uid,
      displayName: cleanName,
      batteryMode: BatteryMode.normal,
      timezone: timezone,
      activeDeviceId: deviceId,
      activeDeviceName: activeDeviceName.trim().isEmpty
          ? platform
          : activeDeviceName.trim(),
      fcmToken: fcmToken,
      platform: platform,
      osMajorVersion: osMajorVersion,
    );

    return _remote.upsertProfile(profile);
  }

  /// Detects OS timezone changes on app launch/resume and syncs them.
  /// Returns true when the timezone changed and future alarms need Quiet Hours re-evaluation.
  Future<bool> syncTimezoneIfChanged({
    required String currentStoredTimezone,
  }) async {
    final uid = _remote.currentUserId;
    if (uid == null) return false;
    final osTimezone = await _readOsTimezone();
    if (osTimezone.isEmpty || osTimezone == currentStoredTimezone) {
      return false;
    }
    await _remote.updateTimezone(userId: uid, timezone: osTimezone);
    return true;
  }

  Future<void> signOut() async {
    await _remote.signOut();
    await _tokenStorage.clearSessionTokens();
  }
}
