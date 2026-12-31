// TASK-151 · TC-T151-1, 16, 17: quét khối JPEG, thu nhỏ hai lượt, chặn ảnh còn EXIF hoặc quá 10 MB.

import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';

import '../../support/fake_image_source.dart';

typedef _Call = ({String from, int minWidth, int minHeight, int quality});

/// Làm sạch với bước nén giả: mỗi lượt lấy ảnh kế tiếp trong [outputs], hết thì lặp ảnh cuối.
(DeviceImageSanitizer, List<_Call>) _sanitizer(List<Uint8List?> outputs) {
  final calls = <_Call>[];
  Uint8List? next() => outputs[min(calls.length, outputs.length) - 1];
  return (
    DeviceImageSanitizer(
      compressFile: (path, {required minWidth, required minHeight, required quality}) async {
        calls.add((from: path, minWidth: minWidth, minHeight: minHeight, quality: quality));
        return next();
      },
      compressBytes: (bytes, {required minWidth, required minHeight, required quality}) async {
        calls.add((from: 'bytes', minWidth: minWidth, minHeight: minHeight, quality: quality));
        return next()!;
      },
    ),
    calls,
  );
}

ImageSanitizeError? _error(ImageSanitizeOutcome outcome) => outcome is ImageNotSanitized ? outcome.error : null;

void main() {
  group('TC-T151-1 · quét khối JPEG', () {
    test('có APP1 Exif, có APP1 XMP, không có APP1', () {
      expect(readJpegHeader(sampleJpeg(app1: jpegExif))!.hasApp1, isTrue);
      expect(readJpegHeader(sampleJpeg(app1: jpegXmp))!.hasApp1, isTrue);
      expect(readJpegHeader(sampleJpeg())!.hasApp1, isFalse);
    });

    test('byte 0xFFE1 trong dữ liệu ảnh không phải khối APP1', () {
      final bytes = Uint8List.fromList([...sampleJpeg(padding: 4), 0xFF, 0xE1, 0, 2]);
      expect(readJpegHeader(bytes)!.hasApp1, isFalse);
    });

    test('byte 0xFF đệm trước mã khối được bỏ qua', () {
      final jpeg = sampleJpeg(app1: jpegExif);
      final padded = Uint8List.fromList([...jpeg.take(2), 0xFF, 0xFF, ...jpeg.skip(2)]);
      expect(readJpegHeader(padded)!.hasApp1, isTrue);
    });

    test('không phải JPEG, rỗng, cụt giữa chừng: không đọc được', () {
      final jpeg = sampleJpeg(app1: jpegExif);
      expect(readJpegHeader(Uint8List(0)), isNull);
      expect(readJpegHeader(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A])), isNull);
      for (var length = 0; length < jpeg.length - 2; length++) {
        final header = readJpegHeader(Uint8List.sublistView(jpeg, 0, length));
        expect(header == null || header.hasApp1, isTrue, reason: 'cắt ở $length');
      }
    });
  });

  group('TC-T151-16, 17 · kích thước và lượt hai', () {
    test('đọc SOF của ảnh baseline và progressive', () {
      for (final sof in [0xC0, 0xC2]) {
        final header = readJpegHeader(sampleJpeg(width: 4000, height: 3000, sof: sof))!;
        expect((header.width, header.height), (4000, 3000));
      }
    });

    test('cạnh dài quá 2.048 thì có lượt hai, làm tròn xuống', () {
      expect(secondPassMinimum(4000, 3000), (width: 2048, height: 1536));
      expect(secondPassMinimum(3000, 4000), (width: 1536, height: 2048));
      expect(secondPassMinimum(1600, 1200), isNull);
      expect(secondPassMinimum(2048, 2048), isNull);
      expect(secondPassMinimum(4100, 1000), (width: 2048, height: 499));
    });

    test('kích thước ra theo công thức của package có cạnh dài ≤ 2.048', () {
      for (final (w, h) in [(4100, 1000), (4000, 3000), (2731, 2048), (9999, 2049), (2049, 2048)]) {
        final target = secondPassMinimum(w, h)!;
        final scale = max(1.0, min(w / target.width, h / target.height));
        expect(max(w ~/ scale, h ~/ scale), lessThanOrEqualTo(2048), reason: '$w×$h');
      }
    });
  });

  group('FR-T151-2 · làm sạch', () {
    test('ảnh nhỏ: một lượt, chất lượng 85, trả đúng byte và cỡ', () async {
      final output = sampleJpeg();
      final (sanitizer, calls) = _sanitizer([output]);

      final result = await sanitizer.sanitize('/cache/a.jpg') as SanitizedImage;

      expect(calls, [(from: '/cache/a.jpg', minWidth: 2048, minHeight: 2048, quality: 85)]);
      expect(result.bytes, same(output));
      expect(result.sizeBytes, output.length);
      expect(result.contentType, 'image/jpeg');
    });

    test('ảnh dài: lượt hai nén từ byte của lượt một', () async {
      final second = sampleJpeg(width: 2048, height: 1536);
      final (sanitizer, calls) = _sanitizer([sampleJpeg(width: 2730, height: 2048), second]);

      final result = await sanitizer.sanitize('/cache/a.jpg') as SanitizedImage;

      expect(calls.last, (from: 'bytes', minWidth: 2048, minHeight: 1536, quality: 85));
      expect(result.bytes, same(second));
    });

    test('quá 10.485.760 byte: thử lại chất lượng 70; vẫn quá thì tooLarge', () async {
      final big = sampleJpeg(padding: maxUploadBytes);
      final small = sampleJpeg();

      final (recovers, calls) = _sanitizer([big, small]);
      expect((await recovers.sanitize('/a') as SanitizedImage).bytes, same(small));
      expect(calls.map((c) => c.quality), [85, 70]);

      final (fails, _) = _sanitizer([big]);
      expect(_error(await fails.sanitize('/a')), ImageSanitizeError.tooLarge);
    });

    test('đúng 10.485.760 byte vẫn nhận', () async {
      final exact = sampleJpeg(padding: maxUploadBytes - sampleJpeg().length);
      expect(exact.length, maxUploadBytes);
      expect(await _sanitizer([exact]).$1.sanitize('/a'), isA<SanitizedImage>());
    });

    test('byte ra còn EXIF hoặc XMP: metadataNotRemoved', () async {
      for (final app1 in [jpegExif, jpegXmp]) {
        final (sanitizer, _) = _sanitizer([sampleJpeg(app1: app1)]);
        expect(_error(await sanitizer.sanitize('/a')), ImageSanitizeError.metadataNotRemoved);
      }
    });

    // Bộ nén của Android 14 trở lên tự ghi XMP và ảnh gainmap khi nguồn là Ultra HDR (đo trên Android 16, 30/12/2026).
    test('ảnh Ultra HDR: bỏ phần HDR, còn đúng ảnh chính không có APP1', () async {
      // Dữ liệu ảnh có 0xFF đã đệm 00, mốc RST, và một lượt quét thứ hai của ảnh progressive.
      const scan = [1, 0xFF, 0, 0xFF, 0xD3, 2, 0xFF, 0xDA, 0, 4, 0xFF, 0xD9, 3, 0xFF, 0, 4];
      final (sanitizer, _) = _sanitizer([sampleUltraHdrJpeg(scan: scan)]);

      final bytes = (await sanitizer.sanitize('/a') as SanitizedImage).bytes;

      expect(readJpegHeader(bytes), (hasApp1: false, width: 1600, height: 1200));
      final text = String.fromCharCodes(bytes);
      expect(text, contains('ICC_PROFILE'));
      for (final gone in ['Exif', 'hdrgm', 'http://ns.adobe.com', 'MPF']) {
        expect(text, isNot(contains(gone)));
      }
      expect(bytes.sublist(bytes.length - scan.length - 2), [...scan, 0xFF, 0xD9]);
    });

    test('ảnh Ultra HDR dài: lượt hai nhận byte đã bỏ phần HDR', () async {
      final seen = <Uint8List>[];
      final sanitizer = DeviceImageSanitizer(
        compressFile: (_, {required minWidth, required minHeight, required quality}) async =>
            sampleUltraHdrJpeg(width: 2730, height: 2048),
        compressBytes: (bytes, {required minWidth, required minHeight, required quality}) async {
          seen.add(bytes);
          return sampleJpeg(width: 2048, height: 1536);
        },
      );

      expect(await sanitizer.sanitize('/a'), isA<SanitizedImage>());
      expect(readJpegHeader(seen.single)!.hasApp1, isFalse);
    });

    test('ảnh Ultra HDR cụt, không thấy hết ảnh chính: vẫn chặn', () async {
      final whole = sampleUltraHdrJpeg();
      final end = String.fromCharCodes(whole).indexOf('\u00FF\u00D9');
      final (sanitizer, _) = _sanitizer([Uint8List.sublistView(whole, 0, end)]);

      expect(_error(await sanitizer.sanitize('/a')), ImageSanitizeError.metadataNotRemoved);
    });

    test('không giải mã được (lỗi, null, byte rỗng): unsupported', () async {
      for (final output in [null, Uint8List(0)]) {
        expect(_error(await _sanitizer([output]).$1.sanitize('/a')), ImageSanitizeError.unsupported);
      }
      final throwing = DeviceImageSanitizer(
        compressFile: (_, {required minWidth, required minHeight, required quality}) => throw StateError('hỏng'),
      );
      expect(_error(await throwing.sanitize('/a')), ImageSanitizeError.unsupported);
    });
  });

  group('TC-T194-6 · nén ảnh đã dựng', () {
    final rendered = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);

    test('bình thường: JPEG không EXIF, một lượt chất lượng 85', () async {
      final output = sampleJpeg(width: 1536, height: 2048);
      final (sanitizer, calls) = _sanitizer([output]);
      final result = await sanitizer.encode(rendered) as SanitizedImage;
      expect(result.bytes, same(output));
      expect(calls, [(from: 'bytes', minWidth: 2048, minHeight: 2048, quality: 85)]);
    });

    test('quá 10 MB thì thử chất lượng 70, vẫn quá thì báo quá lớn', () async {
      final big = sampleJpeg(padding: maxUploadBytes);
      final (recovers, calls) = _sanitizer([big, sampleJpeg()]);
      expect(await recovers.encode(rendered), isA<SanitizedImage>());
      expect(calls.map((c) => c.quality), [85, 70]);
      expect(_error(await _sanitizer([big]).$1.encode(rendered)), ImageSanitizeError.tooLarge);
    });

    test('còn EXIF thì chặn; plugin lỗi thì báo, không ném lỗi', () async {
      final (tagged, _) = _sanitizer([sampleJpeg(app1: jpegExif)]);
      expect(_error(await tagged.encode(rendered)), ImageSanitizeError.metadataNotRemoved);
      final throwing = DeviceImageSanitizer(
        compressBytes: (_, {required minWidth, required minHeight, required quality}) => throw StateError('hỏng'),
      );
      expect(_error(await throwing.encode(rendered)), ImageSanitizeError.unsupported);
    });
  });
}
