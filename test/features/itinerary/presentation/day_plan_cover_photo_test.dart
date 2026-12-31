// TASK-181 · TC-T181-4 → 9: ảnh điểm đến từ máy chủ ở ảnh bìa RD-63, lịch đã lưu và phương án đang xem.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_photos_provider.dart';
import 'package:travel_connect/core/shared/photos/photo_info_sheet.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/presentation/day_plan_view.dart';
import 'package:travel_connect/features/itinerary/presentation/detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';

import '../../../core/shared/destinations/destination_photo_loader_test.dart' show settleImages, testWithPhotos;
import '../../../support/destination_photos.dart';
import '../../../support/fake_server_itinerary.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _tripId = 'trip-1';
final _day = DateTime(2026, 12, 1);

/// Tám nơi: ngày đủ dài để ảnh bìa thu gọn hẳn khi cuộn.
const _stopCount = 8;

/// `photos[0]` của Hội An trong [_photos].
const _author = 'Ảnh đầu';

FakeDestinationPhotos _photos() => FakeDestinationPhotos(
  Ok([
    photoPlace('d-1', 'Hội An', const [_author, 'Ảnh hai']),
  ]),
);

List<PlanDay> _planDays() => [
  PlanDay(
    date: _day,
    stops: [
      for (var i = 0; i < _stopCount; i++)
        Stop(
          id: i,
          name: 'Nơi $i',
          time: 480 + i * 90,
          length: 60,
          kind: StopKind.spot,
          address: 'Minh An, Hội An',
        ),
    ],
  ),
];

Itinerary _itinerary() => Itinerary(
  tripId: _tripId,
  version: 1,
  days: [
    ItineraryDay(
      date: _day,
      dayIndex: 1,
      destinationId: 'd-1',
      activities: [
        for (var i = 0; i < _stopCount; i++) serverActivity('a$i', 'Nơi $i', 480 + i * 90, 540 + i * 90),
      ],
      legs: const [],
    ),
  ],
);

PlanOption _option() => PlanOption(
  name: 'Thong thả',
  summary: '',
  estimatedCost: 1175000,
  who: 'cho 2 người',
  days: _planDays(),
  overBudget: false,
  missing: const [],
);

/// Lịch đã lưu trên máy chủ.
Widget _saved({String? city = 'Hội An', Map<String, String> cityNames = const {'d-1': 'Hội An'}}) =>
    ItineraryScreen.server(tripId: _tripId, title: 'Chuyến cuối năm', city: city, cityNames: cityNames);

/// Phương án đang xem (RD-63e).
Widget _viewed() {
  final draft = TripDraft(
    destinations: const [Destination(id: 'd-1', name: 'Hội An', province: '')],
    start: _day,
    end: _day,
    people: 2,
  );
  final job = PlanningJob(
    draft: draft,
    trip: Trip(id: 1, destinations: draft.destinations, start: _day, end: _day, people: 2),
  )
    ..options = [_option()]
    ..done = true;
  return DetailScreen(job: job, optionIndex: 0, onChoose: () {});
}

/// Danh mục không bao giờ về.
class _PendingPhotos extends FakeDestinationPhotos {
  @override
  Future<Result<List<Destination>>> fetchAll() => Completer<Result<List<Destination>>>().future;
}

/// Màn nằm dưới đang nghe ảnh điểm đến, nút "Mở" đẩy [screen].
class _Watching extends ConsumerWidget {
  const _Watching(this.screen);

  final Widget screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(destinationPhotosProvider);
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)),
          child: const Text('Mở'),
        ),
      ),
    );
  }
}

/// Mở [screen] ở khung 360×640dp. Ảnh chưa được chờ tải.
Future<void> _open(
  WidgetTester tester,
  Widget screen,
  FakeDestinationPhotos photos, {
  AppState? state,
  double textScale = 1,
  double pixelRatio = 3,
}) async {
  tester.view.physicalSize = const Size(360, 640) * pixelRatio;
  tester.view.devicePixelRatio = pixelRatio;
  addTearDown(tester.view.reset);
  final app = state ?? AppState();
  addTearDown(app.dispose);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        itineraryRepositoryProvider.overrideWithValue(FakeServerItinerary(_itinerary())),
        destinationPhotosRepositoryProvider.overrideWithValue(photos),
      ],
      child: AppScope(
        state: app,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: screen,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Cuộn lịch tới đúng [offset] dp.
Future<void> _scrollTo(WidgetTester tester, double offset) async {
  final scrollable = find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first;
  final position = tester.state<ScrollableState>(scrollable).position;
  expect(position.maxScrollExtent, greaterThanOrEqualTo(offset), reason: 'lịch phải đủ dài để cuộn tới mức này');
  position.jumpTo(offset);
  await tester.pump();
  expect(position.pixels, offset);
}

/// Đếm số lượt tải ảnh: `NetworkImage` xin client đúng một lần mỗi lượt.
int Function() _countImageRequests() {
  final serve = debugNetworkImageHttpClientProvider!;
  var count = 0;
  debugNetworkImageHttpClientProvider = () {
    count++;
    return serve();
  };
  return () => count;
}

/// Ảnh đóng gói [key] đang vẽ.
Finder _bundled(String key) =>
    find.byWidgetPredicate((w) => w is Image && w.image == AssetImage('assets/photos/$key.jpg'));

/// Cả vùng chạm của nút có chú thích [tooltip].
Finder _button(String tooltip) => find.ancestor(of: find.byTooltip(tooltip), matching: find.byType(IconButton));

final _info = find.byType(PhotoInfoButton);
final _sheet = find.byType(BottomSheet);

Future<void> _closeSheet(WidgetTester tester) async {
  await tester.tap(find.descendant(of: _sheet, matching: find.byIcon(AppIcons.x)));
  await tester.pumpAndSettle();
  expect(_sheet, findsNothing);
}

void main() {
  group('TC-T181-4 · AC-T181-3 · ảnh bìa là ảnh máy chủ, có nút ⓘ', () {
    // Nơi có mã của chuyến mang tên khác, nơi trùng tên mang mã khác: thấy được đang tra theo mã hay theo tên.
    final catalog = [
      photoPlace('d-khac', 'Hội An', const ['Theo tên']),
      photoPlace('d-1', 'Phố cổ Hội An', const ['Theo mã']),
    ];
    for (final (name, screen, author) in [
      (
        'lịch đã lưu, cityNames có mã của điểm đến',
        () => _saved(cityNames: const {'d-0': 'Huế', 'd-1': 'Hội An'}),
        'Theo mã',
      ),
      ('lịch đã lưu, nơi mở chỉ biết tên: tra theo tên', () => _saved(cityNames: const {}), 'Theo tên'),
      ('phương án đang xem', _viewed, 'Theo mã'),
    ]) {
      testWithPhotos(name, (tester) async {
        await _open(tester, screen(), FakeDestinationPhotos(Ok(catalog)));
        await settlePhotos(tester);

        expect(drawnPhoto(author), findsOneWidget);
        expect(_bundled('hoianst'), findsNothing);

        await tester.tap(_info);
        await tester.pumpAndSettle();
        expect(find.descendant(of: _sheet, matching: find.text('Hội An')), findsOneWidget);
        expect(find.descendant(of: _sheet, matching: find.text(author)), findsOneWidget);
      });
    }
  });

  testWithPhotos('TC-T181-5 · mở không kèm tên điểm đến: ảnh mặc định, không nút ⓘ', (tester) async {
    await _open(tester, _saved(city: null, cityNames: const {}), _photos());
    await settlePhotos(tester);

    expect(find.text('Nơi 0'), findsOneWidget);
    expect(_bundled('palms'), findsOneWidget);
    expect(drawnPhoto(_author), findsNothing);
    expect(_info, findsNothing);
  });

  testWithPhotos('TC-T181-6 · AC-T181-4 · thu gọn thì chỗ cũ của ⓘ không mở tấm; cuộn về đầu thì lại bấm được', (
    tester,
  ) async {
    final tabs = <String>[];
    await _open(
      tester,
      Scaffold(
        body: DayPlanView(
          days: _planDays(),
          city: 'Hội An',
          title: 'Chuyến cuối năm',
          planName: '',
          start: _day,
          people: 2,
          saved: true,
          onTabs: tabs.add,
        ),
      ),
      _photos(),
    );
    await settlePhotos(tester);
    final spot = tester.getCenter(_info);

    await _scrollTo(tester, 200);
    expect(find.byKey(const ValueKey('rd63-bar-title')), findsOneWidget, reason: 'ảnh bìa đã thu gọn');
    await tester.tapAt(spot);
    await tester.pumpAndSettle();
    expect(_sheet, findsNothing);
    expect(tabs, ['notes'], reason: 'lúc thu gọn chỗ đó là tab Ghi chú, chạm phải tới tab');

    await _scrollTo(tester, 0);
    await tester.tapAt(spot);
    await tester.pumpAndSettle();
    expect(find.descendant(of: _sheet, matching: find.text(_author)), findsOneWidget);
  });

  testWithPhotos('TC-T181-7 · cuộn lên xuống năm lần: vẫn một lượt tải ảnh, không giải mã lại', (tester) async {
    final requests = _countImageRequests();
    // Ở mật độ này khung đầy đủ và khung đã cuộn rơi vào hai nấc giải mã khác nhau (TASK-180 §6.3), nên tính cỡ theo
    // lúc cuộn là lộ ngay thành lượt tải thứ hai.
    await _open(tester, _saved(), _photos(), pixelRatio: 3.4);
    await settlePhotos(tester);
    expect(requests(), 1);

    final drawn = <ImageProvider>{tester.widget<Image>(drawnPhoto(_author)).image};
    for (var i = 0; i < 5; i++) {
      for (final offset in [36.0, 100.0, 200.0, 72.0, 0.0]) {
        await _scrollTo(tester, offset);
        drawn.add(tester.widget<Image>(drawnPhoto(_author)).image);
      }
      await settlePhotos(tester);
    }

    expect(drawn, hasLength(1));
    // Khung đầy đủ 360 × 264dp (có thanh tab): 396dp × 3,4 = 1347px, lên nấc 1920. Thiếu thanh tab hay lấy khung đã thu
    // gọn thì chỉ 1280.
    expect((drawn.single as ResizeImage).width, 1920, reason: 'cỡ theo khung chưa cuộn (§6.2)');
    expect(requests(), 1);
  });

  group('TC-T181-8 · AC-T181-5 · RD-63 chưa có ảnh: ảnh đóng gói, không nút ⓘ, phần khác chạy như cũ', () {
    Future<void> expectBundled(WidgetTester tester, FakeDestinationPhotos photos) async {
      await _open(tester, _saved(), photos);
      await settleImages(tester);

      expect(_bundled('hoianst'), findsOneWidget);
      expect(_info, findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Nơi 0'), findsOneWidget);
      await tester.tap(find.text(L10n.tabsNotes));
      await tester.pumpAndSettle();
      expect(find.text(_vi.tripNotesEmpty), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    for (final (name, photos) in <(String, FakeDestinationPhotos Function())>[
      ('đang tải danh mục', _PendingPhotos.new),
      ('photos rỗng', () => FakeDestinationPhotos(Ok([photoPlace('d-1', 'Hội An', const [])]))),
      ('máy chủ 500', () => FakeDestinationPhotos(const Err(ServerFailure()))),
      ('mất mạng', () => FakeDestinationPhotos(const Err(OfflineFailure()))),
    ]) {
      testWithPhotos(name, (tester) => expectBundled(tester, photos()));
    }

    testWithPhotos('đang tải ảnh', (tester) => expectBundled(tester, _photos()), status: null);

    testWithPhotos('ảnh tải lỗi', (tester) => expectBundled(tester, _photos()), status: 400);
  });

  testWithPhotos('TC-T181-8 (b) · lượt đọc trước lỗi, có mạng rồi mở RD-63: gọi lại một lần, có ảnh', (tester) async {
    final photos = FakeDestinationPhotos(const Err(OfflineFailure()));
    await _open(tester, _Watching(_saved()), photos);
    expect(photos.calls, 1);
    photos.result = _photos().result;

    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
    await settlePhotos(tester);

    expect(photos.calls, 2);
    expect(drawnPhoto(_author), findsOneWidget);
    expect(_info, findsOneWidget);
  });

  testWithPhotos('TC-T181-9 · AC-T181-4 · RD-63 360dp, chữ 130%: ⓘ không chồng nút khác, từ 36dp nhường nút bản đồ', (
    tester,
  ) async {
    // Chuyến chỉ có trong máy, nơi không có mã: ảnh tra theo tên (§6.5). Nút bản đồ của chuyến này báo bằng snackbar.
    final state = AppState();
    final trip = state.addTrip(
      TripDraft(
        destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
        start: _day,
        end: _day,
        people: 2,
      ),
    );
    state.savePlan(trip, _option());
    await _open(tester, ItineraryScreen(trip: trip), _photos(), state: state, textScale: 1.3);
    await settlePhotos(tester);

    final spot = tester.getCenter(_info);
    final map = _button(_vi.itineraryMapRoute);
    final menu = _button(_vi.itineraryTripOptions);
    final cityName = find
        .descendant(of: find.byKey(const ValueKey('rd63-cover-info')), matching: find.byType(Column))
        .first;

    for (final offset in [0.0, 30.0]) {
      await _scrollTo(tester, offset);
      final info = tester.getRect(_info);
      expect(info.shortestSide, greaterThanOrEqualTo(48));
      for (final (name, other) in [('nút bản đồ', map), ('nút ba chấm', menu), ('tên điểm đến', cityName)]) {
        expect(info.overlaps(tester.getRect(other)), isFalse, reason: 'cuộn $offset, ⓘ chồng $name');
      }
      await tester.tap(_info);
      await tester.pumpAndSettle();
      expect(_sheet, findsOneWidget, reason: 'cuộn $offset, ⓘ còn nhận chạm');
      await _closeSheet(tester);
      expect(tester.takeException(), isNull);
    }

    final noMap = find.text(_vi.mapNoMapForTrip);
    Future<void> clearSnackBar() async {
      tester.state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger)).removeCurrentSnackBar();
      await tester.pumpAndSettle();
      expect(noMap, findsNothing);
    }

    for (final offset in [36.0, 40.0, 60.0, 72.0]) {
      await _scrollTo(tester, offset);
      await tester.tapAt(spot);
      await tester.pumpAndSettle();
      expect(_sheet, findsNothing, reason: 'cuộn $offset, chỗ cũ của ⓘ không nhận chạm');
      // Từ 72dp nút bản đồ đã lên tới chỗ cũ của ⓘ nên lần chạm trên có thể vừa mở snackbar.
      await clearSnackBar();

      await tester.tap(map);
      await tester.pumpAndSettle();
      expect(noMap, findsOneWidget, reason: 'cuộn $offset, nút bản đồ bấm được');
      await clearSnackBar();
      expect(tester.takeException(), isNull);
    }
  });
}
