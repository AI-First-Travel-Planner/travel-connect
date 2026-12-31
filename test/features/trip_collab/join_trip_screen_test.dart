// TASK-037 · AC 9: gửi mã tham gia (RD-13k).
// TASK-235 · TC-T235-3 đến 9, 15: dán link chia sẻ chuyến vào cùng ô.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/community/state/trip_link_controller.dart';
import 'package:travel_connect/core/shared/trip_members/domain/trip_members.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/features/trip_collab/presentation/join_trip_screen.dart';

import '../../support/fake_trip_members_repository.dart';
import 'collab_rig.dart';

const _screen = JoinTripScreen();
const _send = 'Gửi yêu cầu';
const _openTrip = 'Mở chuyến';
const _nothing = 'Không thấy mã hoặc link chuyến đi trong phần vừa dán.';
const _link = 'https://a.test/s/AbC_12-xyz';

/// Nút chính, phải đang mang tên [label].
AppButton _button(WidgetTester tester, [String label = _send]) =>
    tester.widget(find.ancestor(of: find.text(label), matching: find.byType(AppButton)));

/// Token khung app nhận được từ màn này.
List<String> _opened(WidgetTester tester) {
  final opened = <String>[];
  ProviderScope.containerOf(tester.element(find.byType(JoinTripScreen))).read(tripLinkControllerProvider)
    ..bind(opened.add)
    ..enterHome();
  return opened;
}

/// Đổi cả nội dung ô như bàn phím làm: gõ, xoá hay dán đều tới bằng một giá trị mới.
Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
}

String _typed(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField)).controller!.text;

void main() {
  testWidgets('mã tự viết hoa, bỏ ký tự khác chữ số; đủ 6 ký tự mới gửi được', (tester) async {
    await pumpCollab(tester, _screen);
    expect(find.text('Mở bằng mã hoặc link'), findsOneWidget);
    expect(find.text('Nhập mã tham gia, hoặc dán link chuyến đi bạn được gửi.'), findsOneWidget);
    expect(_button(tester, 'Tiếp tục').onPressed, isNull);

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
    await tapOn(tester, find.byTooltip('Dán'));
    expect(_typed(tester), 'K7M29Q');

    rig.clipboard = 'Mã tham gia chuyến đi: Q8R3TN';
    await tapOn(tester, find.byTooltip('Dán'));
    expect(_typed(tester), 'Q8R3TN');

    rig.clipboard = 'https://example.com/j/P4XW8H';
    await tapOn(tester, find.byTooltip('Dán'));
    expect(_typed(tester), 'P4XW8H');
  });

  testWidgets('BUG-063 · dán câu có mã viết thường thì lấy đúng mã; câu không có mã thì giữ ô như cũ', (tester) async {
    final rig = await pumpCollab(tester, _screen, prepare: (rig) => rig.clipboard = 'mã tham gia: k7m29q');
    await tapOn(tester, find.byTooltip('Dán'));
    expect(_typed(tester), 'K7M29Q');

    rig.clipboard = 'chào bạn nhé';
    await tapOn(tester, find.byTooltip('Dán'));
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
    expect(find.bySemanticsLabel(RegExp('Mã hoặc link')), findsOneWidget);

    await _type(tester, 'https://travel.example.com/s/${'aB3_' * 32}');
    expect(find.text(_openTrip), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  group('TASK-235 · dán link chia sẻ chuyến', () {
    testWidgets('TC-T235-3: "Dán" tin nhắn có link: ô chỉ còn link, "Mở chuyến" giao đúng token, không gửi mã', (tester) async {
      final rig = await pumpCollab(
        tester,
        _screen,
        prepare: (rig) => rig.clipboard = 'Xem chuyến này nhé: $_link?fbclid=1 hay lắm',
      );
      final opened = _opened(tester);
      await tapOn(tester, find.byTooltip('Dán'));
      expect(_typed(tester), _link);

      await tapOn(tester, find.text(_openTrip));
      expect(opened, ['AbC_12-xyz']);
      expect(_typed(tester), _link, reason: 'quay lại vẫn còn link');

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(opened, ['AbC_12-xyz', 'AbC_12-xyz'], reason: 'phím Xong chạy như nút chính');
      expect(rig.repo.calls.where((c) => c.startsWith('join:')), isEmpty);
    });

    testWidgets('TC-T235-4: dán bằng bàn phím: lấy link trong tin; link dán sau thay link trước', (tester) async {
      await pumpCollab(tester, _screen);
      await _type(tester, 'Xem chuyến này nhé: $_link?fbclid=1 hay lắm');
      expect(_typed(tester), _link);

      await _type(tester, '${_link}https://a.test/s/tok-2');
      expect(_typed(tester), 'https://a.test/s/tok-2');
      expect(_button(tester, _openTrip).onPressed, isNotNull);
    });

    testWidgets('TC-T235-5: chưa đủ mã thì phím Xong không gửi; đủ mã thì gửi như nút', (tester) async {
      final rig = await pumpCollab(tester, _screen);
      await _type(tester, 'K7M29');
      expect(_button(tester).onPressed, isNull);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(rig.repo.calls.where((c) => c.startsWith('join:')), isEmpty);

      await _type(tester, 'K7M29Q');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(rig.repo.calls.where((c) => c.startsWith('join:')), ['join:K7M29Q']);
    });

    testWidgets('TC-T235-6: "Dán" không ra gì: báo dưới ô, ô giữ như cũ; sửa ô thì hết báo', (tester) async {
      final rig = await pumpCollab(tester, _screen);
      for (final copied in [
        'chào bạn nhé',
        'https://travel.test/abc',
        'travel.test/s/tok-1',
        '(travel.test/s/tok-1)',
        '',
      ]) {
        await _type(tester, 'K7M29Q');
        rig.clipboard = copied;
        await tapOn(tester, find.byTooltip('Dán'));
        expect(find.text(_nothing), findsOneWidget, reason: copied);
        expect(_typed(tester), 'K7M29Q', reason: copied);

        await _type(tester, 'K7M29');
        expect(find.text(_nothing), findsNothing, reason: copied);
      }
    });

    testWidgets('TC-T235-7: "Dán" câu có mã và một link khác: lấy mã, không lấy chữ trong link', (tester) async {
      final rig = await pumpCollab(
        tester,
        _screen,
        prepare: (rig) => rig.clipboard = 'Mã tham gia: K7M29Q, tải app ở https://google.test/travel',
      );
      await tapOn(tester, find.byTooltip('Dán'));
      expect(_typed(tester), 'K7M29Q');

      rig.clipboard = 'Mã là P4XW8H.Nhập nhé';
      await tapOn(tester, find.byTooltip('Dán'));
      expect(_typed(tester), 'P4XW8H');
    });

    testWidgets('TC-T235-8: xoá bớt link thì ô về trống, không để mảnh link thành mã; chọn hết rồi gõ thì là mã', (tester) async {
      await pumpCollab(tester, _screen);
      for (final left in ['https://a.test/s/', 'abc123', 'xyz']) {
        await _type(tester, 'https://a.test/s/xyzabc123');
        await _type(tester, left);
        expect(_typed(tester), '', reason: left);
        expect(_button(tester, 'Tiếp tục').onPressed, isNull);
      }

      await _type(tester, _link);
      tester.widget<TextField>(find.byType(TextField)).controller!.selection =
          const TextSelection(baseOffset: 0, extentOffset: _link.length);
      await tester.pump();
      await _type(tester, 'k');
      expect(_typed(tester), 'K');
    });

    testWidgets('TC-T235-9: dán bằng bàn phím một link khác: link mời ra mã, còn lại giữ ô như cũ', (tester) async {
      await pumpCollab(tester, _screen);
      await _type(tester, 'https://a.test/j/k7m29q');
      expect(_typed(tester), 'K7M29Q');

      await _type(tester, 'K7M');
      await _type(tester, 'K7Mhttps://a.test/abc');
      expect(_typed(tester), 'K7M');
      expect(find.text(_nothing), findsNothing);

      await _type(tester, '');
      await _type(tester, 'Mã: K7M29Q, tải app ở https://google.test/travel');
      expect(_typed(tester), 'K7M29Q');

      await _type(tester, '');
      await _type(tester, 'k7m 29q');
      expect(_typed(tester), 'K7M29Q');
    });
  });
}
