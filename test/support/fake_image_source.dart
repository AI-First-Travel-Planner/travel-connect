import 'dart:async';
import 'dart:typed_data';

import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/media/image_source_client.dart';

/// Thư viện ảnh và máy ảnh giả của test (TASK-151): trả [outcome], đợi [gate] nếu có.
class FakeImageSource implements ImageSourceClient {
  FakeImageSource([this.outcome = const ImagePicked('/cache/anh.jpg')]);

  ImagePickOutcome outcome;
  Completer<void>? gate;
  final origins = <ImageOrigin>[];

  @override
  Future<ImagePickOutcome> pick(ImageOrigin origin) async {
    origins.add(origin);
    await gate?.future;
    return outcome;
  }
}

/// Bước làm sạch giả: trả [outcome], ghi đường dẫn đã nhận.
class FakeImageSanitizer implements ImageSanitizer {
  FakeImageSanitizer(this.outcome);

  ImageSanitizeOutcome outcome;
  final paths = <String>[];

  @override
  Future<ImageSanitizeOutcome> sanitize(String path) async {
    paths.add(path);
    return outcome;
  }
}

const jpegExif = [0x45, 0x78, 0x69, 0x66, 0, 0]; // "Exif\0\0"
final jpegXmp = [...'http://ns.adobe.com/xap/1.0/'.codeUnits, 0];

/// JPEG tối thiểu: SOI, APP0, APP1 (nếu có), SOF0, SOS, [padding] byte dữ liệu, EOI. Chỉ đủ cho hàm quét khối.
Uint8List sampleJpeg({List<int>? app1, int width = 1600, int height = 1200, int padding = 0, int sof = 0xC0}) =>
    Uint8List.fromList([
      0xFF, 0xD8,
      ..._segment(0xE0, [...'JFIF'.codeUnits, 0, 1, 1, 0, 0, 1, 0, 1, 0, 0]),
      if (app1 != null) ..._segment(0xE1, app1),
      ..._segment(sof, [8, height >> 8, height & 0xFF, width >> 8, width & 0xFF, 1, 1, 0x11, 0]),
      ..._segment(0xDA, [1, 1, 0, 0, 0x3F, 0]),
      ...Uint8List(padding),
      0xFF, 0xD9,
    ]);

List<int> _segment(int marker, List<int> body) =>
    [0xFF, marker, (body.length + 2) >> 8, (body.length + 2) & 0xFF, ...body];
