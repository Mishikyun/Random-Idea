import 'dart:math';

/// Crockford Base32 8-character invite code utilities (`XXXX-XXXX`).
class InviteCode {
  const InviteCode._();

  static const String alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
  static final RegExp pattern = RegExp(
    r'^[0-9A-HJKMNP-TV-Z]{4}-[0-9A-HJKMNP-TV-Z]{4}$',
  );

  /// Generates a cryptographically random `XXXX-XXXX` Crockford Base32 code.
  static String generate([Random? random]) {
    final rng = random ?? Random.secure();
    final buffer = StringBuffer();
    for (var i = 0; i < 8; i++) {
      if (i == 4) buffer.write('-');
      buffer.write(alphabet[rng.nextInt(alphabet.length)]);
    }
    return buffer.toString();
  }

  /// Normalizes user input (`a1b2 c3d4` or `a1b2-c3d4`) into `XXXX-XXXX`.
  static String normalize(String raw) {
    final compact = raw.toUpperCase().replaceAll(RegExp(r'[\s-]+'), '');
    if (compact.length != 8) {
      return raw.trim().toUpperCase();
    }
    return '${compact.substring(0, 4)}-${compact.substring(4, 8)}';
  }

  static bool isValid(String code) => pattern.hasMatch(normalize(code));
}
