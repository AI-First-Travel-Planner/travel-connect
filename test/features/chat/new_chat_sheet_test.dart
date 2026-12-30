// TASK-135 · Tấm "Nhắn cho ai?" RD-03l (§3 FR-T135-5, §7, §10). TASK-196 · Chọn người thì mở cuộc thật, tải tiếp.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/shell/placeholder_screen.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/features/chat/presentation/chat_thread_screen.dart';
import 'package:travel_connect/features/chat/presentation/widgets/new_chat_sheet.dart';

import 'chat_harness.dart';

Finder _inSheet(Finder what) => find.descendant(of: find.byType(NewChatSheet), matching: what);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Nhắn tin mới'));
  await tester.pumpAndSettle();
}

Future<void> _close(WidgetTester tester) async {
  await tester.tap(_inSheet(find.bySemanticsLabel('Đóng')));
  await tester.pumpAndSettle();
}

/// Tên của cuộc đang mở.
String? _opened(WidgetTester tester) =>
    tester.widget<ChatThreadScreen>(find.byType(ChatThreadScreen)).thread?.title;

/// Tên người trong tấm, bỏ tiêu đề và dòng "@tên".
List<String> _names(WidgetTester tester) => [
      for (final t in tester.widgetList<Text>(_inSheet(find.byType(Text))))
        if (RegExp(r'^\p{Lu}\p{Ll}+ \p{Lu}', unicode: true).hasMatch(t.data!)) t.data!,
    ];

void main() {
  testWidgets('TC-T135-14: ba người quen; theo dõi thêm Nam Phong thì mở lại có thêm', (tester) async {
    final (:container, navigator: _) = await pumpChat(tester);
    await _open(tester);
    expect(find.text('Nhắn cho ai?'), findsOneWidget);
    expect(_names(tester), ['Minh Anh', 'Quốc Huy', 'Thu Hà']);
    for (final u in ['@minhanh', '@quochuy', '@thuha']) {
      expect(_inSheet(find.text(u)), findsOneWidget);
    }
    await _close(tester);
    expect(find.byType(NewChatSheet), findsNothing);

    unawaited(container.read(communityInteractionsProvider.notifier).setFollowing('u-nam-phong', true));
    await tester.pumpAndSettle();
    await _open(tester);
    expect(_names(tester), ['Minh Anh', 'Nam Phong', 'Quốc Huy', 'Thu Hà']);
  });

  testWidgets('TC-T135-15: chọn Thu Hà, chạm đúp chỉ mở một lần, tấm đóng, danh sách không thêm dòng', (tester) async {
    final repo = ChatRepo()..holdOpen = Completer<void>();
    await pumpChat(tester, repo: repo);
    await _open(tester);
    await tester.tap(find.text('Thu Hà'));
    await tester.tap(find.text('Thu Hà'));
    repo.holdOpen!.complete();
    await tester.pumpAndSettle();
    expect(repo.opened, ['u-thu-ha']);
    expect(find.byType(NewChatSheet), findsNothing);
    expect(_opened(tester), 'Thu Hà');
    await tester.tap(find.bySemanticsLabel('Quay lại'));
    await tester.pumpAndSettle();
    expect(find.text('Thu Hà'), findsNothing);
  });

  testWidgets('Đóng tấm khi chưa mở xong thì không nhảy sang cuộc', (tester) async {
    final repo = ChatRepo()..holdOpen = Completer<void>();
    await pumpChat(tester, repo: repo);
    await _open(tester);
    await tester.tap(find.text('Thu Hà'));
    await _close(tester);
    repo.holdOpen!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(PlaceholderScreen), findsNothing);
    expect(find.byType(ChatThreadScreen), findsNothing);
    expect(find.text('Trò chuyện'), findsOneWidget);
  });

  testWidgets('Đóng tấm khi chưa mở xong, mở lại thì chọn được người khác', (tester) async {
    final repo = ChatRepo()..holdOpen = Completer<void>();
    await pumpChat(tester, repo: repo);
    await _open(tester);
    await tester.tap(find.text('Thu Hà'));
    await _close(tester);
    final late = repo.holdOpen!;
    repo.holdOpen = Completer<void>();
    await _open(tester);
    await tester.tap(_inSheet(find.text('Minh Anh')));
    expect(repo.opened, ['u-thu-ha', 'u-minh-anh']);
    // Lời gọi của lần trước về muộn không mở khoá cho lần đang chờ.
    late.complete();
    await tester.pump();
    await tester.tap(_inSheet(find.text('Minh Anh')));
    expect(repo.opened, ['u-thu-ha', 'u-minh-anh']);
    repo.holdOpen!.complete();
    await tester.pumpAndSettle();
    expect(_opened(tester), 'Minh Anh');
  });

  testWidgets('TC-T135-16: không mở được thì giữ tấm, báo câu của máy chủ, chọn lại được', (tester) async {
    final repo = ChatRepo()
      ..failOpen = const ApiFailure(code: 'PROFILE_NOT_FOUND', messageVi: 'Không tìm thấy người này.');
    await pumpChat(tester, repo: repo);
    await _open(tester);
    await tester.tap(find.text('Thu Hà'));
    await tester.pumpAndSettle();
    expect(find.byType(NewChatSheet), findsOneWidget);
    expect(_inSheet(find.text('Không tìm thấy người này.')), findsOneWidget);
    repo.failOpen = null;
    await tester.tap(find.text('Minh Anh').last);
    await tester.pumpAndSettle();
    expect(repo.opened, ['u-thu-ha', 'u-minh-anh']);
    expect(_opened(tester), 'Minh Anh');
  });

  testWidgets('TC-T135-17: người đang bị chặn không có trong tấm', (tester) async {
    final (:container, navigator: _) = await pumpChat(tester);
    unawaited(container.read(communityInteractionsProvider.notifier).setBlocked('u-quoc-huy', true));
    await tester.pumpAndSettle();
    await _open(tester);
    expect(_names(tester), ['Minh Anh', 'Thu Hà']);
  });

  testWidgets('Không có ai thì ghi "Chưa có ai để nhắn"; lỗi thì có Thử lại', (tester) async {
    final repo = ChatRepo(isBlocked: (_) => true);
    await pumpChat(tester, repo: repo);
    await _open(tester);
    expect(find.text('Chưa có ai để nhắn'), findsOneWidget);
    await _close(tester);
    repo.fail = const OfflineFailure();
    await _open(tester);
    expect(_inSheet(find.text('Thử lại')), findsOneWidget);
    // Tấm vẫn là tấm, không phình kín màn.
    expect(tester.getTopLeft(find.text('Nhắn cho ai?')).dy, greaterThan(300));
    repo.fail = null;
    await tester.tap(_inSheet(find.text('Thử lại')));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có ai để nhắn'), findsOneWidget);
  });

  testWidgets('TC-T196-18: 60 người: trang đầu 50, trang hai lỗi thì có Thử lại, đủ 60 không trùng', (tester) async {
    final repo = ChatRepo(people: [
      for (var i = 0; i < 60; i++) AuthorRef(accountId: 'p$i', displayName: 'Bạn Số $i', username: 'ban$i'),
    ])
      ..failMorePeople = const NetworkFailure();
    await pumpChat(tester, repo: repo);
    await _open(tester);
    expect(repo.peopleOffsets, [0]);
    final list = _inSheet(find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(_inSheet(find.text('Thử lại')), 400, scrollable: list);
    expect(_inSheet(find.text('Bạn Số 49')), findsOneWidget);
    expect(find.text('Chưa tải được thêm cuộc trò chuyện.'), findsNothing);
    expect(repo.peopleOffsets, [0, 50]);
    repo.failMorePeople = null;
    await tester.ensureVisible(_inSheet(find.text('Thử lại')));
    await tester.pumpAndSettle();
    await tester.tap(_inSheet(find.text('Thử lại')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Bạn Số 59'), 400, scrollable: list);
    expect(_inSheet(find.text('Thử lại')), findsNothing);
    expect(repo.peopleOffsets, [0, 50, 50]);
  });

  testWidgets('Đang tải trang tiếp mà mở cuộc hỏng, đọc lại cũng hỏng thì có Thử lại, không kẹt vòng quay',
      (tester) async {
    final repo = ChatRepo(people: [
      for (var i = 0; i < 60; i++) AuthorRef(accountId: 'p$i', displayName: 'Bạn Số $i', username: 'ban$i'),
    ])
      ..holdMorePeople = Completer<void>()
      ..failOpen = const ServerFailure();
    await pumpChat(tester, repo: repo);
    await _open(tester);
    final list = _inSheet(find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(_inSheet(find.byType(CircularProgressIndicator)), 400, scrollable: list);
    expect(repo.peopleOffsets, [0, 50]);

    repo.fail = const OfflineFailure();
    await tester.tap(_inSheet(find.text('Bạn Số 49')));
    final late = repo.holdMorePeople!;
    repo.holdMorePeople = null;
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // Trang hai về sau lượt đọc lại nên bị bỏ.
    late.complete();
    await tester.pump(const Duration(seconds: 1));
    expect(_inSheet(find.byType(CircularProgressIndicator)), findsNothing);
    expect(_inSheet(find.text('Thử lại')), findsOneWidget);

    repo.fail = null;
    ScaffoldMessenger.of(tester.element(_inSheet(find.text('Thử lại')))).clearSnackBars();
    await tester.pumpAndSettle();
    await tester.tap(_inSheet(find.text('Thử lại')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Bạn Số 59'), 400, scrollable: list);
  });

  testWidgets('Tải lỗi thì nút Thử lại nằm trên thanh điều hướng của máy', (tester) async {
    tester.view.padding = const FakeViewPadding(bottom: 48 * 3);
    final repo = ChatRepo();
    await pumpChat(tester, repo: repo);
    repo.fail = const OfflineFailure();
    await _open(tester);
    final retry = find.ancestor(of: _inSheet(find.text('Thử lại')), matching: find.byType(AppButton));
    expect(tester.getBottomLeft(retry).dy, lessThanOrEqualTo(844 - 48));
  });

  testWidgets('TC-T135-23: tấm ở cỡ chữ 130%, rộng 360 không tràn', (tester) async {
    for (final brightness in Brightness.values) {
      await pumpChat(tester, width: 360, textScale: 1.3, brightness: brightness);
      await _open(tester);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tester.pumpWidget(const SizedBox());
    }
  });
}
