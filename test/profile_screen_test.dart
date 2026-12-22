// Widget test Hồ sơ du lịch (RD-73): điền, xoá từng mục, tấm chọn phương tiện,
// ngân sách, tuổi, giới hạn giá trị, nút Lưu chỉ bật khi có thay đổi và hỏi
// trước khi bỏ thay đổi chưa lưu.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/travel_profile.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/profile/data/fake_travel_profile_repository.dart';
import 'package:travel_connect/features/profile/presentation/profile_screen.dart';
import 'package:travel_connect/features/profile/state/travel_profile_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';

/// RD-73 đọc, lưu hồ sơ qua repository (TASK-014): test dựng màn trong `ProviderScope` với repository giả, hồ sơ trống.
Widget _scope(Widget child) => ProviderScope(
      overrides: [travelProfileRepositoryProvider.overrideWithValue(FakeTravelProfileRepository())],
      retry: (_, _) => null,
      child: child,
    );

void _test(String description, Future<void> Function(WidgetTester, AppState) body) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = const Size(1200, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState();
    addTearDown(state.dispose);
    await tester.pumpWidget(_scope(AppScope(
      state: state,
      child: MaterialApp(theme: AppTheme.light(), home: const ProfileScreen()),
    )));
    await tester.pumpAndSettle();
    await body(tester, state);
  });
}

/// Các chip trong tấm có nhãn [label] ("Ô tô cá nhân" có ở cả hai nhóm nên ra hai chip).
List<AppChip> _chip(WidgetTester tester, String label) =>
    tester.widgetList<AppChip>(_inSheet(find.widgetWithText(AppChip, label))).toList();

Finder _inSheet(Finder matching) => find.descendant(of: find.byType(BottomSheet), matching: matching);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

AppButton _save(WidgetTester tester) => tester.widget<AppButton>(find.widgetWithText(AppButton, L10n.profileSave).first);

/// Chờ snackbar "Đã lưu" tự tắt để không che nút ở đáy màn.
Future<void> _waitSnack(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  _test('mở từ danh sách chuyến: chưa điền thì nút Lưu tắt, có ghi chú', (tester, _) async {
    expect(find.text(L10n.profileTitle), findsOneWidget);
    expect(find.text(L10n.profileNote), findsOneWidget);
    expect(find.text(L10n.notChosen), findsNWidgets(3));
    expect(_save(tester).onPressed, isNull);
    for (final like in TravelOptions.likes) {
      expect(find.text(like), findsOneWidget);
    }
    for (final style in TravelOptions.styles) {
      expect(find.text(style), findsOneWidget);
    }
  });

  _test('chọn sở thích và phong cách: Lưu bật, lưu xong hồ sơ nhận giá trị', (tester, state) async {
    await _tap(tester, find.text(TravelOptions.likes[0]));
    await _tap(tester, find.text(TravelOptions.likes[2]));
    await _tap(tester, find.text(TravelOptions.styles[1]));
    expect(_save(tester).onPressed, isNotNull);

    await _tap(tester, find.widgetWithText(AppButton, L10n.profileSave));
    expect(find.text(L10n.profileSaved), findsOneWidget);
    expect(state.profile.likes, {0, 2});
    expect(state.profile.style, 1);
    // Đã lưu nên không còn thay đổi: nút Lưu tắt lại.
    expect(_save(tester).onPressed, isNull);
    await _waitSnack(tester);

    // Bấm lại để bỏ chọn.
    await _tap(tester, find.text(TravelOptions.styles[1]));
    expect(_save(tester).onPressed, isNotNull);
    expect(state.profile.style, 1); // chưa lưu
    await _tap(tester, find.widgetWithText(AppButton, L10n.profileSave));
    expect(state.profile.style, isNull);
    expect(state.profile.likes, {0, 2});
  });

  _test('nút Xoá của mục Sở thích chỉ hiện khi có chọn và xoá hết', (tester, _) async {
    expect(find.widgetWithText(AppButton, L10n.profileClear), findsNothing);
    await _tap(tester, find.text(TravelOptions.likes[1]));
    expect(find.widgetWithText(AppButton, L10n.profileClear), findsOneWidget);
    await _tap(tester, find.widgetWithText(AppButton, L10n.profileClear));
    expect(_save(tester).onPressed, isNull);
  });

  // TASK-014 TC-11: Sang phán Type B 22/12, phương tiện chọn một (thay test chọn nhiều hai nhóm).
  _test('phương tiện: chọn một trên cả hai nhóm, Ô tô cá nhân sáng hai chip, xoá từ tấm', (tester, _) async {
    await _tap(tester, find.text(L10n.profileMove));
    expect(_inSheet(find.text(TravelOptions.moveFarTitle)), findsOneWidget);
    expect(_inSheet(find.text(TravelOptions.moveNearTitle)), findsOneWidget);

    // Chọn Máy bay rồi Xe máy: chỉ còn Xe máy.
    await _tap(tester, _inSheet(find.text(TravelOptions.moveFar[0])));
    await _tap(tester, _inSheet(find.text(TravelOptions.moveNear[1])));
    expect(_chip(tester, TravelOptions.moveFar[0]).every((c) => !c.selected), isTrue);
    expect(_chip(tester, TravelOptions.moveNear[1]).single.selected, isTrue);
    await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
    expect(find.text(TravelOptions.moveNear[1]), findsOneWidget);
    expect(find.text(TravelOptions.moveFar[0]), findsNothing);

    // Ô tô cá nhân chọn ở nhóm gần: cả hai chip cùng sáng, Xe máy tắt.
    await _tap(tester, find.text(L10n.profileMove));
    await _tap(tester, _inSheet(find.text(TravelOptions.moveNear[3])).last);
    final cars = _chip(tester, TravelOptions.moveNear[3]);
    expect(cars, hasLength(2));
    expect(cars.every((c) => c.selected), isTrue);
    expect(_chip(tester, TravelOptions.moveNear[1]).single.selected, isFalse);
    await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
    expect(find.text(TravelOptions.moveNear[3]), findsOneWidget);

    await _tap(tester, find.text(L10n.profileMove));
    await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.profileClear)).first);
    expect(tester.takeException(), isNull);
    expect(find.text(L10n.notChosen), findsNWidgets(3));
  });

  _test('ngân sách: chip triệu điền số, số 0 báo lỗi, Xoá bỏ giá trị', (tester, _) async {
    await _tap(tester, find.text(L10n.profileMoney));
    await _tap(tester, _inSheet(find.text(L10n.millionShortcut(5))));
    await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
    expect(find.text('5.000.000 đ'), findsOneWidget);

    await _tap(tester, find.text(L10n.profileMoney));
    // Hậu tố ô nhập theo MASTER §8 (BUG-020).
    expect(_inSheet(find.text('đ')), findsOneWidget);
    await tester.enterText(_inSheet(find.byType(TextField)), '0');
    await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
    expect(_inSheet(find.text(L10n.profileMoneyInvalid)), findsOneWidget);

    await tester.enterText(_inSheet(find.byType(TextField)), '1200000');
    await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
    expect(find.text('1.200.000 đ'), findsOneWidget);

    await _tap(tester, find.text(L10n.profileMoney));
    await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.profileClear)));
    expect(find.text(L10n.notChosen), findsNWidgets(3));
  });

  _test('tuổi: 17 báo lỗi, 28 nhận, Xoá bỏ', (tester, _) async {
    await _tap(tester, find.text(L10n.profileAge));
    await tester.enterText(_inSheet(find.byType(TextField)), '17');
    await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
    expect(_inSheet(find.text(L10n.profileAgeInvalid)), findsOneWidget);

    await tester.enterText(_inSheet(find.byType(TextField)), '28');
    await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.done)));
    expect(find.text(L10n.profileAgeValue(28)), findsOneWidget);

    await _tap(tester, find.text(L10n.profileAge));
    await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.profileClear)));
    expect(find.text(L10n.notChosen), findsNWidgets(3));
  });

  _test('có thay đổi chưa lưu: quay lại thì hỏi, Ở lại giữ màn, Bỏ thì đóng', (tester, _) async {
    await _tap(tester, find.text(TravelOptions.likes[0]));
    await _tap(tester, find.byIcon(Icons.arrow_back));

    expect(find.text(L10n.profileLeaveTitle), findsOneWidget);
    await _tap(tester, find.widgetWithText(AppButton, L10n.profileStay));
    expect(find.text(L10n.profileTitle), findsOneWidget);

    await _tap(tester, find.byIcon(Icons.arrow_back));
    await _tap(tester, find.widgetWithText(AppButton, L10n.profileDiscard));
    expect(tester.takeException(), isNull);
  });

  _test('đã lưu rồi thì quay lại không hỏi', (tester, _) async {
    await _tap(tester, find.text(TravelOptions.likes[0]));
    await _tap(tester, find.widgetWithText(AppButton, L10n.profileSave));
    await _waitSnack(tester);
    await _tap(tester, find.byIcon(Icons.arrow_back));
    expect(find.text(L10n.profileLeaveTitle), findsNothing);
  });

  for (final size in const [Size(360, 800), Size(393, 852), Size(430, 932)]) {
    testWidgets('khung ${size.width.toInt()}×${size.height.toInt()} không tràn bố cục', (tester) async {
      tester.view.physicalSize = size * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final state = AppState();
      addTearDown(state.dispose);
      await tester.pumpWidget(_scope(AppScope(
        state: state,
        child: MaterialApp(theme: AppTheme.light(), home: const ProfileScreen()),
      )));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // Cuộn tới đáy để dựng hết các mục.
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Tấm chọn phương tiện cũng không tràn ở khung hẹp.
      await tester.ensureVisible(find.text(L10n.profileMove));
      await tester.pumpAndSettle();
      await tester.tap(find.text(L10n.profileMove));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  _test('hồ sơ đã có sẵn: mở màn nạp đúng giá trị, chưa sửa thì nút Lưu tắt', (tester, state) async {
    expect(find.text(TravelOptions.likes[0]), findsOneWidget);
    expect(_save(tester).onPressed, isNull);
  });

  testWidgets('Thông tin chuyến (RD-31): chuyến mới gợi ý lấy từ hồ sơ', (tester) async {
    tester.view.physicalSize = const Size(1200, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState()
      ..profile.likes.addAll({0})
      ..profile.far.add(0);
    addTearDown(state.dispose);
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(theme: AppTheme.light(), home: const TripInfoScreen()),
    ));
    await tester.pumpAndSettle();
    expect(find.text(L10n.fromProfile(TravelOptions.likes[0])), findsOneWidget);
    expect(find.text(L10n.fromProfile(TravelOptions.moveFar[0])), findsOneWidget);
  });

  testWidgets('Thông tin chuyến (RD-31): hồ sơ trống thì vẫn "Chưa chọn"', (tester) async {
    tester.view.physicalSize = const Size(1200, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState();
    addTearDown(state.dispose);
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(theme: AppTheme.light(), home: const TripInfoScreen()),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining(L10n.fromProfile('')), findsNothing);
    expect(find.text(L10n.notChosen), findsWidgets);
  });

  test('TravelProfile: sao chép, so sánh và ghi đè độc lập', () {
    final a = TravelProfile(likes: {0, 1}, style: 2, money: 500000);
    expect(a.isEmpty, isFalse);
    expect(TravelProfile().isEmpty, isTrue);

    final copy = a.copy();
    expect(copy.sameAs(a), isTrue);
    copy.likes.add(2);
    expect(copy.sameAs(a), isFalse, reason: 'bản sao không chia sẻ tập hợp với bản gốc');
    expect(a.likes, {0, 1});

    a.setFrom(copy);
    expect(a.likes, {0, 1, 2});
    expect(a.style, 2);
    expect(a.money, 500000);
  });

  test('TravelOptions: phương tiện gộp bỏ trùng theo thứ tự', () {
    expect(TravelOptions.moveNames({}, {}), isEmpty);
    expect(TravelOptions.moveNames({2}, {0}), ['Xe khách', 'Đi bộ']);
    // Ô tô cá nhân ở cả hai nhóm chỉ kể một lần.
    expect(TravelOptions.moveNames({3}, {3}), ['Ô tô cá nhân']);
    // Ảnh thẻ sở thích quay vòng theo chỉ số.
    expect(TravelOptions.photo(0), 'miquang');
    expect(TravelOptions.photo(TravelOptions.likes.length), 'miquang');
  });
}
