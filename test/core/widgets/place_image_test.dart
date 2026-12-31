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
  testWidgets('TC-T181-1 · có image thì vẽ đúng ảnh đó, giữ góc cắt, lớp tối, errorBuilder; null thì ảnh đóng gói', (
    tester,
  ) async {
    final server = MemoryImage(File('assets/photos/hue.jpg').readAsBytesSync());
    for (final (image, drawn) in [(server, server), (null, const AssetImage('assets/photos/dalat.jpg'))]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 200,
              height: 104,
              child: PlaceImage(name: 'dalat', image: image, overlay: true, alignment: const Alignment(0.7, 0.7)),
            ),
          ),
        ),
      );

      final picture = tester.widget<Image>(find.byType(Image));
      expect(picture.image, drawn);
      expect(picture.alignment, const Alignment(0.7, 0.7));
      expect(picture.fit, BoxFit.cover);
      expect(picture.errorBuilder, isNotNull);
      final overlay = find.descendant(of: find.byType(PlaceImage), matching: find.byType(DecoratedBox));
      expect((tester.widget<DecoratedBox>(overlay).decoration as BoxDecoration).gradient, isNotNull);
      expect(tester.getSize(overlay), const Size(200, 104), reason: 'lớp tối phủ kín ảnh');
    }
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
