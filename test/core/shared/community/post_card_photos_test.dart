// BUG-052 · Bài chuyến chia sẻ không có ảnh riêng thì hiện ảnh điểm đến của máy chủ, có ghi công.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/presentation/post_card.dart';
import 'package:travel_connect/core/shared/community/presentation/trip_photo_pages.dart';
import 'package:travel_connect/core/shared/destinations/domain/destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_photos_provider.dart';
import 'package:travel_connect/core/shared/photos/photo_info_sheet.dart';
import 'package:travel_connect/core/widgets/place_image.dart';

import '../../../support/fake_community_navigator.dart';
import '../destinations/destination_photo_loader_test.dart' show destinationPhoto, testWithPhotos;

Destination _place(String id, String name, List<String> authors) => Destination(
  id: id,
  name: name,
  province: '',
  photos: [for (final a in authors) destinationPhoto(a)],
);

final _catalog = [
  _place('d-dn', 'Đà Nẵng', ['DN0', 'DN1', 'DN2']),
  _place('d-ha', 'Hội An', ['HA0', 'HA1']),
];

class _Photos implements DestinationCatalogRepository {
  const _Photos(this.result);

  final Result<List<Destination>> result;

  @override
  Future<Result<List<Destination>>> fetchAll() async => result;
}

SharedTripSummary _trip({
  String id = 'a',
  List<(String?, String)> places = const [('d-dn', 'Đà Nẵng')],
  List<CommunityPhoto> photos = const [],
}) => SharedTripSummary(
  id: id,
  author: const AuthorRef(accountId: 'u', displayName: 'An Nhiên'),
  destinationIds: [for (final (id, _) in places) ?id],
  destinationNames: [for (final (_, name) in places) name],
  dayCount: 3,
  activityCount: 5,
  photos: photos,
  publishedAt: DateTime(2026, 12, 1, 8),
);

late FakeCommunityNavigator _navigator;

/// Chờ tới khi không còn ảnh nào đang tải, không chờ một khoảng cố định: máy bận thì ảnh giải mã lâu hơn.
Future<void> _settlePhotos(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 40; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    if (imageCache.pendingImageCount == 0) return;
  }
}

Future<void> _pump(
  WidgetTester tester,
  SharedTripSummary trip, {
  Result<List<Destination>>? catalog,
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  _navigator = FakeCommunityNavigator();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...communityOverrides(MockCommunityRepository(latency: Duration.zero), _navigator),
        destinationPhotosRepositoryProvider.overrideWithValue(_Photos(catalog ?? Ok(_catalog))),
      ],
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(body: SingleChildScrollView(child: PostCard(post: SharedTripPost(trip)))),
      ),
    ),
  );
  await _settlePhotos(tester);
}

/// Tác giả của ảnh máy chủ đang hiện; `null` khi không có nút thông tin ảnh.
String? _author(WidgetTester tester) =>
    tester.widgetList<PhotoInfoButton>(find.byType(PhotoInfoButton)).firstOrNull?.photo.author;

/// Ảnh máy chủ của [author] đang được vẽ, không chỉ có nút ghi công.
Finder _drawn(String author) => find.byWidgetPredicate(
  (w) => w is Image && w.image is ResizeImage && (w.image as ResizeImage).imageProvider == NetworkImage('${destinationPhoto(author).url}'),
);

Future<void> _swipe(WidgetTester tester) async {
  await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
  await tester.pumpAndSettle();
  await _settlePhotos(tester);
}

Finder _dot(int i) => find.byKey(ValueKey('postCardDot-$i-on'));

void main() {
  group('tripPhotoPages', () {
    List<(String?, String, int)> pages(SharedTripSummary trip, [List<Destination>? catalog]) => [
      for (final p in tripPhotoPages(trip, catalog ?? _catalog)) (p.destinationId, p.name, p.index),
    ];

    test('AC1: một nơi thì đủ mọi ảnh của nơi đó, mỗi ảnh một lần', () {
      expect({for (final p in pages(_trip())) p.$3}, {0, 1, 2});
      expect(pages(_trip()), hasLength(3));
      expect(pages(_trip()), pages(_trip()), reason: 'mở lại vẫn cùng thứ tự');
    });

    test('AC1: ảnh mở đầu đổi theo mã chuyến', () {
      expect({for (final id in ['a', 'b', 'c']) pages(_trip(id: id)).first.$3}, {0, 1, 2});
    });

    test('AC2: nhiều nơi thì mỗi nơi ảnh đầu, đúng thứ tự đi', () {
      final trip = _trip(places: const [('d-ha', 'Hội An'), ('d-dn', 'Đà Nẵng')]);
      expect(pages(trip), [('d-ha', 'Hội An', 0), ('d-dn', 'Đà Nẵng', 0)]);
    });

    test('AC4: chưa có danh mục, hoặc nơi chưa có ảnh, vẫn có một trang cho ảnh đóng gói', () {
      expect(pages(_trip(), const []), [('d-dn', 'Đà Nẵng', 0)]);
      expect(pages(_trip(), [_place('d-dn', 'Đà Nẵng', const [])]), [('d-dn', 'Đà Nẵng', 0)]);
    });

    test('thiếu mã nơi thì tra theo tên; không có nơi nào thì không có trang', () {
      expect(pages(_trip(places: const [(null, 'Đà Nẵng')])), hasLength(3));
      expect(pages(_trip(places: const [])), isEmpty);
    });
  });

  testWithPhotos('AC1, AC3: chuyến một nơi hiện ảnh máy chủ, vuốt qua đủ ảnh, chấm chạy theo', (tester) async {
    await _pump(tester, _trip());
    expect(find.byIcon(Icons.landscape_outlined), findsNothing);
    expect(find.byType(PlacePhoto), findsNothing);
    expect(_drawn(_author(tester)!), findsOneWidget);

    final seen = [_author(tester)];
    expect(_dot(0), findsOneWidget);
    await _swipe(tester);
    seen.add(_author(tester));
    expect(_dot(1), findsOneWidget);
    await _swipe(tester);
    seen.add(_author(tester));
    expect(_dot(2), findsOneWidget);
    expect(seen.toSet(), {'DN0', 'DN1', 'DN2'});
  });

  testWithPhotos('AC2: chuyến nhiều nơi, mỗi nơi một ảnh ghi đúng tên nơi', (tester) async {
    await _pump(tester, _trip(places: const [('d-ha', 'Hội An'), ('d-dn', 'Đà Nẵng')]));
    expect(_author(tester), 'HA0');
    expect(_drawn('HA0'), findsOneWidget);
    expect(find.byTooltip('Thông tin ảnh Hội An'), findsOneWidget);

    await _swipe(tester);
    expect(_author(tester), 'DN0');
    expect(_drawn('DN0'), findsOneWidget);
    expect(find.byTooltip('Thông tin ảnh Đà Nẵng'), findsOneWidget);
  });

  testWithPhotos('AC3: nút thông tin ảnh mở tấm ghi công, không mở chuyến; chạm ảnh thì mở chuyến', (tester) async {
    await _pump(tester, _trip(places: const [('d-ha', 'Hội An'), ('d-dn', 'Đà Nẵng')]));
    expect(tester.getSize(find.byType(PhotoInfoButton)).shortestSide, greaterThanOrEqualTo(48));

    await tester.tap(find.byType(PhotoInfoButton));
    await tester.pumpAndSettle();
    expect(find.text('Thông tin ảnh'), findsOneWidget);
    expect(find.text('HA0'), findsOneWidget);
    expect(find.text('CC BY-SA 4.0'), findsOneWidget);
    expect(_navigator.calls, isEmpty);

    await tester.tapAt(const Offset(195, 10));
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(find.byType(PageView)));
    await tester.pumpAndSettle();
    expect(_navigator.calls, ['post:a']);
  });

  testWithPhotos('AC4: ảnh tải lỗi thì hiện ảnh đóng gói, không có nút thông tin ảnh', (tester) async {
    await _pump(tester, _trip());
    expect(tester.widget<PlacePhoto>(find.byType(PlacePhoto)).name, 'danang');
    expect(find.byType(PhotoInfoButton), findsNothing);
  }, status: 400);

  testWithPhotos('AC4: danh mục lỗi thì hiện ảnh đóng gói; nơi chưa có ảnh nào thì giữ khung biểu tượng', (tester) async {
    await _pump(tester, _trip(), catalog: const Err(OfflineFailure()));
    expect(tester.widget<PlacePhoto>(find.byType(PlacePhoto)).name, 'danang');
    expect(find.byType(PhotoInfoButton), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await _pump(tester, _trip(places: const [('d-x', 'Hà Giang')]));
    expect(find.byType(PlacePhoto), findsNothing);
    expect(find.byIcon(Icons.landscape_outlined), findsOneWidget);
  });

  testWithPhotos('AC6: chuyến có ảnh riêng thì dùng ảnh riêng', (tester) async {
    await _pump(tester, _trip(photos: const [CommunityPhoto.asset('hue')]));
    expect(tester.widget<PlacePhoto>(find.byType(PlacePhoto)).name, 'hue');
    expect(find.byType(PhotoInfoButton), findsNothing);
  });

  testWithPhotos('tải lại cùng bài khi đang xem ảnh thứ hai thì ảnh và chấm giữ nguyên', (tester) async {
    await _pump(tester, _trip());
    await _swipe(tester);
    final author = _author(tester);

    await _pump(tester, _trip());
    expect(_dot(1), findsOneWidget);
    expect(_author(tester), author);
  });

  testWithPhotos('cùng bài mà chuyến bớt nơi khi đang xem ảnh cuối thì chấm của ảnh cuối còn lại sáng', (tester) async {
    const places = [('d-ha', 'Hội An'), ('d-dn', 'Đà Nẵng'), ('d-x', 'Hà Giang')];
    await _pump(tester, _trip(places: places));
    await _swipe(tester);
    await _swipe(tester);
    expect(_dot(2), findsOneWidget);

    await _pump(tester, _trip(places: places.sublist(0, 2)));
    expect(_dot(1), findsOneWidget);
    expect(_author(tester), 'DN0');
  });

  testWithPhotos('360dp, chữ 130%: nút thông tin ảnh không chồng tên nơi, không tràn', (tester) async {
    await _pump(
      tester,
      _trip(places: const [('d-dn', 'Đà Nẵng'), ('d-ha', 'Hội An'), ('d-1', 'Thành phố Hồ Chí Minh'), ('d-2', 'Vũng Tàu')]),
      size: const Size(360, 640),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.byType(PhotoInfoButton)).overlaps(tester.getRect(find.textContaining('Đà Nẵng, Hội An'))),
      isFalse,
    );
  });
}
