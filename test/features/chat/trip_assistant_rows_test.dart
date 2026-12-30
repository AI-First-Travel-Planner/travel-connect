// TASK-209 · TC-T209-10 đến 16, 19: các dòng La Cà theo chuyến ở RD-03 (§4, §6).

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/features/chat/domain/trip_assistant.dart';
import 'package:travel_connect/features/chat/presentation/chat_list_screen.dart';
import 'package:travel_connect/features/chat/presentation/widgets/conversation_row.dart';

import 'chat_harness.dart';

const _failed = 'Chưa tải được các chuyến.';
const _more = 'Xem thêm chuyến';

/// Tên các dòng từ trên xuống, dòng La Cà theo chuyến gồm cả ngày.
List<String> _rows(WidgetTester tester) => [
  for (final r in tester.widgetList<ChatRow>(find.byType(ChatRow))) '${r.title}${r.titleTail ?? ''}',
];

Finder _row(String name) =>
    find.byWidgetPredicate((w) => w is ChatRow && '${w.title}${w.titleTail ?? ''}' == name);

String _subtitle(WidgetTester tester, String name) => tester.widget<ChatRow>(_row(name)).subtitle;

ChatRepo _people(int n) => ChatRepo(conversations: [for (var i = 0; i < n; i++) conversation(i)]);

Future<void> _tab(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(Tab, label));
  await tester.pumpAndSettle();
}

/// Phông mặc định của khung test rộng bằng cỡ chữ, đo chỗ của tên và ngày không đúng.
Future<void> _loadRoboto() async {
  final dir = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final file in ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf']) {
    loader.addFont(File('$dir/$file').readAsBytes().then(ByteData.sublistView));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadRoboto);

  testWidgets('TC-T209-10: ba dòng nằm giữa dòng La Cà và cuộc với người đầu tiên, câu phụ đúng', (tester) async {
    await pumpChat(
      tester,
      repo: _people(2),
      trips: TripRepo([
        tripAssistant(1, places: ['Đà Nẵng'], mine: true, text: 'Đổi quán ăn ngày 1'),
        tripAssistant(2, text: 'Mình đổi xong rồi', at: DateTime(2026, 12, 26, 20)),
        tripAssistant(3, places: ['Hội An'], state: TripAssistantReply.pending, text: null),
      ]),
    );

    expect(_rows(tester), [
      'La Cà',
      'La Cà · Đà Nẵng, 12/1',
      'La Cà · Huế, 12/1',
      'La Cà · Hội An, 12/1',
      'Người 0',
      'Người 1',
    ]);
    expect(_subtitle(tester, 'La Cà · Đà Nẵng, 12/1'), 'Bạn: Đổi quán ăn ngày 1');
    expect(_subtitle(tester, 'La Cà · Huế, 12/1'), 'Mình đổi xong rồi');
    expect(_subtitle(tester, 'La Cà · Hội An, 12/1'), 'La Cà đang xem lịch trình');
    expect(tester.widget<ChatRow>(_row('La Cà · Đà Nẵng, 12/1')).time, '08:59');
    expect(tester.widget<ChatRow>(_row('La Cà · Huế, 12/1')).time, 'Hôm qua');
    expect(find.text(_more), findsNothing);
  });

  testWidgets('TC-T209-11: tin hỏng, chuyến mới có lời chào, câu có xuống dòng, câu trống', (tester) async {
    await pumpChat(
      tester,
      trips: TripRepo([
        tripAssistant(1, places: ['Huế'], state: TripAssistantReply.failed, text: null),
        tripAssistant(2, places: ['Hội An'], text: 'Chào bạn,\n\nmình là La Cà'),
        tripAssistant(3, places: ['Đà Lạt'], mine: true, text: null),
      ]),
    );

    expect(_subtitle(tester, 'La Cà · Huế, 12/1'), 'La Cà chưa trả lời được câu này. Bạn thử lại nhé.');
    expect(_subtitle(tester, 'La Cà · Hội An, 12/1'), 'Chào bạn, mình là La Cà');
    expect(_subtitle(tester, 'La Cà · Đà Lạt, 12/1'), isEmpty);
  });

  testWidgets('TC-T209-12: tên theo số điểm đến, không tên, không ngày, hai chuyến cùng nơi', (tester) async {
    await pumpChat(
      tester,
      trips: TripRepo([
        tripAssistant(1),
        tripAssistant(2, places: ['Đà Nẵng', 'Hội An']),
        tripAssistant(3, places: ['Đà Nẵng', 'Hội An', 'Huế', 'Quảng Trị']),
        tripAssistant(4, places: []),
        tripAssistant(5, noDate: true),
        tripAssistant(6, places: ['Đà Nẵng']),
        tripAssistant(7, places: ['Đà Nẵng'], start: DateTime(2027, 2, 3)),
      ]),
    );
    await tester.tap(find.text(_more));
    await tester.pumpAndSettle();

    expect(_rows(tester).skip(1).take(7), [
      'La Cà · Huế, 12/1',
      'La Cà · Đà Nẵng, Hội An, 12/1',
      'La Cà · Đà Nẵng, Hội An và 2 nơi, 12/1',
      'La Cà · chưa xác định, 12/1',
      'La Cà · Huế',
      'La Cà · Đà Nẵng, 12/1',
      'La Cà · Đà Nẵng, 3/2',
    ]);
  });

  testWidgets('TC-T209-13: đang tải, lỗi, thử lại được; danh sách người hiện suốt', (tester) async {
    final trips = TripRepo([tripAssistant(1)]);
    final hold = trips.hold = Completer<void>();
    await pumpChat(tester, repo: _people(2), trips: trips, settle: false);
    expect(find.byKey(const ValueKey('tripAssistantSkeleton')), findsOneWidget);
    expect(_rows(tester), ['La Cà', 'Người 0', 'Người 1']);

    trips.fail = const ServerFailure();
    hold.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tripAssistantSkeleton')), findsNothing);
    expect(find.text(_failed), findsOneWidget);
    expect(_rows(tester), ['La Cà', 'Người 0', 'Người 1']);

    trips
      ..fail = null
      ..hold = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text(_failed), findsNothing);
    expect(_rows(tester), ['La Cà', 'La Cà · Huế, 12/1', 'Người 0', 'Người 1']);
  });

  testWidgets('TC-T209-14: danh sách người lỗi thì các dòng theo chuyến vẫn hiện', (tester) async {
    await pumpChat(tester, repo: ChatRepo()..fail = const ServerFailure(), trips: TripRepo([tripAssistant(1)]));

    expect(_rows(tester), ['La Cà', 'La Cà · Huế, 12/1']);
    expect(find.textContaining('Đã có lỗi'), findsOneWidget);
    expect(find.text(_failed), findsNothing);
  });

  testWidgets('TC-T209-15: thẻ Chưa đọc, Nhóm và phần Tìm không có dòng theo chuyến', (tester) async {
    await pumpChat(tester, trips: TripRepo([tripAssistant(1)]));
    final name = _row('La Cà · Huế, 12/1');
    expect(name, findsOneWidget);
    for (final label in ['Chưa đọc', 'Nhóm']) {
      await _tab(tester, label);
      expect(name, findsNothing, reason: label);
    }
    await _tab(tester, 'Tất cả');
    expect(name, findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Tìm trong trò chuyện'));
    await tester.pumpAndSettle();
    expect(name, findsNothing);
  });

  testWidgets('TC-T209-16: chạm dòng mở đúng chuyến; trở lại, app về từ nền thì lấy lại cả hai', (tester) async {
    final people = _people(2);
    final trips = TripRepo([
      tripAssistant(1, places: ['Đà Nẵng', 'Hội An']),
      tripAssistant(2, places: []),
    ]);
    final (:navigator, container: _) = await pumpChat(tester, repo: people, trips: trips);
    await tester.tap(_row('La Cà · Đà Nẵng, Hội An, 12/1'));
    await tester.tap(_row('La Cà · chưa xác định, 12/1'));
    expect(navigator.calls, ['trip-assistant:t-1:Đà Nẵng:Đà Nẵng, Hội An', 'trip-assistant:t-2:null:null']);

    Navigator.of(tester.element(find.byType(ChatListScreen)))
        .push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('Che'))));
    await tester.pumpAndSettle();
    expect((people.lists.length, trips.calls.length), (1, 1));
    Navigator.of(tester.element(find.text('Che'))).pop();
    await tester.pumpAndSettle();
    expect((people.lists.length, trips.calls.length), (2, 2));

    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
    expect((people.lists.length, trips.calls.length), (3, 3));
  });

  testWidgets('TC-T209-16: kéo xuống mà cả hai hỏng thì một snackbar, giữ các dòng', (tester) async {
    final people = _people(2);
    final trips = TripRepo([tripAssistant(1)]);
    await pumpChat(tester, repo: people, trips: trips);
    final rows = _rows(tester);
    for (final (failPeople, failTrips) in [(true, true), (false, true)]) {
      people.fail = failPeople ? const OfflineFailure() : null;
      trips.fail = failTrips ? const OfflineFailure() : null;
      await tester.fling(_row('Người 0'), const Offset(0, 400), 1200);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(_rows(tester), rows);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing, reason: 'không có câu thứ hai xếp hàng');
    }
  });

  testWidgets('§6 quy tắc 3: đang mở rộng, tìm rồi thôi tìm hoặc đổi thẻ thì vẫn mở rộng, không tải lại từ đầu', (
    tester,
  ) async {
    final trips = TripRepo([for (var i = 0; i < 5; i++) tripAssistant(i)]);
    await pumpChat(tester, repo: _people(1), trips: trips, height: 1400);
    await tester.tap(find.text(_more));
    await tester.pumpAndSettle();
    expect(_rows(tester), hasLength(7));

    await tester.tap(find.bySemanticsLabel('Tìm trong trò chuyện'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_rows(tester), hasLength(7));

    await _tab(tester, 'Nhóm');
    await _tab(tester, 'Tất cả');
    expect(_rows(tester), hasLength(7));
    expect(trips.calls, hasLength(1));
  });

  testWidgets('Ở thẻ Chưa đọc: mỗi lần làm mới gọi một lần; phần chuyến hỏng thì không báo', (tester) async {
    final trips = TripRepo([tripAssistant(1)]);
    await pumpChat(
      tester,
      repo: ChatRepo(conversations: [conversation(0, unread: 2)]),
      trips: trips,
    );
    await _tab(tester, 'Chưa đọc');
    trips.fail = const OfflineFailure();
    await tester.fling(_row('Người 0'), const Offset(0, 400), 1200);
    await tester.pumpAndSettle();

    expect(trips.calls, hasLength(2));
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('Tải thêm chuyến: nút thành vòng quay, hỏng thì có câu báo và Thử lại', (tester) async {
    final trips = TripRepo([for (var i = 0; i < 25; i++) tripAssistant(i)]);
    await pumpChat(tester, repo: _people(1), trips: trips, height: 3000);
    await tester.tap(find.text(_more));
    await tester.pumpAndSettle();
    expect(find.text(_more), findsOneWidget);

    final hold = trips.hold = Completer<void>();
    trips.failNextPage = const NetworkFailure();
    await tester.tap(find.text(_more));
    await tester.pump();
    expect(find.text(_more), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    hold.complete();
    await tester.pumpAndSettle();
    expect(find.text(_failed), findsOneWidget);
    expect(_rows(tester), hasLength(22));

    trips
      ..hold = null
      ..failNextPage = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(_rows(tester), hasLength(27));
    expect(find.text(_failed), findsNothing);
    expect(find.text(_more), findsNothing);
  });

  testWidgets('TC-T209-19: cỡ chữ 130%, 360×640: không tràn, ngày thấy trọn, vùng chạm đủ 48', (tester) async {
    await pumpChat(
      tester,
      width: 360,
      height: 640,
      textScale: 1.3,
      repo: _people(1),
      trips: TripRepo([
        tripAssistant(1, places: ['Thừa Thiên Huế', 'Đà Nẵng', 'Hội An', 'Quảng Trị'], at: DateTime(2026, 12, 10)),
        for (var i = 2; i < 6; i++) tripAssistant(i),
      ]),
    );
    expect(tester.takeException(), isNull);
    final row = _row('La Cà · Thừa Thiên Huế, Đà Nẵng và 2 nơi, 12/1');
    final date = find.descendant(of: row, matching: find.text(', 12/1'));
    final time = find.descendant(of: row, matching: find.text('10 thg 12'));
    expect(tester.renderObject<RenderBox>(date).size.width, greaterThan(0));
    expect(tester.getRect(date).right, lessThanOrEqualTo(tester.getRect(time).left));
    await tester.scrollUntilVisible(find.text(_more), 200, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });

  testWidgets('TC-T209-19: trình đọc màn hình đọc mỗi dòng thành một câu có tên đủ', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpChat(
      tester,
      trips: TripRepo([
        tripAssistant(1, places: ['Đà Nẵng', 'Hội An', 'Huế'], mine: true, text: 'Đổi quán'),
      ]),
    );
    expect(
      find.bySemanticsLabel('La Cà · Đà Nẵng, Hội An và 1 nơi, 12/1, Bạn: Đổi quán, 08:59'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('TC-T209-19: câu phụ trống thì trình đọc màn hình bỏ qua, không đọc chỗ trống', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpChat(tester, trips: TripRepo([tripAssistant(1, text: null)]));
    expect(find.bySemanticsLabel('La Cà · Huế, 12/1, 08:59'), findsOneWidget);
    handle.dispose();
  });
}
