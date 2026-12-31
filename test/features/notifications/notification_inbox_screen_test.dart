// TASK-149 · TC-T149-8 đến 16: RD-05 đọc hộp thông báo từ máy chủ, chạm để đọc và mở đích, đọc hết, 4 trạng thái.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/notice.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/notifications/domain/notification_models.dart';
import 'package:travel_connect/core/shared/notifications/state/notification_inbox_controller.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/notifications/presentation/notifications_screen.dart';
import 'package:travel_connect/features/trip_create/domain/trip_edit_repository.dart';
import 'package:travel_connect/features/trip_create/state/trip_edit_controller.dart';
import 'package:travel_connect/features/trips/presentation/reopen_options_screen.dart';

import '../../support/fake_community_navigator.dart';
import '../../support/fake_notification_repository.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

/// RD-62 đọc chuyến khi mở; giữ đang tải để test chỉ kiểm màn được đẩy.
class _PendingTrips implements TripEditRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => Completer<Never>().future;
}

class _Client extends Mock implements HttpClient {}

class _Request extends Mock implements HttpClientRequest {}

class _Response extends Mock implements HttpClientResponse {}

class _Headers extends Mock implements HttpHeaders {}

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

/// Trả PNG 1×1 sau khi [ready] xong.
HttpClient _photoClient(Future<void> ready) {
  final response = _Response();
  when(() => response.statusCode).thenReturn(200);
  when(() => response.contentLength).thenReturn(_png.length);
  when(() => response.compressionState).thenReturn(HttpClientResponseCompressionState.notCompressed);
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
  when(request.close).thenAnswer((_) async {
    await ready;
    return response;
  });
  final client = _Client();
  when(() => client.getUrl(any())).thenAnswer((_) async => request);
  return client;
}

class _Rig {
  _Rig({List<AppNotification>? items, int? total, AppState? state})
    : repo = FakeNotificationRepository(items: items, total: total),
      state = state ?? AppState();

  final FakeNotificationRepository repo;
  final AppState state;
  final navigator = FakeCommunityNavigator();

  Future<void> pump(WidgetTester tester, {bool settle = true}) async {
    addTearDown(state.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationRepositoryProvider.overrideWithValue(repo),
          communityNavigatorProvider.overrideWithValue(navigator),
          tripEditRepositoryProvider.overrideWithValue(_PendingTrips()),
        ],
        retry: (_, _) => null,
        child: AppScope(
          state: state,
          child: LaunchScope(
            store: LaunchStore(notificationsOn: true),
            child: MaterialApp(theme: AppTheme.light(), home: const NotificationsScreen()),
          ),
        ),
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }
}

Finder get _unreadDots => find.bySemanticsLabel(L10n.noticeUnread);

void main() {
  setUpAll(() => registerFallbackValue(Uri()));

  testWidgets('TC-T149-8: chạm dòng phương án đã xong thì đọc, mở RD-62 của t1, quay lại hết chấm chưa đọc', (
    tester,
  ) async {
    final rig = _Rig(
      items: [
        sampleNotification(
          'n1',
          type: 'plan.job.completed',
          title: 'Đã có 3 phương án',
          body: 'Chuyến Huế, chọn một để lưu',
          kind: 'plan_options',
          tripId: 't1',
        ),
      ],
    );
    await rig.pump(tester);
    expect(_unreadDots, findsOneWidget);

    await tester.tap(find.text('Đã có 3 phương án'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(rig.repo.markReadIds, ['n1']);
    expect(tester.widget<ReopenOptionsScreen>(find.byType(ReopenOptionsScreen)).tripId, 't1');

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.text('Đã có 3 phương án'), findsOneWidget);
    expect(_unreadDots, findsNothing);
  });

  testWidgets('TC-T149-9: chạm dòng có người theo dõi thì mở RD-08 của a2', (tester) async {
    final rig = _Rig(items: [sampleNotification('n1', accountId: 'a2')]);
    await rig.pump(tester);

    await tester.tap(find.text('Hà'));
    await tester.pumpAndSettle();

    expect(rig.repo.markReadIds, ['n1']);
    expect(rig.navigator.calls, ['person:a2']);
  });

  testWidgets('TC-T149-10: đích bài không còn thì không mở màn, báo "Nội dung này không còn"', (tester) async {
    final rig = _Rig(
      items: [
        sampleNotification(
          'n1',
          type: 'feed.like.received',
          body: 'đã thích chuyến bạn chia sẻ',
          kind: 'post',
          postId: 'p1',
          available: false,
        ),
      ],
    );
    await rig.pump(tester);

    await tester.tap(find.text('đã thích chuyến bạn chia sẻ'));
    await tester.pumpAndSettle();

    expect(rig.repo.markReadIds, ['n1']);
    expect(rig.navigator.calls, isEmpty);
    expect(find.text(L10n.noticeTargetGone), findsOneWidget);
    expect(_unreadDots, findsNothing);
  });

  testWidgets('TC-T149-10b: chạm dòng bình luận mở RD-10 của p1', (tester) async {
    final rig = _Rig(
      items: [
        sampleNotification(
          'n1',
          type: 'feed.comment.received',
          body: 'đã bình luận về chuyến bạn chia sẻ',
          kind: 'post',
          postId: 'p1',
        ),
      ],
    );
    await rig.pump(tester);

    await tester.tap(find.text('đã bình luận về chuyến bạn chia sẻ'));
    await tester.pumpAndSettle();

    expect(rig.navigator.calls, ['trip:p1']);
  });

  testWidgets('TC-T149-10c: phương án thiếu tripId thì chỉ đọc, không mở màn nào', (tester) async {
    final rig = _Rig(
      items: [sampleNotification('n1', type: 'plan.job.completed', title: 'Đã có 2 phương án', kind: 'plan_options')],
    );
    await rig.pump(tester);

    await tester.tap(find.text('Đã có 2 phương án'));
    await tester.pumpAndSettle();

    expect(rig.repo.markReadIds, ['n1']);
    expect(find.byType(ReopenOptionsScreen), findsNothing);
    expect(rig.navigator.calls, isEmpty);
  });

  testWidgets('TC-T149-10d: chạm hai lần khi đang chờ thì chỉ gọi đọc và mở màn một lần', (tester) async {
    final rig = _Rig(items: [sampleNotification('n1', accountId: 'a2')]);
    final reply = Completer<Result<({AppNotification notification, int unreadCount})>>();
    rig.repo.onMarkRead = (_) => reply.future;
    await rig.pump(tester);

    await tester.tap(find.text('Hà'));
    await tester.pump();
    await tester.tap(find.text('Hà'));
    await tester.pump();
    reply.complete(Ok((notification: rig.repo.items.single.read(DateTime.utc(2027)), unreadCount: 0)));
    await tester.pumpAndSettle();

    expect(rig.repo.markReadIds, ['n1']);
    expect(rig.navigator.calls, ['person:a2']);
  });

  testWidgets('TC-T149-11: loại lạ hiện đúng chữ; chạm thì đọc, không mở màn', (tester) async {
    final rig = _Rig(
      items: [
        sampleNotification(
          'n1',
          type: 'trip.poll.created',
          title: 'Bình chọn mới',
          body: 'Chuyến Huế có bình chọn',
          kind: 'poll',
          tripId: 't1',
        ),
      ],
    );
    await rig.pump(tester);
    expect(find.text('Bình chọn mới'), findsOneWidget);
    expect(find.text('Chuyến Huế có bình chọn'), findsOneWidget);
    expect(find.byIcon(Icons.notifications_none), findsOneWidget);

    await tester.tap(find.text('Bình chọn mới'));
    await tester.pumpAndSettle();

    expect(rig.repo.markReadIds, ['n1']);
    expect(rig.navigator.calls, isEmpty);
    expect(find.byType(ReopenOptionsScreen), findsNothing);
  });

  testWidgets('TC-T149-12: đọc gặp 404 thì báo câu máy chủ và tải lại từ offset=0', (tester) async {
    final rig = _Rig(items: [sampleNotification('n1')]);
    rig.repo.onMarkRead = (_) async =>
        const Err(ApiFailure(code: 'NOTIFICATION_NOT_FOUND', messageVi: 'Thông báo này không còn.'));
    await rig.pump(tester);

    await tester.tap(find.text('Hà'));
    await tester.pumpAndSettle();

    expect(find.text('Thông báo này không còn.'), findsOneWidget);
    expect(rig.repo.fetchOffsets, [0, 0]);
    expect(rig.navigator.calls, isEmpty);
  });

  testWidgets('đọc gặp mất mạng thì dòng giữ chưa đọc, không mở đích, báo mất mạng', (tester) async {
    final rig = _Rig(items: [sampleNotification('n1')]);
    rig.repo.onMarkRead = (_) async => const Err(OfflineFailure());
    await rig.pump(tester);

    await tester.tap(find.text('Hà'));
    await tester.pumpAndSettle();

    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    expect(_unreadDots, findsOneWidget);
    expect(rig.navigator.calls, isEmpty);
  });

  testWidgets('TC-T149-13: đọc hết gọi máy chủ một lần, báo "Đã đọc hết", ẩn nút, không có Hoàn tác', (tester) async {
    final rig = _Rig(items: [sampleNotification('n1'), sampleNotification('n2', title: 'Lan')]);
    await rig.pump(tester);
    expect(_unreadDots, findsNWidgets(2));

    await tester.tap(find.text(L10n.noticeReadAll));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(rig.repo.readAllCalls, 1);
    expect(find.text(L10n.noticeReadAllToast), findsOneWidget);
    expect(find.text(L10n.noticeReadAll), findsNothing);
    expect(find.text(L10n.undo), findsNothing);
    expect(_unreadDots, findsNothing);
  });

  testWidgets('TC-T149-13b: chỉ có dòng tính trên máy thì không gọi máy chủ, giữ Hoàn tác', (tester) async {
    final state = AppState()
      ..notices.add(
        Notice(id: 'local-1', kind: NoticeKind.plan, who: '', title: 'Nhắc lịch', at: DateTime.now(), unread: true),
      );
    final rig = _Rig(state: state);
    await rig.pump(tester);
    expect(_unreadDots, findsOneWidget);

    await tester.tap(find.text(L10n.noticeReadAll));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(rig.repo.readAllCalls, 0);
    expect(find.text(L10n.noticeReadAllToast), findsOneWidget);
    expect(_unreadDots, findsNothing);
    await tester.tap(find.text(L10n.undo));
    await tester.pumpAndSettle();
    expect(_unreadDots, findsOneWidget);
  });

  testWidgets('TC-T149-14: đọc hết gặp mất mạng thì dòng vẫn chưa đọc, báo mất mạng, nút còn', (tester) async {
    final rig = _Rig(items: [sampleNotification('n1')]);
    rig.repo.onReadAll = () async => const Err(OfflineFailure());
    await rig.pump(tester);

    await tester.tap(find.text(L10n.noticeReadAll));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    expect(_unreadDots, findsOneWidget);
    expect(find.text(L10n.noticeReadAll), findsOneWidget);
  });

  group('TC-T149-15: 4 trạng thái', () {
    testWidgets('(a) đang tải: chỉ báo đang tải', (tester) async {
      final rig = _Rig();
      rig.repo.onFetch = (_, _) => Completer<Result<NotificationPage>>().future;
      await rig.pump(tester, settle: false);
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(StateView), findsOneWidget);
      expect(find.text(L10n.noticeEmpty), findsNothing);
      expect(find.text(_vi.stateRetry), findsNothing);
    });

    testWidgets('(b) rỗng: "Chưa có thông báo"', (tester) async {
      await _Rig().pump(tester);

      expect(find.text(L10n.noticeEmpty), findsOneWidget);
      expect(find.text(L10n.noticeEmptyBody), findsOneWidget);
    });

    for (final (name, failure, text) in [
      ('(c) lỗi máy chủ', const ServerFailure() as Failure, _vi.stateErrorMessage),
      ('(d) mất mạng', const OfflineFailure() as Failure, _vi.stateOfflineMessage),
    ]) {
      testWidgets('$name: có Thử lại, bấm thì gọi lại offset=0', (tester) async {
        final rig = _Rig(items: [sampleNotification('n1')]);
        var fail = true;
        rig.repo.onFetch = (_, _) async =>
            fail ? Err(failure) : Ok(NotificationPage(items: rig.repo.items, total: rig.repo.items.length));
        await rig.pump(tester);

        expect(find.text(text), findsOneWidget);
        expect(find.text('Hà'), findsNothing);
        fail = false;
        // Hàng thẻ luôn hiện nên nút nằm dưới mép khung thử cao 600.
        await tester.ensureVisible(find.text(_vi.stateRetry));
        await tester.pumpAndSettle();
        await tester.tap(find.text(_vi.stateRetry));
        await tester.pumpAndSettle();

        expect(rig.repo.fetchOffsets, [0, 0]);
        expect(find.text('Hà'), findsOneWidget);
      });
    }
  });

  testWidgets('TC-T149-16: trang 2 lỗi thì giữ 20 dòng, có Thử lại ở cuối, bấm thì gọi lại offset=20', (tester) async {
    final first = [for (var i = 0; i < 20; i++) sampleNotification('n$i', title: 'Người $i')];
    final rig = _Rig();
    rig.repo.onFetch = (offset, _) async =>
        offset == 0 ? Ok(NotificationPage(items: first, total: 25)) : const Err(ServerFailure());
    await rig.pump(tester);

    await tester.scrollUntilVisible(find.text(_vi.stateRetry), 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();

    expect(rig.repo.fetchOffsets, [0, 20]);
    expect(find.text('Người 19'), findsOneWidget);
    await tester.tap(find.text(_vi.stateRetry));
    await tester.pumpAndSettle();
    expect(rig.repo.fetchOffsets, [0, 20, 20]);
    // Danh sách chỉ dựng dòng gần vùng nhìn: cuộn lại đầu để thấy dòng đầu vẫn còn.
    await tester.scrollUntilVisible(find.text('Người 0'), -300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Người 0'), findsOneWidget);
  });

  testWidgets('dòng máy chủ và dòng tính trên máy chung một danh sách, mới trước', (tester) async {
    final now = DateTime.now();
    final state = AppState()
      ..notices.add(
        Notice(
          id: 'local-1',
          kind: NoticeKind.plan,
          who: '',
          title: 'Dòng trên máy',
          at: now.subtract(const Duration(minutes: 30)),
        ),
      );
    final rig = _Rig(
      state: state,
      items: [
        sampleNotification('n2', title: 'Mới hơn', createdAt: now.toUtc()),
        sampleNotification('n1', title: 'Cũ hơn', createdAt: now.subtract(const Duration(hours: 1)).toUtc()),
      ],
    );
    await rig.pump(tester);

    final ys = [
      for (final t in ['Mới hơn', 'Dòng trên máy', 'Cũ hơn']) tester.getTopLeft(find.text(t)).dy,
    ];
    expect(ys[0], lessThan(ys[1]));
    expect(ys[1], lessThan(ys[2]));
  });

  testWidgets('TC-T171-3: dòng có ảnh người gửi; ảnh lỗi hoặc dòng hệ thống thì hiện icon theo loại', (tester) async {
    final base = sampleNotification('n1');
    final rig = _Rig(
      items: [
        AppNotification(
          id: base.id,
          type: base.type,
          title: base.title,
          body: base.body,
          target: base.target,
          actorPhotoUrl: 'https://i.test/ha',
          createdAt: base.createdAt,
        ),
        sampleNotification('n2', type: 'plan.job.completed', title: 'Đã có 3 phương án'),
      ],
    );
    await rig.pump(tester);
    final photo = find.byWidgetPredicate(
      (w) => w is Image && w.image is NetworkImage && (w.image as NetworkImage).url == 'https://i.test/ha',
    );
    Finder iconIn(String title) => find.descendant(
      of: find.ancestor(of: find.text(title), matching: find.byType(InkWell)).first,
      matching: find.byType(Icon),
    );

    expect(photo, findsOneWidget);
    expect(tester.getSize(photo), const Size(52, 52));
    // Test không có mạng nên ảnh tải lỗi: còn icon theo loại, dòng vẫn chạm được.
    expect(iconIn('Hà'), findsOneWidget);
    expect(iconIn('Đã có 3 phương án'), findsOneWidget);
    expect(find.descendant(of: photo, matching: find.byType(Icon)), findsOneWidget);
    await tester.tap(find.text('Hà'));
    await tester.pumpAndSettle();
    expect(rig.repo.markReadIds, ['n1']);
    expect(photo, findsOneWidget);
  });

  testWidgets('AC-T171-1: đang tải thì còn icon theo loại; tải xong thì chỉ còn ảnh người gửi', (tester) async {
    final gate = Completer<void>();
    debugNetworkImageHttpClientProvider = () => _photoClient(gate.future);
    try {
      final base = sampleNotification('n1');
      final rig = _Rig(
        items: [
          AppNotification(
            id: base.id,
            type: base.type,
            title: base.title,
            body: base.body,
            target: base.target,
            actorPhotoUrl: 'https://i.test/that',
            createdAt: base.createdAt,
          ),
        ],
      );
      await rig.pump(tester);
      final photo = find.byWidgetPredicate((w) => w is Image && w.image is NetworkImage);
      final icon = find.descendant(of: photo, matching: find.byType(Icon));
      final painted = find.descendant(
        of: photo,
        matching: find.byWidgetPredicate((w) => w is RawImage && w.image != null),
      );
      expect(icon, findsOneWidget);
      expect(painted, findsNothing);

      // Giải mã ảnh chạy ngoài đồng hồ giả.
      await tester.runAsync(() async {
        gate.complete();
        for (var i = 0; i < 50 && painted.evaluate().isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await tester.pump();
        }
      });
      expect(painted, findsOneWidget);
      expect(icon, findsNothing);
      expect(tester.getSize(painted), const Size(52, 52));
    } finally {
      debugNetworkImageHttpClientProvider = null;
      imageCache.clear();
      imageCache.clearLiveImages();
    }
  });
}
