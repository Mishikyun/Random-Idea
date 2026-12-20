import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_dailies/features/groups/data/group_repository.dart';

class _MockGroupRemote extends Mock implements GroupRemoteGateway {}

class _MockLocalCleanup extends Mock implements LocalGroupCleanup {}

void main() {
  group('GroupRepository', () {
    late _MockGroupRemote remote;
    late _MockLocalCleanup cleanup;
    late GroupRepository repo;

    setUp(() {
      remote = _MockGroupRemote();
      cleanup = _MockLocalCleanup();
      repo = GroupRepository(remote: remote, localCleanup: cleanup);
    });

    test('maps rate limit and 10-member cap errors to typed GroupJoinException',
        () async {
      when(() => remote.joinGroupByInviteCode(any())).thenThrow(
        Exception('Too many failed invite attempts. Try again in 15 minutes.'),
      );

      await expectLater(
        () => repo.joinByInviteCode('abcd2345'),
        throwsA(
          isA<GroupJoinException>().having(
            (e) => e.reason,
            'reason',
            GroupJoinFailureReason.rateLimited,
          ),
        ),
      );

      when(() => remote.joinGroupByInviteCode(any())).thenThrow(
        Exception('Group has reached the v1 limit of 10 members'),
      );

      await expectLater(
        () => repo.joinByInviteCode('abcd2345'),
        throwsA(
          isA<GroupJoinException>().having(
            (e) => e.reason,
            'reason',
            GroupJoinFailureReason.groupFull,
          ),
        ),
      );
    });

    test('leaveGroup purges local alarms and cached clips after remote RPC',
        () async {
      when(() => remote.leaveGroup('g1')).thenAnswer((_) async {});
      when(() => cleanup.purgeGroupAlarmsAndClips('g1'))
          .thenAnswer((_) async {});

      await repo.leaveGroup('g1');

      verifyInOrder([
        () => remote.leaveGroup('g1'),
        () => cleanup.purgeGroupAlarmsAndClips('g1'),
      ]);
    });
  });
}
