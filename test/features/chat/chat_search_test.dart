// TASK-135 · Tìm trong trò chuyện RD-03m (§3 FR-T135-4, §7, §10).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/shell/placeholder_screen.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/chat/presentation/chat_list_screen.dart';
import 'package:travel_connect/features/chat/presentation/widgets/conversation_row.dart';

import 'chat_harness.dart';

const _pause = Duration(milliseconds: 300);

List<String> _rows(WidgetTester tester) =>
    [for (final r in tester.widgetList<ChatRow>(find.byType(ChatRow))) r.title];

Future<void> _openSearch(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Tìm trong trò chuyện'));
  await tester.pumpAndSettle();
}

Future<void> _find(WidgetTester tester, String q) async {
  await tester.enterText(find.byType(TextField), q);
  await tester.pump(_pause);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Mở ô tìm: con trỏ nằm sẵn, chưa gõ thì trống, tối đa 40 ký tự', (tester) async {
    final repo = ChatRepo();
    await pumpChat(tester, repo: repo);
    await _openSearch(tester);
    expect(tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus, isTrue);
    expect(find.text('Tìm tên hoặc tin nhắn'), findsOneWidget);
    expect(_rows(tester), isEmpty);
    await _find(tester, 'a' * 50);
    expect(repo.searches, ['a' * 40]);
  });

  testWidgets('TC-T135-9: "minh anh" ra hai nhóm kết quả', (tester) async {
    await pumpChat(tester);
    await _openSearch(tester);
    await _find(tester, 'minh anh');
    expect(find.text('Cuộc trò chuyện'), findsOneWidget);
    expect(find.text('Tin nhắn'), findsOneWidget);
    expect(_rows(tester), ['Minh Anh', 'Vũng Tàu']);
    expect(find.text('Thu Hà: Chuyến sau rủ thêm Minh Anh nhé'), findsOneWidget);
    expect(find.text('8 thg 11'), findsOneWidget);
  });

  testWidgets('TC-T135-10: tin hôm nay ghi Hôm nay, không có nhóm cuộc khi không khớp tên', (tester) async {
    await pumpChat(tester);
    await _openSearch(tester);
    await _find(tester, 'SON TRA');
    expect(find.text('Cuộc trò chuyện'), findsNothing);
    expect(find.text('Minh Anh: Ngày cuối mình ghé Sơn Trà nhé, đường đẹp lắm'), findsOneWidget);
    expect(find.text('Hôm nay'), findsOneWidget);
  });

  testWidgets('TC-T135-11: ngừng gõ 300 ms mới tìm; toàn khoảng trắng thì không gọi', (tester) async {
    final repo = ChatRepo();
    await pumpChat(tester, repo: repo);
    await _openSearch(tester);
    await tester.enterText(find.byType(TextField), 'mi');
    await tester.pump(const Duration(milliseconds: 200));
    await _find(tester, 'minh');
    expect(repo.searches, ['minh']);
    await _find(tester, '   ');
    expect(repo.searches, ['minh']);
    expect(_rows(tester), isEmpty);
    expect(find.text('Không tìm thấy'), findsNothing);
  });

  testWidgets('TC-T135-12: kết quả cũ về muộn bị bỏ', (tester) async {
    final repo = ChatRepo()..holdSearch['son'] = Completer<void>();
    await pumpChat(tester, repo: repo);
    await _openSearch(tester);
    await tester.enterText(find.byType(TextField), 'son');
    await tester.pump(_pause);
    await _find(tester, 'minh anh');
    repo.holdSearch['son']!.complete();
    await tester.pumpAndSettle();
    expect(repo.searches, ['son', 'minh anh']);
    expect(_rows(tester), ['Minh Anh', 'Vũng Tàu']);
  });

  testWidgets('TC-T135-13: không thấy; Thôi tìm hoặc nút lùi về danh sách, giữ thẻ đang chọn', (tester) async {
    await pumpChat(tester);
    await tester.tap(find.widgetWithText(Tab, 'Nhóm'));
    await tester.pumpAndSettle();
    await _openSearch(tester);
    await _find(tester, 'zzzz');
    expect(find.text('Không tìm thấy'), findsOneWidget);
    expect(find.text('Thử một tên hoặc từ khác nhé.'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Thôi tìm'));
    await tester.pumpAndSettle();
    expect(_rows(tester), ['Đà Nẵng', 'Vũng Tàu']);

    await _openSearch(tester);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
    expect(find.text('Không tìm thấy'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ChatListScreen), findsOneWidget);
    expect(_rows(tester), ['Đà Nẵng', 'Vũng Tàu']);
  });

  testWidgets('Tìm lỗi có Thử lại, giữ chữ đang gõ', (tester) async {
    final repo = ChatRepo();
    await pumpChat(tester, repo: repo);
    await _openSearch(tester);
    repo.fail = const NetworkFailure();
    await _find(tester, 'minh anh');
    expect(find.text('minh anh'), findsOneWidget);
    repo.fail = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('minh anh'), findsOneWidget);
    expect(_rows(tester), ['Minh Anh', 'Vũng Tàu']);
  });

  testWidgets('TC-T135-17: đang tìm mà chặn thì kết quả tải lại', (tester) async {
    final (:container, navigator: _) = await pumpChat(tester);
    await _openSearch(tester);
    await _find(tester, 'quoc huy');
    expect(_rows(tester), ['Quốc Huy']);
    unawaited(container.read(communityInteractionsProvider.notifier).setBlocked('u-quoc-huy', true));
    await tester.pumpAndSettle();
    expect(_rows(tester), isEmpty);
    expect(find.text('Không tìm thấy'), findsOneWidget);
  });

  testWidgets('TC-T135-22: hết phiên thì chữ và kết quả tìm cũ mất', (tester) async {
    final (:container, navigator: _) = await pumpChat(tester);
    await _openSearch(tester);
    await _find(tester, 'minh anh');
    container.invalidate(communitySessionProvider);
    await tester.pumpAndSettle();
    expect(find.text('minh anh'), findsNothing);
    expect(find.text('Thu Hà: Chuyến sau rủ thêm Minh Anh nhé'), findsNothing);
  });

  testWidgets('TC-T135-19: chạm một tin trong kết quả mở màn chờ RD-03b', (tester) async {
    await pumpChat(tester);
    await _openSearch(tester);
    await _find(tester, 'son tra');
    await tester.tap(find.byType(ChatRow));
    await tester.pumpAndSettle();
    expect(tester.widget<PlaceholderScreen>(find.byType(PlaceholderScreen)).code, 'RD-03b');
  });

  testWidgets('TC-T135-23: tìm ở cỡ chữ 130%, rộng 360 không tràn', (tester) async {
    for (final brightness in Brightness.values) {
      await pumpChat(tester, width: 360, textScale: 1.3, brightness: brightness);
      await _openSearch(tester);
      await _find(tester, 'minh anh');
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await _find(tester, 'zzzz');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
