// TASK-037 · AC 9: màn Tham gia chuyến đi (RD-13k).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/trip_members/domain/trip_members.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/features/trip_collab/presentation/join_trip_screen.dart';

import '../../support/fake_trip_members_repository.dart';
import 'collab_rig.dart';

const _screen = JoinTripScreen();
const _send = 'Gửi yêu cầu';

AppButton _button(WidgetTester tester) =>
    tester.widget(find.ancestor(of: find.text(_send), matching: find.byType(AppButton)));

String _typed(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField)).controller!.text;

void main() {
  testWidgets('mã tự viết hoa, bỏ ký tự khác chữ số; đủ 6 ký tự mới gửi được', (tester) async {
    await pumpCollab(tester, _screen);
    expect(find.text('Tham gia chuyến đi'), findsOneWidget);
    expect(find.text('Nhập mã do người tạo chuyến gửi cho bạn.'), findsOneWidget);
    expect(_button(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'k7m-29');
    await tester.pump();
    expect(_typed(tester), 'K7M29');
    expect(_button(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'k7m 29qxx');
    await tester.pump();
    expect(_typed(tester), 'K7M29Q');
    expect(_button(tester).onPressed, isNotNull);
  });

  testWidgets('gửi xong: về danh sách chuyến và báo tên trưởng nhóm; bấm hai lần chỉ gửi một', (tester) async {
    final rig = await pumpCollab(tester, _screen);
    rig.repo.gates['join'] = Completer();
    await tester.enterText(find.byType(TextField), 'K7M29Q');
    await tester.pump();

    await tester.tap(find.text(_send));
    await tester.pump();
    await tester.tap(find.byType(AppButton).last, warnIfMissed: false);
    rig.repo.gates['join']!.complete();
    await tester.pumpAndSettle();

    expect(rig.repo.calls.where((c) => c.startsWith('join:')), ['join:K7M29Q']);
    expect(find.byType(JoinTripScreen), findsNothing);
    expect(rig.navigator.calls, ['my-trips']);
    expect(find.text('Đã gửi yêu cầu tới Minh Anh'), findsOneWidget);
  });

  testWidgets('mã sai, đã ở trong chuyến: báo dưới ô, giữ mã đã gõ; sửa chữ thì hết báo', (tester) async {
    final rig = await pumpCollab(tester, _screen);
    const wrong = 'Không có chuyến nào dùng mã này. Kiểm tra lại giúp nhé.';
    rig.repo.failures['join'] = apiFailure('TRIP_JOIN_CODE_INVALID', wrong);
    await tester.enterText(find.byType(TextField), 'AAAAAA');
    await tester.pump();
    await tapOn(tester, find.text(_send));
    expect(find.text(wrong), findsOneWidget);
    expect(_typed(tester), 'AAAAAA');

    await tester.enterText(find.byType(TextField), 'AAAAA');
    await tester.pump();
    expect(find.text(wrong), findsNothing);

    rig.repo.failures['join'] = apiFailure('TRIP_MEMBER_ALREADY_EXISTS', 'Người này đã ở trong chuyến.');
    await tester.enterText(find.byType(TextField), 'BBBBBB');
    await tester.pump();
    await tapOn(tester, find.text(_send));
    expect(find.text('Bạn đã ở trong chuyến này.'), findsOneWidget);
  });

  testWidgets('đang chờ chuyến này rồi: báo đang chờ, ở lại màn', (tester) async {
    const waiting = MyJoinRequest(id: 'r1', ownerName: 'Minh Anh');
    await pumpCollab(
      tester,
      _screen,
      repo: FakeTripMembersRepository(requests: const [waiting])..nextRequest = waiting,
    );
    await tester.enterText(find.byType(TextField), 'K7M29Q');
    await tester.pump();
    await tapOn(tester, find.text(_send));

    expect(find.text('Bạn đã gửi yêu cầu, đang chờ Minh Anh.'), findsOneWidget);
    expect(find.byType(JoinTripScreen), findsOneWidget);
  });

  testWidgets('mất mạng rồi gửi lại: giữ mã và khoá', (tester) async {
    final rig = await pumpCollab(tester, _screen);
    rig.repo.failures['join'] = failOffline;
    await tester.enterText(find.byType(TextField), 'K7M29Q');
    await tester.pump();
    await tapOn(tester, find.text(_send));
    expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
    await tapOn(tester, find.text(_send));

    expect(rig.repo.keys, hasLength(2));
    expect(rig.repo.keys.toSet(), hasLength(1));
  });

  testWidgets('Dán mã lấy mã trong bảng nhớ tạm, kể cả khi chép cả link', (tester) async {
    final rig = await pumpCollab(tester, _screen, prepare: (rig) => rig.clipboard = ' k7m29q ');
    await tapOn(tester, find.byTooltip('Dán mã'));
    expect(_typed(tester), 'K7M29Q');

    rig.clipboard = 'Mã tham gia chuyến đi: Q8R3TN';
    await tapOn(tester, find.byTooltip('Dán mã'));
    expect(_typed(tester), 'Q8R3TN');

    rig.clipboard = 'https://example.com/j/P4XW8H';
    await tapOn(tester, find.byTooltip('Dán mã'));
    expect(_typed(tester), 'P4XW8H');
  });

  testWidgets('BUG-063 · dán câu có mã viết thường thì lấy đúng mã; câu không có mã thì giữ ô như cũ', (tester) async {
    final rig = await pumpCollab(tester, _screen, prepare: (rig) => rig.clipboard = 'mã tham gia: k7m29q');
    await tapOn(tester, find.byTooltip('Dán mã'));
    expect(_typed(tester), 'K7M29Q');

    rig.clipboard = 'chào bạn nhé';
    await tapOn(tester, find.byTooltip('Dán mã'));
    expect(_typed(tester), 'K7M29Q');
  });

  testWidgets('BUG-063 · nhập quá nhiều lần: câu của máy chủ dưới ô, giữ mã và khoá', (tester) async {
    const tooFast = 'Bạn thao tác quá nhanh, vui lòng thử lại sau.';
    final rig = await pumpCollab(tester, _screen);
    rig.repo.failures['join'] = apiFailure('COMMON_RATE_LIMITED', tooFast);
    await tester.enterText(find.byType(TextField), 'K7M29Q');
    await tester.pump();
    await tapOn(tester, find.text(_send));
    expect(find.text(tooFast), findsOneWidget);
    expect(_typed(tester), 'K7M29Q');
    await tapOn(tester, find.text(_send));

    expect(rig.repo.keys, hasLength(2));
    expect(rig.repo.keys.toSet(), hasLength(1));
  });

  testWidgets('chữ 130%, màn 360 × 640: không tràn; ô có tên cho trình đọc màn hình', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpCollab(tester, _screen, size: const Size(360, 640), textScale: 1.3);

    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel(RegExp('Mã chuyến đi')), findsOneWidget);
    semantics.dispose();
  });
}
