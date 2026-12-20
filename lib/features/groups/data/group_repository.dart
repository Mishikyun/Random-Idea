import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/invite_code.dart';

@immutable
class GroupModel {
  const GroupModel({
    required this.id,
    required this.name,
    required this.inviteCode,
    this.createdBy,
  });

  final String id;
  final String name;
  final String inviteCode;
  final String? createdBy;

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    return GroupModel(
      id: json['id'] as String,
      name: json['name'] as String,
      inviteCode: json['invite_code'] as String,
      createdBy: json['created_by'] as String?,
    );
  }
}

enum GroupJoinFailureReason {
  invalidFormat,
  notFound,
  rateLimited,
  groupFull,
  unknown,
}

class GroupJoinException implements Exception {
  const GroupJoinException(this.reason, this.message);

  final GroupJoinFailureReason reason;
  final String message;

  @override
  String toString() => 'GroupJoinException($reason): $message';
}

/// Cleans local native alarms and cached voice clips when leaving/removed from a Group.
abstract interface class LocalGroupCleanup {
  Future<void> purgeGroupAlarmsAndClips(String groupId);
}

abstract interface class GroupRemoteGateway {
  String? get currentUserId;
  Future<GroupModel> createGroup({
    required String name,
    required String inviteCode,
  });
  Future<GroupModel> joinGroupByInviteCode(String normalizedCode);
  Future<void> leaveGroup(String groupId);
}

class SupabaseGroupRemoteGateway implements GroupRemoteGateway {
  SupabaseGroupRemoteGateway(this._client);

  final SupabaseClient _client;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Future<GroupModel> createGroup({
    required String name,
    required String inviteCode,
  }) async {
    final uid = currentUserId;
    if (uid == null) {
      throw StateError('Authentication required to create a Group.');
    }

    final groupRow = await _client
        .from('groups')
        .insert(<String, dynamic>{
          'name': name.trim(),
          'invite_code': inviteCode,
          'created_by': uid,
        })
        .select()
        .single();

    final group = GroupModel.fromJson(groupRow);
    await _client.from('group_members').insert(<String, dynamic>{
      'group_id': group.id,
      'user_id': uid,
      'role': 'owner',
    });
    return group;
  }

  @override
  Future<GroupModel> joinGroupByInviteCode(String normalizedCode) async {
    final data = await _client.rpc<Map<String, dynamic>>(
      'join_group_by_invite_code',
      params: <String, dynamic>{'code': normalizedCode},
    );
    return GroupModel.fromJson(data);
  }

  @override
  Future<void> leaveGroup(String groupId) async {
    await _client.rpc<void>(
      'leave_group',
      params: <String, dynamic>{'gid': groupId},
    );
  }
}

class GroupRepository {
  GroupRepository({
    required GroupRemoteGateway remote,
    required LocalGroupCleanup localCleanup,
  })  : _remote = remote,
        _localCleanup = localCleanup;

  final GroupRemoteGateway _remote;
  final LocalGroupCleanup _localCleanup;

  Future<GroupModel> createGroup({required String name}) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty || cleanName.length > 60) {
      throw const FormatException('Group name must be 1 to 60 characters.');
    }
    final code = InviteCode.generate();
    return _remote.createGroup(name: cleanName, inviteCode: code);
  }

  Future<GroupModel> joinByInviteCode(String rawCode) async {
    final normalized = InviteCode.normalize(rawCode);
    if (!InviteCode.isValid(normalized)) {
      throw const GroupJoinException(
        GroupJoinFailureReason.invalidFormat,
        'Enter an 8-character invite code (XXXX-XXXX).',
      );
    }

    try {
      return await _remote.joinGroupByInviteCode(normalized);
    } catch (error) {
      final text = error.toString().toLowerCase();
      if (text.contains('too many failed invite attempts')) {
        throw const GroupJoinException(
          GroupJoinFailureReason.rateLimited,
          'Too many failed attempts. Please wait 15 minutes and try again.',
        );
      }
      if (text.contains('limit of 10 members')) {
        throw const GroupJoinException(
          GroupJoinFailureReason.groupFull,
          'This Group already has the maximum of 10 Members.',
        );
      }
      if (text.contains('not found')) {
        throw const GroupJoinException(
          GroupJoinFailureReason.notFound,
          'Invite code not found. Double-check and try again.',
        );
      }
      throw const GroupJoinException(
        GroupJoinFailureReason.unknown,
        'Unable to join Group right now. Please try again.',
      );
    }
  }

  Future<void> leaveGroup(String groupId) async {
    await _remote.leaveGroup(groupId);
    await _localCleanup.purgeGroupAlarmsAndClips(groupId);
  }
}
