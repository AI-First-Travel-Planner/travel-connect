// TASK-020 · TC-06: so sánh điểm đến theo `id` khi cả hai có, còn lại theo tên (FR-T020-3).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/models/models.dart';

void main() {
  group('TC-06 · Destination ==', () {
    test('cùng id, khác tên hiển thị: bằng nhau', () {
      const a = Destination(id: 'x1', code: 'tp_hcm', name: 'TP.HCM', province: '');
      const b = Destination(id: 'x1', code: 'tp_hcm', name: 'Hồ Chí Minh', province: '');
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('khác id, cùng tên: khác nhau', () {
      const a = Destination(id: 'x1', name: 'Hội An', province: '');
      const b = Destination(id: 'x2', name: 'Hội An', province: '');
      expect(a, isNot(b));
    });

    test('một bên thiếu id, cùng tên: bằng nhau (nháp từ câu kể ở RD-01)', () {
      const fromServer = Destination(id: 'x3', code: 'hoi_an', name: 'Hội An', province: '');
      const fromPrompt = Destination(name: 'Hội An', province: 'Đà Nẵng');
      expect(fromServer, fromPrompt);
      expect(fromPrompt, fromServer);
      expect(fromServer.hashCode, fromPrompt.hashCode);
    });

    test('không bên nào có id: so tên như trước', () {
      expect(const Destination(name: 'Huế', province: 'Huế'), const Destination(name: 'Huế', province: 'khác'));
      expect(const Destination(name: 'Huế', province: 'Huế'), isNot(const Destination(name: 'Hà Nội', province: 'Hà Nội')));
    });

    test('id và code mặc định null', () {
      const d = Destination(name: 'Huế', province: 'Huế');
      expect(d.id, isNull);
      expect(d.code, isNull);
    });
  });
}
