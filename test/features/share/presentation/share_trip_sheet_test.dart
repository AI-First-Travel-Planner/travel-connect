// TASK-049 · TC-05 → TC-10, TC-12, TC-14, TC-16, TC-17 (hai vế khoá ở TC-09 theo TASK-050 AC-10): dòng menu ở RD-11, tấm Chia sẻ chuyến đi, tấm Người xem thấy gì, cờ mức.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/export/file_export_service.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/share/domain/trip_share.dart';
import 'package:travel_connect/features/share/presentation/share_trip_sheet.dart';
import 'package:travel_connect/features/share/state/trip_share_controller.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

class _MockRepo extends Mock implements TripShareRepository {}

class _FakeTextShare implements TextShareService {
  final sent = <({String text, String? subject})>[];

  @override
  Future<Result<void>> shareText(String text, {String? subject}) async {
    sent.add((text: text, subject: subject));
    return const Ok(null);
  }
}

class _FakeTrips implements TripManageRepository {
  _FakeTrips(this.rows);
  final List<TripSummary> rows;

  /// Số lần RD-11 đọc danh sách, để kiểm làm mới sau khi tấm báo chuyến không còn (TC-14).
  int reads = 0;

  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) async {
    reads++;
    return Ok(
      TripListResult(
        items: rows,
        pagination: (limit: limit, offset: 0, total: rows.length),
        counts: (ongoing: 0, upcoming: rows.length, past: 0),
      ),
    );
  }

  @override
  Future<Result<TripSummary>> fetchTrip(String tripId) async => const Err(ServerFailure());

  @override
  Future<Result<TripDeletionPreview>> fetchDeletionPreview(String tripId) async => const Err(ServerFailure());

  @override
  Future<Result<DeletedTrip>> deleteTrip(String tripId) async => const Err(ServerFailure());
}

const _t = '01900000-0000-7000-8000-0000000c0001';
const _url = 'https://x.test/s/abc';

TripSummary _trip({
  String id = _t,
  String title = 'Biển Đà Nẵng',
  ScheduleStatus? schedule = ScheduleStatus.saved,
  TripRole role = TripRole.owner,
}) => TripSummary(
  id: id,
  title: title,
  destinations: const [TripDestinationRef(destinationId: 'd1', name: 'Đà Nẵng', order: 1)],
  startDate: '2027-02-01',
  endDate: '2027-02-03',
  calendarDays: 3,
  phase: TripPhase.upcoming,
  scheduleStatus: schedule,
  myRole: role,
  membership: const TripMembership(status: MembershipStatus.active),
);

TripShare _share({ShareLevel level = ShareLevel.private, String? link, bool showDates = false, bool showCost = false}) =>
    TripShare(
      tripId: _t,
      level: level,
      linkUrl: link ?? (level == ShareLevel.private ? null : _url),
      showDates: showDates,
      showCost: showCost,
    );

void main() {
  late _MockRepo repo;
  late _FakeTextShare textShare;
  ShareSheetExit? exit;

  setUpAll(() => registerFallbackValue(ShareLevel.private));

  setUp(() {
    repo = _MockRepo();
    textShare = _FakeTextShare();
    exit = null;
  });

  List<Override> overrides({bool enabled = true}) => [
    tripShareRepositoryProvider.overrideWithValue(repo),
    shareLevelsEnabledProvider.overrideWithValue(enabled),
    textShareServiceProvider.overrideWithValue(textShare),
  ];

  Future<void> openSheet(
    WidgetTester tester, {
    TripSummary? trip,
    bool enabled = true,
    double textScale = 1,
    Size size = const Size(1200, 2600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      appRoot(
        overrides(enabled: enabled),
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => exit = await showShareTripSheet(context, trip ?? _trip()),
                child: const Text('mở'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('mở'));
    await tester.pump();
  }

  void fetchReturns(Result<TripShare> result) => when(() => repo.fetch(_t)).thenAnswer((_) async => result);

  void updateReturns(ShareLevel level, Result<TripShare> result, {bool showDates = false, bool showCost = false}) =>
      when(
        () => repo.update(_t, level: level, showDates: showDates, showCost: showCost),
      ).thenAnswer((_) async => result);

  bool enabledLevel(WidgetTester tester, ShareLevel level) =>
      tester.widget<InkWell>(find.byKey(ValueKey('share-level-${level.name}'))).onTap != null;

  group('ba mức xem là ba ô ngang', () {
    Finder box(ShareLevel level) => find.byKey(ValueKey('share-level-${level.name}'));

    void expectOneRow(WidgetTester tester) {
      final rects = [for (final level in ShareLevel.values) tester.getRect(box(level))]
        ..sort((a, b) => a.left.compareTo(b.left));
      expect(rects, hasLength(3));
      for (final rect in rects) {
        expect(rect.top, rects.first.top);
        expect(rect.height, rects.first.height);
        expect(rect.height, greaterThanOrEqualTo(92));
        expect(rect.width, moreOrLessEquals(rects.first.width, epsilon: 0.5));
      }
      expect(rects[1].left, greaterThan(rects[0].right));
      expect(rects[2].left, greaterThan(rects[1].right));
    }

    BoxDecoration decorationOf(WidgetTester tester, ShareLevel level) =>
        tester.widget<Ink>(find.ancestor(of: box(level), matching: find.byType(Ink)).first).decoration!
            as BoxDecoration;

    testWidgets('một hàng, bằng nhau, biểu tượng trên chữ, ô đang chọn có viền', (tester) async {
      fetchReturns(Ok(_share(level: ShareLevel.link)));
      await openSheet(tester);
      await tester.pumpAndSettle();

      expectOneRow(tester);
      expect(
        tester.getRect(find.descendant(of: box(ShareLevel.link), matching: find.byType(Icon))).bottom,
        lessThanOrEqualTo(tester.getRect(find.text('Chỉ link')).top),
      );
      for (final level in ShareLevel.values) {
        final selected = level == ShareLevel.link;
        final decoration = decorationOf(tester, level);
        expect((decoration.border! as Border).top.color == AppColors.primary, selected);
        expect(decoration.color, selected ? AppColors.primaryContainer : AppColors.surfaceVariant);
        // Android chỉ báo "nút chọn một" khi node có trạng thái checked, không đủ nếu chỉ có selected.
        expect(
          tester.getSemantics(find.byKey(ValueKey('share-level-${level.name}-semantics'))),
          isSemantics(hasCheckedState: true, isChecked: selected, isInMutuallyExclusiveGroup: true),
        );
      }
    });

    testWidgets('đang gửi: vòng chờ thay biểu tượng, ô không đổi cỡ', (tester) async {
      fetchReturns(Ok(_share()));
      final sending = Completer<Result<TripShare>>();
      when(
        () => repo.update(_t, level: ShareLevel.link, showDates: false, showCost: false),
      ).thenAnswer((_) => sending.future);
      await openSheet(tester);
      await tester.pumpAndSettle();
      final before = tester.getRect(box(ShareLevel.link)).size;

      await tester.tap(find.text('Chỉ link'));
      await tester.pump();

      expect(
        find.descendant(of: box(ShareLevel.link), matching: find.byType(CircularProgressIndicator)),
        findsOneWidget,
      );
      expect(find.descendant(of: box(ShareLevel.link), matching: find.byType(Icon)), findsNothing);
      expect(tester.getRect(box(ShareLevel.link)).size, before);
      sending.complete(Ok(_share(level: ShareLevel.link)));
      await tester.pumpAndSettle();
    });

    testWidgets('máy rộng 320dp, chữ 130%: đủ ba ô, không tràn', (tester) async {
      fetchReturns(Ok(_share()));
      await openSheet(tester, textScale: 1.3, size: const Size(960, 1920));
      await tester.pumpAndSettle();

      expectOneRow(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('TC-05 · dòng menu ở RD-11', () {
    testWidgets('chuyến của mình có "Chia sẻ chuyến đi", chuyến người khác làm chủ thì không', (tester) async {
      tester.view.physicalSize = const Size(2400, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      fetchReturns(Ok(_share()));
      final trips = _FakeTrips([
        _trip(),
        _trip(id: '01900000-0000-7000-8000-0000000c0002', title: 'Đà Lạt', role: TripRole.editor),
      ]);
      await tester.pumpWidget(
        appRoot(
          [...overrides(), tripManageRepositoryProvider.overrideWith((ref, _) => trips)],
          child: AppScope(
            state: AppState(),
            child: MaterialApp(theme: AppTheme.light(), home: const TripsScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.more_vert).at(1));
      await tester.pumpAndSettle();
      expect(find.text('Chia sẻ chuyến đi'), findsNothing);
      expect(find.text('Rời chuyến đi'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.more_vert).at(0));
      await tester.pumpAndSettle();
      expect(find.text('Quản lý chuyến đi'), findsOneWidget);
      expect(find.text('Xoá chuyến đi'), findsOneWidget);
      await tester.tap(find.text('Chia sẻ chuyến đi'));
      await tester.pumpAndSettle();

      expect(find.text('Ai xem được chuyến đi này?'), findsOneWidget);
      verify(() => repo.fetch(_t)).called(1);
    });
  });

  group('TC-06 · bốn trạng thái', () {
    testWidgets('đang tải: khối đang tải, chưa có nút mức', (tester) async {
      final pending = Completer<Result<TripShare>>();
      when(() => repo.fetch(_t)).thenAnswer((_) => pending.future);
      await openSheet(tester);

      expect(find.byType(StateView), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);
      expect(find.text('Riêng tư'), findsNothing);
      pending.complete(Ok(_share()));
      await tester.pumpAndSettle();
    });

    testWidgets('riêng tư: Riêng tư đang chọn, không link, không Người xem thấy gì', (tester) async {
      fetchReturns(Ok(_share()));
      await openSheet(tester);
      await tester.pumpAndSettle();

      expect(find.text('Riêng tư'), findsOneWidget);
      expect(find.text('Chỉ thành viên chuyến đi xem được.'), findsOneWidget);
      expect(
        tester.widget<Semantics>(find.byKey(const ValueKey('share-level-private-semantics'))).properties.selected,
        isTrue,
      );
      expect(find.text('Chép link'), findsNothing);
      expect(find.text('Gửi link'), findsNothing);
      expect(find.text('Người xem thấy gì'), findsNothing);
    });

    testWidgets('lỗi 5xx: Thử lại gọi GET lần hai', (tester) async {
      var fail = true;
      when(() => repo.fetch(_t)).thenAnswer((_) async => fail ? const Err(ServerFailure()) : Ok(_share()));
      await openSheet(tester);
      await tester.pumpAndSettle();

      expect(find.text('Đã có lỗi xảy ra. Vui lòng thử lại.'), findsOneWidget);
      fail = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      verify(() => repo.fetch(_t)).called(2);
      expect(find.text('Riêng tư'), findsOneWidget);
    });

    testWidgets('mất mạng: câu mất mạng và Thử lại', (tester) async {
      fetchReturns(const Err(OfflineFailure()));
      await openSheet(tester);
      await tester.pumpAndSettle();

      expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
    });
  });

  group('TC-07 · bật link, chép, gửi', () {
    testWidgets('Riêng tư → Chỉ link → Chép link → Gửi link', (tester) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied.add((call.arguments as Map)['text'] as String);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      fetchReturns(Ok(_share()));
      updateReturns(ShareLevel.link, Ok(_share(level: ShareLevel.link)));
      await openSheet(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Chỉ link'));
      await tester.pumpAndSettle();
      expect(find.text('Đã bật link'), findsOneWidget);
      expect(find.text('Hoàn tác'), findsOneWidget);
      verify(() => repo.update(_t, level: ShareLevel.link, showDates: false, showCost: false)).called(1);
      // Snackbar có Hoàn tác vẫn tự tắt (persist: false), không che mãi nút Chép link ở đáy tấm.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Đã bật link'), findsNothing);

      await tester.tap(find.text('Chép link'));
      await tester.pumpAndSettle();
      expect(copied, [_url]);
      expect(find.text('Đã chép link'), findsOneWidget);

      await tester.tap(find.text('Gửi link'));
      await tester.pumpAndSettle();
      expect(textShare.sent, [(text: _url, subject: 'Biển Đà Nẵng')]);
    });
  });

  group('TC-08 · chưa có lịch trình', () {
    const noSchedule = 'Chọn xong lịch trình rồi mới chia sẻ được.';

    testWidgets('scheduleStatus none: khoá sẵn Chỉ link, Công khai', (tester) async {
      fetchReturns(Ok(_share()));
      await openSheet(tester, trip: _trip(schedule: ScheduleStatus.none));
      await tester.pumpAndSettle();

      expect(find.text(noSchedule), findsOneWidget);
      expect(enabledLevel(tester, ShareLevel.link), isFalse);
      expect(enabledLevel(tester, ShareLevel.public), isFalse);
    });

    testWidgets('saved nhưng máy chủ trả 409: chuyển sang chưa chia sẻ được, giữ Riêng tư', (tester) async {
      fetchReturns(Ok(_share()));
      updateReturns(ShareLevel.link, const Err(ApiFailure(code: 'COMMUNITY_TRIP_NOT_SHAREABLE')));
      await openSheet(tester);
      await tester.pumpAndSettle();
      expect(find.text(noSchedule), findsNothing);

      await tester.tap(find.text('Chỉ link'));
      await tester.pumpAndSettle();

      expect(find.text(noSchedule), findsOneWidget);
      expect(enabledLevel(tester, ShareLevel.link), isFalse);
      expect(
        tester.widget<Semantics>(find.byKey(const ValueKey('share-level-private-semantics'))).properties.selected,
        isTrue,
      );
      expect(find.text('Chép link'), findsNothing);
    });

    for (final status in [ScheduleStatus.unknown, ScheduleStatus.planning, null]) {
      testWidgets('scheduleStatus $status: Chỉ link bấm được, chưa có câu RD-14g', (tester) async {
        fetchReturns(Ok(_share()));
        await openSheet(tester, trip: _trip(schedule: status));
        await tester.pumpAndSettle();

        expect(enabledLevel(tester, ShareLevel.link), isTrue);
        expect(find.text(noSchedule), findsNothing);
      });
    }
  });

  group('TC-09 · về Riêng tư, đổi link, khoá mức', () {
    const gone = 'Link cũ không mở được nữa';

    testWidgets('Chỉ link → Riêng tư: có Hoàn tác; ở Chỉ link nút Công khai mở màn Đăng', (tester) async {
      fetchReturns(Ok(_share(level: ShareLevel.link)));
      updateReturns(ShareLevel.private, Ok(_share()));
      await openSheet(tester);
      await tester.pumpAndSettle();
      expect(enabledLevel(tester, ShareLevel.public), isTrue);
      await tester.tap(find.text('Công khai'));
      await tester.pumpAndSettle();
      expect(find.text('Đăng lên Khám phá'), findsOneWidget);
      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Riêng tư'));
      await tester.pumpAndSettle();

      expect(find.text(gone), findsOneWidget);
      expect(find.text('Hoàn tác'), findsOneWidget);
    });

    testWidgets('bấm Hoàn tác: PUT lại mức và hai cờ trước khi đổi', (tester) async {
      fetchReturns(Ok(_share(level: ShareLevel.link, showDates: true)));
      updateReturns(ShareLevel.private, Ok(_share(showDates: true)), showDates: true);
      updateReturns(ShareLevel.link, Ok(_share(level: ShareLevel.link, showDates: true)), showDates: true);
      await openSheet(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Riêng tư'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hoàn tác'));
      await tester.pumpAndSettle();

      verifyInOrder([
        () => repo.update(_t, level: ShareLevel.private, showDates: true, showCost: false),
        () => repo.update(_t, level: ShareLevel.link, showDates: true, showCost: false),
      ]);
      expect(find.text(_url), findsOneWidget);
    });

    testWidgets('đổi link gặp 409 COMMUNITY_SHARE_PRIVATE mà đọc lại lỗi: khối lỗi có Thử lại', (tester) async {
      var reads = 0;
      when(() => repo.fetch(_t)).thenAnswer(
        (_) async => reads++ == 0 ? Ok(_share(level: ShareLevel.link)) : const Err(ServerFailure()),
      );
      when(() => repo.rotateLink(_t, idempotencyKey: any(named: 'idempotencyKey'))).thenAnswer(
        (_) async => const Err(ApiFailure(code: 'COMMUNITY_SHARE_PRIVATE', messageVi: 'Chuyến đang ở chế độ riêng tư.')),
      );
      await openSheet(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Đổi link khác'));
      await tester.pumpAndSettle();

      expect(find.text('Thử lại'), findsOneWidget);
      expect(find.text('Chỉ link'), findsNothing);
    });

    testWidgets('Công khai → Riêng tư: không có Hoàn tác; ở Công khai nút Chỉ link bấm được', (tester) async {
      fetchReturns(Ok(_share(level: ShareLevel.public)));
      updateReturns(ShareLevel.private, Ok(_share()));
      await openSheet(tester);
      await tester.pumpAndSettle();
      expect(enabledLevel(tester, ShareLevel.link), isTrue);

      await tester.tap(find.text('Riêng tư'));
      await tester.pumpAndSettle();

      expect(find.text(gone), findsOneWidget);
      expect(find.text('Hoàn tác'), findsNothing);
    });

    testWidgets('Đổi link khác: link mới, không có Hoàn tác', (tester) async {
      fetchReturns(Ok(_share(level: ShareLevel.link)));
      when(
        () => repo.rotateLink(_t, idempotencyKey: any(named: 'idempotencyKey')),
      ).thenAnswer((_) async => Ok(_share(level: ShareLevel.link, link: 'https://x.test/s/new')));
      await openSheet(tester);
      await tester.pumpAndSettle();
      expect(find.text(_url), findsOneWidget);

      await tester.tap(find.text('Đổi link khác'));
      await tester.pumpAndSettle();

      expect(find.text(gone), findsOneWidget);
      expect(find.text('Hoàn tác'), findsNothing);
      expect(find.text('https://x.test/s/new'), findsOneWidget);
    });

    testWidgets('404 TRIP_NOT_FOUND: đóng tấm, báo chuyến không còn', (tester) async {
      fetchReturns(const Err(ApiFailure(code: 'TRIP_NOT_FOUND')));
      await openSheet(tester);
      await tester.pumpAndSettle();

      expect(find.text('Ai xem được chuyến đi này?'), findsNothing);
      expect(exit, ShareSheetExit.tripGone);
    });
  });

  group('TC-10 · Người xem thấy gì', () {
    testWidgets('gạt Ngày đi mà mất mạng: công tắc về tắt, snackbar mất mạng', (tester) async {
      fetchReturns(Ok(_share(level: ShareLevel.link)));
      updateReturns(ShareLevel.link, const Err(OfflineFailure()), showDates: true);
      await openSheet(tester);
      await tester.pumpAndSettle();
      expect(find.text('Lịch trình'), findsOneWidget);

      await tester.tap(find.text('Người xem thấy gì'));
      await tester.pumpAndSettle();
      expect(find.text('Ghi chú, tên thành viên và từng khoản chi không bao giờ hiện.'), findsOneWidget);
      expect(find.text('Nên tắt tới khi bạn đi về'), findsOneWidget);

      await tester.tap(find.text('Ngày đi'));
      await tester.pumpAndSettle();

      expect(tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, 'Ngày đi')).value, isFalse);
      expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
      expect(find.text('Ghi chú, tên thành viên và từng khoản chi không bao giờ hiện.'), findsOneWidget);
    });
  });

  group('TC-10 · Người xem thấy gì khi đang ghi', () {
    testWidgets('đang đổi link: dòng Người xem thấy gì không mở được, xong thì mở lại', (tester) async {
      fetchReturns(Ok(_share(level: ShareLevel.link)));
      final rotation = Completer<Result<TripShare>>();
      when(
        () => repo.rotateLink(_t, idempotencyKey: any(named: 'idempotencyKey')),
      ).thenAnswer((_) => rotation.future);
      await openSheet(tester);
      await tester.pumpAndSettle();
      ListTile row() => tester.widget<ListTile>(find.widgetWithText(ListTile, 'Người xem thấy gì'));

      await tester.tap(find.text('Đổi link khác'));
      await tester.pump();
      expect(row().onTap, isNull);

      rotation.complete(Ok(_share(level: ShareLevel.link, link: 'https://x.test/s/b')));
      await tester.pumpAndSettle();
      expect(row().onTap, isNotNull);
    });
  });

  group('TC-10 · Người xem thấy gì, chuyến đã bị xoá', () {
    testWidgets('gạt Chi phí gặp 404 TRIP_NOT_FOUND: đóng cả hai tấm, báo chuyến không còn', (tester) async {
      var reads = 0;
      when(() => repo.fetch(_t)).thenAnswer(
        (_) async => reads++ == 0 ? Ok(_share(level: ShareLevel.link)) : const Err(ApiFailure(code: 'TRIP_NOT_FOUND')),
      );
      updateReturns(ShareLevel.link, const Err(ApiFailure(code: 'TRIP_NOT_FOUND')), showCost: true);
      await openSheet(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Người xem thấy gì'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Chi phí'));
      await tester.pumpAndSettle();

      expect(find.text('Ghi chú, tên thành viên và từng khoản chi không bao giờ hiện.'), findsNothing);
      expect(find.text('Ai xem được chuyến đi này?'), findsNothing);
      expect(exit, ShareSheetExit.tripGone);
    });
  });

  group('TC-12 · cờ SHARE_LEVELS_ENABLED tắt', () {
    testWidgets('mức private: chỉ có Riêng tư', (tester) async {
      fetchReturns(Ok(_share()));
      await openSheet(tester, enabled: false);
      await tester.pumpAndSettle();

      expect(find.text('Riêng tư'), findsOneWidget);
      expect(find.text('Chỉ link'), findsNothing);
      expect(find.text('Công khai'), findsNothing);
    });

    testWidgets('mức link: hiện, khoá, không có link; về Riêng tư không Hoàn tác, một PUT', (tester) async {
      fetchReturns(Ok(_share(level: ShareLevel.link)));
      updateReturns(ShareLevel.private, Ok(_share()));
      await openSheet(tester, enabled: false);
      await tester.pumpAndSettle();

      expect(find.text('Chỉ link'), findsOneWidget);
      expect(enabledLevel(tester, ShareLevel.link), isFalse);
      expect(
        tester.widget<Semantics>(find.byKey(const ValueKey('share-level-link-semantics'))).properties.hint,
        'Chưa mở ở bản này',
      );
      for (final hidden in [_url, 'Chép link', 'Gửi link', 'Đổi link khác', 'Người xem thấy gì']) {
        expect(find.text(hidden), findsNothing, reason: hidden);
      }

      await tester.tap(find.text('Riêng tư'));
      await tester.pumpAndSettle();

      expect(find.text('Link cũ không mở được nữa'), findsOneWidget);
      expect(find.text('Hoàn tác'), findsNothing);
      verify(() => repo.update(_t, level: ShareLevel.private, showDates: false, showCost: false)).called(1);
      verifyNever(
        () => repo.update(
          _t,
          level: ShareLevel.link,
          showDates: any(named: 'showDates'),
          showCost: any(named: 'showCost'),
        ),
      );
    });

    testWidgets('mức public: Công khai hiện và khoá, không có Chỉ link', (tester) async {
      fetchReturns(Ok(_share(level: ShareLevel.public)));
      await openSheet(tester, enabled: false);
      await tester.pumpAndSettle();

      expect(find.text('Công khai'), findsOneWidget);
      expect(enabledLevel(tester, ShareLevel.public), isFalse);
      expect(find.text('Chỉ link'), findsNothing);
    });
  });

  group('TC-14 · 404 TRIP_NOT_FOUND mở từ RD-11', () {
    Future<_FakeTrips> openFromTrips(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 2600);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final trips = _FakeTrips([_trip()]);
      await tester.pumpWidget(
        appRoot(
          [...overrides(), tripManageRepositoryProvider.overrideWith((ref, _) => trips)],
          child: AppScope(
            state: AppState(),
            child: MaterialApp(theme: AppTheme.light(), home: const TripsScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chia sẻ chuyến đi'));
      await tester.pumpAndSettle();
      return trips;
    }

    testWidgets('đọc nhận 404: đóng tấm, báo chuyến không còn, đọc lại danh sách một lần', (tester) async {
      fetchReturns(const Err(ApiFailure(code: 'TRIP_NOT_FOUND')));
      final trips = await openFromTrips(tester);

      expect(find.text('Ai xem được chuyến đi này?'), findsNothing);
      expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
      expect(trips.reads, 2);
    });

    testWidgets('mức link, chọn Riêng tư nhận 404: đóng tấm, báo, đọc lại danh sách một lần', (tester) async {
      fetchReturns(Ok(_share(level: ShareLevel.link)));
      updateReturns(ShareLevel.private, const Err(ApiFailure(code: 'TRIP_NOT_FOUND')));
      final trips = await openFromTrips(tester);
      expect(trips.reads, 1);

      await tester.tap(find.text('Riêng tư'));
      await tester.pumpAndSettle();

      expect(find.text('Ai xem được chuyến đi này?'), findsNothing);
      expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
      expect(trips.reads, 2);
    });
  });

  group('TC-16 · đổi link khi chuyến đã về riêng tư ở máy khác', () {
    testWidgets('409 COMMUNITY_SHARE_PRIVATE: báo, đọc lại, tấm hiện Riêng tư không link', (tester) async {
      var reads = 0;
      when(
        () => repo.fetch(_t),
      ).thenAnswer((_) async => reads++ == 0 ? Ok(_share(level: ShareLevel.link)) : Ok(_share()));
      when(() => repo.rotateLink(_t, idempotencyKey: any(named: 'idempotencyKey'))).thenAnswer(
        (_) async => const Err(ApiFailure(code: 'COMMUNITY_SHARE_PRIVATE', messageVi: 'Chuyến đang ở chế độ riêng tư.')),
      );
      await openSheet(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Đổi link khác'));
      await tester.pumpAndSettle();

      expect(find.text('Chuyến đang ở chế độ riêng tư.'), findsOneWidget);
      verify(() => repo.fetch(_t)).called(2);
      expect(
        tester.widget<Semantics>(find.byKey(const ValueKey('share-level-private-semantics'))).properties.selected,
        isTrue,
      );
      expect(find.text(_url), findsNothing);
      expect(find.text('Đổi link khác'), findsNothing);
    });
  });

  group('TC-17 · đang chia sẻ mà chuyến không còn lịch trình', () {
    void expectLockedLink(WidgetTester tester) {
      final semantics = tester.widget<Semantics>(find.byKey(const ValueKey('share-level-link-semantics'))).properties;
      expect(semantics.selected, isTrue);
      expect(semantics.hint, 'Chọn xong lịch trình rồi mới chia sẻ được.');
      expect(enabledLevel(tester, ShareLevel.link), isFalse);
      expect(enabledLevel(tester, ShareLevel.private), isTrue);
      expect(find.text('Chọn xong lịch trình rồi mới chia sẻ được.'), findsOneWidget);
      for (final gone in ['Chép link', 'Gửi link', 'Đổi link khác', 'Người xem thấy gì', _url]) {
        expect(find.text(gone), findsNothing, reason: gone);
      }
    }

    testWidgets('mức link, scheduleStatus none: Chỉ link đang chọn và khoá, không công cụ link', (tester) async {
      fetchReturns(Ok(_share(level: ShareLevel.link)));
      await openSheet(tester, trip: _trip(schedule: ScheduleStatus.none));
      await tester.pumpAndSettle();

      expectLockedLink(tester);
    });

    testWidgets('mức link, gạt Ngày đi nhận 409 NOT_SHAREABLE: đóng tấm Người xem, khoá như trên', (tester) async {
      fetchReturns(Ok(_share(level: ShareLevel.link)));
      updateReturns(
        ShareLevel.link,
        const Err(ApiFailure(code: 'COMMUNITY_TRIP_NOT_SHAREABLE')),
        showDates: true,
      );
      await openSheet(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Người xem thấy gì'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ngày đi'));
      await tester.pumpAndSettle();

      expect(find.text('Ghi chú, tên thành viên và từng khoản chi không bao giờ hiện.'), findsNothing);
      expectLockedLink(tester);
    });

    testWidgets('từ ca không lịch trình chọn Riêng tư: báo link cũ, không có Hoàn tác', (tester) async {
      fetchReturns(Ok(_share(level: ShareLevel.link)));
      updateReturns(ShareLevel.private, Ok(_share()));
      await openSheet(tester, trip: _trip(schedule: ScheduleStatus.none));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Riêng tư'));
      await tester.pumpAndSettle();

      expect(find.text('Link cũ không mở được nữa'), findsOneWidget);
      expect(find.text('Hoàn tác'), findsNothing);
    });
  });
}
