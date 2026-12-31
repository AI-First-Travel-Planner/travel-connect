// TASK-194 · TC-T194-1, 4, 5: dựng ảnh check-in có bộ lọc và khung bằng bộ vẽ thật.

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/features/checkin/data/photo_renderer.dart';
import 'package:travel_connect/features/checkin/domain/photo_look.dart';
import 'package:travel_connect/features/checkin/domain/photo_painter.dart';

import '../../support/fake_image_source.dart';

const _red = Color(0xFFFF0000);
const _blue = Color(0xFF0000FF);
final PhotoCaption _caption = (place: 'Mì Quảng Bà Mua', day: DateTime.utc(2026, 12, 30));

/// Ảnh nửa trái [left], nửa phải [right].
Future<Uint8List> _source(int width, int height, {Color left = _red, Color right = _blue}) async {
  final recorder = ui.PictureRecorder();
  final half = width / 2;
  Canvas(recorder)
    ..drawRect(Rect.fromLTWH(0, 0, half, height.toDouble()), Paint()..color = left)
    ..drawRect(Rect.fromLTWH(half, 0, half, height.toDouble()), Paint()..color = right);
  final image = await recorder.endRecording().toImage(width, height);
  return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
}

class _Pixels {
  _Pixels(this.width, this.height, this._bytes);

  final int width;
  final int height;
  final ByteData _bytes;

  (int, int, int) at(int x, int y) {
    final i = (y * width + x) * 4;
    return (_bytes.getUint8(i), _bytes.getUint8(i + 1), _bytes.getUint8(i + 2));
  }
}

/// Dựng ảnh rồi đọc điểm màu của bản đưa cho bước nén.
Future<_Pixels> _render(Uint8List source, PhotoLook look, {PhotoCaption? caption}) async {
  final sanitizer = FakeImageSanitizer(SanitizedImage(Uint8List(1)));
  final outcome = await DevicePhotoRenderer(sanitizer).render(source, look: look, caption: caption ?? _caption);
  expect(outcome, same(sanitizer.outcome));
  final codec = await ui.instantiateImageCodec(sanitizer.encoded.single);
  final image = (await codec.getNextFrame()).image;
  return _Pixels(image.width, image.height, (await image.toByteData())!);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('TC-T194-1: Đen trắng trên điểm màu (200, 100, 50)', () async {
    const color = Color(0xFFC86432);
    final pixels = await _render(
      await _source(8, 8, left: color, right: color),
      (filter: PhotoFilter.mono, frame: PhotoFrame.none),
    );
    final (r, g, b) = pixels.at(4, 4);
    expect((pixels.width, pixels.height), (8, 8));
    expect((g, b), (r, r));
    expect(r, closeTo(118, 1));
  });

  test('TC-T194-4: Cuộn phim thêm dải lỗ trên và dưới, ảnh bên trong không méo', () async {
    final pixels = await _render(await _source(40, 30), (filter: PhotoFilter.original, frame: PhotoFrame.film));
    expect(pixels.width, 40);
    expect(pixels.height, greaterThan(30));
    final middle = pixels.height ~/ 2;
    expect(pixels.at(2, middle), (255, 0, 0));
    expect(pixels.at(37, middle), (0, 0, 255));
    final isPhoto = [for (var y = 0; y < pixels.height; y++) pixels.at(2, y) == (255, 0, 0)];
    expect(isPhoto.where((is_) => is_).length, closeTo(30, 1), reason: 'ảnh vẫn cao 30, rộng 40');
    expect((isPhoto.first, isPhoto.last), (false, false));
  });

  test('ảnh ra không quá 2.048 px, giữ tỉ lệ', () {
    for (final frame in PhotoFrame.values) {
      final size = photoLookSize(const Size(1536, 2048), frame);
      expect(size.longestSide, lessThanOrEqualTo(2048), reason: '$frame');
      if (frame != PhotoFrame.film) expect(size, const Size(1536, 2048));
    }
  });

  test('Ảnh lấy liền: viền giấy trắng quanh ảnh, đủ hai nửa ảnh', () async {
    for (final (width, height) in [(320, 240), (240, 320), (640, 160)]) {
      final pixels = await _render(
        await _source(width, height),
        (filter: PhotoFilter.original, frame: PhotoFrame.instant),
      );
      expect((pixels.width, pixels.height), (width, height));
      final row = [for (var x = 0; x < width; x++) pixels.at(x, height * 2 ~/ 5)];
      final red = row.where((c) => c == (255, 0, 0)).length;
      final blue = row.where((c) => c == (0, 0, 255)).length;
      expect(red, greaterThan(10), reason: '$width×$height');
      expect(blue, closeTo(red, 2), reason: 'không cắt lệch, $width×$height');
      expect(row, contains((255, 255, 255)));
      expect(row.first, isNot((255, 0, 0)), reason: 'nền ngoài thẻ là ảnh làm mờ, tối hơn');
    }
  });

  test('bộ lọc áp vào ảnh, không áp vào giấy của khung', () async {
    final pixels = await _render(await _source(320, 240), (filter: PhotoFilter.sepia, frame: PhotoFrame.placeCard));
    final (r, g, b) = pixels.at(10, 10);
    expect(r, greaterThan(g));
    expect(g, greaterThan(b));
    // Thẻ trắng 94% nên còn ám màu ảnh rất nhẹ.
    final (cr, cg, cb) = pixels.at(300, 220);
    expect([cr, cg, cb], everyElement(greaterThan(235)));
  });

  for (final frame in [PhotoFrame.instant, PhotoFrame.placeCard]) {
    test('AC-T194-3: $frame có tên nơi và ngày trên ảnh dựng ra', () async {
      final source = await _source(320, 240);
      final look = (filter: PhotoFilter.original, frame: frame);
      final layout = layoutPhotoCaption(const Size(320, 240), frame, _caption);
      final full = await _render(source, look);
      final blank = await _render(source, look, caption: (place: null, day: null));
      for (final text in [layout.placeAt & layout.place.size, layout.dayAt & layout.day.size]) {
        var different = 0;
        for (var y = text.top.ceil(); y < text.bottom; y++) {
          for (var x = text.left.ceil(); x < text.right; x++) {
            if (full.at(x, y) != blank.at(x, y)) different++;
          }
        }
        expect(different, greaterThan(50));
      }
      layout.place.dispose();
      layout.day.dispose();
    });
  }

  group('TC-T194-5 · chữ in trên khung', () {
    test('tên dài bị cắt có dấu ba chấm', () {
      final layout = layoutPhotoCaption(const Size(320, 240), PhotoFrame.placeCard, (place: 'a' * 80, day: null));
      expect(layout.place.didExceedMaxLines, isTrue);
      layout.place.dispose();
      layout.day.dispose();
    });

    final long = 'Quán ăn gia đình ' * 5;
    for (final frame in [PhotoFrame.instant, PhotoFrame.placeCard]) {
      for (final size in const [Size(320, 240), Size(240, 320), Size(1536, 2048), Size(2048, 512), Size(512, 2048)]) {
        test('$frame $size: tên 80 ký tự tối đa hai dòng, không tràn', () {
          final layout = layoutPhotoCaption(size, frame, (place: long.substring(0, 80), day: _caption.day));
          expect(layout.place.computeLineMetrics().length, lessThanOrEqualTo(2));
          final place = layout.placeAt & layout.place.size;
          final day = layout.dayAt & layout.day.size;
          for (final text in [place, day]) {
            expect(text.left, greaterThanOrEqualTo(layout.box.left));
            expect(text.top, greaterThanOrEqualTo(layout.box.top));
            expect(text.right, lessThanOrEqualTo(layout.box.right));
            expect(text.bottom, lessThanOrEqualTo(layout.box.bottom));
          }
          expect(place.overlaps(day), isFalse);
          expect((Offset.zero & size).intersect(layout.box), layout.box);
          expect(layout.day.plainText, '30/12/2026');
          layout.place.dispose();
          layout.day.dispose();
        });
      }
    }
  });

  test('byte không phải ảnh: báo không dùng được, không ném lỗi', () async {
    final sanitizer = FakeImageSanitizer(SanitizedImage(Uint8List(1)));
    final outcome = await DevicePhotoRenderer(sanitizer).render(
      Uint8List.fromList([1, 2, 3]),
      look: (filter: PhotoFilter.sea, frame: PhotoFrame.none),
      caption: _caption,
    );
    expect((outcome as ImageNotSanitized).error, ImageSanitizeError.unsupported);
    expect(sanitizer.encoded, isEmpty);
  });
}
