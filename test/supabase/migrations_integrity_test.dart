import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Supabase SQL Migrations Integrity', () {
    late String initSql;
    late String rlsSql;
    late String bucketSql;

    setUpAll(() {
      initSql = File('supabase/migrations/202612200001_init_schema.sql')
          .readAsStringSync();
      rlsSql = File('supabase/migrations/202612200002_triggers_rls_rpcs.sql')
          .readAsStringSync();
      bucketSql = File('supabase/migrations/202612200003_voice_clips_bucket.sql')
          .readAsStringSync();
    });

    test('contains zero deprecated event_* table names', () {
      final combined = '$initSql\n$rlsSql\n$bucketSql';
      expect(
        RegExp(
          r'\b(events|event_recipients|event_checklist_items|event_quick_replies)\b',
        ).hasMatch(combined),
        isFalse,
      );
    });

    test('enables RLS on every table created in 0001', () {
      final tableMatches = RegExp(
        r'CREATE TABLE public\.([a-z0-9_]+)',
      ).allMatches(initSql);
      final tables = tableMatches.map((m) => m.group(1)!).toList();

      expect(
        tables,
        containsAll(<String>[
          'users',
          'groups',
          'group_members',
          'member_alarm_permissions',
          'dailies',
          'daily_checklist_items',
          'daily_recipients',
          'daily_quick_replies',
          'invite_join_attempts',
        ]),
      );

      for (final table in tables) {
        expect(
          rlsSql,
          contains('ALTER TABLE public.$table ENABLE ROW LEVEL SECURITY;'),
          reason: 'Missing ENABLE ROW LEVEL SECURITY for $table',
        );
      }
    });

    test('defines required integrity triggers and RPCs', () {
      for (final symbol in <String>[
        'is_group_member(',
        'enforce_group_member_cap(',
        'handle_group_member_departure(',
        'enforce_daily_creator_only_fields(',
        'reset_recipients_on_daily_reschedule(',
        'join_group_by_invite_code(',
        'leave_group(',
      ]) {
        expect(rlsSql, contains(symbol));
      }
    });

    test('configures private voice-clips bucket with 1.5MB cap and RLS', () {
      expect(bucketSql, contains("'voice-clips'"));
      expect(bucketSql, contains('1572864'));
      expect(bucketSql, contains('false'));
      expect(bucketSql, contains('voice_clips_select_scoped'));
      expect(bucketSql, contains('voice_clips_insert_scoped'));
      expect(bucketSql, contains('voice_clips_delete_owner'));
    });
  });
}
