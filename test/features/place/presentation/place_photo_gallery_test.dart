// TASK-138 · TC-T138-9 → TC-T138-16, TC-T138-22, AC-T138-1 → 5: ảnh, ghi công ảnh ở RD-06 và ảnh bìa thẻ nơi gần.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/links/external_link_opener.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/saved/state/saved_controller.dart';
import 'package:travel_connect/features/place/domain/place_detail.dart';
import 'package:travel_connect/features/place/presentation/place_detail_screen.dart';
import 'package:travel_connect/features/place/state/place_detail_controller.dart';
import 'package:travel_connect/features/place/state/place_review_controller.dart';
import 'package:travel_connect/features/place/state/place_shared_trips_controller.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_place_repository.dart';
import '../../../support/fake_place_review_repository.dart';
import '../../../support/fake_place_shared_trip_repository.dart';
import '../../../support/fake_saved_repository.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _Client extends Mock implements HttpClient {}

class _Request extends Mock implements HttpClientRequest {}

class _Response extends Mock implements HttpClientResponse {}

class _Headers extends Mock implements HttpHeaders {}

/// Trả PNG 1×1 với mã 200, hoặc mã lỗi [status]. [status] `null` thì phản hồi không bao giờ về.
HttpClient _images({int? status = 200}) {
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

/// Ca test có ảnh mạng giả; xoá đệm ảnh để ca trước không ảnh hưởng ca sau.
void _testPhotos(String name, WidgetTesterCallback body, {int? status = 200}) => testWidgets(name, (tester) async {
  debugNetworkImageHttpClientProvider = () => _images(status: status);
  try {
    await body(tester);
  } finally {
    debugNetworkImageHttpClientProvider = null;
    imageCache.clear();
    imageCache.clearLiveImages();
  }
});

Future<void> _pump(
  WidgetTester tester, {
  List<PlaceImage> photos = const [],
  PlaceInfo? place,
  Uri? introductionSourceUrl,
  List<NearbyPlace> near = const [],
  FakeLinkOpener? links,
  Size size = const Size(400, 2400),
  double scale = 1,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  final detail = PlaceDetail(
    place: place ?? placeInfo(),
    introduction: 'Bài.',
    introductionSourceUrl: introductionSourceUrl,
    photos: photos,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        placeRepositoryProvider.overrideWithValue(
          FakePlaceRepository(details: {'p1': detail}, nearbyByKind: {PlaceKind.attraction: near}),
        ),
        placeReviewRepositoryProvider.overrideWithValue(FakePlaceReviewRepository()),
        placeSharedTripRepositoryProvider.overrideWithValue(FakePlaceSharedTripRepository()),
        ...communityOverrides(MockCommunityRepository(latency: Duration.zero), FakeCommunityNavigator()),
        placeUtcNowProvider.overrideWithValue(() => DateTime.utc(2027, 1, 4, 3)),
        savedRepositoryProvider.overrideWithValue(FakeSavedRepository()),
        externalLinkOpenerProvider.overrideWithValue(links ?? FakeLinkOpener()),
      ],
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: const PlaceDetailScreen(placeId: 'p1'),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _settleImages(tester);
}

/// Ảnh tải và giải mã trong vùng async thật, nên phải nhường chỗ rồi mới vẽ lại.
Future<void> _settleImages(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  await tester.pumpAndSettle();
}

final _frame = find.byType(AspectRatio);

Finder _frameIcon(IconData icon) => find.descendant(of: _frame, matching: find.byIcon(icon));

Finder _photo(String label) =>
    find.byWidgetPredicate((w) => w is Semantics && w.properties.image == true && w.properties.label == label);

/// Dòng trong tấm hoặc trên trang chứa [text].
Finder _row(String text) => find.ancestor(of: find.text(text), matching: find.byType(InkWell));

final _license = Uri.parse('https://creativecommons.org/licenses/by-sa/4.0');
final _source = Uri.parse('https://commons.wikimedia.org/wiki/File:A.jpg');

void main() {
  setUpAll(() => registerFallbackValue(Uri()));

  _testPhotos('TC-T138-9 · AC-T138-1, 2 · ba ảnh: vuốt đổi số đếm và dòng ghi công', (tester) async {
    await _pump(
      tester,
      photos: [placeImage('A'), placeImage('B', license: 'CC BY 4.0'), placeImage('C', license: null)],
    );

    expect(find.text('1/3'), findsOneWidget);
    expect(find.text('Ảnh: A · CC BY-SA 4.0'), findsOneWidget);
    expect(_photo('Ảnh 1 trên 3, Chùa Cầu'), findsOneWidget);
    expect(_frameIcon(AppIcons.bank), findsNothing);

    await tester.fling(_frame, const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('2/3'), findsOneWidget);
    expect(find.text('Ảnh: B · CC BY 4.0'), findsOneWidget);
    expect(find.text('Ảnh: A · CC BY-SA 4.0'), findsNothing);
    expect(_photo('Ảnh 2 trên 3, Chùa Cầu'), findsOneWidget);

    await tester.fling(_frame, const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('3/3'), findsOneWidget);
    expect(find.text('Ảnh: C'), findsOneWidget);
    expect(_photo('Ảnh 3 trên 3, Chùa Cầu'), findsOneWidget);
  });

  _testPhotos('TC-T138-10 · một ảnh: không có số đếm, vẫn có ghi công', (tester) async {
    await _pump(tester, photos: [placeImage('A')]);

    expect(find.text('1/1'), findsNothing);
    expect(_photo('Ảnh Chùa Cầu'), findsOneWidget);
    expect(find.text('Ảnh: A · CC BY-SA 4.0'), findsOneWidget);
  });

  testWidgets('TC-T138-11 · AC-T138-4 · không có ảnh: khung theo loại, không có dòng ghi công', (tester) async {
    await _pump(tester, place: placeInfo(kind: PlaceKind.dining, category: null));

    expect(_frameIcon(AppIcons.forkKnife), findsOneWidget);
    expect(find.textContaining('Ảnh:'), findsNothing);
  });

  _testPhotos('TC-T138-12 · AC-T138-4 · ảnh tải lỗi: khung theo loại, URL ký không lọt ra lỗi chung', (tester) async {
    final errors = <FlutterErrorDetails>[];
    final old = FlutterError.onError;
    FlutterError.onError = errors.add;
    try {
      await _pump(
        tester,
        place: placeInfo(kind: PlaceKind.dining, category: null),
        photos: [placeImage('A'), placeImage('B')],
        near: [nearby('a', 180, coverPhoto: placeImage('Bìa'))],
      );
    } finally {
      FlutterError.onError = old;
    }

    expect(errors, isEmpty);
    expect(imageCache.pendingImageCount, 0, reason: 'lỗi đã về, không phải đang tải');
    expect(
      find.descendant(of: _photo('Ảnh 1 trên 2, Chùa Cầu'), matching: find.byIcon(AppIcons.forkKnife)),
      findsOneWidget,
    );
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('Ảnh: A · CC BY-SA 4.0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, status: 403);

  _testPhotos('TC-T138-12 (b) · AC-T138-4 · ảnh đang tải: khung theo loại ở trang và ở thẻ nơi gần', (tester) async {
    await _pump(
      tester,
      place: placeInfo(kind: PlaceKind.dining, category: null),
      photos: [placeImage('A')],
      near: [nearby('a', 180, coverPhoto: placeImage('Bìa'))],
    );

    expect(imageCache.pendingImageCount, greaterThan(0), reason: 'ảnh phải còn đang tải');
    expect(_frameIcon(AppIcons.forkKnife), findsOneWidget);
    expect(find.descendant(of: _row('Nơi a').first, matching: find.byIcon(AppIcons.bank)), findsOneWidget);
  }, status: null);

  _testPhotos('TC-T138-13 · AC-T138-3 · tấm Thông tin ảnh mở đúng trang giấy phép và ảnh gốc', (tester) async {
    final semantics = tester.ensureSemantics();
    final links = FakeLinkOpener();
    await _pump(tester, photos: [placeImage('A', licenseUrl: _license, sourceUrl: _source)], links: links);
    final credit = find.text('Ảnh: A · CC BY-SA 4.0');
    expect(tester.getSize(_row('Ảnh: A · CC BY-SA 4.0')).height, greaterThanOrEqualTo(48));
    expect(find.descendant(of: _row('Ảnh: A · CC BY-SA 4.0'), matching: find.byIcon(AppIcons.caretRight)), findsOneWidget);
    // Nút riêng cho trình đọc màn hình: khung đúng bằng dòng, không trùm lên ảnh.
    final button = tester.getSemantics(credit);
    expect(button.getSemanticsData().flagsCollection.isButton, isTrue);
    expect(button.rect.size, tester.getSize(_row('Ảnh: A · CC BY-SA 4.0')));

    await tester.tap(credit);
    await tester.pumpAndSettle();
    expect(find.text('Thông tin ảnh'), findsOneWidget);
    expect(find.text('Tác giả'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('CC BY-SA 4.0'), findsOneWidget);
    await tester.tap(find.text('Giấy phép'));
    await tester.pumpAndSettle();
    expect(find.text('Thông tin ảnh'), findsNothing);
    expect(links.opened, [_license]);

    await tester.tap(credit);
    await tester.pumpAndSettle();
    expect(tester.getSize(_row('Xem ảnh gốc')).height, greaterThanOrEqualTo(48));
    await tester.tap(find.text('Xem ảnh gốc'));
    await tester.pumpAndSettle();
    expect(find.text('Thông tin ảnh'), findsNothing);
    expect(links.opened, [_license, _source]);
    semantics.dispose();
  });

  _testPhotos('TC-T138-14 · ảnh đội tự chụp: dòng ghi công chỉ là chữ', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, photos: [placeImage('Đội dự án', license: null)]);

    final credit = find.text('Ảnh: Đội dự án');
    expect(credit, findsOneWidget);
    expect(_row('Ảnh: Đội dự án'), findsNothing);
    expect(tester.getSemantics(credit).getSemanticsData().flagsCollection.isButton, isFalse);
    await tester.tap(credit, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Thông tin ảnh'), findsNothing);
    semantics.dispose();
  });

  _testPhotos('TC-T138-15 · không có trang giấy phép: dòng Giấy phép không bấm được', (tester) async {
    final links = FakeLinkOpener();
    await _pump(tester, photos: [placeImage('A', sourceUrl: _source)], links: links);

    await tester.tap(find.text('Ảnh: A · CC BY-SA 4.0'));
    await tester.pumpAndSettle();
    expect(find.text('CC BY-SA 4.0'), findsOneWidget);
    expect(_row('Giấy phép'), findsNothing);
    // Ảnh gốc là liên kết duy nhất trong tấm.
    expect(
      find.descendant(of: find.byType(BottomSheet), matching: find.byIcon(AppIcons.arrowSquareOut)),
      findsOneWidget,
    );
    await tester.tap(find.text('Giấy phép'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(links.opened, isEmpty);

    await tester.tap(find.text('Xem ảnh gốc'));
    await tester.pumpAndSettle();
    expect(links.opened, [_source]);
  });

  _testPhotos('TC-T138-16 · AC-T138-5 · thẻ nơi gần có ảnh bìa và thẻ không có', (tester) async {
    final semantics = tester.ensureSemantics();
    final cover = placeImage('Bìa', url: 'https://img.example.test/bia.jpg?sig=1');
    await _pump(
      tester,
      near: [
        nearby('a', 180, kind: PlaceKind.dining, coverPhoto: cover),
        nearby('b', 300, kind: PlaceKind.dining),
      ],
    );

    final withPhoto = _row('Nơi a').first;
    final image = tester.widget<Image>(find.descendant(of: withPhoto, matching: find.byType(Image)));
    expect((image.image as NetworkImage).url, cover.url.toString());
    expect(find.descendant(of: withPhoto, matching: find.byIcon(AppIcons.forkKnife)), findsNothing);
    final without = _row('Nơi b').first;
    expect(find.descendant(of: without, matching: find.byType(Image)), findsNothing);
    expect(find.descendant(of: without, matching: find.byIcon(AppIcons.forkKnife)), findsOneWidget);
    expect(find.textContaining('Ảnh:'), findsNothing);
    expect(find.bySemanticsLabel('Nơi a, cách 180 m'), findsOneWidget);
    expect(find.bySemanticsLabel('Nơi b, cách 300 m'), findsOneWidget);
    semantics.dispose();
  });

  _testPhotos('TC-T138-22 · chữ 130%, màn 360dp, tác giả dài: trang và tấm không tràn', (tester) async {
    final author = 'Nguyễn Hoàng Thanh Phương ' * 3;
    await _pump(
      tester,
      place: placeInfo(providerUrl: Uri.parse('https://booking.example.test/p1')),
      introductionSourceUrl: Uri.parse('https://example.org/chua-cau'),
      photos: [for (final _ in [1, 2, 3]) placeImage(author.trim(), licenseUrl: _license, sourceUrl: _source)],
      size: const Size(360, 800),
      scale: 1.3,
    );
    expect(tester.takeException(), isNull);

    final credit = find.text('Ảnh: ${author.trim()} · CC BY-SA 4.0');
    await tester.ensureVisible(credit);
    await tester.pumpAndSettle();
    await tester.tap(credit);
    await tester.pumpAndSettle();
    expect(find.text('Thông tin ảnh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  _testPhotos('TC-T138-22 (b) · chữ 130%, màn 360dp: mục Bản đồ, nhà cung cấp, thẻ nơi gần không tràn', (tester) async {
    await _pump(
      tester,
      place: placeInfo(providerUrl: Uri.parse('https://booking.example.test/p1')),
      introductionSourceUrl: Uri.parse('https://example.org/chua-cau'),
      photos: [placeImage('A', licenseUrl: _license)],
      near: [nearby('a', 180, coverPhoto: placeImage('Bìa'))],
      size: const Size(360, 3000),
      scale: 1.3,
    );
    await tester.tap(find.text('Bản đồ'));
    await tester.pumpAndSettle();

    expect(find.text('Chỉ đường'), findsOneWidget);
    expect(find.text('Xem trên trang nhà cung cấp'), findsOneWidget);
    expect(find.text('Nơi a'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
