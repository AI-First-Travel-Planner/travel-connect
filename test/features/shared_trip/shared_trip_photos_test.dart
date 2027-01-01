// BUG-053 · RD-10 và RD-10h hiện ảnh điểm đến khi chuyến chia sẻ không có ảnh riêng.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/presentation/trip_photo_pages.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_photos_provider.dart';
import 'package:travel_connect/core/shared/photos/photo_info_sheet.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/features/shared_trip/presentation/adjust_trip_screen.dart';
import 'package:travel_connect/features/shared_trip/presentation/shared_trip_screen.dart';
import 'package:travel_connect/features/shared_trip/state/shared_trip_controller.dart';

import '../../core/shared/destinations/destination_photo_loader_test.dart' show testWithPhotos;
import '../../support/destination_photos.dart';
import '../../support/fake_community_navigator.dart';
import 'shared_trip_screen_test.dart' show pumpTrip, tapVisible;

/// Máy chủ trả đúng một chuyến, không có ảnh riêng như staging.
class _Repo extends MockCommunityRepository {
  _Repo(this.places, {this.photos = const [], this.stopPhoto}) : super(latency: Duration.zero);

  List<(String, String)> places;
  final List<CommunityPhoto> photos;

  /// Ảnh bìa của nơi trong lịch (BUG-064).
  final CommunityPhoto? stopPhoto;

  @override
  Future<Result<SharedTripDetail>> fetchSharedTrip(String sharedTripId) async => Ok(SharedTripDetail(
        summary: SharedTripSummary(
          id: 'a',
          author: const AuthorRef(accountId: 'u', displayName: 'An Nhiên'),
          destinationIds: [for (final (id, _) in places) id],
          destinationNames: [for (final (_, name) in places) name],
          dayCount: 2,
          activityCount: 1,
          photos: photos,
          publishedAt: DateTime(2026, 12, 1, 8),
        ),
        days: [
          SharedDay(dayIndex: 1, activities: [
            SharedActivity(
              placeId: 'p',
              name: 'Chợ Hàn',
              type: StopType.attraction,
              startTime: '08:00',
              photo: stopPhoto,
            ),
          ]),
        ],
      ));
}

const _daNang = [('d-dn', 'Đà Nẵng')];

Future<FakeDestinationPhotos> _open(
  WidgetTester tester, {
  List<(String, String)> places = _daNang,
  _Repo? repo,
  FakeDestinationPhotos? photos,
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  final fake = photos ?? FakeDestinationPhotos(Ok(photoCatalog));
  await pumpTrip(
    tester,
    repo ?? _Repo(places),
    FakeCommunityNavigator(),
    'a',
    size: size,
    textScale: textScale,
    overrides: [destinationPhotosRepositoryProvider.overrideWithValue(fake)],
  );
  await settlePhotos(tester);
  return fake;
}

Future<void> _openAdjust(WidgetTester tester) async {
  await tapVisible(tester, find.text('Dùng lịch này'));
  await tester.tap(find.text('Nhờ AI chỉnh'));
  await settlePhotos(tester);
  expect(find.byType(AdjustTripScreen), findsOneWidget);
}

/// Các chấm dưới ảnh, `true` là chấm đang sáng.
List<bool> _dots(WidgetTester tester) => [
      for (final c in tester.widgetList<Container>(find.byType(Container)))
        if (c.constraints == const BoxConstraints.tightFor(width: 8, height: 8))
          (c.decoration! as BoxDecoration).color!.a == 1,
    ];

/// Tên chuyến là dòng đầu của vé thông tin.
Finder get _ticketTitle => find.text('Đà Nẵng').first;

void main() {
  group('BUG-064 · ảnh nơi trong lịch', () {
    const url = 'https://img.example.test/cho-han.jpg?sig=1';
    final stop = find.byKey(const ValueKey('sharedStop-1-0'));
    final photo = find.byWidgetPredicate((w) => w is Image && w.image == const NetworkImage(url));
    final kindIcon = find.descendant(of: stop, matching: find.byIcon(AppIcons.bank));

    Future<void> open(WidgetTester tester, {CommunityPhoto? stopPhoto = const CommunityPhoto.network(url)}) async {
      await pumpTrip(
        tester,
        _Repo(_daNang, stopPhoto: stopPhoto),
        FakeCommunityNavigator(),
        'a',
        overrides: [destinationPhotosRepositoryProvider.overrideWithValue(FakeDestinationPhotos(Ok(photoCatalog)))],
      );
      await Scrollable.ensureVisible(tester.element(stop), alignment: 0.5);
      await tester.pumpAndSettle();
    }

    testWithPhotos('đang tải là khung theo loại, tải xong là ảnh kín khung 60×60', (tester) async {
      await open(tester);
      expect(photo, findsOneWidget);
      expect(kindIcon, findsOneWidget, reason: 'chưa tải xong');

      await settlePhotos(tester);
      expect(kindIcon, findsNothing);
      expect(tester.getSize(photo), const Size(60, 60));
      expect(find.ancestor(of: photo, matching: find.byType(ExcludeSemantics)), findsWidgets);
    });

    testWithPhotos('ảnh lỗi thì về khung theo loại, lỗi có URL ký không lọt ra ngoài', (tester) async {
      await open(tester);
      await settlePhotos(tester);

      expect(kindIcon, findsOneWidget);
      expect(tester.takeException(), isNull);
    }, status: 400);

    testWithPhotos('nơi chưa có ảnh thì giữ khung theo loại', (tester) async {
      await open(tester, stopPhoto: null);

      expect(kindIcon, findsOneWidget);
      expect(photo, findsNothing);
    });
  });

  testWithPhotos('AC1: RD-10 hiện ảnh máy chủ cùng thứ tự với thẻ ở Khám phá, chấm chạy theo', (tester) async {
    final repo = _Repo(_daNang);
    await _open(tester, repo: repo);
    final trip = (await repo.fetchSharedTrip('a') as Ok<SharedTripDetail>).value.summary;
    // Thẻ ở Khám phá dùng đúng hàm này (post_card_photos_test.dart).
    final order = [for (final p in tripPhotoPages(trip, photoCatalog)) 'DN${p.index}'];
    expect(order.first, isNot('DN0'), reason: 'chuyến này không mở đầu bằng ảnh đầu, nên lệch thứ tự là thấy');

    for (final (i, author) in order.indexed) {
      expect(shownPhotoAuthor(tester), author);
      expect(drawnPhoto(author), findsOneWidget);
      expect(_dots(tester), [for (var d = 0; d < 3; d++) d == i]);
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await settlePhotos(tester);
    }
  });

  testWithPhotos('AC1: tải lại mà chuyến bớt nơi khi đang xem ảnh cuối thì chấm cuối còn lại sáng', (tester) async {
    final repo = _Repo(const [('d-ha', 'Hội An'), ('d-dn', 'Đà Nẵng'), ('d-hu', 'Huế')]);
    await _open(tester, repo: repo);
    for (var i = 0; i < 2; i++) {
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await settlePhotos(tester);
    }
    expect(_dots(tester), [false, false, true]);

    repo.places = repo.places.sublist(0, 2);
    ProviderScope.containerOf(tester.element(find.byType(SharedTripScreen))).invalidate(sharedTripProvider('a'));
    await settlePhotos(tester);
    expect(_dots(tester), [false, true]);
    expect(shownPhotoAuthor(tester), 'DN0');
  });

  testWithPhotos('AC7: chuyến có ảnh riêng thì RD-10 và RD-10h dùng ảnh riêng, không có nút thông tin ảnh', (tester) async {
    await _open(tester, repo: _Repo(_daNang, photos: const [CommunityPhoto.asset('hue')]));
    expect(tester.widget<PlacePhoto>(find.byType(PlacePhoto)).name, 'hue');
    expect(find.byType(PhotoInfoButton), findsNothing);

    await _openAdjust(tester);
    expect(tester.widget<PlacePhoto>(find.byType(PlacePhoto)).name, 'hue');
    expect(find.byType(PhotoInfoButton), findsNothing);
  });

  testWithPhotos('AC1: chuyến nhiều nơi thì mỗi nơi một ảnh', (tester) async {
    await _open(tester, places: const [('d-ha', 'Hội An'), ('d-dn', 'Đà Nẵng')]);
    expect(drawnPhoto('HA0'), findsOneWidget);
    expect(find.byTooltip('Thông tin ảnh Hội An'), findsOneWidget);
  });

  testWithPhotos('AC2: 360dp, chữ 130%: nút thông tin ảnh dưới thanh trên, trên vé, bấm mở tấm ghi công', (tester) async {
    // Máy thật có thanh trạng thái; `pumpTrip` trả lại mặc định sau ca.
    tester.view.padding = const FakeViewPadding(top: 48);
    await _open(tester, size: const Size(360, 640), textScale: 1.3);
    expect(tester.takeException(), isNull);

    final info = tester.getRect(find.byType(PhotoInfoButton));
    final back = find.byWidgetPredicate((w) => w is AppIconButton && w.icon == AppIcons.arrowLeft);
    expect(info.top, greaterThanOrEqualTo(tester.getRect(back).bottom));
    expect(info.bottom, lessThanOrEqualTo(tester.getRect(_ticketTitle).top));
    expect(info.shortestSide, greaterThanOrEqualTo(48));

    await tester.tap(find.byType(PhotoInfoButton));
    await tester.pumpAndSettle();
    expect(find.text('Thông tin ảnh'), findsOneWidget);
    expect(find.text('CC BY-SA 4.0'), findsOneWidget);
  });

  testWithPhotos('AC5: ảnh tải lỗi thì RD-10 hiện ảnh đóng gói, không có nút thông tin ảnh', (tester) async {
    await _open(tester);
    expect(tester.widget<PlacePhoto>(find.byType(PlacePhoto)).name, 'danang');
    expect(find.byType(PhotoInfoButton), findsNothing);
  }, status: 400);

  testWithPhotos('AC5: nơi chưa có ảnh nào thì RD-10 và RD-10h giữ bố cục không ảnh', (tester) async {
    await _open(tester, places: const [('d-x', 'Hà Giang')]);
    expect(find.byType(PageView), findsNothing);
    expect(tester.getTopLeft(find.text('Hà Giang').first).dy, lessThan(150));

    await _openAdjust(tester);
    expect(find.byIcon(Icons.landscape_outlined), findsNothing);
  });

  testWithPhotos('AC6: danh mục từng lỗi thì mở RD-10 gọi lại một lần', (tester) async {
    final photos = await _open(tester, photos: FakeDestinationPhotos());
    expect(photos.calls, 1);
    // Màn dưới (Khám phá) vẫn nghe nên giữ lượt lỗi sau khi đóng RD-10.
    final hold = ProviderScope.containerOf(tester.element(find.byType(SharedTripScreen)))
        .listen(destinationPhotosProvider, (_, _) {});
    addTearDown(hold.close);
    await tester.tap(find.byWidgetPredicate((w) => w is AppIconButton && w.icon == AppIcons.arrowLeft));
    await tester.pumpAndSettle();
    expect(photos.calls, 1);

    photos.result = Ok(photoCatalog);
    await tester.tap(find.text('mở'));
    await settlePhotos(tester);
    expect(photos.calls, 2);
    expect(find.byType(PhotoInfoButton), findsOneWidget);
  });

  testWithPhotos('AC4: RD-10h hiện ảnh thu nhỏ của nơi đầu, chạm ảnh mở tấm ghi công', (tester) async {
    await _open(tester);
    await _openAdjust(tester);
    expect(drawnPhoto('DN0', width: 320, height: 320), findsOneWidget);

    await tester.tap(find.byType(PhotoInfoButton));
    await tester.pumpAndSettle();
    expect(find.text('Thông tin ảnh'), findsOneWidget);
    expect(find.text('DN0'), findsOneWidget);
  });
}
