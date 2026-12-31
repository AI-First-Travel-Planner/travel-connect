// BUG-053 · thẻ chuyến ở RD-08 hiện ảnh thu nhỏ của điểm đến đầu khi chuyến không có ảnh riêng.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/presentation/shared_trip_ticket.dart';
import 'package:travel_connect/core/shared/community/presentation/trip_photo.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_photos_provider.dart';
import 'package:travel_connect/core/shared/photos/photo_info_sheet.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/core/widgets/ticket.dart';
import 'package:travel_connect/features/people/presentation/person_screen.dart';
import 'package:travel_connect/features/people/presentation/widgets/shared_trip_tile.dart';

import '../../core/shared/destinations/destination_photo_loader_test.dart' show testWithPhotos;
import '../../support/destination_photos.dart';
import '../../support/fake_community_navigator.dart';

const _author = AuthorRef(accountId: 'u', displayName: 'An Nhiên');

SharedTripSummary _trip({String id = 'd-dn', String name = 'Đà Nẵng', List<CommunityPhoto> photos = const []}) =>
    SharedTripSummary(
      id: 'a',
      author: _author,
      destinationIds: [id],
      destinationNames: [name],
      dayCount: 3,
      activityCount: 12,
      travelerCount: 4,
      photos: photos,
      publishedAt: DateTime(2026, 12, 1, 8),
    );

Future<List<String>> _pump(WidgetTester tester, SharedTripSummary trip, {double textScale = 1, bool grid = false}) async {
  tester.view.physicalSize = const Size(360, 640) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final opened = <String>[];
  await tester.pumpWidget(ProviderScope(
    overrides: [destinationPhotosRepositoryProvider.overrideWithValue(FakeDestinationPhotos(Ok(photoCatalog)))],
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: grid
            ? Builder(
                builder: (context) => Column(
                  children: ticketGridRows(context, [
                    SharedTripTicketTile(trip: trip, serverPhoto: true, onTap: () => opened.add(trip.id)),
                  ]),
                ),
              )
            : SharedTripTile(trip: trip, onOpen: () => opened.add(trip.id)),
      ),
    ),
  ));
  await settlePhotos(tester);
  return opened;
}

/// Một chuyến ở đầu, nhiều check-in phía dưới để cuộn thẻ chuyến khỏi khung.
class _PostsRepo extends MockCommunityRepository {
  _PostsRepo() : super(latency: Duration.zero);

  @override
  Future<Result<List<FeedPost>>> fetchPosts(String accountId) async => Ok([SharedTripPost(_trip())]);

  @override
  Future<Result<CommunityPage<CheckinPost>>> fetchCheckins(String accountId) async => Ok(CommunityPage(
        items: [
          for (var i = 0; i < 8; i++)
            CheckinPost(
              id: 'c$i',
              author: _author,
              place: PostPlace(placeId: 'p$i', name: 'Nơi $i'),
              publishedAt: DateTime(2026, 11, 20 - i),
            ),
        ],
        total: 8,
      ));
}

void main() {
  for (final grid in [false, true]) {
    testWithPhotos('AC3 ${grid ? 'xem lưới' : 'xem khung'}: hiện ảnh thu nhỏ; nút ⓘ mở tấm ghi công, chạm chỗ khác trên ảnh thì '
        'mở chuyến', (tester) async {
      final opened = await _pump(tester, _trip(), textScale: 1.3, grid: grid);
      expect(tester.takeException(), isNull);
      final cover = find.descendant(of: find.byType(TripCover), matching: find.byType(RawImage));
      expect(cover, findsOneWidget);
      if (!grid) expect(drawnPhoto('DN0', width: 320, height: 320), findsOneWidget);
      expect(tester.getSize(find.byType(PhotoInfoButton)).shortestSide, greaterThanOrEqualTo(48));

      await tester.tapAt(tester.getRect(cover).bottomLeft + const Offset(12, -12));
      await tester.pumpAndSettle();
      expect(opened, ['a']);

      await tester.tap(find.byType(PhotoInfoButton));
      await tester.pumpAndSettle();
      expect(find.text('Thông tin ảnh'), findsOneWidget);
      expect(find.text('DN0'), findsOneWidget);
      expect(opened, ['a']);
    });
  }

  testWithPhotos('AC5: ảnh lỗi thì hiện ảnh đóng gói, không có nút ⓘ', (tester) async {
    await _pump(tester, _trip());
    expect(tester.widget<PlacePhoto>(find.byType(PlacePhoto)).name, 'danang');
    expect(find.byType(PhotoInfoButton), findsNothing);
  }, status: 400);

  testWithPhotos('AC5, AC7: nơi chưa có ảnh nào thì vé hiện icon; chuyến có ảnh riêng thì dùng ảnh riêng', (tester) async {
    await _pump(tester, _trip(id: 'd-x', name: 'Hà Giang'));
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.landscape_outlined), findsNothing);
    expect(find.byType(TicketNoImage), findsOneWidget);

    await _pump(tester, _trip(photos: const [CommunityPhoto.asset('hue')]));
    expect(tester.widget<PlacePhoto>(find.byType(PlacePhoto)).name, 'hue');
    expect(find.byType(PhotoInfoButton), findsNothing);
  });

  testWithPhotos('AC6: danh mục lỗi thì cuộn thẻ chuyến ra rồi vào khung không gọi lại', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final photos = FakeDestinationPhotos();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        ...communityOverrides(_PostsRepo(), FakeCommunityNavigator()),
        destinationPhotosRepositoryProvider.overrideWithValue(photos),
      ],
      retry: (_, _) => null,
      child: MaterialApp(theme: AppTheme.light(), home: const PersonScreen(accountId: 'u-minh-anh')),
    ));
    await tester.pumpAndSettle();
    final page = find.byType(CustomScrollView);
    await tester.drag(page, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.byType(SharedTripTile), findsOneWidget);
    expect(photos.calls, 1);

    await tester.drag(page, const Offset(0, -2500));
    await tester.pumpAndSettle();
    expect(find.byType(SharedTripTile), findsNothing, reason: 'thẻ chuyến đã rời cây');
    await tester.drag(page, const Offset(0, 2500));
    await tester.pumpAndSettle();
    expect(find.byType(SharedTripTile), findsOneWidget);
    expect(photos.calls, 1);
  });

  testWithPhotos('AC6: danh mục từng lỗi thì mở RD-08 gọi lại một lần', (tester) async {
    final photos = FakeDestinationPhotos();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        ...communityOverrides(_PostsRepo(), FakeCommunityNavigator()),
        destinationPhotosRepositoryProvider.overrideWithValue(photos),
      ],
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        // Màn dưới (Khám phá) đang nghe nên giữ lượt lỗi.
        home: Consumer(
          builder: (context, ref, _) {
            ref.listen(destinationPhotosProvider, (_, _) {});
            return TextButton(
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const PersonScreen(accountId: 'u-minh-anh'))),
              child: const Text('mở'),
            );
          },
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(photos.calls, 1);

    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
    expect(photos.calls, 2);
  });
}
