import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/features/groups/domain/invite_code.dart';

void main() {
  group('InviteCode', () {
    test('generate produces valid XXXX-XXXX Crockford Base32 strings', () {
      for (var i = 0; i < 20; i++) {
        final code = InviteCode.generate();
        expect(code.length, 9);
        expect(InviteCode.isValid(code), isTrue);
      }
    });

    test('normalize uppercases and inserts hyphen on 8-char codes', () {
      expect(InviteCode.normalize('ab23 cd45'), 'AB23-CD45');
      expect(InviteCode.normalize('ab23cd45'), 'AB23-CD45');
      expect(InviteCode.isValid('ab23cd45'), isTrue);
    });

    test('rejects ambiguous Crockford characters I, L, O, U', () {
      expect(InviteCode.isValid('ILOU-1234'), isFalse);
      expect(InviteCode.isValid('1234'), isFalse);
    });
  });
}
