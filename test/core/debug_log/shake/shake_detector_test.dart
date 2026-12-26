import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/debug_log/shake/shake_detector.dart';

/// Mẫu gia tốc tiêm tay — không cảm biến thật.
AccelSample _g(double g, int ms) => AccelSample(
  0,
  0,
  g * 9.80665,
  DateTime(2026).add(Duration(milliseconds: ms)),
);

void main() {
  group('ngưỡng', () {
    test('máy nằm yên (1g) và đi bộ (~1.8g) không kích hoạt', () {
      final d = ShakeDetector();
      for (var ms = 0; ms < 3000; ms += 60) {
        expect(d.add(_g(ms.isEven ? 1 : 1.8, ms)), isFalse);
      }
    });

    test('MỘT đỉnh vượt ngưỡng (va chạm) chưa đủ — cần minHits', () {
      final d = ShakeDetector();
      expect(d.add(_g(3.5, 0)), isFalse);
      expect(d.add(_g(1, 60)), isFalse);
    });

    test('hai đỉnh trong cửa sổ 500ms ⇒ kích hoạt đúng một lần', () {
      final d = ShakeDetector();
      expect(d.add(_g(3, 0)), isFalse);
      expect(d.add(_g(3, 120)), isTrue);
    });

    test('hai đỉnh cách nhau quá cửa sổ ⇒ không kích hoạt', () {
      final d = ShakeDetector();
      expect(d.add(_g(3, 0)), isFalse);
      expect(d.add(_g(3, 700)), isFalse);
    });

    test('ngưỡng cấu hình được', () {
      final gentle = ShakeDetector(thresholdG: 1.5);
      expect(gentle.add(_g(1.8, 0)), isFalse);
      expect(gentle.add(_g(1.8, 60)), isTrue);
    });
  });

  group('cooldown', () {
    test('lắc liên tục trong 1s chỉ kích hoạt một lần', () {
      final d = ShakeDetector();
      final triggers = <int>[];
      for (var ms = 0; ms < 1000; ms += 60) {
        if (d.add(_g(3.2, ms))) triggers.add(ms);
      }
      expect(triggers, [60]);
    });

    test('hết cooldown thì kích hoạt lại được', () {
      final d = ShakeDetector();
      expect(d.add(_g(3, 0)), isFalse);
      expect(d.add(_g(3, 100)), isTrue);
      expect(d.add(_g(3, 900)), isFalse); // trong cooldown
      expect(d.add(_g(3, 1150)), isFalse); // đỉnh đầu sau cooldown
      expect(d.add(_g(3, 1250)), isTrue);
    });

    test('reset (app vào nền) quên cooldown và đỉnh dở dang', () {
      final d = ShakeDetector()
        ..add(_g(3, 0))
        ..add(_g(3, 100))
        ..reset();
      expect(d.add(_g(3, 200)), isFalse);
      expect(d.add(_g(3, 260)), isTrue);
    });
  });
}
