import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/firebase/firebase_bootstrap.dart';

void main() {
  group('initFirebase', () {
    test('trả true khi bộ khởi tạo chạy xong', () async {
      var called = 0;

      final ok = await initFirebase(initializer: () async => called++);

      expect(ok, isTrue);
      expect(called, 1);
    });

    test('trả false và không ném lỗi khi bộ khởi tạo lỗi (thiếu google-services.json)', () async {
      final ok = await initFirebase(initializer: () async => throw StateError('thiếu cấu hình'));

      expect(ok, isFalse);
    });
  });
}
