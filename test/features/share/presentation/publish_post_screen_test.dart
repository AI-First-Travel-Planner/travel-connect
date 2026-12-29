// TASK-050 · TC-05 → TC-07: màn "Đăng lên Khám phá" / "Sửa bài đăng" (RD-14d).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/features/share/domain/trip_share.dart';
import 'package:travel_connect/features/share/presentation/publish_post_screen.dart';
import 'package:travel_connect/features/share/presentation/share_trip_sheet.dart';
import 'package:travel_connect/features/share/state/trip_share_controller.dart';

class _MockRepo extends Mock implements TripShareRepository {}

const _t = '01900000-0000-7000-8000-0000000c0001';
const _offline = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';

TripSummary _trip({String? start = '2027-02-01', String? end = '2027-02-03', int? days = 3, String title = 'Biển Đà Nẵng'}) =>
    TripSummary(
      id: _t,
      title: title,
      destinations: const [TripDestinationRef(destinationId: 'd1', name: 'Đà Nẵng', order: 1)],
      startDate: start,
      endDate: end,
      calendarDays: days,
      scheduleStatus: ScheduleStatus.saved,
      myRole: TripRole.owner,
      membership: const TripMembership(status: MembershipStatus.active),
    );

const _link = TripShare(tripId: _t, level: ShareLevel.link, showDates: false, showCost: false);

void main() {
  late _MockRepo repo;

  setUpAll(() {
    registerFallbackValue(ShareLevel.private);
    registerFallbackValue(const CaptionKeep());
  });

  setUp(() {
    repo = _MockRepo();
    when(() => repo.fetch(_t)).thenAnswer((_) async => const Ok(_link));
  });

  void onUpdate(Future<Result<TripShare>> Function() answer) => when(
    () => repo.update(
      _t,
      level: any(named: 'level'),
      showDates: any(named: 'showDates'),
      showCost: any(named: 'showCost'),
      caption: any(named: 'caption'),
    ),
  ).thenAnswer((_) => answer());

  int updates() => verify(
    () => repo.update(
      _t,
      level: any(named: 'level'),
      showDates: any(named: 'showDates'),
      showCost: any(named: 'showCost'),
      caption: any(named: 'caption'),
    ),
  ).callCount;

  Future<void> pumpApp(WidgetTester tester, Widget home, {double textScale = 1, Size size = const Size(1200, 2600)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      appRoot(
        [
          tripShareRepositoryProvider.overrideWithValue(repo),
          shareLevelsEnabledProvider.overrideWithValue(true),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Mở màn qua tấm Chia sẻ, như người dùng.
  Future<void> openFromSheet(WidgetTester tester) async {
    await pumpApp(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) =>
              TextButton(onPressed: () => showShareTripSheet(context, _trip()), child: const Text('mở')),
        ),
      ),
    );
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Công khai'));
    await tester.pumpAndSettle();
  }

  AppButton button(WidgetTester tester, String label) =>
      tester.widget<AppButton>(find.widgetWithText(AppButton, label));

  String typed(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField)).controller!.text;

  bool on(WidgetTester tester, String title) =>
      tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, title)).value;

  group('TC-05 · nhắc ngày đi', () {
    testWidgets('chuyến chưa kết thúc: nhắc nên tắt', (tester) async {
      await pumpApp(tester, PublishPostScreen(trip: _trip(), share: _link, today: '2027-02-03'));

      expect(find.text('Nên tắt tới khi bạn đi về'), findsOneWidget);
    });

    testWidgets('chuyến đã qua: hiện khoảng ngày', (tester) async {
      await pumpApp(tester, PublishPostScreen(trip: _trip(), share: _link, today: '2027-02-04'));

      expect(find.text('Nên tắt tới khi bạn đi về'), findsNothing);
      expect(find.text('01/02/2027 – 03/02/2027'), findsOneWidget);
    });

    testWidgets('chưa có ngày về: nhắc nên tắt', (tester) async {
      await pumpApp(tester, PublishPostScreen(trip: _trip(end: null), share: _link, today: '2027-02-04'));

      expect(find.text('Nên tắt tới khi bạn đi về'), findsOneWidget);
    });
  });

  group('FR-T050-2 · chữ trên ảnh', () {
    testWidgets('tên chuyến, số ngày; bật Ngày đi mới có khoảng ngày; gạt không gọi máy chủ', (tester) async {
      await pumpApp(tester, PublishPostScreen(trip: _trip(), share: _link, today: '2027-01-01'));

      expect(find.text('Biển Đà Nẵng'), findsOneWidget);
      expect(find.text('3 ngày'), findsOneWidget);
      expect(find.text('01/02/2027 – 03/02/2027'), findsNothing);
      expect(on(tester, 'Ngày đi'), isFalse);

      await tester.tap(find.text('Ngày đi'));
      await tester.pumpAndSettle();

      expect(find.text('01/02/2027 – 03/02/2027'), findsOneWidget);
      verifyNever(
        () => repo.update(
          _t,
          level: any(named: 'level'),
          showDates: any(named: 'showDates'),
          showCost: any(named: 'showCost'),
          caption: any(named: 'caption'),
        ),
      );
    });

    testWidgets('không biết số ngày: bỏ phần đó, không hiện 0', (tester) async {
      await pumpApp(tester, PublishPostScreen(trip: _trip(days: null), share: _link, today: '2027-01-01'));

      expect(find.textContaining(' ngày'), findsNothing);
    });

    testWidgets('chữ hệ thống 130%, máy hẹp, tên chuyến dài: không tràn', (tester) async {
      await pumpApp(
        tester,
        PublishPostScreen(
          trip: _trip(title: 'Ba ngày thong thả ở Đà Nẵng, Hội An và Bà Nà cùng cả nhà mười hai người'),
          share: const TripShare(tripId: _t, level: ShareLevel.link, showDates: true, showCost: true),
          today: '2027-01-01',
        ),
        textScale: 1.3,
        size: const Size(960, 1920),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Đăng'), findsOneWidget);
    });
  });

  group('TC-06 · trạng thái màn Đăng', () {
    testWidgets('mở màn: ô trống, công tắc theo chuyến, nút Đăng bấm được', (tester) async {
      await openFromSheet(tester);

      expect(find.text('Đăng lên Khám phá'), findsOneWidget);
      expect(typed(tester), '');
      expect(find.text('0/300'), findsOneWidget);
      expect(on(tester, 'Ngày đi'), isFalse);
      expect(on(tester, 'Chi phí'), isFalse);
      expect(button(tester, 'Đăng').onPressed, isNotNull);
    });

    testWidgets('đang lưu: nút có vòng chờ, khoá ô kể và công tắc, bấm lặp không gửi thêm', (tester) async {
      final pending = Completer<Result<TripShare>>();
      onUpdate(() => pending.future);
      await openFromSheet(tester);

      await tester.tap(find.text('Đăng'));
      await tester.pump();
      await tester.tap(find.text('Đăng'), warnIfMissed: false);
      await tester.pump();

      expect(button(tester, 'Đăng').busy, isTrue);
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      expect(tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, 'Ngày đi')).onChanged, isNull);
      expect(updates(), 1);
      pending.complete(const Err(ServerFailure()));
      await tester.pumpAndSettle();
    });

    for (final (name, failure, message) in [
      ('lỗi 5xx', const ServerFailure(), 'Đã có lỗi xảy ra. Vui lòng thử lại.'),
      ('mất mạng', const OfflineFailure(), _offline),
      ('hết thời gian chờ', const NetworkFailure(), _offline),
      (
        '429',
        const ApiFailure(code: 'COMMON_RATE_LIMITED', messageVi: 'Bạn thao tác quá nhanh, vui lòng thử lại sau.'),
        'Bạn thao tác quá nhanh, vui lòng thử lại sau.',
      ),
    ]) {
      testWidgets('$name: giữ màn, chữ, công tắc; bấm lại là thử lại', (tester) async {
        onUpdate(() async => Err(failure));
        await openFromSheet(tester);
        await tester.enterText(find.byType(TextField), 'Ăn là chính');
        await tester.tap(find.text('Chi phí'));
        await tester.pump();

        await tester.tap(find.text('Đăng'));
        await tester.pumpAndSettle();

        expect(find.text('Đăng lên Khám phá'), findsOneWidget);
        expect(find.text(message), findsOneWidget);
        expect(typed(tester), 'Ăn là chính');
        expect(on(tester, 'Chi phí'), isTrue);

        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Đăng'));
        await tester.pumpAndSettle();
        expect(updates(), 2);
      });
    }

    testWidgets('422 tại caption: lỗi dưới ô kể, sửa chữ thì hết lỗi', (tester) async {
      const message = 'Lời kể tối đa 300 ký tự.';
      onUpdate(
        () async => const Err(
          ApiFailure(
            code: 'COMMON_VALIDATION_FAILED',
            messageVi: 'Dữ liệu chưa hợp lệ.',
            fieldErrors: [FieldError(field: 'caption', code: 'TOO_LONG', messageVi: message)],
          ),
        ),
      );
      await openFromSheet(tester);
      await tester.enterText(find.byType(TextField), 'Ăn là chính');
      await tester.tap(find.text('Đăng'));
      await tester.pumpAndSettle();

      expect(find.descendant(of: find.byType(TextField), matching: find.text(message)), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(typed(tester), 'Ăn là chính');

      await tester.enterText(find.byType(TextField), 'Ăn là vui');
      await tester.pumpAndSettle();
      expect(find.text(message), findsNothing);
    });

    testWidgets('422 không tại caption: snackbar lỗi chung', (tester) async {
      onUpdate(
        () async => const Err(
          ApiFailure(
            code: 'COMMON_VALIDATION_FAILED',
            fieldErrors: [FieldError(field: 'level', code: 'INVALID', messageVi: 'Mức chưa hợp lệ.')],
          ),
        ),
      );
      await openFromSheet(tester);
      await tester.tap(find.text('Đăng'));
      await tester.pumpAndSettle();

      expect(find.text('Đã có lỗi xảy ra. Vui lòng thử lại.'), findsOneWidget);
    });
  });

  group('TC-07 · ô kể 300 code point', () {
    testWidgets('gõ 301 ký tự có emoji: dừng ở 300, bộ đếm 300/300', (tester) async {
      await pumpApp(tester, PublishPostScreen(trip: _trip(), share: _link, today: '2027-01-01'));

      await tester.enterText(find.byType(TextField), '🌊${'a' * 300}');
      await tester.pump();

      expect(typed(tester).runes.length, 300);
      expect(typed(tester), '🌊${'a' * 299}');
      expect(find.text('300/300'), findsOneWidget);
    });

    testWidgets('chèn vào giữa khi đủ hoặc gần đủ 300: chỉ cắt phần chèn, giữ chữ ở cuối và con trỏ', (tester) async {
      await pumpApp(tester, PublishPostScreen(trip: _trip(), share: _link, today: '2027-01-01'));
      // Bàn phím gửi cả chữ mới lẫn vị trí con trỏ ngay sau phần vừa chèn.
      Future<TextEditingValue> insertAtStart(String old, String inserted) async {
        await tester.enterText(find.byType(TextField), old);
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: '$inserted$old',
            selection: TextSelection.collapsed(offset: inserted.length),
          ),
        );
        await tester.pump();
        return tester.widget<TextField>(find.byType(TextField)).controller!.value;
      }

      final full = '${'b' * 299}z';
      final atMax = await insertAtStart(full, 'c');
      expect(atMax.text, full);
      expect(atMax.selection.baseOffset, 0);

      final near = '${'b' * 297}z';
      final emoji = await insertAtStart(near, '👨‍👩‍👧');
      expect(emoji.text, near);

      final pasted = await insertAtStart(near, 'xyw');
      expect(pasted.text, 'xy$near');
      expect(pasted.selection.baseOffset, 2);
    });

    testWidgets('không cắt đôi emoji ghép', (tester) async {
      await pumpApp(tester, PublishPostScreen(trip: _trip(), share: _link, today: '2027-01-01'));

      // 👨‍👩‍👧 là 5 code point: 298 + 5 vượt 300 nên bỏ cả emoji.
      await tester.enterText(find.byType(TextField), '${'a' * 298}👨‍👩‍👧');
      await tester.pump();

      expect(typed(tester), 'a' * 298);
    });
  });

  testWidgets('ô kể có nhãn cho trình đọc màn hình', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, PublishPostScreen(trip: _trip(), share: _link, today: '2027-01-01'));
    await tester.enterText(find.byType(TextField), 'Đi biển');
    await tester.pump();

    expect(find.bySemanticsLabel(RegExp('Lời kể')), findsOneWidget);
    handle.dispose();
  });
}
