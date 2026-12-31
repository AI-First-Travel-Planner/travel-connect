// TASK-179 · TC-T179-7 → 10, 9b, 13: mở "Ai xem được", "Sửa bài đăng" từ bài của mình ở Khám phá, chỉ có mã bài.
// TASK-236 · TC-T236-7 → 10: mở lịch trình của bài mình ở RD-10, nhớ chuyến đã tra khi bài về Riêng tư.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app.dart' show AppTripSource;
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/community/state/shared_post_revision.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/share/domain/my_trip_shares.dart';
import 'package:travel_connect/features/share/domain/trip_share.dart';
import 'package:travel_connect/features/share/presentation/my_post_actions.dart';
import 'package:travel_connect/features/share/presentation/publish_post_screen.dart';
import 'package:travel_connect/features/share/presentation/share_trip_sheet.dart';
import 'package:travel_connect/features/share/state/my_trip_shares_provider.dart';
import 'package:travel_connect/features/share/state/trip_share_controller.dart';

import '../../../support/fake_community_navigator.dart';

const _offline = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';
const _error = 'Đã có lỗi xảy ra. Vui lòng thử lại.';
const _gone = 'Không tìm thấy chuyến đi.';
const _question = 'Ai xem được chuyến đi này?';
const _notFound = ApiFailure(code: 'TRIP_NOT_FOUND', messageVi: _gone);
const _notShareable = ApiFailure(code: 'COMMUNITY_TRIP_NOT_SHAREABLE');

class _Shares implements MyTripSharesRepository {
  final tripIds = <String, String>{'s1': 't1'};
  Failure? failure;
  Completer<void>? gate;
  final asked = <String>[];

  @override
  Future<Result<Map<String, ShareLevel?>>> fetchLevels() async => const Ok({});

  @override
  Future<Result<String?>> findTripId(String sharedTripId) async {
    asked.add(sharedTripId);
    await gate?.future;
    if (failure case final f?) return Err(f);
    return Ok(tripIds[sharedTripId]);
  }
}

class _Trips extends Fake implements TripManageRepository {
  Failure? failure;
  final asked = <String>[];

  @override
  Future<Result<TripSummary>> fetchTrip(String tripId) async {
    asked.add(tripId);
    if (failure case final f?) return Err(f);
    return Ok(TripSummary(
      id: tripId,
      title: 'Biển Đà Nẵng',
      startDate: '2027-02-01',
      endDate: '2027-02-03',
      calendarDays: 3,
      scheduleStatus: ScheduleStatus.saved,
      myRole: TripRole.owner,
      membership: const TripMembership(status: MembershipStatus.active),
    ));
  }
}

typedef _Put = ({ShareLevel level, bool showDates, bool showCost, String caption});

/// Máy chủ giả giữ trạng thái chia sẻ của một chuyến.
class _Server implements TripShareRepository {
  TripShare share = _share(ShareLevel.public, showCost: true, caption: 'Đi biển');
  Failure? putFailure;
  Failure? getFailure;
  Completer<void>? hold;
  Completer<void>? getGate;
  final reads = <String>[];
  final puts = <_Put>[];

  @override
  Future<Result<TripShare>> fetch(String tripId) async {
    reads.add(tripId);
    await getGate?.future;
    if (getFailure case final f?) return Err(f);
    return Ok(share);
  }

  @override
  Future<Result<TripShare>> update(
    String tripId, {
    required ShareLevel level,
    required bool showDates,
    required bool showCost,
    CaptionEdit caption = const CaptionKeep(),
  }) async {
    final text = switch (caption) {
      CaptionKeep() => share.caption,
      CaptionClear() => null,
      CaptionSet(:final text) => text,
    };
    puts.add((level: level, showDates: showDates, showCost: showCost, caption: text ?? 'null'));
    await hold?.future;
    if (putFailure case final f?) return Err(f);
    return Ok(share = _share(level, showDates: showDates, showCost: showCost, caption: text));
  }

  @override
  Future<Result<TripShare>> rotateLink(String tripId, {required String idempotencyKey}) async {
    await hold?.future;
    if (putFailure case final f?) return Err(f);
    return Ok(share);
  }
}

TripShare _share(
  ShareLevel level, {
  bool levelKnown = true,
  bool showDates = false,
  bool showCost = false,
  String? caption,
}) => TripShare(
  tripId: 't1',
  sharedTripId: 's1',
  level: level,
  levelKnown: levelKnown,
  linkUrl: 'https://x.test/s/abc',
  showDates: showDates,
  showCost: showCost,
  caption: caption,
);

void main() {
  late _Shares shares;
  late _Trips trips;
  late _Server server;

  setUp(() {
    shares = _Shares();
    trips = _Trips();
    server = _Server();
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState();
    addTearDown(state.dispose);
    final source = AppTripSource.of(state);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        myTripSharesRepositoryProvider.overrideWith((ref) {
          ref.watch(communitySessionProvider);
          return shares;
        }),
        tripManageRepositoryProvider.overrideWith((ref, _) => trips),
        tripShareRepositoryProvider.overrideWithValue(server),
        shareLevelsEnabledProvider.overrideWithValue(true),
        communityNavigatorProvider.overrideWithValue(FakeCommunityNavigator()),
      ],
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                const Text('bảng tin'),
                TextButton(
                  onPressed: () => showMyPostAudience(context, source: source, sharedTripId: 's1'),
                  child: const Text('xem'),
                ),
                TextButton(
                  onPressed: () => openMyPostEditor(context, source: source, sharedTripId: 's1'),
                  child: const Text('sửa'),
                ),
                TextButton(
                  onPressed: () => openMyPostTrip(
                    context,
                    source: source,
                    sharedTripId: 's1',
                    screenOf: (trip) => Scaffold(body: Text('màn của ${trip.id}')),
                  ),
                  child: const Text('lịch'),
                ),
              ],
            ),
          ),
        ),
      ),
    ));
  }

  /// Đủ nhịp cho màn trượt xong; không `pumpAndSettle` vì khung xương lúc đang tải chạy mãi.
  Future<void> beat(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await beat(tester);
  }

  Future<void> open(WidgetTester tester, String button) async {
    await pump(tester);
    await tapText(tester, button);
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.text('bảng tin', skipOffstage: false)), listen: false);
  int revision(WidgetTester tester) => container(tester).read(sharedPostRevisionProvider);

  /// Trạng thái chia sẻ của chuyến còn được giữ không: đã bỏ thì đọc lại phải gọi máy chủ.
  bool held(WidgetTester tester) {
    final reads = server.reads.length;
    container(tester).read(tripShareControllerProvider('t1'));
    return server.reads.length == reads;
  }

  /// Như app khi hết phiên: gỡ mọi khung rồi đổi phiên.
  void endSession(WidgetTester tester) {
    tester.state<NavigatorState>(find.byType(Navigator).first).popUntil((route) => route.isFirst);
    tester.state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger).first).clearSnackBars();
    container(tester).invalidate(communitySessionProvider);
  }

  group('TC-T179-7 · Ai xem được', () {
    testWidgets('đang chờ thì đang tải và đóng được; xong thì hiện tấm của đúng chuyến', (tester) async {
      final gate = shares.gate = Completer<void>();
      await open(tester, 'xem');

      expect(find.text('Chia sẻ chuyến đi'), findsOneWidget);
      expect(find.byType(StateView), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);
      expect(find.byTooltip('Đóng'), findsOneWidget);
      expect(find.byType(ShareTripSheet), findsNothing);

      gate.complete();
      await beat(tester);
      expect(find.text(_question), findsOneWidget);
      expect(shares.asked, ['s1']);
      expect(trips.asked, ['t1']);
      expect(server.reads, ['t1']);
      expect(tester.widget<ShareTripSheet>(find.byType(ShareTripSheet)).trip.id, 't1');
    });

    testWidgets('500 rồi Thử lại thì hiện tấm', (tester) async {
      shares.failure = const ServerFailure();
      await open(tester, 'xem');
      expect(find.text(_error), findsOneWidget);
      expect(find.text(_gone), findsNothing);

      shares.failure = null;
      await tapText(tester, 'Thử lại');
      expect(find.byType(ShareTripSheet), findsOneWidget);
    });

    testWidgets('mất mạng: câu mất mạng kèm Thử lại, bộ đếm không tăng', (tester) async {
      trips.failure = const OfflineFailure();
      await open(tester, 'xem');

      expect(find.text(_offline), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(revision(tester), 0);
    });

    testWidgets('đóng rồi mở lại thì tra lại từ đầu', (tester) async {
      await open(tester, 'xem');
      await tester.tap(find.byTooltip('Đóng'));
      await beat(tester);
      await tapText(tester, 'xem');

      expect(shares.asked, ['s1', 's1']);
      expect(find.byType(ShareTripSheet), findsOneWidget);
    });

    testWidgets('đóng khung lúc đang tra: kết quả về sau không đóng nhầm, không báo', (tester) async {
      final gate = shares.gate = Completer<void>();
      shares.tripIds.clear();
      await open(tester, 'xem');
      await tester.tap(find.byTooltip('Đóng'));
      await tester.pump();
      gate.complete();
      await beat(tester);

      expect(find.text('bảng tin'), findsOneWidget);
      expect(find.text(_gone), findsNothing);
    });
  });

  group('TC-T179-8 · Sửa bài đăng', () {
    testWidgets('điền sẵn, Lưu về chỗ mở, Hoàn tác gửi lại như cũ', (tester) async {
      await open(tester, 'sửa');
      expect(find.byType(PublishPostScreen), findsOneWidget);
      expect(find.text('Sửa bài đăng'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Đi biển');
      expect(tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, 'Chi phí')).value, isTrue);

      await tester.enterText(find.byType(TextField), 'Đi núi');
      await tapText(tester, 'Lưu');
      expect(find.byType(PublishPostScreen), findsNothing);
      expect(find.text('bảng tin'), findsOneWidget);
      expect(find.text('Đã lưu bài đăng'), findsOneWidget);
      expect(revision(tester), 1);

      await tapText(tester, 'Hoàn tác');
      expect(server.puts, [
        (level: ShareLevel.public, showDates: false, showCost: true, caption: 'Đi núi'),
        (level: ShareLevel.public, showDates: false, showCost: true, caption: 'Đi biển'),
      ]);
      expect(revision(tester), 2);
    });

    testWidgets('đang tra: khung màn có nút đóng; 500 rồi Thử lại', (tester) async {
      final gate = shares.gate = Completer<void>();
      shares.failure = const ServerFailure();
      await open(tester, 'sửa');
      expect(find.text('Sửa bài đăng'), findsOneWidget);
      expect(find.byTooltip('Đóng'), findsOneWidget);

      gate.complete();
      await beat(tester);
      expect(find.text(_error), findsOneWidget);
      shares.failure = null;
      await tapText(tester, 'Thử lại');
      expect(find.byType(PublishPostScreen), findsOneWidget);
    });

    testWidgets('đọc mức xem mất mạng rồi Thử lại', (tester) async {
      server.getFailure = const OfflineFailure();
      await open(tester, 'sửa');
      expect(find.text(_offline), findsOneWidget);

      server.getFailure = null;
      await tapText(tester, 'Thử lại');
      expect(find.byType(PublishPostScreen), findsOneWidget);
    });

    testWidgets('snackbar đóng rồi thì thôi giữ trạng thái chia sẻ của chuyến', (tester) async {
      await open(tester, 'sửa');
      await tapText(tester, 'Lưu');
      expect(held(tester), isTrue);

      await tester.pump(const Duration(seconds: 5));
      await beat(tester);
      expect(find.text('Đã lưu bài đăng'), findsNothing);
      expect(held(tester), isFalse);
    });

    testWidgets('đóng màn mà không lưu: không báo, không giữ trạng thái', (tester) async {
      await open(tester, 'sửa');
      await tester.tap(find.byTooltip('Đóng'));
      await beat(tester);

      expect(find.byType(SnackBar), findsNothing);
      expect(server.puts, isEmpty);
      expect(held(tester), isFalse);
    });
  });

  group('TC-T179-9 · đóng màn sửa khi PUT còn chờ', () {
    Future<void> closeWhileSaving(WidgetTester tester) async {
      await open(tester, 'sửa');
      final hold = server.hold = Completer<void>();
      await tester.tap(find.text('Lưu'));
      await tester.pump();
      await tester.tap(find.byTooltip('Đóng'));
      await beat(tester);
      expect(find.byType(PublishPostScreen), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      hold.complete();
      await beat(tester);
    }

    testWidgets('xong: báo đã lưu kèm Hoàn tác, bộ đếm tăng một', (tester) async {
      await closeWhileSaving(tester);

      expect(find.text('Đã lưu bài đăng'), findsOneWidget);
      expect(find.text('Hoàn tác'), findsOneWidget);
      expect(revision(tester), 1);
    });

    testWidgets('lỗi: báo câu lỗi, bộ đếm không tăng', (tester) async {
      server.putFailure = const ServerFailure();
      await closeWhileSaving(tester);

      expect(find.text(_error), findsOneWidget);
      expect(revision(tester), 0);
    });
  });

  group('TC-T179-9b', () {
    testWidgets('Lưu nhận 409: đóng màn, báo trên bảng tin', (tester) async {
      server.putFailure = _notShareable;
      await open(tester, 'sửa');
      await tapText(tester, 'Lưu');

      expect(find.byType(PublishPostScreen), findsNothing);
      expect(find.text('Chọn xong lịch trình rồi mới chia sẻ được.'), findsOneWidget);
      expect(revision(tester), 0);
    });

    testWidgets('mức đã về Chỉ link: màn Đăng lên Khám phá, báo Đã đăng', (tester) async {
      server.share = _share(ShareLevel.link);
      await open(tester, 'sửa');
      expect(find.text('Đăng lên Khám phá'), findsOneWidget);
      expect(find.text('Sửa bài đăng'), findsNothing);

      await tapText(tester, 'Đăng');
      expect(find.text('Đã đăng lên Khám phá'), findsOneWidget);
      expect(revision(tester), 1);
    });

    testWidgets('mức app chưa biết: câu lỗi, không có ô lời kể; Thử lại đọc lại', (tester) async {
      server.share = _share(ShareLevel.private, levelKnown: false);
      await open(tester, 'sửa');
      expect(find.text(_error), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(server.puts, isEmpty);

      server.share = _share(ShareLevel.public);
      await tapText(tester, 'Thử lại');
      expect(find.byType(PublishPostScreen), findsOneWidget);
    });

    testWidgets('Hoàn tác mất mạng: câu mất mạng trên bảng tin', (tester) async {
      await open(tester, 'sửa');
      await tapText(tester, 'Lưu');
      server.putFailure = const OfflineFailure();
      await tapText(tester, 'Hoàn tác');

      expect(find.text('bảng tin'), findsOneWidget);
      expect(find.text(_offline), findsOneWidget);
      expect(revision(tester), 1);
    });
  });

  group('TC-T179-10 · không còn chuyến', () {
    for (final button in ['xem', 'sửa']) {
      testWidgets('"$button": bài không có trong me/shares', (tester) async {
        shares.tripIds.clear();
        await open(tester, button);

        expect(find.byTooltip('Đóng'), findsNothing);
        expect(find.text('bảng tin'), findsOneWidget);
        expect(find.text(_gone), findsOneWidget);
        expect(trips.asked, isEmpty);
        expect(revision(tester), 1);
      });

      testWidgets('"$button": đọc chuyến nhận 404', (tester) async {
        trips.failure = _notFound;
        await open(tester, button);

        expect(find.byTooltip('Đóng'), findsNothing);
        expect(find.text(_gone), findsOneWidget);
        expect(revision(tester), 1);
      });

      testWidgets('"$button": đọc mức xem nhận 404', (tester) async {
        server.getFailure = _notFound;
        await open(tester, button);

        expect(find.byTooltip('Đóng'), findsNothing);
        expect(find.text(_gone), findsOneWidget);
        expect(revision(tester), 1);
      });
    }

    // §6 luật 7: tấm đã đóng thì bảng tin vẫn phải đọc lại, và không được đóng nhầm màn dưới.
    for (final sliding in [false, true]) {
      for (final action in ['Chỉ link', 'Đổi link khác']) {
        testWidgets('đóng tấm khi "$action" còn chờ, 404 về ${sliding ? 'lúc tấm còn trượt ra' : 'sau khi tấm đã đóng'}',
            (tester) async {
          server.putFailure = _notFound;
          await open(tester, 'xem');
          final hold = server.hold = Completer<void>();
          await tester.tap(find.text(action));
          await tester.pump();
          await tester.tap(find.byTooltip('Đóng'));
          if (sliding) {
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 50));
          } else {
            await beat(tester);
          }
          expect(revision(tester), 0);
          hold.complete();
          await beat(tester);

          expect(find.byType(ShareTripSheet), findsNothing);
          expect(find.text('bảng tin'), findsOneWidget);
          expect(revision(tester), 1);
        });
      }
    }

    testWidgets('đóng tấm khi đang đọc mức xem, 404 về lúc tấm còn trượt ra: không đóng nhầm màn dưới', (tester) async {
      server.getFailure = _notFound;
      final gate = server.getGate = Completer<void>();
      await open(tester, 'xem');
      await tester.tap(find.byTooltip('Đóng'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      gate.complete();
      await beat(tester);

      expect(find.text('bảng tin'), findsOneWidget);
    });

    testWidgets('Lưu nhận 404', (tester) async {
      server.putFailure = _notFound;
      await open(tester, 'sửa');
      await tapText(tester, 'Lưu');

      expect(find.byType(PublishPostScreen), findsNothing);
      expect(find.text(_gone), findsOneWidget);
      expect(revision(tester), 1);
    });

    testWidgets('Hoàn tác nhận 404', (tester) async {
      await open(tester, 'sửa');
      await tapText(tester, 'Lưu');
      server.putFailure = _notFound;
      await tapText(tester, 'Hoàn tác');

      expect(find.text(_gone), findsOneWidget);
      expect(revision(tester), 2);
    });
  });

  group('TC-T179-13 · hết phiên', () {
    for (final button in ['xem', 'sửa']) {
      for (final sliding in [false, true]) {
        testWidgets('"$button" đang tra, kết quả về ${sliding ? 'lúc khung còn trượt ra' : 'sau khi khung đã gỡ'}',
            (tester) async {
          final gate = shares.gate = Completer<void>();
          await open(tester, button);
          endSession(tester);
          if (sliding) {
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 50));
          } else {
            await beat(tester);
          }
          gate.complete();
          for (var i = 0; i < 10; i++) {
            await tester.pump(const Duration(milliseconds: 20));
            expect(find.byType(ShareTripSheet), findsNothing);
            expect(find.byType(PublishPostScreen), findsNothing);
          }
          await beat(tester);

          expect(find.byType(SnackBar), findsNothing);
          expect(shares.asked, ['s1'], reason: 'hết phiên thì không tra lại');
          expect(trips.asked, isEmpty);
          expect(server.reads, isEmpty);
        });
      }

      testWidgets('"$button": bài không còn, kết quả về sau khi hết phiên thì không báo', (tester) async {
        final gate = shares.gate = Completer<void>();
        shares.tripIds.clear();
        await open(tester, button);
        endSession(tester);
        await tester.pump(const Duration(milliseconds: 50));
        gate.complete();
        await beat(tester);

        expect(find.text('bảng tin'), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);
      });
    }

    testWidgets('đã đóng màn sửa khi PUT còn chờ rồi hết phiên: không báo', (tester) async {
      await open(tester, 'sửa');
      final hold = server.hold = Completer<void>();
      await tester.tap(find.text('Lưu'));
      await tester.pump();
      await tester.tap(find.byTooltip('Đóng'));
      await beat(tester);
      endSession(tester);
      hold.complete();
      await beat(tester);

      expect(find.byType(SnackBar), findsNothing);
      expect(held(tester), isFalse);
    });
  });

  group('TC-T236-7 · Mở lịch trình', () {
    testWidgets('đang chờ thì đang tải, có tiêu đề và quay lại được; xong thì ra màn của đúng chuyến', (tester) async {
      final gate = shares.gate = Completer<void>();
      await open(tester, 'lịch');
      expect(find.byType(StateView), findsOneWidget);
      expect(find.text('Lịch trình'), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);

      gate.complete();
      await beat(tester);
      expect(find.text('màn của t1'), findsOneWidget);
      expect(trips.asked, ['t1']);

      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await beat(tester);
      expect(find.text('màn của t1'), findsNothing);
      expect(find.text('bảng tin'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(revision(tester), 0);
    });

    testWidgets('quay lại lúc đang tra: kết quả về sau không mở màn, không báo', (tester) async {
      final gate = shares.gate = Completer<void>();
      await open(tester, 'lịch');
      await tester.tap(find.byType(BackButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      gate.complete();
      await beat(tester);

      expect(find.text('bảng tin'), findsOneWidget);
      expect(find.text('màn của t1'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('500 rồi Thử lại thì ra màn', (tester) async {
      shares.failure = const ServerFailure();
      await open(tester, 'lịch');
      expect(find.text(_error), findsOneWidget);
      expect(find.text(_gone), findsNothing);

      shares.failure = null;
      await tapText(tester, 'Thử lại');
      expect(find.text('màn của t1'), findsOneWidget);
    });

    testWidgets('mất mạng: câu mất mạng kèm Thử lại, bộ đếm không tăng', (tester) async {
      shares.failure = const OfflineFailure();
      await open(tester, 'lịch');
      expect(find.text(_offline), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(revision(tester), 0);
    });
  });

  group('TC-T236-8 · Mở lịch trình mà không còn chuyến', () {
    for (final (name, arrange) in <(String, void Function())>[
      ('bài không có trong me/shares', () => shares.tripIds.clear()),
      ('đọc chuyến nhận 404', () => trips.failure = _notFound),
    ]) {
      testWidgets(name, (tester) async {
        arrange();
        await open(tester, 'lịch');

        expect(find.byType(BackButton), findsNothing);
        expect(find.text('bảng tin'), findsOneWidget);
        expect(find.text(_gone), findsOneWidget);
        expect(revision(tester), 1);
      });
    }
  });

  group('TC-T236-9 · nhớ chuyến đã tra', () {
    /// Mở tấm một lần để tra ra chuyến, rồi bài về Riêng tư nên `me/shares` không còn dòng của bài.
    Future<void> openOnceThenPrivate(WidgetTester tester) async {
      await open(tester, 'xem');
      expect(find.byType(ShareTripSheet), findsOneWidget);
      await tester.tap(find.byTooltip('Đóng'));
      await beat(tester);
      shares.tripIds.clear();
      server.share = _share(ShareLevel.private);
      trips.asked.clear();
    }

    testWidgets('mở lịch trình', (tester) async {
      await openOnceThenPrivate(tester);
      await tapText(tester, 'lịch');
      expect(find.text('màn của t1'), findsOneWidget);
      expect(shares.asked, ['s1', 's1'], reason: 'vẫn hỏi me/shares trước');
    });

    testWidgets('mở lại tấm', (tester) async {
      await openOnceThenPrivate(tester);
      await tapText(tester, 'xem');
      expect(tester.widget<ShareTripSheet>(find.byType(ShareTripSheet)).trip.id, 't1');
    });

    testWidgets('sửa bài thì ra màn Đăng lên Khám phá', (tester) async {
      await openOnceThenPrivate(tester);
      await tapText(tester, 'sửa');
      expect(tester.widget<PublishPostScreen>(find.byType(PublishPostScreen)).trip.id, 't1');
      expect(find.text('Đăng lên Khám phá'), findsOneWidget);
    });

    testWidgets('chuyến đã xoá thì báo không còn', (tester) async {
      await openOnceThenPrivate(tester);
      trips.failure = _notFound;
      await tapText(tester, 'lịch');
      expect(find.text(_gone), findsOneWidget);
      expect(trips.asked, ['t1']);
    });

    testWidgets('đổi phiên thì bỏ phần nhớ', (tester) async {
      await openOnceThenPrivate(tester);
      endSession(tester);
      await beat(tester);
      await tapText(tester, 'lịch');
      expect(find.text(_gone), findsOneWidget);
      expect(trips.asked, isEmpty);
    });

    testWidgets('me/shares lỗi thì báo lỗi, không lấy phần nhớ', (tester) async {
      await openOnceThenPrivate(tester);
      shares.failure = const ServerFailure();
      await tapText(tester, 'lịch');
      expect(find.text(_error), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(trips.asked, isEmpty);
    });
  });

  group('TC-T236-10 · hết phiên khi đang tra lịch trình', () {
    for (final sliding in [false, true]) {
      testWidgets('kết quả về ${sliding ? 'lúc khung còn trượt ra' : 'sau khi khung đã gỡ'}', (tester) async {
        final gate = shares.gate = Completer<void>();
        await open(tester, 'lịch');
        endSession(tester);
        if (sliding) {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 50));
        } else {
          await beat(tester);
        }
        gate.complete();
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 20));
          expect(find.text('màn của t1'), findsNothing);
        }
        await beat(tester);

        expect(find.byType(SnackBar), findsNothing);
        expect(shares.asked, ['s1'], reason: 'hết phiên thì không tra lại');
        expect(trips.asked, isEmpty);
      });
    }
  });
}
