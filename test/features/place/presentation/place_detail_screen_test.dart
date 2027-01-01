// TASK-114 · TC-T114-7 → TC-T114-21, AC-T114-1 → 8: màn RD-06 chi tiết địa điểm và nơi gần đó.
// TASK-119 · TC-T119-9 → TC-T119-18, AC-T119-1 → 5: nhãn, biểu tượng loại quán và dòng Điện thoại.
// TASK-138 · TC-T138-17 → TC-T138-21, AC-T138-6, 7: ba liên kết ra ngoài app.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/community_navigator.dart';
import 'package:travel_connect/app/shell/placeholder_screen.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/links/external_link_opener.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/saved/state/saved_controller.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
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

final _vi = lookupAppLocalizations(const Locale('vi'));

/// Thứ Hai 04/01/2027 10:00 giờ Việt Nam.
final _monday = DateTime.utc(2027, 1, 4, 3);

/// Mở RD-06 của [placeId] từ một màn trước, để kiểm cả nút quay lại.
Future<void> _pump(
  WidgetTester tester,
  FakePlaceRepository repo, {
  String placeId = 'p1',
  DateTime? utcNow,
  Size size = const Size(400, 2400),
  double scale = 1,
  void Function(BuildContext context)? open,
  FakeLinkOpener? links,
  FakePlaceReviewRepository? reviews,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  final now = utcNow ?? _monday;
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        placeRepositoryProvider.overrideWithValue(repo),
        // Điểm ở đầu trang là điểm của người dùng app (TASK-184 D1).
        placeReviewRepositoryProvider.overrideWithValue(reviews ?? FakePlaceReviewRepository()),
        placeSharedTripRepositoryProvider.overrideWithValue(FakePlaceSharedTripRepository()),
        ...communityOverrides(MockCommunityRepository(latency: Duration.zero), FakeCommunityNavigator()),
        placeUtcNowProvider.overrideWithValue(() => now),
        // Nút lưu và dấu trang đọc danh sách đã lưu (TASK-148).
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
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => open != null
                  ? open(context)
                  : Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PlaceDetailScreen(placeId: placeId, initialName: 'Tên tạm'),
                      ),
                    ),
              child: const Text('mở'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('mở'));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

FakePlaceRepository _one(
  PlaceInfo place, {
  String? introduction,
  Uri? introductionSourceUrl,
  String? phone,
  Map<PlaceKind, List<NearbyPlace>>? nearby,
}) => FakePlaceRepository(
  details: {
    place.id: PlaceDetail(
      place: place,
      introduction: introduction,
      introductionSourceUrl: introductionSourceUrl,
      phone: phone,
    ),
  },
  nearbyByKind: nearby,
);

/// Icon trong khung ảnh đầu trang (16:9). Dòng "Món" cũng dùng `forkKnife`, nên phải tìm trong khung.
Finder _headerIcon(IconData icon) => find.descendant(of: find.byType(AspectRatio), matching: find.byIcon(icon));

/// Giả kênh nền tảng để bắt `Clipboard.setData`. Trả danh sách văn bản đã chép.
List<String> _captureClipboard(WidgetTester tester, {bool fail = false}) {
  final copied = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') {
      if (fail) throw PlatformException(code: 'clipboard_unavailable');
      copied.add((call.arguments as Map)['text'] as String);
    }
    return null;
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  return copied;
}

Future<void> _openMap(WidgetTester tester) async {
  await tester.tap(find.text(_vi.placeDetailMap));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC-T114-1 · mở trang gọi chi tiết một lần, mỗi dải nơi gần một lần', (tester) async {
    final repo = FakePlaceRepository();
    await _pump(tester, repo);

    expect(repo.detailCalls, ['p1']);
    expect(repo.nearbyCalls, unorderedEquals([('p1', PlaceKind.attraction), ('p1', PlaceKind.dining)]));
  });

  testWidgets('nơi tham quan đủ dữ liệu: đầu trang, giờ, thời lượng, vé, nhãn loại', (tester) async {
    await _pump(
      tester,
      FakePlaceRepository(),
      reviews: FakePlaceReviewRepository(count: 12850, averageStars: 4.6),
    );

    expect(find.text('Chùa Cầu'), findsOneWidget);
    expect(find.text('Nguyễn Thị Minh Khai, Hội An'), findsOneWidget);
    expect(find.text('4.6 (12.850)'), findsOneWidget);
    expect(find.text('Điểm đến'), findsOneWidget);
    expect(find.text(_vi.placeDetailOpeningHours), findsOneWidget);
    expect(find.text('08:00 – 17:00'), findsOneWidget);
    expect(find.text(_vi.placeDetailVisitDuration), findsOneWidget);
    expect(find.text('45 phút'), findsOneWidget);
    expect(find.text(_vi.placeDetailTicket), findsOneWidget);
    expect(find.text('120.000 đ'), findsOneWidget);
    expect(find.text(_vi.placeDetailCostNoteNoDate), findsOneWidget);
  });

  testWidgets('TC-T114-7 · AC-T114-2 · nơi thiếu thông tin: nhãn thiếu từng phần, không hiện 0', (tester) async {
    await _pump(
      tester,
      _one(
        placeInfo(
          address: null,
          rating: null,
          ratingCount: null,
          openingHours: const PlaceOpeningHours(isKnown: false),
          visitDuration: const PlaceVisitDuration(minutes: null, isKnown: false),
          price: const PlacePrice(amountVnd: null, isKnown: false, unit: PriceUnit.perPerson),
        ),
      ),
    );

    expect(find.text(_vi.scheduleMissingHours), findsOneWidget);
    expect(find.text(_vi.placeDetailNoDuration), findsOneWidget);
    expect(find.text(_vi.notDetermined), findsOneWidget);
    expect(find.text(_vi.placeDetailAddressUnknown), findsOneWidget);
    expect(find.text('Đánh giá: Không có'), findsOneWidget);
    expect(find.textContaining('0 đ'), findsNothing);
    expect(find.textContaining('0 phút'), findsNothing);
    expect(find.textContaining('0.0'), findsNothing);
  });

  testWidgets('TC-T114-8 · AC-T114-3 · giá 0 đã xác nhận: Miễn phí', (tester) async {
    await _pump(
      tester,
      _one(placeInfo(price: const PlacePrice(amountVnd: 0, isKnown: true, unit: PriceUnit.perPerson))),
    );

    expect(find.text(_vi.placeDetailFree), findsOneWidget);
    expect(find.textContaining('0 đ'), findsNothing);
  });

  testWidgets('TC-T114-9 · quán ăn: Món, Chi phí mỗi người, không có Thời lượng', (tester) async {
    await _pump(
      tester,
      _one(
        placeInfo(
          kind: PlaceKind.dining,
          category: null,
          dishes: const ['Cao lầu', 'Mì Quảng'],
          price: const PlacePrice(amountVnd: 45000, isKnown: true, unit: PriceUnit.perPerson),
        ),
      ),
    );

    expect(find.text(_vi.placeDetailDishes), findsOneWidget);
    expect(find.text('Cao lầu, Mì Quảng'), findsOneWidget);
    expect(find.text(_vi.placeDetailCostPerPerson), findsOneWidget);
    expect(find.text('45.000 đ'), findsOneWidget);
    expect(find.text('Ăn uống'), findsOneWidget);
    expect(find.text(_vi.placeDetailOpeningHours), findsOneWidget);
    expect(find.text(_vi.placeDetailVisitDuration), findsNothing);
  });

  testWidgets('quán ăn thiếu món: chưa xác định', (tester) async {
    await _pump(tester, _one(placeInfo(kind: PlaceKind.dining, category: null, dishes: null)));

    expect(find.text(_vi.placeDetailDishes), findsOneWidget);
    expect(find.text(_vi.notDetermined), findsOneWidget);
  });

  testWidgets('TC-T114-10 · chỗ ở: Phòng mỗi đêm, không có Giờ mở cửa', (tester) async {
    await _pump(
      tester,
      _one(
        placeInfo(
          kind: PlaceKind.lodging,
          category: null,
          price: const PlacePrice(amountVnd: 850000, isKnown: true, unit: PriceUnit.perRoomNight),
        ),
      ),
    );

    expect(find.text(_vi.placeDetailRoomPerNight), findsOneWidget);
    expect(find.text('850.000 đ'), findsOneWidget);
    expect(find.text('Chỗ ở'), findsOneWidget);
    expect(find.text(_vi.placeDetailOpeningHours), findsNothing);
    expect(find.text(_vi.placeDetailVisitDuration), findsNothing);
  });

  testWidgets('nhãn loại theo category', (tester) async {
    await _pump(tester, _one(placeInfo(category: PlaceCategory.beach)));
    expect(find.text('Bãi biển'), findsOneWidget);
  });

  testWidgets('TC-T114-11 · AC-T114-8 · ngày lấy theo giờ Việt Nam, thứ Hai đóng cửa', (tester) async {
    await _pump(
      tester,
      _one(
        placeInfo(
          openingHours: PlaceOpeningHours(
            isKnown: true,
            weekly: [
              const PlaceDayHours(dayOfWeek: 1, isClosed: true),
              for (var d = 2; d <= 7; d++)
                PlaceDayHours(dayOfWeek: d, isClosed: false, periods: const [PlacePeriod('08:00', '17:00')]),
            ],
          ),
        ),
      ),
      utcNow: DateTime.utc(2027, 1, 3, 23),
    );

    expect(find.text(_vi.placeDetailClosedToday), findsOneWidget);
    expect(find.text('08:00 – 17:00'), findsNothing);
  });

  testWidgets('TC-T114-11b · AC-T114-8 · hôm nay nằm trong closedDates: đóng cửa', (tester) async {
    await _pump(
      tester,
      _one(
        placeInfo(
          openingHours: PlaceOpeningHours(
            isKnown: true,
            weekly: everyDay(const [PlacePeriod('08:00', '17:00')]).weekly,
            closedDates: const ['2027-01-04'],
          ),
        ),
      ),
      utcNow: DateTime.utc(2027, 1, 4, 3),
    );

    expect(find.text(_vi.placeDetailClosedToday), findsOneWidget);
  });

  testWidgets('TC-T114-12 · hôm nay hai ca: nối bằng dấu phẩy', (tester) async {
    await _pump(
      tester,
      _one(placeInfo(openingHours: everyDay(const [PlacePeriod('07:00', '11:00'), PlacePeriod('13:30', '17:00')]))),
    );

    expect(find.text('07:00 – 11:00, 13:30 – 17:00'), findsOneWidget);
  });

  testWidgets('TC-T114-13 · thời lượng ước tính theo loại có nhãn', (tester) async {
    await _pump(
      tester,
      _one(
        placeInfo(
          visitDuration: const PlaceVisitDuration(minutes: 60, isKnown: true, source: 'ước tính theo loại địa điểm'),
        ),
      ),
    );

    expect(find.text('1 giờ'), findsOneWidget);
    expect(find.text(_vi.placeDetailTypeEstimate), findsOneWidget);
  });

  testWidgets('TC-T114-13 · 95 phút nhập tay: 1 giờ 35, không có nhãn ước tính', (tester) async {
    await _pump(
      tester,
      _one(placeInfo(visitDuration: const PlaceVisitDuration(minutes: 95, isKnown: true, source: 'nhập tay'))),
    );

    expect(find.text('1 giờ 35'), findsOneWidget);
    expect(find.text(_vi.placeDetailTypeEstimate), findsNothing);
  });

  testWidgets('TC-T184-11 · điểm và số lượt đánh giá', (tester) async {
    await _pump(tester, FakePlaceRepository(), reviews: FakePlaceReviewRepository(count: 4699, averageStars: 4.7));

    expect(find.text('4.7 (4.699)'), findsOneWidget);
  });

  testWidgets('TC-T114-14 · đang tải hiện StateView, rồi mất mạng có Thử lại', (tester) async {
    final repo = FakePlaceRepository()..detailGate = Completer<void>();
    await _pump(tester, repo);

    expect(find.byType(StateView), findsOneWidget);
    expect(find.text('Tên tạm'), findsOneWidget, reason: 'đang tải dùng tên từ nơi mở');

    repo.detailFailure = const OfflineFailure();
    repo.detailGate!.complete();
    repo.detailGate = null;
    await tester.pumpAndSettle();

    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    expect(find.text(_vi.stateRetry), findsOneWidget);

    repo.detailFailure = null;
    await tester.tap(find.text(_vi.stateRetry));
    await tester.pumpAndSettle();

    expect(repo.detailCalls, ['p1', 'p1']);
    expect(repo.nearbyCalls.where((c) => c.$2 == PlaceKind.attraction), hasLength(2));
    expect(repo.nearbyCalls.where((c) => c.$2 == PlaceKind.dining), hasLength(2));
    expect(find.text('Chùa Cầu'), findsOneWidget);
  });

  testWidgets('TC-T114-14 · bấm Thử lại khi đang lỗi: hiện đang tải, không còn nút Thử lại', (tester) async {
    final repo = FakePlaceRepository()..detailFailure = const ServerFailure();
    await _pump(tester, repo);
    expect(find.text(_vi.stateRetry), findsOneWidget);

    repo
      ..detailFailure = null
      ..detailGate = Completer<void>();
    await tester.tap(find.text(_vi.stateRetry));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(_vi.stateRetry), findsNothing);
    expect(find.text(_vi.stateErrorMessage), findsNothing);
    expect(find.byType(StateView), findsOneWidget);

    repo.detailGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Chùa Cầu'), findsOneWidget);
  });

  testWidgets('TC-T114-14 · lỗi máy chủ: StateView lỗi có Thử lại', (tester) async {
    await _pump(tester, FakePlaceRepository()..detailFailure = const ServerFailure());

    expect(find.text(_vi.stateErrorMessage), findsOneWidget);
    expect(find.text(_vi.stateRetry), findsOneWidget);
  });

  testWidgets('AC-T114-6 · 404 PLACE_NOT_FOUND: câu của máy chủ và Thử lại', (tester) async {
    await _pump(tester, FakePlaceRepository(details: {}), placeId: 'gone');

    expect(find.text('Không tìm thấy địa điểm.'), findsOneWidget);
    expect(find.text(_vi.stateRetry), findsOneWidget);
  });

  testWidgets('TC-T114-15 · AC-T114-5 · nơi gần lỗi hoặc rỗng: ẩn dải, trang vẫn hiện', (tester) async {
    final repo = FakePlaceRepository()..nearbyFailures[PlaceKind.attraction] = const ServerFailure();
    await _pump(tester, repo);

    expect(find.text(_vi.placeDetailNearbyAttractions), findsNothing);
    expect(find.text(_vi.placeDetailNearbyDining), findsNothing);
    expect(find.text(_vi.placeDetailOpeningHours), findsOneWidget);
    expect(find.text(_vi.stateErrorMessage), findsNothing);
  });

  testWidgets('TC-T114-16 · AC-T114-4 · khoảng cách và thứ tự thẻ nơi gần', (tester) async {
    final semantics = tester.ensureSemantics();
    final repo = FakePlaceRepository(
      nearbyByKind: {
        PlaceKind.attraction: [nearby('a', 180), nearby('b', 1000), nearby('c', 1250)],
      },
    );
    await _pump(tester, repo);

    expect(find.text(_vi.placeDetailNearbyAttractions), findsOneWidget);
    expect(find.textContaining('180 m'), findsOneWidget);
    expect(find.textContaining('1,0 km'), findsOneWidget);
    expect(find.textContaining('1,3 km'), findsOneWidget);
    final xs = [
      for (final id in ['a', 'b', 'c']) tester.getTopLeft(find.text('Nơi $id')).dx,
    ];
    expect(xs[0], lessThan(xs[1]));
    expect(xs[1], lessThan(xs[2]));
    expect(find.bySemanticsLabel('Nơi a, cách 180 m'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('TC-T114-16b · ngày cập nhật đổi sang ngày Việt Nam', (tester) async {
    await _pump(
      tester,
      _one(
        placeInfo(
          price: PlacePrice(
            amountVnd: 120000,
            isKnown: true,
            unit: PriceUnit.perPerson,
            updatedAt: DateTime.utc(2026, 12, 24, 18, 30),
          ),
        ),
      ),
    );

    expect(find.text(_vi.placeDetailCostNote('25/12/2026')), findsOneWidget);
  });

  testWidgets('TC-T114-16b · không có ngày cập nhật: bỏ chữ Cập nhật', (tester) async {
    await _pump(tester, _one(placeInfo(updatedAt: null)));

    expect(find.text(_vi.placeDetailCostNoteNoDate), findsOneWidget);
    expect(find.textContaining('Cập nhật'), findsNothing);
  });

  testWidgets('ngày cập nhật lấy của bản ghi khi giá không có', (tester) async {
    await _pump(tester, _one(placeInfo(updatedAt: DateTime.utc(2026, 10, 22))));

    expect(find.text(_vi.placeDetailCostNote('22/10/2026')), findsOneWidget);
  });

  testWidgets('TC-T114-17 · chạm thẻ nơi gần mở RD-06 của nơi đó, quay lại về nơi trước', (tester) async {
    final repo = FakePlaceRepository(
      details: {
        'p1': PlaceDetail(place: placeInfo()),
        'p2': PlaceDetail(
          place: placeInfo(id: 'p2', name: 'Hội quán Phúc Kiến'),
        ),
      },
      nearbyByKind: {
        PlaceKind.attraction: [nearby('p2', 400, name: 'Hội quán Phúc Kiến')],
      },
    );
    await _pump(tester, repo);

    await tester.tap(find.text('Hội quán Phúc Kiến'));
    await tester.pumpAndSettle();

    expect(repo.detailCalls, ['p1', 'p2']);
    expect(find.byType(PlaceDetailScreen), findsOneWidget);
    expect(find.text('Chùa Cầu'), findsNothing);

    // Màn dùng `AppHeader` của app, không phải `AppBar`, nên bấm thẳng nút quay lại của trang trên cùng.
    await tester.tap(find.byIcon(Icons.arrow_back).last);
    await tester.pumpAndSettle();

    expect(find.text('Chùa Cầu'), findsOneWidget);
  });

  testWidgets('TC-T114-18 · không có toạ độ: mở Bản đồ thấy câu không định vị được', (tester) async {
    await _pump(tester, _one(placeInfo(coordinates: null)));

    expect(find.text(_vi.placeDetailNoCoordinates), findsNothing, reason: 'mục Bản đồ mặc định đóng');
    await _openMap(tester);

    expect(find.text(_vi.placeDetailNoCoordinates), findsOneWidget);
  });

  testWidgets('có toạ độ: mở Bản đồ thấy toạ độ bốn chữ số', (tester) async {
    await _pump(tester, FakePlaceRepository());
    await _openMap(tester);

    expect(find.text('15.8770, 108.3260'), findsOneWidget);
  });

  testWidgets('TC-T114-19 · bài giới thiệu: có thì hiện chữ, không có liên kết; null thì ẩn', (tester) async {
    const intro = 'Cây cầu có mái che bắc qua con lạch nhỏ trong phố cổ.';
    await _pump(tester, _one(placeInfo(), introduction: intro));
    expect(find.text(intro), findsOneWidget);
    expect(find.ancestor(of: find.text(intro), matching: find.byType(InkWell)), findsNothing);
    expect(find.ancestor(of: find.text(intro), matching: find.byType(GestureDetector)), findsNothing);

    await _pump(tester, _one(placeInfo()));
    expect(find.text(intro), findsNothing);
  });

  testWidgets('TC-T114-20 · AC-T114-7 · openPlace mở RD-06 thật', (tester) async {
    final repo = FakePlaceRepository();
    await _pump(
      tester,
      repo,
      open: (context) => const AppCommunityNavigator().openPlace(context, placeId: 'p1', name: 'Chùa Cầu'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PlaceDetailScreen), findsOneWidget);
    expect(find.byType(PlaceholderScreen), findsNothing);
    expect(repo.detailCalls, ['p1']);
  });

  testWidgets('TC-T114-21 · chữ 130%, màn 360dp, tên dài: không tràn', (tester) async {
    final repo = FakePlaceRepository(
      details: {
        'p1': PlaceDetail(
          place: placeInfo(
            name: 'Khu di tích lịch sử văn hoá quốc gia đặc biệt phố cổ Hội An bên sông',
            dishes: const ['Cao lầu', 'Mì Quảng', 'Bánh mì Phượng', 'Cơm gà Bà Buội'],
            kind: PlaceKind.dining,
            category: null,
          ),
          introduction: 'Cây cầu có mái che bắc qua con lạch nhỏ trong phố cổ.',
        ),
      },
      nearbyByKind: {
        PlaceKind.attraction: [nearby('a', 180, name: 'Một nơi có cái tên rất dài để thử chữ to trên thẻ')],
        PlaceKind.dining: [nearby('b', 12500, kind: PlaceKind.dining)],
      },
    );
    await _pump(tester, repo, size: const Size(360, 800), scale: 1.3);

    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  // TASK-119 · RD-06 loại quán ăn và số điện thoại (F-58, CR-014 đợt 1).
  final labelsByCategory = <(DiningCategory, String, IconData)>[
    (DiningCategory.restaurant, 'Quán ăn', AppIcons.forkKnife),
    (DiningCategory.cafe, 'Cà phê', AppIcons.coffee),
    (DiningCategory.streetFood, 'Quán vỉa hè', AppIcons.bowlSteam),
    (DiningCategory.seafood, 'Hải sản', AppIcons.fishSimple),
    (DiningCategory.dessertDrinks, 'Kem, chè, đồ uống', AppIcons.iceCream),
    (DiningCategory.bar, 'Quán bar', AppIcons.beerStein),
  ];
  for (final (category, label, icon) in labelsByCategory) {
    testWidgets('TC-T119-9 · AC-T119-1 · quán ${category.name}: nhãn "$label" và biểu tượng ở đầu trang', (tester) async {
      await _pump(tester, _one(placeInfo(kind: PlaceKind.dining, category: null, diningCategory: category)));

      expect(find.text(label), findsOneWidget);
      expect(find.text('Ăn uống'), findsNothing);
      expect(_headerIcon(icon), findsOneWidget);
    });
  }

  testWidgets('TC-T119-10 · AC-T119-2 · quán không có diningCategory: Ăn uống và forkKnife', (tester) async {
    await _pump(tester, _one(placeInfo(kind: PlaceKind.dining, category: null)));

    expect(find.text('Ăn uống'), findsOneWidget);
    expect(_headerIcon(AppIcons.forkKnife), findsOneWidget);
  });

  testWidgets('TC-T119-11 · AC-T119-1 · thẻ nơi gần đổi biểu tượng theo loại, không thêm nhãn loại', (tester) async {
    final semantics = tester.ensureSemantics();
    final repo = FakePlaceRepository(
      nearbyByKind: {
        PlaceKind.dining: [nearby('s', 800, kind: PlaceKind.dining, diningCategory: DiningCategory.seafood)],
      },
    );
    await _pump(tester, repo);

    final card = find.ancestor(of: find.text('Nơi s'), matching: find.byType(InkWell)).first;
    expect(find.descendant(of: card, matching: find.byIcon(AppIcons.fishSimple)), findsOneWidget);
    expect(find.text('Hải sản'), findsNothing);
    expect(find.bySemanticsLabel('Nơi s, cách 800 m'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('TC-T119-12 · AC-T119-3 · có phone: dòng Điện thoại, số đã nhóm, nút chép ≥ 48dp', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, _one(placeInfo(kind: PlaceKind.dining, category: null), phone: '+842412345678'));

    expect(find.text('Điện thoại'), findsOneWidget);
    expect(find.text('+84 24 1234 5678'), findsOneWidget);
    expect(find.byTooltip('Chép số điện thoại'), findsOneWidget);
    final button = find.widgetWithIcon(IconButton, AppIcons.copy);
    expect(tester.getSize(button).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    expect(find.bySemanticsLabel('Điện thoại\n+84 24 1234 5678'), findsOneWidget);
    expect(find.bySemanticsLabel('Chép số điện thoại'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('TC-T119-13 · AC-T119-4 · phone null: không có dòng Điện thoại ở tham quan lẫn quán ăn', (tester) async {
    await _pump(tester, _one(placeInfo()));
    expect(find.text('Điện thoại'), findsNothing);
    expect(find.byTooltip('Chép số điện thoại'), findsNothing);

    await _pump(tester, _one(placeInfo(kind: PlaceKind.dining, category: null)));
    expect(find.text('Điện thoại'), findsNothing);
  });

  testWidgets('TC-T119-14 · AC-T119-5 · bấm chép: bộ nhớ tạm nhận chuỗi gốc, hiện snackbar', (tester) async {
    final copied = _captureClipboard(tester);
    await _pump(tester, _one(placeInfo(kind: PlaceKind.dining, category: null), phone: '+842412345678'));

    await tester.tap(find.byTooltip('Chép số điện thoại'));
    await tester.pump();

    expect(copied, ['+842412345678']);
    expect(find.text('Đã chép số điện thoại'), findsOneWidget);
    expect(find.text('Hoàn tác'), findsNothing, reason: 'snackbar không có Hoàn tác');
  });

  testWidgets('TC-T119-15 · chỗ ở có phone: dòng Điện thoại ngay sau Phòng mỗi đêm, trước dòng chi phí ước tính', (
    tester,
  ) async {
    await _pump(
      tester,
      _one(
        placeInfo(
          kind: PlaceKind.lodging,
          category: null,
          price: const PlacePrice(amountVnd: 850000, isKnown: true, unit: PriceUnit.perRoomNight),
        ),
        phone: '+842412345678',
      ),
    );

    final room = tester.getTopLeft(find.text(_vi.placeDetailRoomPerNight)).dy;
    final phone = tester.getTopLeft(find.text('Điện thoại')).dy;
    final note = tester.getTopLeft(find.text(_vi.placeDetailCostNoteNoDate)).dy;
    expect(room, lessThan(phone));
    expect(phone, lessThan(note));
  });

  testWidgets('TC-T119-16 · chữ 130%, màn 360dp, quán dessert_drinks có phone: không tràn', (tester) async {
    await _pump(
      tester,
      _one(
        placeInfo(kind: PlaceKind.dining, category: null, diningCategory: DiningCategory.dessertDrinks),
        phone: '+842412345678',
      ),
      size: const Size(360, 800),
      scale: 1.3,
    );

    expect(find.text('Kem, chè, đồ uống'), findsOneWidget);
    expect(find.text('+84 24 1234 5678'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TC-T119-18 · §7 · Clipboard.setData lỗi: không snackbar, không văng lỗi', (tester) async {
    _captureClipboard(tester, fail: true);
    await _pump(tester, _one(placeInfo(kind: PlaceKind.dining, category: null), phone: '+842412345678'));

    await tester.tap(find.byTooltip('Chép số điện thoại'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Đã chép số điện thoại'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  // TASK-138 · RD-06 ba liên kết ra ngoài app (F-58, B-23).
  testWidgets('TC-T138-17 · AC-T138-6 · nguồn bài giới thiệu: có URL thì mở đúng URL, không có thì ẩn', (tester) async {
    final links = FakeLinkOpener();
    final source = Uri.parse('https://example.org/chua-cau');
    await _pump(tester, _one(placeInfo(), introduction: 'Bài.', introductionSourceUrl: source), links: links);

    final row = find.ancestor(of: find.text('Xem nguồn bài viết'), matching: find.byType(InkWell));
    expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
    await tester.tap(find.text('Xem nguồn bài viết'));
    await tester.pump();
    expect(links.opened, [source]);

    await _pump(tester, _one(placeInfo(), introduction: 'Bài.'));
    expect(find.text('Bài.'), findsOneWidget);
    expect(find.text('Xem nguồn bài viết'), findsNothing);
  });

  testWidgets('TC-T138-18 · AC-T138-6 · trang nhà cung cấp: đúng chỗ, mở nguyên URL; null thì ẩn', (tester) async {
    final links = FakeLinkOpener();
    final place = placeInfo(
      kind: PlaceKind.lodging,
      category: null,
      providerUrl: Uri.parse('https://booking.example.test/p1?ref=x'),
    );
    final near = {
      PlaceKind.attraction: [nearby('a', 180)],
    };
    await _pump(tester, _one(place, nearby: near), links: links);

    expect(find.text('Ứng dụng không đặt chỗ hay thanh toán.'), findsOneWidget);
    final row = tester.getTopLeft(find.text('Xem trên trang nhà cung cấp')).dy;
    expect(tester.getTopLeft(find.text(_vi.placeDetailMap)).dy, lessThan(row));
    expect(row, lessThan(tester.getTopLeft(find.text(_vi.placeDetailNearbyAttractions)).dy));
    await tester.tap(find.text('Xem trên trang nhà cung cấp'));
    await tester.pump();
    expect(links.opened.map((u) => u.toString()), ['https://booking.example.test/p1?ref=x']);

    await _pump(tester, _one(placeInfo(kind: PlaceKind.lodging, category: null)));
    expect(find.text('Xem trên trang nhà cung cấp'), findsNothing);
  });

  testWidgets('TC-T138-19 · AC-T138-6 · Chỉ đường ở thanh trên và trong Bản đồ mở Google Maps', (tester) async {
    final semantics = tester.ensureSemantics();
    final links = FakeLinkOpener();
    await _pump(tester, FakePlaceRepository(), links: links);

    final header = find.byTooltip('Chỉ đường bằng Google Maps');
    expect(header, findsOneWidget);
    final button = find.widgetWithIcon(IconButton, AppIcons.navigationArrow);
    expect(tester.getSize(button).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    expect(find.bySemanticsLabel('Chỉ đường bằng Google Maps'), findsOneWidget);
    await tester.tap(header);
    await tester.pump();
    await _openMap(tester);
    await tester.tap(find.text('Chỉ đường'));
    await tester.pump();

    final directions = Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': '15.877,108.326'});
    expect(links.opened, [directions, directions]);
    semantics.dispose();
  });

  testWidgets('TC-T138-19 · không có toạ độ: không có nút Chỉ đường nào', (tester) async {
    await _pump(tester, _one(placeInfo(coordinates: null)));
    await _openMap(tester);

    expect(find.byTooltip('Chỉ đường bằng Google Maps'), findsNothing);
    expect(find.text(_vi.placeDetailNoCoordinates), findsOneWidget);
    expect(find.text('Chỉ đường'), findsNothing);
  });

  testWidgets('TC-T138-20 · AC-T138-7 · không mở được liên kết: snackbar, trang giữ nguyên', (tester) async {
    final place = placeInfo(providerUrl: Uri.parse('https://booking.example.test/p1'));
    await _pump(tester, _one(place), links: FakeLinkOpener()..result = false);

    await tester.tap(find.text('Xem trên trang nhà cung cấp'));
    await tester.pump();

    expect(find.text('Không mở được trang này.'), findsOneWidget);
    expect(find.text('Chùa Cầu'), findsOneWidget);
  });

  testWidgets('TC-T138-21 · đang tải, lỗi: thanh trên không có nút Chỉ đường', (tester) async {
    final repo = FakePlaceRepository()..detailGate = Completer<void>();
    await _pump(tester, repo);
    expect(find.byTooltip('Chỉ đường bằng Google Maps'), findsNothing);

    repo
      ..detailFailure = const ServerFailure()
      ..detailGate!.complete();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Chỉ đường bằng Google Maps'), findsNothing);
  });
}
