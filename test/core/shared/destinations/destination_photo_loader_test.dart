// TASK-180 · TC-T180-7, 8: bộ tải ảnh điểm đến. File này cũng giữ phần giả mạng cho ảnh, dùng lại ở test RD-31.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/domain/destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/presentation/destination_photo_loader.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_photos_provider.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _Client extends Mock implements HttpClient {}

class _Request extends Mock implements HttpClientRequest {}

class _Response extends Mock implements HttpClientResponse {}

class _Headers extends Mock implements HttpHeaders {}

/// Trả PNG 1×1 với mã 200, hoặc mã lỗi [status]. [status] `null` thì phản hồi không bao giờ về.
HttpClient _images(int? status) {
  final client = _Client();
  when(() => client.getUrl(any())).thenAnswer((_) async {
    if (status == null) return Completer<HttpClientRequest>().future;
    final response = _Response();
    when(() => response.statusCode).thenReturn(status);
    when(() => response.contentLength).thenReturn(_png.length);
    when(() => response.compressionState).thenReturn(HttpClientResponseCompressionState.notCompressed);
    when(() => response.drain<List<int>>(any())).thenAnswer((_) async => <int>[]);
    when(
      () => response.listen(
        any(),
        onError: any(named: 'onError'),
        onDone: any(named: 'onDone'),
        cancelOnError: any(named: 'cancelOnError'),
      ),
    ).thenAnswer(
      (c) => Stream<List<int>>.value(_png).listen(
        c.positionalArguments.single as void Function(List<int>),
        onDone: c.namedArguments[#onDone] as void Function()?,
      ),
    );
    final request = _Request();
    when(() => request.headers).thenReturn(_Headers());
    when(request.close).thenAnswer((_) async => response);
    return request;
  });
  return client;
}

/// Đổi cách máy chủ ảnh trả lời ngay trong một ca (vd mất mạng giữa chừng).
void setImageStatus(int? status) {
  registerFallbackValue(Uri());
  debugNetworkImageHttpClientProvider = () => _images(status);
}

/// Ca test có ảnh mạng giả; xoá đệm ảnh để ca trước không ảnh hưởng ca sau.
void testWithPhotos(String name, WidgetTesterCallback body, {int? status = 200}) => testWidgets(name, (tester) async {
  setImageStatus(status);
  try {
    await body(tester);
  } finally {
    debugNetworkImageHttpClientProvider = null;
    imageCache.clear();
    imageCache.clearLiveImages();
  }
});

/// Ảnh tải và giải mã trong vùng async thật, nên phải nhường chỗ rồi mới vẽ lại.
Future<void> settleImages(WidgetTester tester) async {
  // Khung này nhận danh mục và bắt đầu tải ảnh.
  await tester.pump();
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  await tester.pumpAndSettle();
}

DestinationPhoto destinationPhoto(
  String author, {
  String? url,
  int width = 1920,
  int height = 1280,
  String? license = 'CC BY-SA 4.0',
  Uri? licenseUrl,
  Uri? sourceUrl,
}) => DestinationPhoto(
  url: Uri.parse(url ?? 'https://img.example.test/${Uri.encodeComponent(author)}-$width.jpg?sig=1'),
  width: width,
  height: height,
  author: author,
  license: license,
  licenseUrl: licenseUrl,
  sourceUrl: sourceUrl,
);

class _Repo implements DestinationCatalogRepository {
  const _Repo(this.places);
  final List<Destination> places;

  @override
  Future<Result<List<Destination>>> fetchAll() async => Ok(places);
}

void main() {
  final daLat = Destination(
    id: 'id-dl',
    name: 'Đà Lạt',
    province: '',
    photos: [destinationPhoto('Lớn'), destinationPhoto('Thứ hai')],
    coverPhoto: destinationPhoto('Nhỏ', width: 320, height: 320),
  );

  final repo = _Repo([daLat]);

  /// Mỗi lần `builder` chạy ghi lại giá trị nhận được.
  Widget host(
    List<LoadedDestinationPhoto?> seen, {
    bool show = true,
    DestinationPhotoKind kind = DestinationPhotoKind.large,
    Destination? place,
  }) => ProviderScope(
    overrides: [
      destinationPhotosRepositoryProvider.overrideWithValue(repo),
    ],
    child: MaterialApp(
      home: !show
          ? const SizedBox()
          : DestinationPhotoLoader(
              destinationId: (place ?? daLat).id,
              name: (place ?? daLat).name,
              kind: kind,
              frame: const Size(148, 184),
              builder: (_, loaded) {
                seen.add(loaded);
                return loaded?.image ?? const Text('ảnh đóng gói');
              },
            ),
    ),
  );

  testWithPhotos('TC-T180-7 · AC-T180-2 · chưa tải xong là null, tải xong mới có ảnh', (tester) async {
    final seen = <LoadedDestinationPhoto?>[];
    await tester.pumpWidget(host(seen));
    await tester.pump();
    expect(seen.toSet(), {null});
    expect(find.text('ảnh đóng gói'), findsOneWidget);

    await settleImages(tester);
    expect(seen.last!.photo.author, 'Lớn');
    expect(find.text('ảnh đóng gói'), findsNothing);
    expect(find.byType(Image), findsOneWidget);
  });

  testWithPhotos('ảnh nhỏ lấy coverPhoto', (tester) async {
    final seen = <LoadedDestinationPhoto?>[];
    await tester.pumpWidget(host(seen, kind: DestinationPhotoKind.cover));
    await settleImages(tester);

    expect(seen.last!.photo.author, 'Nhỏ');
  });

  testWithPhotos('TC-T180-7 (b) · AC-T180-2 · ảnh lỗi 400: luôn null, lỗi có URL ký không lọt ra ngoài', (tester) async {
    final errors = <FlutterErrorDetails>[];
    final old = FlutterError.onError;
    FlutterError.onError = errors.add;
    final seen = <LoadedDestinationPhoto?>[];
    try {
      await tester.pumpWidget(host(seen));
      await settleImages(tester);
    } finally {
      FlutterError.onError = old;
    }

    expect(imageCache.pendingImageCount, 0, reason: 'lỗi đã về, không phải đang tải');
    expect(seen.toSet(), {null});
    expect(errors, isEmpty);
    expect(tester.takeException(), isNull);
  }, status: 400);

  testWithPhotos('TC-T180-7 (c) · ảnh còn trong bộ đệm: dựng lại là có ngay ở khung hình đầu', (tester) async {
    final seen = <LoadedDestinationPhoto?>[];
    await tester.pumpWidget(host(seen));
    await settleImages(tester);
    await tester.pumpWidget(host(seen, show: false));
    seen.clear();

    await tester.pumpWidget(host(seen));

    expect(seen, isNotEmpty);
    expect(seen, everyElement(isNotNull));
  });

  testWithPhotos('đổi sang nơi không có ảnh: bỏ ảnh cũ ngay', (tester) async {
    final seen = <LoadedDestinationPhoto?>[];
    await tester.pumpWidget(host(seen));
    await settleImages(tester);
    seen.clear();

    await tester.pumpWidget(host(seen, place: const Destination(id: 'id-la', name: 'Đà Lạt', province: '')));

    expect(seen, isNotEmpty);
    expect(seen, everyElement(isNull));
  });

  testWithPhotos('ảnh vẽ ra có errorBuilder là nền nhạt, không phải ảnh đóng gói (§6.2)', (tester) async {
    final seen = <LoadedDestinationPhoto?>[];
    await tester.pumpWidget(host(seen));
    await settleImages(tester);

    final image = tester.widget<Image>(find.byType(Image));
    final fallback = image.errorBuilder!(tester.element(find.byType(Image)), 'lỗi', null);
    expect((fallback as ColoredBox).color, AppColors.surfaceVariant);
  });

  test('TC-T180-8 · cỡ giải mã theo khung, chia nấc 640, không vượt bề rộng ảnh', () {
    int width(Size frame, DestinationPhoto photo, double ratio) =>
        destinationPhotoProvider(photo, frame: frame, devicePixelRatio: ratio).width!;

    expect(width(const Size(148, 184), destinationPhoto('A'), 2), 640);
    expect(width(const Size(800, 600), destinationPhoto('A', width: 1200, height: 800), 3), 1200);
    expect(width(const Size(400, 200), destinationPhoto('A'), 2), 1280);
    expect(width(const Size.square(56), destinationPhoto('A', width: 320, height: 320), 3), 320);
  });
}
