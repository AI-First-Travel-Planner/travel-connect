// TASK-197 · TC-T197-17 đến 27, 29: menu của tin, tim, trả lời, thu hồi, sao chép (RD-03h, RD-03i).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/features/chat/domain/chat_thread.dart';
import 'package:travel_connect/features/chat/presentation/chat_thread_screen.dart';
import 'package:travel_connect/features/chat/presentation/widgets/message_bubble.dart';
import 'package:travel_connect/features/chat/presentation/widgets/message_menu.dart';
import 'package:travel_connect/features/chat/presentation/widgets/reply_bar.dart';

import 'chat_thread_harness.dart';

final _send = find.byTooltip('Gửi');
final _input = find.byType(TextField);
final _heart = find.descendant(of: find.byType(MessageBubble), matching: find.byIcon(AppIcons.heartFill));
final _dialog = find.text('Thu hồi tin nhắn này?');

Finder _bubble(String text) => find.widgetWithText(MessageBubble, text);
Finder _inBar(String text) => find.descendant(of: find.byType(ReplyBar), matching: find.text(text));

/// Các mục của menu đang mở, theo thứ tự.
List<String> _items(WidgetTester tester) => [
      for (final text in tester.widgetList<Text>(find.descendant(
        of: find.byWidgetPredicate((w) => w is PopupMenuItem),
        matching: find.byType(Text),
      )))
        text.data!,
    ];

Future<void> _open(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> _pick(WidgetTester tester, String text, String item) async {
  await _open(tester, text);
  await tester.tap(find.text(item));
  await tester.pumpAndSettle();
}

/// Bấm "Thu hồi" trong hộp thoại hỏi lại. Dùng `pump` để xem được lúc đang chờ máy chủ.
Future<void> _confirmRecall(WidgetTester tester) async {
  expect(_dialog, findsOneWidget);
  await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Thu hồi')));
  await tester.pumpAndSettle();
}

/// Bộ nhớ tạm của máy trong lúc test.
List<String> _clipboard(WidgetTester tester) {
  final copied = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') copied.add((call.arguments as Map)['text'] as String);
    return null;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
  return copied;
}

void main() {
  group('TC-T197-17: menu của một tin', () {
    testWidgets('tin của người kia, của mình, tin ảnh không chữ', (tester) async {
      await pumpThread(
        tester,
        FakeThreadRepository(messages: [
          message(1, text: 'Đi không?'),
          message(2, mine: true, text: 'Đi'),
          message(3, kind: ThreadMessageKind.image),
        ]),
      );
      for (final (text, items) in [
        ('Đi không?', ['Thả tim', 'Trả lời', 'Sao chép']),
        ('Đi', ['Thả tim', 'Trả lời', 'Sao chép', 'Thu hồi']),
        ('Đã gửi một ảnh', ['Thả tim', 'Trả lời']),
      ]) {
        await _open(tester, text);
        expect(_items(tester), items);
        await tester.tapAt(const Offset(4, 4));
        await tester.pumpAndSettle();
        expect(_items(tester), isEmpty);
      }
    });

    testWidgets('tin đã thu hồi, ẩn vì chặn, đang gửi, chưa gửi được: không có menu', (tester) async {
      final repo = FakeThreadRepository(messages: [message(1, recalled: true), message(2, hidden: true)]);
      final reply = Completer<Result<ThreadMessage>>();
      repo.onSend = (_, _) => reply.future;
      await pumpThread(tester, repo);
      await tester.enterText(_input, 'Chào');
      await tester.pump();
      await tester.tap(_send);
      await tester.pumpAndSettle();
      for (final text in ['Tin nhắn đã thu hồi', 'Tin nhắn từ người bạn đã chặn', 'Chào']) {
        await _open(tester, text);
        expect(_items(tester), isEmpty, reason: text);
      }
      reply.complete(const Err(OfflineFailure()));
      await tester.pumpAndSettle();
      await _open(tester, 'Chào');
      expect(_items(tester), isEmpty, reason: 'chưa gửi được');
    });

    for (final item in ['Sao chép', 'Trả lời', 'Thả tim']) {
      testWidgets('tin bị thu hồi khi menu đang mở, chọn "$item" thì không làm gì', (tester) async {
        final copied = _clipboard(tester);
        final timers = ManualTimers();
        final repo = FakeThreadRepository(messages: [message(1, text: 'Đi không?')]);
        await pumpThread(tester, repo, timers: timers);
        // Lượt bù đã gọi trước lúc mở menu, về trong lúc menu đang mở.
        final late = Completer<Result<ThreadPage>>();
        repo.onMessages = (_, _) => late.future;
        timers.tick();
        await _open(tester, 'Đi không?');
        repo.acceptRecall('m1');
        late.complete(Ok(repo.page(since: 1)));
        repo.onMessages = null;
        await tester.pumpAndSettle();
        await tester.tap(find.text(item));
        await tester.pumpAndSettle();

        expect(find.text('Tin nhắn đã thu hồi'), findsOneWidget);
        expect(copied, isEmpty);
        expect(find.byType(ReplyBar), findsNothing);
        expect(repo.logOf('heart'), isEmpty);
        expect(find.byType(SnackBar), findsNothing);
      });
    }
  });

  testWidgets('TC-T197-18: người kia đã xoá tài khoản thì không có Trả lời', (tester) async {
    await pumpThread(
      tester,
      FakeThreadRepository(
        messages: [message(1, text: 'Đi không?'), message(2, mine: true, text: 'Đi')],
        thread: const ChatThread(id: 'c1', title: 'Người dùng', canSend: false),
      ),
    );
    await _open(tester, 'Đi không?');
    expect(_items(tester), ['Thả tim', 'Sao chép']);
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    await _open(tester, 'Đi');
    expect(_items(tester), ['Thả tim', 'Sao chép', 'Thu hồi']);
  });

  group('Tim', () {
    testWidgets('TC-T197-19: thả tim, bỏ tim; các tin khác không xê dịch', (tester) async {
      final repo = FakeThreadRepository(messages: messages(1, 3));
      await pumpThread(tester, repo);
      final tops = [for (var i = 1; i <= 3; i++) tester.getTopLeft(find.text('Tin $i')).dy];
      await _pick(tester, 'Tin 2', 'Thả tim');
      expect(find.descendant(of: _bubble('Tin 2'), matching: _heart), findsOneWidget);
      expect([for (var i = 1; i <= 3; i++) tester.getTopLeft(find.text('Tin $i')).dy], tops);

      await _open(tester, 'Tin 2');
      expect(_items(tester).first, 'Bỏ tim');
      await tester.tap(find.text('Bỏ tim'));
      await tester.pumpAndSettle();
      expect(_heart, findsNothing);
      expect(repo.log.where((l) => l.endsWith('heart m2')), ['heart m2', 'unheart m2']);
    });

    testWidgets('TC-T197-19: 1 tim không có số, 3 tim có số', (tester) async {
      await pumpThread(tester, FakeThreadRepository(messages: [message(1, hearts: 1), message(2, hearts: 3)]));
      expect(_heart, findsNWidgets(2));
      expect(find.descendant(of: _bubble('Tin 1'), matching: find.text('1')), findsNothing);
      expect(find.descendant(of: _bubble('Tin 2'), matching: find.text('3')), findsOneWidget);
    });

    for (final (failure, text) in [
      (messageRecalled, 'Tin nhắn này đã được thu hồi.'),
      (const OfflineFailure(), 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'),
    ]) {
      testWidgets('TC-T197-20: thả tim hỏng, $text', (tester) async {
        final repo = FakeThreadRepository(messages: messages(1, 3))..onHeart = (_, _) async => Err(failure);
        await pumpThread(tester, repo);
        await _pick(tester, 'Tin 3', 'Thả tim');
        expect(_heart, findsNothing);
        expect(find.text(text), findsOneWidget);
        expect(tester.getRect(find.byType(SnackBar)).bottom, lessThanOrEqualTo(tester.getRect(_input).top));
      });
    }
  });

  group('Trả lời', () {
    testWidgets('TC-T197-21: thanh trả lời, con trỏ trong ô nhập, Thôi trả lời giữ chữ đang gõ', (tester) async {
      await pumpThread(
        tester,
        FakeThreadRepository(messages: [
          message(1, text: 'Đi không?'),
          message(2, mine: true, text: 'Đi'),
          message(3, kind: ThreadMessageKind.place, placeName: 'Bà Nà'),
        ]),
      );
      await tester.enterText(_input, 'Chào');
      await tester.pump();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();

      await _pick(tester, 'Đi không?', 'Trả lời');
      expect(_inBar('Trả lời Minh Anh'), findsOneWidget);
      expect(_inBar('Đi không?'), findsOneWidget);
      expect(tester.widget<TextField>(_input).focusNode!.hasFocus, isTrue);
      await tester.tap(find.bySemanticsLabel('Thôi trả lời'));
      await tester.pumpAndSettle();
      expect(find.byType(ReplyBar), findsNothing);
      expect(tester.widget<TextField>(_input).controller!.text, 'Chào');

      await _pick(tester, 'Đi', 'Trả lời');
      expect(_inBar('Trả lời Bạn'), findsOneWidget);
      await _pick(tester, 'Đã gửi Bà Nà', 'Trả lời');
      expect(_inBar('Đã gửi Bà Nà'), findsOneWidget);
      expect(find.byType(ReplyBar), findsOneWidget);
    });

    testWidgets('TC-T197-22: tin đang gửi có dòng trích ngay, xong vẫn đúng một dòng', (tester) async {
      final repo = FakeThreadRepository(messages: [message(1, text: 'Đi không?')]);
      final reply = Completer<Result<ThreadMessage>>();
      late String clientId;
      repo.onSend = (id, _) {
        clientId = id;
        return reply.future;
      };
      await pumpThread(tester, repo);
      await _pick(tester, 'Đi không?', 'Trả lời');
      await tester.enterText(_input, 'Ừ');
      await tester.pump();
      await tester.tap(_send);
      await tester.pump();
      final quote = find.descendant(of: _bubble('Ừ'), matching: find.text('Minh Anh: Đi không?'));
      expect(quote, findsOneWidget);
      expect(find.byType(ReplyBar), findsNothing);

      reply.complete(Ok(repo.accept(clientId, 'Ừ', replyTo: 'm1')));
      await tester.pumpAndSettle();
      expect(find.text('Đang gửi'), findsNothing);
      expect(quote, findsOneWidget);
      expect(find.text('Minh Anh: Đi không?'), findsOneWidget);
    });

    testWidgets('TC-T197-23: tên trong dòng trích ở cuộc riêng', (tester) async {
      await pumpThread(
        tester,
        FakeThreadRepository(messages: [
          message(1, text: 'a', reply: quoteOf(message(90, mine: true, text: 'Của mình'))),
          message(2, text: 'b', reply: quoteOf(message(91, text: 'Của bạn ấy'))),
          message(3, text: 'c', reply: quoteOf(message(92, text: 'Không rõ ai'), senderId: null)),
          message(4, text: 'd', reply: quoteOf(message(93, recalled: true))),
        ]),
      );
      expect(find.text('Bạn: Của mình'), findsOneWidget);
      expect(find.text('Minh Anh: Của bạn ấy'), findsOneWidget);
      expect(find.text('Người dùng đã xoá: Không rõ ai'), findsOneWidget);
      expect(find.text('Minh Anh: Tin nhắn đã thu hồi'), findsOneWidget);
    });

    testWidgets('TC-T197-23: tên trong dòng trích ở nhóm', (tester) async {
      const quang = AuthorRef(accountId: 'a3', displayName: 'Quang');
      await pumpThread(
        tester,
        FakeThreadRepository(
          thread: const ChatThread(
            id: 'g1',
            title: 'Đà Nẵng',
            isGroup: true,
            members: [AuthorRef(accountId: 'a2', displayName: 'Hà Trần')],
          ),
          messages: [
            message(1, text: 'a', sender: quang, reply: quoteOf(message(90, text: 'Từ Hà'), senderId: 'a2')),
            message(2, text: 'b', sender: quang, reply: quoteOf(message(91, text: 'Từ Quang'), senderId: 'a3')),
            message(3, text: 'c', sender: quang, reply: quoteOf(message(92, text: 'Từ ai đó'), senderId: 'a9')),
          ],
        ),
        screen: const ChatThreadScreen.trip('t1'),
      );
      expect(find.text('Hà Trần: Từ Hà'), findsOneWidget);
      expect(find.text('Quang: Từ Quang'), findsOneWidget);
      expect(find.text('Từ ai đó'), findsOneWidget);
    });
  });

  group('Thu hồi', () {
    testWidgets('TC-T197-24: đang thu hồi thì mờ và không mở menu; xong thì báo, không có Hoàn tác', (tester) async {
      final repo = FakeThreadRepository(messages: [message(1), message(2, mine: true, text: 'Đi')]);
      final reply = Completer<Result<ThreadMessage>>();
      repo.onRecall = (_) => reply.future;
      await pumpThread(tester, repo);
      await _pick(tester, 'Đi', 'Thu hồi');
      await _confirmRecall(tester);
      expect(tester.widget<MessageBubble>(_bubble('Đi')).sending, isTrue);
      await _open(tester, 'Đi');
      expect(_items(tester), isEmpty);

      reply.complete(Ok(repo.acceptRecall('m2')));
      await tester.pumpAndSettle();
      expect(find.text('Tin nhắn đã thu hồi'), findsOneWidget);
      expect(find.text('Đã thu hồi tin nhắn'), findsOneWidget);
      expect(find.text('Hoàn tác'), findsNothing);
    });

    testWidgets('TC-T197-24: hỏng thì tin như cũ, có lý do', (tester) async {
      final repo = FakeThreadRepository(messages: [message(1, mine: true, text: 'Đi')])
        ..onRecall = (_) async => const Err(OfflineFailure());
      await pumpThread(tester, repo);
      await _pick(tester, 'Đi', 'Thu hồi');
      await _confirmRecall(tester);
      expect(tester.widget<MessageBubble>(_bubble('Đi')).sending, isFalse);
      expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
    });

    testWidgets('TC-T197-29: hỏi lại; Huỷ hoặc chạm ra ngoài thì giữ tin, chưa gọi máy chủ', (tester) async {
      final repo = FakeThreadRepository(messages: [message(1, mine: true, text: 'Đi')]);
      await pumpThread(tester, repo);
      await _pick(tester, 'Đi', 'Thu hồi');
      expect(_dialog, findsOneWidget);
      await tester.tap(find.text('Huỷ'));
      await tester.pumpAndSettle();
      await _pick(tester, 'Đi', 'Thu hồi');
      expect(_dialog, findsOneWidget);
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();

      expect(_dialog, findsNothing);
      expect(repo.logOf('recall'), isEmpty);
      expect(find.text('Đi'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('TC-T197-29: tin đã bị thu hồi từ máy khác khi đang hỏi lại thì không gọi nữa', (tester) async {
      final timers = ManualTimers();
      final repo = FakeThreadRepository(messages: [message(1, mine: true, text: 'Đi')]);
      await pumpThread(tester, repo, timers: timers);
      // Lượt bù đã gọi trước lúc mở menu, về khi hộp thoại đang mở.
      final late = Completer<Result<ThreadPage>>();
      repo.onMessages = (_, _) => late.future;
      timers.tick();
      await _pick(tester, 'Đi', 'Thu hồi');
      expect(_dialog, findsOneWidget);
      repo.acceptRecall('m1');
      late.complete(Ok(repo.page(since: 1)));
      repo.onMessages = null;
      await tester.pumpAndSettle();
      await _confirmRecall(tester);

      expect(repo.logOf('recall'), isEmpty);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Tin nhắn đã thu hồi'), findsOneWidget);
    });
  });

  testWidgets('TC-T197-25: sao chép đúng chữ của tin, không kèm câu thay thế', (tester) async {
    final copied = _clipboard(tester);
    await pumpThread(
      tester,
      FakeThreadRepository(
        messages: [message(1, kind: ThreadMessageKind.place, placeName: 'Bà Nà', text: 'Đi không?')],
      ),
    );
    await _pick(tester, 'Đi không?', 'Sao chép');
    expect(copied, ['Đi không?']);
    expect(find.text('Đã sao chép'), findsOneWidget);
  });

  group('TC-T197-26: khung 360, chữ 130%', () {
    for (final brightness in Brightness.values) {
      testWidgets('không tràn, vùng chạm đủ 48, menu nằm trọn trong màn, ${brightness.name}', (tester) async {
        final repo = FakeThreadRepository(
          thread: ChatThread(id: 'c1', title: 'Nguyễn Hoàng Minh Anh ' * 4, other: peerThread.other),
          messages: [
            message(1, text: 'a' * 200, reply: quoteOf(message(90, text: 'b' * 80))),
            message(2, text: 'Tin 12 tim', hearts: 12),
            message(3, mine: true, text: 'Ừ', reply: quoteOf(message(90, text: 'b' * 80)), hearts: 1),
          ],
        );
        await pumpThread(tester, repo, width: 360, textScale: 1.3, brightness: brightness);
        expect(tester.getSize(_bubble('Tin 12 tim')).height, greaterThanOrEqualTo(48));
        await _open(tester, 'Ừ');
        final menu = tester.getRect(find.ancestor(of: find.text('Thu hồi'), matching: find.byType(Material)).first);
        expect(menu.left, greaterThanOrEqualTo(0));
        expect(menu.top, greaterThanOrEqualTo(0));
        expect(menu.right, lessThanOrEqualTo(360));
        expect(menu.bottom, lessThanOrEqualTo(844));
        for (final item in find.byWidgetPredicate((w) => w is PopupMenuItem).evaluate()) {
          expect(item.size!.height, greaterThanOrEqualTo(48));
        }
        await tester.tap(find.text('Thu hồi'));
        await tester.pumpAndSettle();
        expect(_dialog, findsOneWidget);
        await tester.tap(find.text('Huỷ'));
        await tester.pumpAndSettle();

        await _pick(tester, 'Tin 12 tim', 'Trả lời');
        expect(find.byType(ReplyBar), findsOneWidget);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      });
    }

    testWidgets('bàn phím đóng khi menu mở: menu vẫn sát dưới tin', (tester) async {
      await pumpThread(tester, FakeThreadRepository(messages: messages(1, 30)), width: 360, textScale: 1.3);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      const text = 'Tin 27';
      await tester.tap(find.text(text));
      await tester.pump();
      for (final bottom in [200.0, 100.0, 0.0]) {
        tester.view.viewInsets = FakeViewPadding(bottom: bottom * 3);
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();

      final bubble = tester.getRect(_bubble(text));
      final first = tester.getRect(find.byWidgetPredicate((w) => w is PopupMenuItem<MessageAction>).first);
      expect(first.top, greaterThanOrEqualTo(bubble.bottom));
      expect(first.top - bubble.bottom, lessThan(24));
    });
  });

  testWidgets('TC-T197-27: trình đọc màn hình', (tester) async {
    final handle = tester.ensureSemantics();
    final at = DateTime(2026, 12, 30, 8, 5);
    await pumpThread(
      tester,
      FakeThreadRepository(messages: [
        message(1, text: 'Đi không?', at: at),
        message(2, mine: true, text: 'Đi', at: at, hearts: 2, reply: quoteOf(message(1, text: 'Đi không?'))),
        message(3, recalled: true, at: at),
      ]),
    );
    SemanticsNode node(String label) => tester.getSemantics(find.bySemanticsLabel(label));

    expect(
      node('Minh Anh: Đi không?, 08:05'),
      isSemantics(isButton: true, hasTapAction: true, onTapHint: 'mở thao tác với tin nhắn'),
    );
    expect(
      node('Bạn: trả lời Minh Anh: Đi không?. Đi, 08:05, 2 lượt thả tim'),
      isSemantics(isButton: true, hasTapAction: true),
    );
    expect(node('Minh Anh: Tin nhắn đã thu hồi, 08:05'), isSemantics(isButton: false, hasTapAction: false));

    await _pick(tester, 'Đi không?', 'Trả lời');
    expect(node('Trả lời Minh Anh\nĐi không?'), isSemantics(isLiveRegion: true));
    handle.dispose();
  });
}
