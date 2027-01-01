// TASK-196 · Mở cuộc thật từ danh sách, từ tìm; danh sách mới lại khi trở về (§3 FR-T196-2, 3, 4, §10).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/chat/domain/chat_models.dart';
import 'package:travel_connect/features/chat/presentation/chat_list_screen.dart';
import 'package:travel_connect/features/chat/presentation/chat_thread_screen.dart';

import 'chat_harness.dart';
import 'chat_thread_harness.dart' show FakeThreadRepository, messages, recipientGone;

const _gone = 'Người này không còn dùng ứng dụng.';

ChatThreadScreen _screen(WidgetTester tester) => tester.widget<ChatThreadScreen>(find.byType(ChatThreadScreen));

Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Quay lại'));
  await tester.pumpAndSettle();
}

Future<void> _send(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
  await tester.tap(find.bySemanticsLabel('Gửi'));
  await tester.pumpAndSettle();
}

Future<void> _search(WidgetTester tester, String q) async {
  await tester.enterText(find.byType(TextField), q);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

Future<void> _openSearch(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Tìm trong trò chuyện'));
  await tester.pumpAndSettle();
}

const _toBack = [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused];
const _toFront = [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed];

void _lifecycle(WidgetTester tester, List<AppLifecycleState> states) {
  for (final s in states) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
}

ChatSearchHit _hit(Conversation c, String text, {bool isMine = false}) => ChatSearchHit(
      conversation: c,
      messageId: 'm-${c.id}',
      senderName: c.title,
      isMine: isMine,
      text: text,
      createdAt: chatNow.toUtc(),
    );

/// Cuộc của một tin tìm được, chưa biết người kia.
Conversation _bare(String id, String title) =>
    Conversation(id: id, kind: ConversationKind.direct, title: title, participants: const []);

void main() {
  testWidgets('TC-T196-11: chạm cuộc riêng thì mở đúng cuộc, tải tin luôn', (tester) async {
    final threads = FakeThreadRepository(messages: messages(1, 3));
    await pumpChat(tester, threads: threads);
    await tester.tap(find.text('Minh Anh'));
    await tester.pumpAndSettle();
    expect((_screen(tester).thread?.title, _screen(tester).accountId), ('Minh Anh', null));
    expect(_screen(tester).thread?.other?.accountId, isNotNull);
    expect(threads.logOf('open'), isEmpty);
    expect(threads.logOf('load'), hasLength(1));
    expect(find.text('Tin 3'), findsOneWidget);
  });

  testWidgets('TC-T196-12: gửi rồi quay lại thì danh sách lấy lại đúng một lần, dòng đó đổi theo', (tester) async {
    final list = [conversation(1, unread: 1)];
    final repo = ChatRepo(conversations: list);
    await pumpChat(tester, repo: repo, threads: FakeThreadRepository(messages: messages(1, 1)));
    expect(find.text('Tin 1'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    await tester.tap(find.text('Người 1'));
    await tester.pumpAndSettle();
    await _send(tester, 'Chào');
    list[0] = conversation(1, mine: 'Chào');
    expect(repo.lists, hasLength(1));

    await _back(tester);

    expect(repo.lists, hasLength(2));
    expect(find.text('Bạn: Chào'), findsOneWidget);
    expect(find.text('1'), findsNothing);
  });

  testWidgets('Trong lúc lấy lại thì danh sách cũ đứng yên, lỗi thì không báo', (tester) async {
    final repo = ChatRepo(conversations: [conversation(1)]);
    await pumpChat(tester, repo: repo);
    await tester.tap(find.text('Người 1'));
    await tester.pumpAndSettle();
    final hold = repo.holdList = Completer<void>();
    await _back(tester);
    expect(repo.lists, hasLength(2));
    expect(find.text('Người 1'), findsOneWidget);
    expect(find.byKey(const ValueKey('chatSkeleton')), findsNothing);
    repo.fail = const ServerFailure();
    hold.complete();
    await tester.pumpAndSettle();
    expect(find.text('Người 1'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('AC-T196-3: trở về và lấy lại thì giữ chỗ đang cuộn', (tester) async {
    final repo = ChatRepo(conversations: [for (var i = 0; i < 30; i++) conversation(i)]);
    await pumpChat(tester, repo: repo);
    double offset() => tester
        .state<ScrollableState>(
            find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first)
        .position
        .pixels;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    final before = offset();
    expect(before, greaterThan(500));
    await tester.tapAt(tester.getCenter(find.byType(CustomScrollView)));
    await tester.pumpAndSettle();
    expect(find.byType(ChatThreadScreen), findsOneWidget);

    final hold = repo.holdList = Completer<void>();
    await _back(tester);
    expect(repo.lists, hasLength(2));
    expect(offset(), before);
    hold.complete();
    await tester.pumpAndSettle();
    expect(offset(), before);
  });

  testWidgets('TC-T196-13: app từ nền trở lại thì lấy lại một lần; kéo thanh thông báo thì không', (tester) async {
    final repo = ChatRepo();
    await pumpChat(tester, repo: repo);
    _lifecycle(tester, _toBack);
    _lifecycle(tester, _toFront);
    await tester.pumpAndSettle();
    expect(repo.lists, hasLength(2));

    _lifecycle(tester, const [AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await tester.pumpAndSettle();
    expect(repo.lists, hasLength(2));

    await tester.tap(find.text('Minh Anh'));
    await tester.pumpAndSettle();
    _lifecycle(tester, _toBack);
    _lifecycle(tester, _toFront);
    await tester.pumpAndSettle();
    expect(repo.lists, hasLength(2));
  });

  testWidgets('TC-T196-10b: ở cuối danh sách, lấy lại hỏng thì trang tiếp vẫn tự tải', (tester) async {
    final repo = ChatRepo(conversations: [for (var i = 0; i < 35; i++) conversation(i)]);
    await pumpChat(tester, repo: repo);
    final page = repo.holdList = Completer<void>();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -4000));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(repo.lists.last, (null, 30));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    final again = repo.holdList = Completer<void>();
    _lifecycle(tester, _toBack);
    _lifecycle(tester, _toFront);
    await tester.pump();
    expect(repo.lists.last, (null, 0));
    page.complete();
    repo.fail = const OfflineFailure();
    again.complete();
    await tester.idle();
    repo
      ..fail = null
      ..holdList = null;
    await tester.pumpAndSettle();

    expect(repo.lists.last, (null, 30));
    await tester.scrollUntilVisible(find.text('Người 34'), 300, scrollable: find.byType(Scrollable).last);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('TC-T196-14: người kia đã xoá tài khoản thì mở được để đọc, không có ô nhập', (tester) async {
    final repo = ChatRepo(conversations: [
      Conversation(
        id: 'c9',
        kind: ConversationKind.direct,
        title: 'Người dùng đã xoá',
        participants: const [],
        canSend: false,
        lastMessage: LastMessage(preview: 'Tạm biệt', createdAt: chatNow.toUtc()),
      ),
    ]);
    await pumpChat(tester, repo: repo, threads: FakeThreadRepository(messages: messages(1, 2)));
    await tester.tap(find.text('Người dùng đã xoá'));
    await tester.pumpAndSettle();
    expect(find.text('Tin 2'), findsOneWidget);
    expect(find.text(_gone), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('TC-T196-14: mở từ tin không rõ người kia, gửi bị từ chối thì giữ tin, thay ô nhập', (tester) async {
    final repo = ChatRepo()
      ..found = ChatSearchResult(conversations: const [], messages: [_hit(_bare('c7', 'Lan'), 'vé xe')]);
    final threads = FakeThreadRepository(messages: messages(1, 2))
      ..onSend = (_, _) async => const Err(recipientGone);
    await pumpChat(tester, repo: repo, threads: threads);
    await _openSearch(tester);
    await _search(tester, 'vé');
    await tester.tap(find.text('Lan: vé xe'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    await _send(tester, 'Còn vé không?');
    expect(find.text('Còn vé không?'), findsOneWidget);
    expect(find.text(_gone), findsWidgets);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('TC-T196-15: dưới 2 ký tự thì không gọi và bỏ kết quả cũ', (tester) async {
    final repo = ChatRepo();
    await pumpChat(tester, repo: repo);
    await _openSearch(tester);
    await _search(tester, 'a');
    expect(repo.searches, isEmpty);
    await _search(tester, 'an');
    expect(repo.searches, ['an']);
    expect(find.text('Minh Anh'), findsWidgets);
    await _search(tester, 'a ');
    expect(repo.searches, ['an']);
    expect(find.text('Minh Anh'), findsNothing);
  });

  testWidgets('TC-T196-16: chạm một tin thì mở đúng cuộc; quay lại thì cả tìm lẫn danh sách được lấy lại',
      (tester) async {
    final list = [conversation(1, unread: 2), conversation(2)];
    final repo = ChatRepo(conversations: list)
      ..found = ChatSearchResult(
        conversations: const [],
        messages: [_hit(_bare('c-1', 'Người 1'), 'vé tàu'), _hit(_bare('c7', 'Lan'), 'vé xe')],
      );
    await pumpChat(tester, repo: repo);
    await _openSearch(tester);
    await _search(tester, 'vé');

    await tester.tap(find.text('Người 1: vé tàu'));
    await tester.pumpAndSettle();
    expect((_screen(tester).thread?.id, _screen(tester).thread?.other?.accountId), ('c-1', 'u-1'));
    list[0] = conversation(1);
    final hold = repo.holdSearch['vé'] = Completer<void>();
    await _back(tester);
    expect(find.text('Người 1: vé tàu'), findsOneWidget);
    hold.complete();
    await tester.pumpAndSettle();
    expect(repo.searches, ['vé', 'vé']);
    expect(repo.lists, hasLength(2));

    await tester.tap(find.text('Lan: vé xe'));
    await tester.pumpAndSettle();
    expect((_screen(tester).thread?.id, _screen(tester).thread?.title), ('c7', 'Lan'));
    expect(_screen(tester).thread?.other, isNull);
    // Tìm lại hỏng thì giữ kết quả cũ.
    repo.fail = const OfflineFailure();
    await _back(tester);
    expect(find.text('Lan: vé xe'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    await tester.tap(find.bySemanticsLabel('Thôi tìm'));
    await tester.pumpAndSettle();
    expect(find.byType(ChatListScreen), findsOneWidget);
    expect(find.text('Người 1'), findsOneWidget);
    expect(find.text('2'), findsNothing);
  });

  testWidgets('TC-T196-17: tin tìm được ghi "Bạn" hoặc tên người kia', (tester) async {
    final repo = ChatRepo()
      ..found = ChatSearchResult(conversations: const [], messages: [
        _hit(_bare('c1', 'Minh Anh'), 'đi tàu nhé', isMine: true),
        _hit(_bare('c7', 'Lan'), 'đi xe nhé'),
      ]);
    await pumpChat(tester, repo: repo);
    await _openSearch(tester);
    await _search(tester, 'đi');
    expect(find.text('Bạn: đi tàu nhé'), findsOneWidget);
    expect(find.text('Lan: đi xe nhé'), findsOneWidget);
  });
}
