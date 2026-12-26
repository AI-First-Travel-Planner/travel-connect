// TASK-114 · TC-T114-7 → TC-T114-21, AC-T114-1 → 8: màn RD-06 chi tiết địa điểm và nơi gần đó.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/community_navigator.dart';
import 'package:travel_connect/app/shell/placeholder_screen.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/place/domain/place_detail.dart';
import 'package:travel_connect/features/place/presentation/place_detail_screen.dart';
import 'package:travel_connect/features/place/state/place_detail_controller.dart';

import '../../../support/fake_place_repository.dart';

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
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  final now = utcNow ?? _monday;
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [placeRepositoryProvider.overrideWithValue(repo), placeUtcNowProvider.overrideWithValue(() => now)],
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

FakePlaceRepository _one(PlaceInfo place, {String? introduction, Map<PlaceKind, List<NearbyPlace>>? nearby}) =>
    FakePlaceRepository(
      details: {place.id: PlaceDetail(place: place, introduction: introduction)},
      nearbyByKind: nearby,
    );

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
    await _pump(tester, FakePlaceRepository());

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
    expect(find.text(_vi.placeDetailRatingUnknown), findsOneWidget);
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

  testWidgets('TC-T114-13b · điểm và số lượt đánh giá', (tester) async {
    await _pump(tester, _one(placeInfo(rating: 4.7, ratingCount: 4699)));

    expect(find.text('4.7 (4.699)'), findsOneWidget);
  });

  testWidgets('có điểm mà không có số lượt: chỉ hiện điểm', (tester) async {
    await _pump(tester, _one(placeInfo(rating: 4.2, ratingCount: null)));

    expect(find.text('4.2'), findsOneWidget);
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
}
