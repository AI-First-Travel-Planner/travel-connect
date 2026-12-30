// TASK-135 · Màn danh sách RD-03, 03n: dòng cuộc, thẻ, trạng thái, đường đi, cỡ chữ (§3, §4, §10).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/shell/placeholder_screen.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/features/chat/presentation/chat_list_screen.dart';
import 'package:travel_connect/features/chat/presentation/chat_search_view.dart';
import 'package:travel_connect/features/chat/presentation/widgets/conversation_row.dart';

import 'chat_harness.dart';

/// Tên các dòng theo thứ tự từ trên xuống.
List<String> _rows(WidgetTester tester) =>
    [for (final r in tester.widgetList<ChatRow>(find.byType(ChatRow))) r.title];

Finder _row(String title) => find.byWidgetPredicate((w) => w is ChatRow && w.title == title);
Finder _in(String title, Finder what) => find.descendant(of: _row(title), matching: what);

Future<void> _tab(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.widgetWithText(Tab, label));
  await tester.tap(find.widgetWithText(Tab, label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('TC-T135-1: La Cà ở đầu rồi các cuộc theo tin mới nhất', (tester) async {
    await pumpChat(tester);
    expect(find.text('Trò chuyện'), findsOneWidget);
    expect(_rows(tester), ['La Cà', 'Quốc Huy', 'Đà Nẵng', 'Minh Anh', 'Vũng Tàu']);
    expect(find.text('Trợ lý AI của riêng bạn'), findsOneWidget);
  });

  testWidgets('TC-T135-2, 3: dòng phụ, giờ, số chưa đọc, icon tắt thông báo', (tester) async {
    await pumpChat(tester);
    for (final (title, texts) in [
      ('Quốc Huy', ['Mình thấy lời mời đi Đà Nẵng rồi, để xem lịch làm rồi trả lời nhé', '08:30', '1']),
      ('Đà Nẵng', ['Minh Anh: Ngày cuối mình ghé Sơn Trà nhé, đường đẹp lắm', '08:12', '2']),
      ('Minh Anh', ['Bạn: Nhìn ngon quá, đi sớm cho khỏi chờ nhé', '10 thg 12']),
      ('Vũng Tàu', ['Bạn: Nhất trí', '8 thg 11']),
    ]) {
      final shown = [for (final t in tester.widgetList<Text>(_in(title, find.byType(Text)))) t.data];
      expect(shown, containsAll(texts), reason: title);
    }
    expect(_in('Minh Anh', find.text('0')), findsNothing);
    expect(find.byIcon(AppIcons.moonFill), findsOneWidget);
    expect(_in('Vũng Tàu', find.byIcon(AppIcons.moonFill)), findsOneWidget);
  });

  testWidgets('Trình đọc màn hình đọc gộp tên, tin cuối, giờ, số chưa đọc, tắt thông báo', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpChat(tester);
    expect(
      find.bySemanticsLabel(
        'Đà Nẵng, Minh Anh: Ngày cuối mình ghé Sơn Trà nhé, đường đẹp lắm, 08:12, 2 tin chưa đọc',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Vũng Tàu, Bạn: Nhất trí, 8 thg 11, Đã tắt thông báo'), findsOneWidget);
    expect(find.bySemanticsLabel('Tìm trong trò chuyện'), findsOneWidget);
    expect(find.bySemanticsLabel('Nhắn tin mới'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('TC-T135-4: hai thẻ sau lọc đúng, không có dòng La Cà', (tester) async {
    await pumpChat(tester);
    await _tab(tester, 'Chưa đọc');
    expect(_rows(tester), ['Quốc Huy', 'Đà Nẵng']);
    await _tab(tester, 'Nhóm');
    expect(_rows(tester), ['Đà Nẵng', 'Vũng Tàu']);
  });

  testWidgets('TC-T187-8: ô tìm dưới tiêu đề, trên ba thẻ; icon mở Tìm bạn bè', (tester) async {
    final (:navigator, container: _) = await pumpChat(tester);
    expect([for (final t in tester.widgetList<Tab>(find.byType(Tab))) t.text], ['Tất cả', 'Chưa đọc', 'Nhóm']);
    final box = tester.getRect(find.bySemanticsLabel('Tìm trong trò chuyện'));
    expect(find.text('Tìm tên hoặc tin nhắn'), findsOneWidget);
    expect(box.top, greaterThanOrEqualTo(tester.getRect(find.text('Trò chuyện')).bottom));
    expect(box.bottom, lessThanOrEqualTo(tester.getRect(find.byType(TabBar)).top));
    await tester.tap(find.bySemanticsLabel('Tìm bạn bè'));
    expect(navigator.calls, ['find-person']);
    await tester.tap(find.bySemanticsLabel('Tìm trong trò chuyện'));
    await tester.pumpAndSettle();
    expect(find.byType(ChatSearchView), findsOneWidget);
  });

  testWidgets('TC-T135-5: 99 tin ghi 99+, tin hôm qua ghi Hôm qua', (tester) async {
    await pumpChat(
      tester,
      repo: ChatRepo(conversations: [conversation(1, unread: 99, at: DateTime(2026, 12, 26, 23, 59))]),
    );
    expect(find.text('99+'), findsOneWidget);
    expect(find.text('Hôm qua'), findsOneWidget);
  });

  testWidgets('TC-T135-6: tài khoản mới chỉ có La Cà và câu rỗng theo thẻ', (tester) async {
    await pumpChat(tester, repo: ChatRepo(conversations: const []));
    expect(_rows(tester), ['La Cà']);
    expect(find.text('Chưa có cuộc trò chuyện nào'), findsOneWidget);
    expect(find.text('Mỗi chuyến đi chung có một nhóm chat. Mời người đi cùng để bắt đầu.'), findsOneWidget);
    await _tab(tester, 'Chưa đọc');
    expect(find.text('Bạn đã đọc hết'), findsOneWidget);
    expect(_rows(tester), isEmpty);
    await _tab(tester, 'Nhóm');
    expect(find.text('Chưa có nhóm nào'), findsOneWidget);
    expect(find.text('Mời người đi cùng, chuyến đó sẽ có nhóm chat.'), findsOneWidget);
  });

  testWidgets('TC-T135-7: đang tải có khung xương, La Cà vẫn chạm được', (tester) async {
    final hold = Completer<void>();
    final (:navigator, container: _) = await pumpChat(tester, repo: ChatRepo()..holdList = hold, settle: false);
    expect(find.byKey(const ValueKey('chatSkeleton')), findsOneWidget);
    await tester.tap(_row('La Cà'));
    expect(navigator.calls, ['assistant']);
    hold.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chatSkeleton')), findsNothing);
    expect(_rows(tester), hasLength(5));
  });

  for (final (name, failure, text) in [
    ('mất mạng', const OfflineFailure() as Failure, 'Không có kết nối mạng'),
    ('lỗi máy chủ', const ServerFailure(), 'Đã có lỗi'),
  ]) {
    testWidgets('TC-T135-7: $name có câu báo và Thử lại, La Cà vẫn chạm được', (tester) async {
      final repo = ChatRepo()..fail = failure;
      final (:navigator, container: _) = await pumpChat(tester, repo: repo);
      expect(find.textContaining(text), findsOneWidget);
      await tester.tap(_row('La Cà'));
      expect(navigator.calls, ['assistant']);
      repo.fail = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(_rows(tester), hasLength(5));
    });
  }

  testWidgets('TC-T135-8: cuộn tới cuối tải trang tiếp; lỗi thì có dòng Thử lại', (tester) async {
    final repo = ChatRepo(conversations: [for (var i = 0; i < 35; i++) conversation(i)])
      ..failNextPage = const NetworkFailure();
    await pumpChat(tester, repo: repo);
    await tester.scrollUntilVisible(find.text('Thử lại'), 600, scrollable: _vertical());
    expect(find.text('Người 29'), findsOneWidget);
    expect(repo.lists, [(null, 0), (null, 30)]);
    repo.failNextPage = null;
    await tester.ensureVisible(find.text('Thử lại'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Người 34'), 600, scrollable: _vertical());
    expect(find.text('Thử lại'), findsNothing);
    expect(repo.lists, hasLength(3));
  });

  testWidgets('TC-T135-8: mở màn chỉ tải trang đầu; mỗi lần cuộn tới cuối tải đúng một trang', (tester) async {
    final repo = ChatRepo(conversations: [for (var i = 0; i < 100; i++) conversation(i)]);
    await pumpChat(tester, repo: repo);
    expect(repo.lists, [(null, 0)]);
    await tester.scrollUntilVisible(find.text('Người 29'), 300, scrollable: _vertical());
    await tester.pumpAndSettle();
    expect(repo.lists, [(null, 0), (null, 30)]);
  });

  testWidgets('"Chưa đọc" chưa có dòng nào ở trang đầu thì tự tải trang tiếp', (tester) async {
    final repo = ChatRepo(conversations: [for (var i = 0; i < 35; i++) conversation(i, unread: i == 33 ? 4 : 0)]);
    await pumpChat(tester, repo: repo);
    await _tab(tester, 'Chưa đọc');
    expect(_rows(tester), ['Người 33']);
  });

  testWidgets('Kéo xuống để tải lại; lỗi thì giữ danh sách và báo', (tester) async {
    final repo = ChatRepo();
    await pumpChat(tester, repo: repo);
    repo.fail = const OfflineFailure();
    await tester.fling(_row('Đà Nẵng'), const Offset(0, 400), 1200);
    await tester.pumpAndSettle();
    expect(repo.lists, hasLength(2));
    expect(find.byType(SnackBar), findsOneWidget);
    expect(_rows(tester), hasLength(5));
  });

  testWidgets('TC-T135-17: đang ở danh sách thì chặn Quốc Huy', (tester) async {
    final (:container, navigator: _) = await pumpChat(tester);
    unawaited(container.read(communityInteractionsProvider.notifier).setBlocked('u-quoc-huy', true));
    await tester.pumpAndSettle();
    expect(_rows(tester), ['La Cà', 'Đà Nẵng', 'Minh Anh', 'Vũng Tàu']);
  });

  testWidgets('TC-T135-24: chặn Minh Anh thì Đà Nẵng hiện tin hôm qua của mình', (tester) async {
    await pumpChat(tester, repo: ChatRepo(isBlocked: (id) => id == 'u-minh-anh'));
    expect(_rows(tester), ['La Cà', 'Quốc Huy', 'Đà Nẵng', 'Vũng Tàu']);
    expect(_in('Đà Nẵng', find.text('Bạn: Được đó, đi sau bữa tối cho đỡ vội')), findsOneWidget);
    expect(_in('Đà Nẵng', find.text('Hôm qua')), findsOneWidget);
  });

  testWidgets('TC-T135-19: dòng La Cà mở trợ lý, dòng cuộc mở màn chờ RD-03b', (tester) async {
    final (:navigator, container: _) = await pumpChat(tester);
    await tester.tap(_row('La Cà'));
    expect(navigator.calls, ['assistant']);
    await tester.tap(_row('Đà Nẵng'));
    await tester.pumpAndSettle();
    expect(tester.widget<PlaceholderScreen>(find.byType(PlaceholderScreen)).code, 'RD-03b');
  });

  testWidgets('TC-T135-25: thanh đáy chọn mục thứ tư, chạm Trang chủ thì về', (tester) async {
    await pumpChat(tester);
    expect(find.byIcon(AppIcons.navSocialFill), findsOneWidget);
    await tester.tap(find.text('Trang chủ'));
    await tester.pumpAndSettle();
    expect(find.byType(ChatListScreen), findsNothing);
    expect(find.text('Trang gốc'), findsOneWidget);
  });

  // Phiếu ghi nút giữa đưa về Trang chủ "như Khám phá"; từ 28/12 Khám phá mở menu làm nhanh tại chỗ (Sang chốt).
  testWidgets('TC-T135-25: nút giữa mở menu làm nhanh như các tab khác', (tester) async {
    await pumpChat(tester);
    await tester.tap(find.byIcon(AppIcons.navCreate));
    await tester.pumpAndSettle();
    expect(find.text('Tạo lịch trình'), findsOneWidget);
  });

  testWidgets('TC-T135-23: cỡ chữ 130%, rộng 360, sáng và tối không tràn, vùng chạm đủ 48', (tester) async {
    for (final brightness in Brightness.values) {
      await pumpChat(tester, width: 360, textScale: 1.3, brightness: brightness);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tester.pumpWidget(const SizedBox());
      await pumpChat(
        tester,
        width: 360,
        textScale: 1.3,
        brightness: brightness,
        repo: ChatRepo(conversations: const []),
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });
}

Finder _vertical() => find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;
