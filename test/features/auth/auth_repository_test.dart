import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_dailies/core/security/secure_token_storage.dart';
import 'package:shared_dailies/features/auth/data/auth_repository.dart';
import 'package:shared_dailies/features/auth/domain/user_profile.dart';

class _MockAuthRemoteGateway extends Mock implements AuthRemoteGateway {}

class _InMemorySecureStore implements SecureKeyValueStore {
  final Map<String, String> _data = <String, String>{};

  @override
  Future<void> delete({required String key}) async => _data.remove(key);

  @override
  Future<void> deleteAll() async => _data.clear();

  @override
  Future<String?> read({required String key}) async => _data[key];

  @override
  Future<void> write({required String key, required String value}) async =>
      _data[key] = value;
}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const UserProfile(
        id: 'u1',
        displayName: 'Alex',
        batteryMode: BatteryMode.normal,
        timezone: 'UTC',
      ),
    );
  });

  group('AuthRepository', () {
    late _MockAuthRemoteGateway remote;
    late SecureTokenStorage storage;
    late String osTimezone;
    late AuthRepository repo;

    setUp(() {
      remote = _MockAuthRemoteGateway();
      storage = SecureTokenStorage(store: _InMemorySecureStore());
      osTimezone = 'Asia/Manila';
      repo = AuthRepository(
        remote: remote,
        tokenStorage: storage,
        readOsTimezone: () async => osTimezone,
      );
    });

    test('rejects invalid email format before hitting remote', () async {
      expect(() => repo.sendEmailOtp('invalid-email'), throwsFormatException);
      verifyNever(() => remote.sendEmailOtp(email: any(named: 'email')));
    });

    test('completeProfileSetup persists deviceId, timezone, and profile',
        () async {
      when(() => remote.currentUserId).thenReturn('user-123');
      when(() => remote.upsertProfile(any())).thenAnswer(
        (inv) async => inv.positionalArguments.first as UserProfile,
      );

      final result = await repo.completeProfileSetup(
        displayName: '  Alex  ',
        activeDeviceName: 'Pixel 9',
        platform: 'android',
        osMajorVersion: 15,
      );

      expect(result.displayName, 'Alex');
      expect(result.timezone, 'Asia/Manila');
      expect(result.activeDeviceId, isNotNull);
      expect(result.activeDeviceName, 'Pixel 9');
      expect(result.batteryMode, BatteryMode.normal);

      // Re-reading device ID returns the exact same persisted ID.
      expect(await storage.getOrCreateDeviceId(), result.activeDeviceId);
    });

    test('syncTimezoneIfChanged updates remote only when OS timezone drifts',
        () async {
      when(() => remote.currentUserId).thenReturn('user-123');
      when(
        () => remote.updateTimezone(
          userId: any(named: 'userId'),
          timezone: any(named: 'timezone'),
        ),
      ).thenAnswer((_) async {});

      final unchanged =
          await repo.syncTimezoneIfChanged(currentStoredTimezone: 'Asia/Manila');
      expect(unchanged, isFalse);

      osTimezone = 'Asia/Tokyo';
      final changed =
          await repo.syncTimezoneIfChanged(currentStoredTimezone: 'Asia/Manila');
      expect(changed, isTrue);

      verify(
        () => remote.updateTimezone(userId: 'user-123', timezone: 'Asia/Tokyo'),
      ).called(1);
    });
  });
}
