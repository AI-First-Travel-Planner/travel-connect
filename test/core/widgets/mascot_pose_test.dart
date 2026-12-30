import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/widgets/mascot_pose.dart';

void main() {
  group('sống động', () {
    test('đầu nhịp lún xuống, giữa nhịp 1,4 giây bật lên, bóng nhỏ lại', () {
      final low = MascotPose.lively(0);
      final high = MascotPose.lively(0.7);

      expect(low.lift, 0);
      expect(low.stretch.dy, lessThan(1));
      expect(high.lift, closeTo(15, 0.01));
      expect(high.stretch.dy, greaterThan(1));
      expect(high.shadow, lessThan(low.shadow));
    });

    test('vẫy tay ở đầu chu kỳ 7 giây, sau đó hạ tay', () {
      expect(MascotPose.lively(0.35).arm, closeTo(-16, 0.01));
      expect(MascotPose.lively(3).arm, 0);
      expect(MascotPose.lively(7.35).arm, closeTo(-16, 0.01));
    });

    test('chớp mắt mỗi 4,7 giây', () {
      expect(MascotPose.lively(1).eyeOpen, 1);
      expect(MascotPose.lively(4.7 * 0.97).eyeOpen, closeTo(0.08, 0.01));
    });

    test('động tai giữa chu kỳ', () {
      expect(MascotPose.lively(1).ear, 0);
      expect(MascotPose.lively(7 * 0.52).ear, closeTo(9, 0.01));
    });
  });

  group('diễn một lượt', () {
    for (final mood in MascotMood.values) {
      test('$mood có cử động rồi về đúng tư thế nghỉ', () {
        final end = MascotPose.lengthOf(mood).inMilliseconds / 1000;
        final frames = [for (var t = 0.0; t < end; t += 0.05) MascotPose.once(mood, t)];

        expect(frames.where((p) => p != MascotPose.rest), isNotEmpty);
        expect(MascotPose.once(mood, end), MascotPose.rest);
      });
    }
  });

  test('đang nghĩ: đảo mắt hai bên và lặp lại sau 2,4 giây', () {
    expect(MascotPose.waiting(0.5).look.dx, lessThan(0));
    expect(MascotPose.waiting(1.7).look.dx, greaterThan(0));
    expect(MascotPose.waiting(2.4 + 0.5).look.dx, closeTo(MascotPose.waiting(0.5).look.dx, 0.01));
  });
}
