import 'package:flutter/painting.dart';

/// Token chữ — MASTER §3.2. `type.family` chờ brand ⇒ dùng phông mặc định hệ thống.
/// `height` = chiều cao dòng ÷ cỡ chữ (vd 22sp / 28 ⇒ 28 / 22).
abstract final class AppTypography {
  static TextStyle get numeralLg => numeral.copyWith(fontSize: 24);
  static TextStyle get numeralMd => numeral.copyWith(fontSize: 22);

  static const TextStyle titleLg = TextStyle(fontSize: 22, height: 28 / 22);
  static const TextStyle titleMd =
      TextStyle(fontSize: 16, height: 24 / 16, fontWeight: FontWeight.w700);
  static const TextStyle body = TextStyle(fontSize: 16, height: 24 / 16);
  static const TextStyle bodySm = TextStyle(fontSize: 14, height: 20 / 14);
  static const TextStyle label =
      TextStyle(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w500);
  static const TextStyle money = TextStyle(
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // ── Chờ duyệt bổ sung vào MASTER §3.2 ─────────────────────────────────────
  // Các màn đã duyệt đang dùng những cỡ chữ này nhưng MASTER chưa có token.
  // Giữ đúng cỡ/chiều cao đang hiển thị; khi MASTER chốt thì gộp lại.

  /// Số lớn (đếm ngày, chặng) trên nền thẻ.
  static const TextStyle numeral = TextStyle(
    fontSize: 40,
    height: 1.1,
    fontWeight: FontWeight.w700,
  );

  /// Tiêu đề lớn đầu màn (Trang chủ).
  static const TextStyle display = TextStyle(
    fontSize: 34,
    height: 1.18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.7,
  );

  /// Tiêu đề màn giới thiệu / đăng nhập.
  static const TextStyle headline = TextStyle(
    fontSize: 30,
    height: 1.2,
    fontWeight: FontWeight.w700,
  );

  /// Câu hỏi lớn (màn phương án).
  static const TextStyle headlineSm = TextStyle(
    fontSize: 27,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
  );

  /// Số/tiêu đề 26sp.
  static const TextStyle headlineXs = TextStyle(
    fontSize: 26,
    height: 1.2,
    fontWeight: FontWeight.w700,
  );

  /// Tiêu đề 24sp.
  static const TextStyle titleXl = TextStyle(
    fontSize: 24,
    height: 1.2,
    fontWeight: FontWeight.w700,
  );

  /// Tiêu đề thẻ 20sp.
  static const TextStyle titleSm = TextStyle(
    fontSize: 20,
    height: 1.35,
    fontWeight: FontWeight.w700,
  );

  /// Chữ 18sp thường (không phải số tiền).
  static const TextStyle subtitle = TextStyle(fontSize: 18, height: 1.3);

  /// Chữ 17sp.
  static const TextStyle bodyLg = TextStyle(fontSize: 17, height: 1.5);

  /// Chữ 15sp.
  static const TextStyle bodyMd = TextStyle(fontSize: 15, height: 22 / 15);

  /// Chữ 13sp.
  static const TextStyle caption = TextStyle(fontSize: 13, height: 18 / 13);

  /// Chữ 12sp.
  static const TextStyle captionSm = TextStyle(fontSize: 12, height: 16 / 12);

  /// Số nhỏ 11sp.
  static const TextStyle micro = TextStyle(fontSize: 11, height: 1);

  static const TextStyle lockClock = TextStyle(
    fontSize: 84,
    height: 96 / 84,
    fontWeight: FontWeight.w700,
    letterSpacing: -2,
  );

  /// Tiêu đề bài chia sẻ / tên điểm trong ảnh bìa (`24px`).
  static const TextStyle titleCard = TextStyle(fontSize: 24, height: 32 / 24, fontWeight: FontWeight.w700);

  /// Lựa chọn mức xem ([15px] trong `.se14`).
  static const TextStyle option = TextStyle(fontSize: 15, height: 20 / 15, fontWeight: FontWeight.w600);

  /// Giấy in A4 thu nhỏ (`.pp16`, 12/17, 17/24, 11/15).
  static const TextStyle paper = TextStyle(fontSize: 12, height: 17 / 12);
  static const TextStyle paperTitle = TextStyle(fontSize: 17, height: 24 / 17, fontWeight: FontWeight.w800);
  static const TextStyle paperHead = TextStyle(fontSize: 11, height: 15 / 11, fontWeight: FontWeight.w700);
  static const TextStyle paperDay = TextStyle(fontSize: 12, height: 17 / 12, fontWeight: FontWeight.w700);
  static const TextStyle paperSummary = TextStyle(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w700);
}
