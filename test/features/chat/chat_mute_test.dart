// TASK-239 · Tắt, bật lại thông báo của một cuộc từ tấm Thông tin (RD-03, chat-api §2.9).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/chat/presentation/chat_thread_screen.dart';

import 'chat_thread_harness.dart';

FakeThreadRepository _repo({required bool muted}) =>
    FakeThreadRepository(messages: messages(1, 1), thread: peerThread.withMuted(muted));

bool _isOn(WidgetTester tester) => tester.widget<Switch>(find.byType(Switch)).value;

Future<void> _openInfo(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Thông tin'));
  await tester.pumpAndSettle();
}

Future<void> _toggle(WidgetTester tester) async {
  await tester.tap(find.byType(Switch));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tắt rồi bật lại: gọi máy chủ theo đúng thứ tự, mở lại tấm vẫn đúng', (tester) async {
    final repo = _repo(muted: false);
    await pumpThread(tester, repo);
    await _openInfo(tester);
    expect(find.text('Tin mới vẫn vào, không rung máy'), findsOneWidget);
    expect(_isOn(tester), isFalse);

    await _toggle(tester);
    expect(_isOn(tester), isTrue);
    Navigator.of(tester.element(find.byType(Switch))).pop();
    await tester.pumpAndSettle();
    await _openInfo(tester);
    expect(_isOn(tester), isTrue);

    await _toggle(tester);
    expect(_isOn(tester), isFalse);
    expect([...repo.logOf('mute'), ...repo.logOf('unmute')], ['mute', 'unmute']);
  });

  testWidgets('hỏng thì trả công tắc về như cũ và báo trong tấm', (tester) async {
    final answer = Completer<Result<void>>();
    final repo = _repo(muted: true)..onMute = (_) => answer.future;
    await pumpThread(tester, repo);
    await _openInfo(tester);
    await _toggle(tester);
    expect(_isOn(tester), isFalse);

    answer.complete(const Err(rateLimited));
    await tester.pumpAndSettle();
    expect(_isOn(tester), isTrue);
    expect(find.text((rateLimited as Failure).displayMessage!), findsOneWidget);
  });

  testWidgets('chưa biết trạng thái thì không có nút Thông tin', (tester) async {
    await pumpThread(
      tester,
      FakeThreadRepository(messages: messages(1, 1)),
      screen: const ChatThreadScreen.thread(peerThread),
    );
    expect(find.bySemanticsLabel('Thông tin'), findsNothing);
  });
}
