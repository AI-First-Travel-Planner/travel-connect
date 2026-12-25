// TASK-082 · TC-20: tra ảnh nơi đến, phân biệt "không có ảnh" với ảnh chung.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/widgets/place_image.dart';

void main() {
  test('TC-01/02 Bảng ảnh theo bước có tệp và nguồn', () {
    final credits = File('assets/photos/CREDITS.md').readAsStringSync();
    for (final entry in const {
      'Vũng Tàu': ['nhinhaidang', 'haidang', 'baisau', 'tuongchua'],
      'Hội An': ['hoianst', 'hoian'],
      'Đà Nẵng': ['danang', 'mykhe', 'sontra', 'cham'],
      'Đà Lạt': ['dalat'],
      'Huế': ['hue'],
      'Hà Tiên': ['hatien'],
      'Hà Nội': ['hanoi'],
      'Nha Trang': ['nhatrang'],
      'TP.HCM': ['hcm'],
      'Hồ Chí Minh': ['hcm'],
      'Sài Gòn': ['hcm'],
      'Côn Đảo': <String>[],
    }.entries) {
      expect(PlaceImage.photosOf(entry.key), entry.value);
      for (final key in entry.value) {
        expect(File('assets/photos/$key.jpg').existsSync(), isTrue);
        expect(credits, contains('$key.jpg'));
      }
    }
    expect(PlaceImage.photoKeyOf('Vũng Tàu'), 'vungtau');
  });
  testWidgets('Ảnh lỗi ở màn khác vẫn có biểu tượng', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(
          children: [
            PlacePhoto(name: 'missing'),
            PlaceImage(name: 'missing', overlay: true),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.landscape_outlined), findsNWidgets(2));
  });
  test('photoKeyOf: có ảnh riêng thì trả khoá, không có thì null', () {
    expect(PlaceImage.photoKeyOf('Đà Lạt'), 'dalat');
    expect(PlaceImage.photoKeyOf('Sài Gòn'), 'hcm');
    expect(PlaceImage.photoKeyOf('Côn Đảo'), isNull);
  });

  test('keyFor giữ ảnh chung cho nơi chưa có ảnh', () {
    expect(PlaceImage.keyFor('Đà Lạt'), 'dalat');
    expect(PlaceImage.keyFor('Côn Đảo'), 'palms');
  });
}
