// TASK-151 · TC-T151-14: làm sạch và tải ảnh trên máy Android. Chạy tay, CI không chạy:
//   flutter test integration_test/media_upload_test.dart --flavor dev \
//     --dart-define-from-file=config/staging.json --dart-define=STAGING_ID_TOKEN=<token>
//
// Nhóm đầu tự chạy (máy ảo cũng được). Nhóm sau mở thư viện, máy ảnh thật nên cần người bấm; thiếu token thì bỏ qua.
// Thử thêm bằng tay: ảnh chụp có GPS, ảnh HEIC.

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/media/image_source_client.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/shared/media/data/direct_uploader.dart';
import 'package:travel_connect/core/shared/media/data/media_api.dart';
import 'package:travel_connect/core/shared/media/data/remote_media_repository.dart';
import 'package:travel_connect/core/shared/media/domain/media_object.dart';
import 'package:travel_connect/core/shared/media/state/media_upload_controller.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

/// 64×32, nửa trái đỏ, nửa phải xanh; EXIF có GPS và hướng 6 (phải xoay 90° theo chiều kim đồng hồ).
final _jpegWithGps = base64Decode(
  '/9j/4AAQSkZJRgABAQAAAQABAAD/4QCURXhpZgAATU0AKgAAAAgAAgESAAMAAAABAAYAAIglAAQAAAABAAAAJgAAAAAABAABAAIA'
  'AAACTgAAAAACAAUAAAADAAAAXAADAAIAAAACRQAAAAAEAAUAAAADAAAAdAAAAAAAAAAKAAAAAQAAAC4AAAABAAAAAAAAAAEAAABq'
  'AAAAAQAAACoAAAABAAAAAAAAAAH/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYaHSUfGhsjHBYWICwgIyYn'
  'KSopGR8tMC0oMCUoKSj/2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgo'
  'KCgoKCgoKCj/wAARCAAgAEADASIAAhEBAxEB/8QAFgABAQEAAAAAAAAAAAAAAAAAAAUG/8QAFBABAAAAAAAAAAAAAAAAAAAAAP/E'
  'ABcBAQEBAQAAAAAAAAAAAAAAAAAIBgf/xAAUEQEAAAAAAAAAAAAAAAAAAAAA/9oADAMBAAIRAxEAPwDJAM67OAAggKBT8AAvAJ+U'
  'CAAggKBT8AA//9k=',
);

Future<ImageSanitizeOutcome> _sanitize(Uint8List bytes) async {
  final dir = await Directory.systemTemp.createTemp('task151');
  try {
    final file = File('${dir.path}/anh');
    await file.writeAsBytes(bytes);
    return await const DeviceImageSanitizer().sanitize(file.path);
  } finally {
    await dir.delete(recursive: true);
  }
}

Future<ui.Image> _decode(Uint8List bytes) async => (await (await ui.instantiateImageCodec(bytes)).getNextFrame()).image;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('bộ giải mã của máy', () {
    testWidgets('ảnh có GPS, hướng 6: ra JPEG không còn APP1, đã xoay đúng', (tester) async {
      expect(readJpegHeader(_jpegWithGps)!.hasApp1, isTrue);

      final result = await _sanitize(_jpegWithGps) as SanitizedImage;

      expect(readJpegHeader(result.bytes), (hasApp1: false, width: 32, height: 64));
      final image = await _decode(result.bytes);
      final pixels = (await image.toByteData())!;
      // Nửa trái (đỏ) lên trên, nửa phải (xanh) xuống dưới.
      int red(int y) => pixels.getUint8((y * image.width + 16) * 4);
      expect(red(8), greaterThan(150));
      expect(red(56), lessThan(110));
    });

    testWidgets('PNG 3000×1000: ra JPEG cạnh dài đúng trần, giữ tỉ lệ', (tester) async {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawRect(const Rect.fromLTWH(0, 0, 3000, 1000), Paint()..color = Colors.teal);
      final image = await recorder.endRecording().toImage(3000, 1000);
      final png = (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();

      final header = readJpegHeader((await _sanitize(png) as SanitizedImage).bytes)!;

      expect(header.hasApp1, isFalse);
      expect(header.width, inInclusiveRange(2045, 2048));
      expect(header.width / header.height, closeTo(3, 0.01));
    });

    // Bộ nén của Android 14 trở lên ghi thêm APP1 cho ảnh này. Ảnh mẫu của Google (Apache-2.0), cần mạng.
    testWidgets('ảnh Ultra HDR 12 MP: vẫn nhận, không còn APP1', (tester) async {
      final request = await HttpClient().getUrl(
        Uri.parse(
          'https://raw.githubusercontent.com/android/platform-samples/main/'
          'samples/graphics/ultrahdr/src/main/assets/gainmaps/lamps.jpg',
        ),
      );
      final photo = await consolidateHttpClientResponseBytes(await request.close());

      final watch = Stopwatch()..start();
      final result = await _sanitize(photo) as SanitizedImage;
      debugPrint('Ultra HDR 4080×3072: làm sạch ${watch.elapsedMilliseconds} ms, ra ${result.sizeBytes} byte');

      final header = readJpegHeader(result.bytes)!;
      expect(header.hasApp1, isFalse);
      expect(header.width, inInclusiveRange(2045, 2048));
      expect(String.fromCharCodes(result.bytes), isNot(contains('hdrgm')));
      expect((await _decode(result.bytes)).width, header.width);
    });

    testWidgets('tệp không phải ảnh: unsupported', (tester) async {
      final result = await _sanitize(utf8.encode('không phải ảnh'));
      expect((result as ImageNotSanitized).error, ImageSanitizeError.unsupported);
    });
  });

  group('chọn ảnh thật rồi tải lên staging', () {
    for (final origin in ImageOrigin.values) {
      testWidgets('nguồn ${origin.name}', (tester) async {
        final sanitizer = _TimedSanitizer();
        final client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(_idToken));
        final uploader = DirectUploader();
        final container = ProviderContainer(
          overrides: [
            imageSourceClientProvider.overrideWithValue(DeviceImageSourceClient()),
            imageSanitizerProvider.overrideWithValue(sanitizer),
            mediaRepositoryProvider.overrideWithValue(
              RemoteMediaRepository(api: MediaApi(client), uploader: uploader),
            ),
          ],
        );
        addTearDown(client.close);
        addTearDown(uploader.close);
        addTearDown(container.dispose);
        container.listen(mediaUploadControllerProvider, (_, _) {});

        await container
            .read(mediaUploadControllerProvider.notifier)
            .pickAndUpload(kind: MediaKind.avatar, origin: origin);

        debugPrint('${origin.name}: làm sạch ${sanitizer.elapsed.inMilliseconds} ms · ${sanitizer.note}');
        final state = container.read(mediaUploadControllerProvider);
        expect(state, isA<MediaUploadReady>());

        // Nhìn bằng mắt: ảnh phải đúng chiều.
        final media = (state as MediaUploadReady).media;
        await tester.pumpWidget(MaterialApp(home: Image.network(media.url!, fit: BoxFit.contain)));
        await Future<void>.delayed(const Duration(seconds: 8));
        await tester.pump();
        await client.delete<void>(MediaPaths.media(media.mediaId), parse: (_) {});
      }, timeout: const Timeout(Duration(minutes: 5)));
    }
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL và STAGING_ID_TOKEN' : null);
}

/// Bước làm sạch thật, thêm đo giờ và ghi ảnh vào có khối APP1 hay không.
class _TimedSanitizer implements ImageSanitizer {
  Duration elapsed = Duration.zero;
  String note = '';

  @override
  Future<ImageSanitizeOutcome> sanitize(String path) async {
    final input = await File(path).readAsBytes();
    final header = readJpegHeader(input);
    note = header == null
        ? 'ảnh vào không phải JPEG, ${input.length} byte'
        : 'ảnh vào ${header.width}×${header.height}, ${input.length} byte, có APP1: ${header.hasApp1}';
    final watch = Stopwatch()..start();
    final result = await const DeviceImageSanitizer().sanitize(path);
    elapsed = watch.elapsed;
    return result;
  }

  @override
  Future<ImageSanitizeOutcome> encode(Uint8List image) => const DeviceImageSanitizer().encode(image);
}
