// TASK-136 · TC-T136-17 đến 26, 31: màn cuộc trò chuyện riêng (RD-03g).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/presentation/community_widgets.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/features/chat/domain/chat_thread.dart';
import 'package:travel_connect/features/chat/presentation/widgets/message_bubble.dart';

import 'chat_thread_harness.dart';

final _send = find.byTooltip('Gửi');
final _input = find.byType(TextField);

Future<Result<T>> _fail<T>(Failure failure) => Future.value(Err(failure));

bool _canSend(WidgetTester tester) =>
    tester.widget<IconButton>(find.descendant(of: _send, matching: find.byType(IconButton))).onPressed != null;

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(_input, text);
  await tester.pump();
}

double _top(WidgetTester tester, String text) => tester.getTopLeft(find.text(text)).dy;

/// Kéo lên đọc tin cũ.
Future<void> _readOlder(WidgetTester tester, {double by = 600}) async {
  await tester.drag(find.byType(CustomScrollView), Offset(0, by));
  await tester.pumpAndSettle();
}

/// Một tin đang nhìn thấy, để xem nó có bị xê dịch không.
String _anchor(WidgetTester tester) => tester
    .widgetList<Text>(find.descendant(of: find.byType(MessageBubble), matching: find.byType(Text)))
    .map((t) => t.data!)
    .firstWhere((t) => t.startsWith('Tin ') && find.text(t).hitTestable().evaluate().isNotEmpty);

void main() {
  testWidgets('TC-T136-17: dải ngày, hai bên, các loại tin, đang ở cuối', (tester) async {
    final repo = FakeThreadRepository(messages: [
      for (var i = 1; i <= 10; i++) message(i, text: 'Cũ $i', at: DateTime(2025, 12, 3, 8, i)),
      message(11, text: 'Tháng này', at: DateTime(2026, 12, 3, 8)),
      message(12, text: 'Chiều qua', at: DateTime(2026, 12, 29, 17)),
      message(13, mine: true, text: 'Của mình', at: DateTime(2026, 12, 30, 8)),
      message(14, recalled: true, at: DateTime(2026, 12, 30, 8, 1)),
      message(15, kind: ThreadMessageKind.image, at: DateTime(2026, 12, 30, 8, 2)),
      message(16, kind: ThreadMessageKind.place, placeName: 'Bà Nà', text: 'Đi không?', at: DateTime(2026, 12, 30, 8, 3)),
      message(17, kind: ThreadMessageKind.post, at: DateTime(2026, 12, 30, 8, 4)),
      message(18, kind: ThreadMessageKind.unknown, at: DateTime(2026, 12, 30, 8, 5)),
      message(19, kind: ThreadMessageKind.place, at: DateTime(2026, 12, 30, 8, 6)),
    ]);
    await pumpThread(tester, repo);

    expect(find.text('Minh Anh'), findsOneWidget);
    expect(find.text('@minhanh'), findsOneWidget);
    expect(find.byType(CommunityAvatar), findsOneWidget);
    expect(find.text('Đã gửi một địa điểm'), findsOneWidget, reason: 'mở ra là ở cuối');
    expect(find.text('Tin nhắn không hiển thị được ở phiên bản này'), findsOneWidget);
    expect(find.text('Đã gửi một bài viết'), findsOneWidget);
    expect(find.text('Đã gửi Bà Nà'), findsOneWidget);
    expect(find.text('Đi không?'), findsOneWidget);
    expect(find.text('Đã gửi một ảnh'), findsOneWidget);
    expect(find.text('Tin nhắn đã thu hồi'), findsOneWidget);
    expect(find.text('Hôm nay'), findsOneWidget);
    final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect(tester.getCenter(find.text('Của mình')).dx, greaterThan(width / 2));
    expect(tester.getCenter(find.text('Đi không?')).dx, lessThan(width / 2));

    await _readOlder(tester, by: 500);
    expect(find.text('Hôm qua'), findsOneWidget);
    expect(find.text('3 thg 12'), findsOneWidget);
    await _readOlder(tester, by: 2000);
    expect(find.text('3 thg 12, 2025'), findsOneWidget);
    expect(_top(tester, '3 thg 12, 2025'), lessThan(_top(tester, 'Cũ 1')));
    expect(_top(tester, 'Cũ 1'), lessThan(_top(tester, 'Cũ 2')));
  });

  testWidgets('TC-T136-17: tin cuối của một loạt có góc nhỏ phía người gửi', (tester) async {
    await pumpThread(tester, FakeThreadRepository(messages: [message(1), message(2), message(3, mine: true)]));
    BorderRadius radius(String text) =>
        (tester.widget<MessageBubble>(find.widgetWithText(MessageBubble, text)).borderRadius);
    expect(radius('Tin 1').bottomLeft, const Radius.circular(16));
    expect(radius('Tin 2').bottomLeft, const Radius.circular(4));
    expect(radius('Tin 3').bottomRight, const Radius.circular(4));
    expect(radius('Tin 3').bottomLeft, const Radius.circular(16));
  });

  testWidgets('TC-T136-18: cuộc chưa có tin', (tester) async {
    await pumpThread(tester, FakeThreadRepository());
    expect(find.text('Gửi lời chào để bắt đầu.'), findsOneWidget);
    expect(find.byType(CommunityAvatar), findsNWidgets(2));
    expect(find.text('Minh Anh'), findsNWidgets(2));
    await _type(tester, 'Chào');
    await tester.tap(_send);
    await tester.pumpAndSettle();
    expect(find.text('Gửi lời chào để bắt đầu.'), findsNothing);
    expect(find.widgetWithText(MessageBubble, 'Chào'), findsOneWidget);
  });

  testWidgets('TC-T136-19: tải tin cũ thì chỗ đang đọc không nhảy; hỏng thì có Thử lại', (tester) async {
    final repo = FakeThreadRepository(messages: messages(1, 60));
    await pumpThread(tester, repo);
    var reply = Completer<Result<ThreadPage>>();
    repo.onMessages = (_, _) => reply.future;
    // Đầu danh sách có vòng quay nên không đợi đứng yên được.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 5000));
    await tester.pump(const Duration(seconds: 1));
    expect(repo.logOf('before'), ['before 31']);

    reply.complete(const Err(OfflineFailure()));
    await tester.pumpAndSettle();
    expect(find.text('Chưa tải được tin cũ.'), findsOneWidget);
    expect(find.text('Tin 31'), findsOneWidget);

    // Cú kéo đầu dừng ở chiều dài ước lượng, kéo tiếp mới tới đầu thật.
    await _readOlder(tester, by: 200);
    reply = Completer();
    await tester.tap(find.text('Thử lại'));
    await tester.pump();
    final before = _top(tester, 'Tin 33');
    reply.complete(Ok(repo.page(before: 31)));
    await tester.pump();
    await tester.pump();
    expect(_top(tester, 'Tin 33'), before);
    expect(find.text('Chưa tải được tin cũ.'), findsNothing);
    await _readOlder(tester, by: 5000);
    expect(find.text('Tin 1'), findsOneWidget);
  });

  testWidgets('TC-T136-19: tin quá ít không đủ một màn mà còn tin cũ thì tự tải thêm', (tester) async {
    final repo = FakeThreadRepository(messages: messages(1, 5));
    repo.onMessages = (before, _) => Future.value(Ok(before == null
        ? ThreadPage(messages: messages(4, 5), latestSyncSeq: 5, hasMore: true)
        : ThreadPage(messages: messages(1, 3), latestSyncSeq: 5, hasMore: false)));
    await pumpThread(tester, repo);
    expect(find.text('Tin 1'), findsOneWidget);
  });

  testWidgets('TC-T136-20: ô nhập, nút Gửi, tin đang gửi', (tester) async {
    final repo = FakeThreadRepository(messages: messages(1, 3));
    final reply = Completer<Result<ThreadMessage>>();
    late String clientId;
    repo.onSend = (id, _) {
      clientId = id;
      return reply.future;
    };
    await pumpThread(tester, repo);
    expect(_canSend(tester), isFalse);
    await _type(tester, '   ');
    expect(_canSend(tester), isFalse);
    await _type(tester, 'a' * 600);
    expect(tester.widget<TextField>(_input).controller!.text, hasLength(500));
    await _type(tester, 'Chào');
    expect(_canSend(tester), isTrue);

    await tester.tap(_send);
    await tester.pump();
    expect(find.widgetWithText(MessageBubble, 'Chào'), findsOneWidget);
    expect(find.text('Đang gửi'), findsOneWidget);
    expect(tester.widget<TextField>(_input).controller!.text, isEmpty);
    expect(_top(tester, 'Chào'), greaterThan(_top(tester, 'Tin 3')));

    reply.complete(Ok(repo.accept(clientId, 'Chào')));
    await tester.pumpAndSettle();
    expect(find.text('Đang gửi'), findsNothing);
    expect(find.widgetWithText(MessageBubble, 'Chào'), findsOneWidget);
  });

  group('TC-T136-21: gửi lỗi', () {
    testWidgets('gửi quá nhanh: có câu của máy chủ và Gửi lại', (tester) async {
      final repo = FakeThreadRepository(messages: messages(1, 3))..onSend = (_, _) => _fail(rateLimited);
      await pumpThread(tester, repo);
      await _type(tester, 'Chào');
      await tester.tap(_send);
      await tester.pumpAndSettle();
      expect(find.textContaining('Chưa gửi được'), findsOneWidget);
      expect(find.textContaining(rateLimited.messageVi!), findsOneWidget);
      expect(find.text('Gửi lại'), findsOneWidget);
    });

    testWidgets('mất mạng: Gửi lại thì gửi được', (tester) async {
      final repo = FakeThreadRepository(messages: messages(1, 3))..onSend = (_, _) => _fail(const OfflineFailure());
      await pumpThread(tester, repo);
      await _type(tester, 'Chào');
      await tester.tap(_send);
      await tester.pumpAndSettle();
      expect(find.text('Chưa gửi được'), findsOneWidget);
      expect(tester.getSize(find.ancestor(of: find.text('Gửi lại'), matching: find.byType(TextButton))).height,
          greaterThanOrEqualTo(48));
      repo.onSend = null;
      await tester.tap(find.text('Gửi lại'));
      await tester.pumpAndSettle();
      expect(find.text('Chưa gửi được'), findsNothing);
      expect(repo.logOf('send'), ['send Chào', 'send Chào']);
    });

    testWidgets('nội dung không hợp lệ: có câu của máy chủ, không có Gửi lại', (tester) async {
      final repo = FakeThreadRepository()..onSend = (_, _) => _fail(messageInvalid);
      await pumpThread(tester, repo);
      await _type(tester, 'Chào');
      await tester.tap(_send);
      await tester.pumpAndSettle();
      expect(find.textContaining(messageInvalid.messageVi!), findsOneWidget);
      expect(find.text('Gửi lại'), findsNothing);
    });

    testWidgets('đang đọc tin cũ mà gửi thì về cuối', (tester) async {
      await pumpThread(tester, FakeThreadRepository(messages: messages(1, 30)));
      await _readOlder(tester);
      expect(find.text('Tin 30'), findsNothing);
      await _type(tester, 'Chào');
      await tester.tap(_send);
      await tester.pumpAndSettle();
      expect(find.text('Chào').hitTestable(), findsOneWidget);
      expect(find.text('Tin 30'), findsOneWidget);
    });
  });

  testWidgets('TC-T136-22: tin mới: đang ở cuối thì cuộn theo, đang đọc tin cũ thì giữ chỗ', (tester) async {
    final timers = ManualTimers();
    final repo = FakeThreadRepository(messages: messages(1, 30));
    await pumpThread(tester, repo, timers: timers);
    expect(repo.logOf('read'), ['read 30']);

    repo.put(message(31, text: 'Mới một\nhai dòng'));
    timers.tick();
    await tester.pumpAndSettle();
    expect(find.text('Mới một\nhai dòng').hitTestable(), findsOneWidget);
    expect(repo.logOf('read'), ['read 30', 'read 31']);

    await _readOlder(tester, by: 700);
    final anchor = _anchor(tester);
    final top = _top(tester, anchor);
    repo.put(message(32, text: 'Mới hai'));
    timers.tick();
    await tester.pumpAndSettle();
    repo.put(message(33, text: 'Mới ba'));
    timers.tick();
    await tester.pumpAndSettle();
    expect(_top(tester, anchor), top);
    expect(find.text('Mới ba').hitTestable(), findsNothing);
    expect(repo.logOf('read'), ['read 30', 'read 31'], reason: 'chưa nhìn thấy thì chưa đọc');

    // Kéo về cuối thì thấy đủ hai tin, rồi lại cuộn theo tin mới.
    await _readOlder(tester, by: -3000);
    expect(find.text('Mới ba').hitTestable(), findsOneWidget);
    expect(_top(tester, 'Mới hai'), lessThan(_top(tester, 'Mới ba')));
    expect(repo.logOf('read').last, 'read 33');
    repo.put(message(34, text: 'Mới bốn'));
    timers.tick();
    await tester.pumpAndSettle();
    expect(find.text('Mới bốn').hitTestable(), findsOneWidget);
  });

  testWidgets('TC-T136-22: đang đọc tin cũ mà dưới cùng có tin chưa gửi được thì tin mới cũng không đẩy chỗ đọc',
      (tester) async {
    final timers = ManualTimers();
    final repo = FakeThreadRepository(messages: messages(1, 30))..onSend = (_, _) => _fail(const OfflineFailure());
    await pumpThread(tester, repo, timers: timers);
    await _type(tester, 'Chào');
    await tester.tap(_send);
    await tester.pumpAndSettle();
    await _readOlder(tester, by: 700);
    final anchor = _anchor(tester);
    final top = _top(tester, anchor);

    repo.put(message(31, text: 'Mới một'));
    timers.tick();
    await tester.pumpAndSettle();
    expect(_top(tester, anchor), top);

    await _readOlder(tester, by: -3000);
    expect(find.text('Chưa gửi được').hitTestable(), findsOneWidget);
    expect(_top(tester, 'Tin 30'), lessThan(_top(tester, 'Mới một')));
    expect(_top(tester, 'Mới một'), lessThan(_top(tester, 'Chào')));
    expect(repo.logOf('read').last, 'read 31');
  });

  testWidgets('TC-T136-22: tin của người kia về muộn hơn tin mình vừa gửi thì cũng không đẩy chỗ đọc', (tester) async {
    final timers = ManualTimers();
    final repo = FakeThreadRepository(messages: messages(1, 30));
    repo.onSend = (id, text) async => Ok(message(33, mine: true, text: text, clientId: id, at: threadNow));
    await pumpThread(tester, repo, timers: timers);
    await _type(tester, 'Chào');
    await tester.tap(_send);
    await tester.pumpAndSettle();
    await _readOlder(tester, by: 700);
    final anchor = _anchor(tester);
    final top = _top(tester, anchor);

    repo
      ..put(message(31, text: 'Mới một'))
      ..put(message(32, text: 'Mới hai'));
    timers.tick();
    await tester.pumpAndSettle();
    expect(_top(tester, anchor), top);

    await _readOlder(tester, by: -3000);
    expect(find.text('Chào').hitTestable(), findsOneWidget);
    expect(_top(tester, 'Mới một'), lessThan(_top(tester, 'Mới hai')));
    expect(_top(tester, 'Mới hai'), lessThan(_top(tester, 'Chào')));
  });

  testWidgets('TC-T136-22: đọc gần cuối thì tin mới cũng không đẩy chỗ đọc', (tester) async {
    final timers = ManualTimers();
    final repo = FakeThreadRepository(messages: messages(1, 30));
    await pumpThread(tester, repo, timers: timers);
    await _readOlder(tester, by: 120);
    final anchor = _anchor(tester);
    final top = _top(tester, anchor);
    repo.put(message(31, text: 'Mới một'));
    timers.tick();
    await tester.pumpAndSettle();
    expect(_top(tester, anchor), top);
  });

  testWidgets('TC-T136-22: tải lại cả trang khi còn tin chưa gửi được: tin đó vẫn dưới cùng, không tự tải dồn tin cũ',
      (tester) async {
    final timers = ManualTimers();
    final repo = FakeThreadRepository(messages: messages(101, 130))..onSend = (_, _) => _fail(const OfflineFailure());
    await pumpThread(tester, repo, timers: timers);
    await _type(tester, 'Chào');
    await tester.tap(_send);
    await tester.pumpAndSettle();
    await _readOlder(tester, by: 400);

    messages(131, 330).forEach(repo.put);
    repo.onMessages =
        (before, since) => since != null ? _fail(syncTooOld) : Future.value(Ok(repo.page(before: before)));
    timers.tick();
    await tester.pumpAndSettle();
    expect(repo.logOf('load'), hasLength(2));
    expect(repo.logOf('before').length, lessThanOrEqualTo(1));
    expect(find.text(_anchor(tester)).hitTestable(), findsOneWidget);

    await _readOlder(tester, by: -3000);
    expect(find.text('Chưa gửi được').hitTestable(), findsOneWidget);
    expect(_top(tester, 'Tin 330'), lessThan(_top(tester, 'Chào')));
  });

  testWidgets('AC-T136-6: tấm khác phủ lên thì ngừng hỏi, đóng ra thì hỏi ngay; app ra nền cũng vậy', (tester) async {
    final timers = ManualTimers();
    final repo = FakeThreadRepository(messages: messages(1, 3));
    await pumpThread(tester, repo, timers: timers);
    final context = tester.element(find.byType(CustomScrollView));
    unawaited(showDialog<void>(context: context, builder: (_) => const AlertDialog(content: Text('Phủ'))));
    await tester.pumpAndSettle();
    expect(timers.isPending, isFalse);
    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    expect(repo.logOf('since'), hasLength(1));
    expect(timers.isPending, isTrue);

    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    expect(timers.isPending, isFalse);
    for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
    expect(repo.logOf('since'), hasLength(2));
  });

  group('TC-T136-23: mở cuộc lỗi', () {
    testWidgets('lỗi 500, mất mạng rồi Thử lại', (tester) async {
      final repo = FakeThreadRepository(messages: messages(1, 3))..onOpen = () => _fail(const ServerFailure());
      await pumpThread(tester, repo);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(_input, findsNothing);
      repo.onOpen = () => _fail(const OfflineFailure());
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Thử lại'), findsOneWidget);
      repo.onOpen = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Tin 3'), findsOneWidget);
      expect(_input, findsOneWidget);
    });

    testWidgets('không mở được: câu của máy chủ, không có Thử lại', (tester) async {
      await pumpThread(tester, FakeThreadRepository()..onOpen = () => _fail(notFound));
      expect(find.text(notFound.messageVi!), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);
      expect(_input, findsNothing);
      expect(find.bySemanticsLabel('Quay lại'), findsOneWidget);
    });
  });

  testWidgets('TC-T136-24: mình đã chặn, bỏ chặn hỏng rồi được', (tester) async {
    final community = _Block();
    final repo = FakeThreadRepository(messages: messages(1, 3));
    final container = await pumpThread(tester, repo, community: community);
    await _type(tester, 'Đang gõ');
    unawaited(container.read(communityInteractionsProvider.notifier).setBlocked(peerId, true));
    await tester.pumpAndSettle();
    expect(find.text('Bạn đã chặn Minh Anh'), findsOneWidget);
    expect(find.byType(MessageBubble), findsNothing);
    expect(_input, findsNothing);

    community.fail = const OfflineFailure();
    await tester.tap(find.text('Bỏ chặn'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Bạn đã chặn Minh Anh'), findsOneWidget);

    community.fail = null;
    await tester.tap(find.text('Bỏ chặn'));
    await tester.pumpAndSettle();
    expect(find.text('Tin 3'), findsOneWidget);
    expect(_input, findsOneWidget);
  });

  testWidgets('TC-T136-24: người kia vừa xoá tài khoản: giữ tin cũ, không còn ô nhập', (tester) async {
    final repo = FakeThreadRepository(messages: messages(1, 3))..onSend = (_, _) => _fail(recipientGone);
    await pumpThread(tester, repo);
    await _type(tester, 'Chào');
    await tester.tap(_send);
    await tester.pumpAndSettle();
    expect(find.text('Người này không còn dùng ứng dụng.'), findsOneWidget);
    expect(_input, findsNothing);
    expect(find.text('Tin 3'), findsOneWidget);
    expect(find.text('Gửi lại'), findsNothing);
  });

  testWidgets('TC-T136-24: cuộc máy chủ báo không gửi được thì không có ô nhập', (tester) async {
    await pumpThread(
      tester,
      FakeThreadRepository(
        messages: messages(1, 3),
        thread: const ChatThread(id: 'c1', title: 'Người dùng', canSend: false),
      ),
    );
    expect(find.text('Người này không còn dùng ứng dụng.'), findsOneWidget);
    expect(_input, findsNothing);
  });

  for (final brightness in Brightness.values) {
    testWidgets('TC-T136-25: khung 360, chữ 130%, ${brightness.name}, bàn phím mở', (tester) async {
      final repo = FakeThreadRepository(
        messages: [
          message(1, text: 'a' * 200),
          message(2, mine: true, text: 'b' * 200),
          message(3, recalled: true),
        ],
        thread: ChatThread(id: 'c1', title: 'Nguyễn Hoàng Minh Anh ' * 4, other: peerThread.other),
      )..onSend = (_, _) => _fail(rateLimited);
      await pumpThread(tester, repo, width: 360, textScale: 1.3, brightness: brightness);
      await _type(tester, 'Dòng\n' * 6);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(find.text('Tin nhắn đã thu hồi').hitTestable(), findsOneWidget, reason: 'đang ở cuối vẫn ở cuối');
      await tester.tap(_send);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });
  }

  testWidgets('TC-T136-26: trình đọc màn hình', (tester) async {
    final handle = tester.ensureSemantics();
    final timers = ManualTimers();
    final repo = FakeThreadRepository(messages: [
      message(1, text: 'Đi không?', at: DateTime(2026, 12, 30, 8, 5)),
      message(2, mine: true, text: 'Đi', at: DateTime(2026, 12, 30, 8, 6)),
    ]);
    await pumpThread(tester, repo, timers: timers);
    expect(find.bySemanticsLabel('Minh Anh: Đi không?, 08:05'), findsOneWidget);
    expect(find.bySemanticsLabel('Bạn: Đi, 08:06'), findsOneWidget);
    expect(find.bySemanticsLabel('Gửi'), findsOneWidget);
    bool live(String label) =>
        tester.getSemantics(find.bySemanticsLabel(label)).getSemanticsData().flagsCollection.isLiveRegion;
    expect(live('Minh Anh: Đi không?, 08:05'), isFalse);

    repo.put(message(3, text: 'Mấy giờ?', at: DateTime(2026, 12, 30, 8, 59)));
    timers.tick();
    await tester.pumpAndSettle();
    expect(live('Minh Anh: Mấy giờ?, 08:59'), isTrue);

    repo.onSend = (_, _) => _fail(const OfflineFailure());
    await _type(tester, 'Tám giờ');
    await tester.tap(_send);
    await tester.pumpAndSettle();
    expect(live('Chưa gửi được'), isTrue);
    handle.dispose();
  });

  testWidgets('TC-T136-26: mọi tin mới của người kia đều được đọc lên, tin đã có thì không', (tester) async {
    final handle = tester.ensureSemantics();
    final timers = ManualTimers();
    final repo = FakeThreadRepository();
    await pumpThread(tester, repo, timers: timers);
    bool live(String text) => tester
        .getSemantics(find.bySemanticsLabel('Minh Anh: $text, 08:55'))
        .getSemanticsData()
        .flagsCollection
        .isLiveRegion;

    repo.put(message(1, text: 'Câu đầu'));
    timers.tick();
    await tester.pumpAndSettle();
    expect(live('Câu đầu'), isTrue, reason: 'cuộc đang trống');

    repo
      ..put(message(2, text: 'Câu hai'))
      ..put(message(3, text: 'Câu ba'));
    timers.tick();
    await tester.pumpAndSettle();
    expect(live('Câu hai'), isTrue, reason: 'hai tin về cùng một lượt');
    expect(live('Câu ba'), isTrue);
    expect(live('Câu đầu'), isFalse, reason: 'đã đọc ở lượt trước');

    repo.onSend = (id, text) async => Ok(message(5, mine: true, text: text, clientId: id, at: threadNow));
    await _type(tester, 'Của mình');
    await tester.tap(_send);
    await tester.pumpAndSettle();
    repo.put(message(4, text: 'Câu bốn'));
    timers.tick();
    await tester.pumpAndSettle();
    expect(live('Câu bốn'), isTrue, reason: 'nằm trên tin mình vừa gửi');
    handle.dispose();
  });

  testWidgets('TC-T136-31: đang chờ máy chủ: khung xương, có nút quay lại, chưa có ô nhập', (tester) async {
    final reply = Completer<Result<ChatThread>>();
    await pumpThread(tester, FakeThreadRepository()..onOpen = (() => reply.future), settle: false);
    expect(find.bySemanticsLabel('Đang tải'), findsOneWidget);
    expect(find.bySemanticsLabel('Quay lại'), findsOneWidget);
    expect(_input, findsNothing);
    reply.complete(const Ok(peerThread));
    await tester.pumpAndSettle();
    expect(_input, findsOneWidget);
  });
}

class _Block extends MockCommunityRepository {
  _Block() : super(latency: Duration.zero);

  Failure? fail;

  @override
  Future<Result<void>> setBlocked(String accountId, bool blocked) async {
    if (fail case final f?) return Err(f);
    return super.setBlocked(accountId, blocked);
  }
}
