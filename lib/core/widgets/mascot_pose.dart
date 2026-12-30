import 'package:flutter/animation.dart';

/// Tâm trạng của nhân vật La Cà, khớp prototype.
enum MascotMood { hi, happy, oops, think, sleep }

/// Cách La Cà cử động.
enum MascotMotion {
  /// Diễn một lượt theo tâm trạng rồi đứng yên.
  once,

  /// Nhún, chớp mắt, động tai, vẫy tay liên tục. Chỉ cho nút La Cà nổi.
  lively,

  /// Nhún và đảo mắt tới khi có kết quả. Chỉ khi đang chờ AI.
  waiting,
}

/// Độ lệch của từng khớp so với hình gốc, theo đơn vị khung vẽ rộng 280. Góc tính bằng độ.
///
/// Nhịp và biên độ chép từ bản chạy thử `spikes/design/la-ca-chuyen-dong.html`
/// và `spikes/design/design-system/motion.css`.
class MascotPose {
  const MascotPose({
    this.lift = 0,
    this.shift = 0,
    this.turn = 0,
    this.stretch = const Offset(1, 1),
    this.shadow = 1,
    this.arm = 0,
    this.eyeOpen = 1,
    this.look = Offset.zero,
    this.hatLift = 0,
    this.hatTurn = 0,
    this.ear = 0,
  });

  static const rest = MascotPose();

  /// Cả người: nhấc lên, dịch ngang, nghiêng, co giãn quanh bàn chân.
  final double lift;
  final double shift;
  final double turn;
  final Offset stretch;

  /// Cỡ bóng dưới chân.
  final double shadow;

  /// Tay đang giơ.
  final double arm;

  /// 1 là mắt mở, gần 0 là nhắm.
  final double eyeOpen;
  final Offset look;
  final double hatLift;
  final double hatTurn;
  final double ear;

  static const _bobSeconds = 1.4;
  static const _waveStart = 0.1;

  /// Nhịp nhún chung: 0 là chạm đất, 1 là cao nhất.
  static double bob(double seconds) => _key(seconds / _bobSeconds % 1, const [(0, 0), (0.5, 1), (1, 0)]);

  static MascotPose lively(double seconds) {
    final up = bob(seconds);
    final cycle = seconds / 7 % 1;
    return MascotPose(
      lift: 15 * up,
      stretch: Offset.lerp(const Offset(1.045, 0.945), const Offset(0.98, 1.03), up)!,
      shadow: 1.06 - 0.26 * up,
      arm: _key(cycle, const [(0.02, 0), (0.05, -16), (0.08, 9), (0.11, -16), (0.14, 9), (0.17, -16), (0.2, 9), (0.22, 0)]),
      eyeOpen: _key(seconds / 4.7 % 1, const [(0.94, 1), (0.97, 0.08), (1, 1)]),
      hatLift: _key(cycle, const [(0.04, 0), (0.08, 6), (0.14, 6), (0.18, 0)]),
      hatTurn: _key(cycle, const [(0.04, 0), (0.08, -4), (0.14, -4), (0.18, 0)]),
      ear: _key(cycle, const [(0.5, 0), (0.52, 9), (0.54, -5), (0.56, 9), (0.58, 0)]),
    );
  }

  static MascotPose waiting(double seconds) {
    final side = _key(seconds / 2.4 % 1, const [(0, -3), (0.4, -3), (0.5, 3), (0.9, 3), (1, -3)]);
    return MascotPose(
      lift: _key(seconds / 0.7 % 1, const [(0, 0), (0.5, 6), (1, 0)]),
      look: Offset(side, -1),
    );
  }

  /// Một lượt diễn dài bao lâu.
  static Duration lengthOf(MascotMood mood) => switch (mood) {
    MascotMood.hi => const Duration(milliseconds: 1600),
    MascotMood.happy => const Duration(milliseconds: 1220),
    MascotMood.oops => const Duration(milliseconds: 1440),
    MascotMood.think => const Duration(milliseconds: 2100),
    MascotMood.sleep => const Duration(milliseconds: 4800),
  };

  static MascotPose once(MascotMood mood, double seconds) {
    if (seconds * 1000 >= lengthOf(mood).inMilliseconds) return rest;
    return switch (mood) {
      MascotMood.hi => _greet(seconds - _waveStart),
      MascotMood.happy => _cheer(seconds - _waveStart),
      MascotMood.oops => MascotPose(
        shift: _key(seconds / 0.5, const [(0, 0), (0.25, -4), (0.6, 3), (1, 0)]),
        eyeOpen: _blinkTwice(seconds),
      ),
      MascotMood.think => waiting(seconds),
      MascotMood.sleep => MascotPose(
        stretch: Offset(1, _key(seconds / 2.4 % 1, const [(0, 1), (0.5, 1.035), (1, 1)])),
      ),
    };
  }

  static MascotPose _greet(double seconds) {
    final lean = seconds / 0.9;
    return MascotPose(
      turn: _key(lean, const [(0, 0), (0.25, -7), (0.6, 6), (1, 0)]),
      hatLift: _key(lean, const [(0, 0), (0.35, 6), (0.6, 6), (1, 0)]),
      hatTurn: _key(lean, const [(0, 0), (0.35, -4), (0.6, -4), (1, 0)]),
      arm: _key(seconds / 1.5, const [(0, 0), (0.15, -16), (0.3, 9), (0.45, -16), (0.6, 9), (0.75, -16), (0.9, 9), (1, 0)]),
      eyeOpen: _blinkTwice(seconds + _waveStart),
    );
  }

  static MascotPose _cheer(double seconds) {
    if (seconds <= 0) return rest;
    final p = seconds / 0.56 % 1;
    return MascotPose(
      lift: _key(p, const [(0.18, 0), (0.55, 14), (1, 0)]),
      stretch: Offset(
        _key(p, const [(0, 1), (0.18, 1.06), (0.55, 0.97), (1, 1)]),
        _key(p, const [(0, 1), (0.18, 0.92), (0.55, 1.04), (1, 1)]),
      ),
    );
  }

  /// Chớp hai cái liền sau giây đầu.
  static double _blinkTwice(double seconds) => _key((seconds - 1) / 0.44, const [(0, 1), (0.25, 0.1), (0.5, 1), (0.75, 0.1), (1, 1)]);

  /// Giá trị tại [p] giữa các mốc, vào ra êm ở từng đoạn như `ease-in-out` của CSS.
  static double _key(double p, List<(double, double)> stops) {
    if (p <= stops.first.$1) return stops.first.$2;
    for (var i = 1; i < stops.length; i++) {
      final (at, value) = stops[i];
      if (p > at) continue;
      final (from, start) = stops[i - 1];
      return start + (value - start) * Curves.easeInOut.transform((p - from) / (at - from));
    }
    return stops.last.$2;
  }

  (double, double, double, Offset, double, double, double, Offset, double, double, double) get _fields =>
      (lift, shift, turn, stretch, shadow, arm, eyeOpen, look, hatLift, hatTurn, ear);

  @override
  bool operator ==(Object other) => other is MascotPose && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}
