// TASK-181 · TC-T181-2, 3, 8, 9: ảnh điểm đến từ máy chủ trên ba thẻ phương án (RD-62).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/presentation/destination_photo_loader.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_photos_provider.dart';
import 'package:travel_connect/core/shared/photos/photo_info_sheet.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/features/itinerary/presentation/detail_screen.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_options_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_options_controller.dart';

import '../../core/shared/destinations/destination_photo_loader_test.dart'
    show destinationPhoto, settleImages, testWithPhotos;
import '../../support/destination_photos.dart';

PlanOption _option(String name, int rank) => PlanOption(
  name: name,
  summary: '',
  estimatedCost: 1175000,
  who: 'cho 2 người',
  days: [
    PlanDay(
      date: DateTime(2026, 12, 1),
      stops: [Stop(id: rank, name: 'Phố cổ', time: 510, length: 60, kind: StopKind.spot, address: '')],
    ),
  ],
  overBudget: false,
  missing: const [],
  rank: rank,
);

class _Options implements PlanOptionsRepository {
  _Options(this.options);

  final List<PlanOption> options;

  @override
  Future<Result<List<PlanOption>>> list(String jobId) async => Ok(options);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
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

String _shortName(int rank) => 'Phương án $rank';

/// Mở RD-62 của chuyến Hội An, ba phương án, khung 360dp đủ cao để cả ba thẻ cùng hiện. Ảnh chưa được chờ tải.
Future<void> _open(
  WidgetTester tester,
  FakeDestinationPhotos photos, {
  String Function(int rank) name = _shortName,
  double textScale = 1,
  Widget Function(Widget screen)? behind,
}) async {
  tester.view.physicalSize = const Size(360, 1200) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState();
  addTearDown(state.dispose);
  final draft = TripDraft(
    destinations: const [Destination(id: 'd-ha', name: 'Hội An', province: '')],
    start: DateTime(2026, 12, 1),
    end: DateTime(2026, 12, 2),
  );
  final job = PlanningJob(draft: draft, trip: state.previewTrip(draft), serverTripId: 'trip-1', jobId: 'job-1')
    ..done = true;
  final screen = OptionsScreen(job: job);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        planOptionsRepositoryProvider.overrideWithValue(
          _Options([for (var rank = 1; rank <= 3; rank++) _option(name(rank), rank)]),
        ),
        destinationPhotosRepositoryProvider.overrideWithValue(photos),
      ],
      child: AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: behind == null ? screen : behind(screen),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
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

/// Ảnh đóng gói của Hội An đang vẽ.
final _bundled = find.byWidgetPredicate((w) => w is Image && w.image == const AssetImage('assets/photos/hoianst.jpg'));

/// Cả vùng chạm của nút cờ.
final _flag = find.ancestor(of: find.byTooltip(L10n.optionsFlagTooltip), matching: find.byType(IconButton));

/// Thẻ đang mở: chỉ thẻ đó có nút cờ trên ảnh.
int _openCard(WidgetTester tester) {
  final flag = tester.getCenter(_flag);
  return [
    for (var i = 0; i < 3; i++) tester.getRect(find.byType(PlaceImage).at(i)),
  ].indexWhere((card) => card.contains(flag));
}

void main() {
  testWithPhotos('TC-T181-2 · AC-T181-1 · ba thẻ hiện photos[0], ba góc cắt, ba nút ⓘ; cả danh sách tải ảnh một lần', (
    tester,
  ) async {
    final requests = _countImageRequests();
    // Ảnh rất ngang (1920 × 900): khung thẻ mở 328 × 208dp lên nấc giải mã 1920, khung thẻ thu 104dp chỉ tới 1280
    // (TASK-180 §6.3), nên lấy cỡ theo từng thẻ hay theo hiệu ứng mở là lộ ngay.
    final hoiAn = Destination(
      id: 'd-ha',
      name: 'Hội An',
      province: '',
      photos: [destinationPhoto('HA0', height: 900), destinationPhoto('HA1')],
    );
    await _open(tester, FakeDestinationPhotos(Ok([hoiAn])));
    await settlePhotos(tester);

    expect(find.byType(DestinationPhotoLoader), findsOneWidget, reason: 'cả danh sách một bộ tải');
    final drawn = tester.widgetList<Image>(drawnPhoto('HA0')).toList();
    expect(drawn, hasLength(3));
    expect(_bundled, findsNothing);
    expect(drawn.map((image) => image.alignment).toSet(), hasLength(3), reason: 'mỗi thẻ một góc cắt');
    expect(drawn.map((image) => (image.image as ResizeImage).width).toSet(), {1920}, reason: 'cỡ theo thẻ mở');
    expect(find.byType(PhotoInfoButton), findsNWidgets(3));
    expect(requests(), 1);

    // Đổi thẻ mở không giải mã lại (FR-T181-2).
    await tester.tap(find.text('Phương án 2'));
    await settlePhotos(tester);
    expect(_openCard(tester), 1);
    expect(drawnPhoto('HA0'), findsNWidgets(3));
    expect(requests(), 1);
  });

  testWithPhotos('TC-T181-3 · AC-T181-2 · ⓘ ở thẻ thu mở tấm, thẻ đầu vẫn mở; nút cờ vẫn mở tấm báo', (tester) async {
    await _open(tester, FakeDestinationPhotos(Ok(photoCatalog)));
    await settlePhotos(tester);
    expect(_openCard(tester), 0);

    await tester.tap(find.byType(PhotoInfoButton).at(1));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    expect(find.descendant(of: sheet, matching: find.text('Thông tin ảnh')), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text('HA0')), findsOneWidget);

    await tester.tap(find.descendant(of: sheet, matching: find.byIcon(AppIcons.x)));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(find.byType(DetailScreen), findsNothing);
    expect(_openCard(tester), 0);

    await tester.tap(_flag);
    await tester.pumpAndSettle();
    expect(find.descendant(of: sheet, matching: find.text('Phương án này chưa ổn?')), findsOneWidget);
  });

  group('TC-T181-8 · AC-T181-5 · RD-62 chưa có ảnh: ảnh đóng gói, không nút ⓘ, phần khác chạy như cũ', () {
    Future<void> expectBundled(WidgetTester tester, FakeDestinationPhotos photos) async {
      await _open(tester, photos);
      await settleImages(tester);

      expect(_bundled, findsNWidgets(3));
      expect(find.byType(PhotoInfoButton), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      await tester.tap(find.text('Phương án 2'));
      await tester.pumpAndSettle();
      expect(_openCard(tester), 1);
      expect(tester.takeException(), isNull);
    }

    for (final (name, photos) in <(String, FakeDestinationPhotos Function())>[
      ('đang tải danh mục', _PendingPhotos.new),
      ('photos rỗng', () => FakeDestinationPhotos(Ok([photoPlace('d-ha', 'Hội An', const [])]))),
      ('máy chủ 500', () => FakeDestinationPhotos(const Err(ServerFailure()))),
      ('mất mạng', () => FakeDestinationPhotos(const Err(OfflineFailure()))),
    ]) {
      testWithPhotos(name, (tester) => expectBundled(tester, photos()));
    }

    testWithPhotos(
      'đang tải ảnh',
      (tester) => expectBundled(tester, FakeDestinationPhotos(Ok(photoCatalog))),
      status: null,
    );

    testWithPhotos(
      'ảnh tải lỗi',
      (tester) => expectBundled(tester, FakeDestinationPhotos(Ok(photoCatalog))),
      status: 400,
    );
  });

  testWithPhotos('TC-T181-8 (b) · lượt đọc trước lỗi, có mạng rồi mở RD-62: gọi lại một lần, có ảnh', (tester) async {
    final photos = FakeDestinationPhotos(const Err(OfflineFailure()));
    await _open(tester, photos, behind: _Watching.new);
    expect(photos.calls, 1);
    photos.result = Ok(photoCatalog);

    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
    await settlePhotos(tester);

    expect(photos.calls, 2);
    expect(drawnPhoto('HA0'), findsNWidgets(3));
    expect(find.byType(PhotoInfoButton), findsNWidgets(3));
  });

  testWithPhotos('TC-T181-9 · RD-62 360dp, chữ 130%, tên dài: không tràn, ⓘ đủ 48dp, không chồng nút cờ và tên', (
    tester,
  ) async {
    String name(int rank) => 'Phương án $rank đi thong thả, nghỉ trưa dài, tối về sớm, nhiều chỗ ăn ngon gần biển';
    await _open(tester, FakeDestinationPhotos(Ok(photoCatalog)), name: name, textScale: 1.3);
    await settlePhotos(tester);

    for (final open in [0, 1]) {
      if (open > 0) {
        await tester.tap(find.text(name(open + 1)));
        await tester.pumpAndSettle();
      }
      expect(_openCard(tester), open);

      for (var i = 0; i < 3; i++) {
        final card = tester.getRect(find.byType(PlaceImage).at(i));
        final info = tester.getRect(find.byType(PhotoInfoButton).at(i));
        expect(info.shortestSide, greaterThanOrEqualTo(48));
        expect(info.top - card.top, moreOrLessEquals(AppSpace.s2));
        if (i == open) {
          final flag = tester.getRect(_flag);
          expect(info.overlaps(flag), isFalse);
          expect(info.right, moreOrLessEquals(flag.left), reason: 'ⓘ ngay bên trái nút cờ');
        } else {
          expect(card.right - info.right, moreOrLessEquals(AppSpace.s2));
          expect(info.bottom, lessThanOrEqualTo(card.bottom));
        }
        expect(info.overlaps(tester.getRect(find.text(name(i + 1)))), isFalse, reason: 'thẻ $i, thẻ mở $open');
      }
      expect(tester.takeException(), isNull);
    }
  });
}
