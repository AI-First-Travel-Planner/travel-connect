import 'dart:math';

final _secure = Random.secure();

/// UUIDv7 chữ thường dạng 8-4-4-4-12: 48 bit mili giây, phiên bản 7, variant 10, còn lại ngẫu nhiên.
/// Tự viết để khỏi thêm package `uuid` (hard rule #5).
String generateUuidV7({DateTime? now, Random? random}) {
  final rng = random ?? _secure;
  final ms = (now ?? DateTime.now()).millisecondsSinceEpoch;
  final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
  for (var i = 0; i < 6; i++) {
    bytes[i] = (ms >> (8 * (5 - i))) & 0xff;
  }
  bytes[6] = 0x70 | (bytes[6] & 0x0f);
  bytes[8] = 0x80 | (bytes[8] & 0x3f);
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
      '${hex.substring(16, 20)}-${hex.substring(20)}';
}
