import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_persistence.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';

import 'core/design_system/contrast_test.dart' show contrastRatio;
import 'support/auth_mocks.dart';

/// Màu chỉ có ở bảng sáng: nếu còn thấy khi đang ở giao diện tối thì chỗ đó
/// đã chụp màu lúc dựng, không đổi theo theme.
Set<String> _lightOnly() {
  const light = AppColorPalette.light;
  const dark = AppColorPalette.dark;
  String hex(Color c) => '#${c.toARGB32().toRadixString(16).padLeft(8, '0')}';
  final lightHex = {
    for (final c in [light.background, light.surface, light.surfaceVariant, light.textPrimary, light.textSecondary, light.textMuted, light.border]) hex(c),
  };
  final darkHex = {
    for (final c in [dark.background, dark.surface, dark.surfaceVariant, dark.textPrimary, dark.textSecondary, dark.textMuted, dark.border]) hex(c),
  };
  return lightHex.difference(darkHex);
}

String _hex(Color c) => '#${c.toARGB32().toRadixString(16).padLeft(8, '0')}';

Future<LaunchPersistence> _signedIn() async {
  final persistence = await LaunchPersistence.memory();
  await persistence.save(LaunchStore(onboarded: true, signedIn: true, email: 'hoaian@example.com', verified: true));
  return persistence;
}

void _expectNoStaleColors(WidgetTester tester, String where) {
  final stale = _lightOnly();
  final hits = <String>[
    for (final e in find.byType(Text, skipOffstage: false).evaluate())
      if ((e.widget as Text).style?.color case final c? when stale.contains(_hex(c))) 'chữ "${(e.widget as Text).data}": ${_hex(c)}',
    for (final e in find.byType(Icon, skipOffstage: false).evaluate())
      if ((e.widget as Icon).color case final c? when stale.contains(_hex(c))) 'icon ${(e.widget as Icon).icon?.codePoint}: ${_hex(c)}',
  ];
  expect(hits, isEmpty, reason: '$where còn màu sáng ở giao diện tối: ${hits.take(15).join(' ; ')}');
}

Color _backdropOf(Element element) {
  Color? found;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    Color? color;
    if (widget is Material) color = widget.color;
    if (widget is ColoredBox) color = widget.color;
    if (widget is DecoratedBox) {
      final decoration = widget.decoration;
      if (decoration is BoxDecoration) color = decoration.color ?? decoration.gradient?.colors.first;
    }
    if (widget is Container) {
      final decoration = widget.decoration;
      if (widget.color != null) color = widget.color;
      if (decoration is BoxDecoration) color = decoration.color ?? decoration.gradient?.colors.first;
    }
    if (color != null && color.a == 1) {
      found = color;
      return false;
    }
    return true;
  });
  return found ?? AppColors.background;
}

/// Chữ nằm trên ảnh hoặc dải chuyển màu: độ tương phản tuỳ ảnh nên không đo tĩnh được.
bool _overPhoto(Element element) {
  var over = false;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    if (widget is Image || widget is PlaceImage) {
      over = true;
      return false;
    }
    final decoration = widget is DecoratedBox
        ? widget.decoration
        : widget is Container
            ? widget.decoration
            : null;
    if (decoration is BoxDecoration && decoration.gradient != null) {
      over = true;
      return false;
    }
    return true;
  });
  return over;
}

void _expectContrast(WidgetTester tester, String where) {
  for (final e in find.byType(Text).evaluate()) {
    final text = e.widget as Text;
    final color = text.style?.color;
    if (color == null || color.a < 1 || text.data == null || (text.data?.trim().isEmpty ?? true)) continue;
    if (_overPhoto(e)) continue;
    final bg = _backdropOf(e);
    final ratio = contrastRatio(color, bg);
    expect(
      ratio,
      greaterThanOrEqualTo(4.5),
      reason: '$where: "${text.data}" ${_hex(color)} trên nền ${_hex(bg)} chỉ $ratio:1',
    );
  }
}

void main() {
  setUp(AppColors.reset);
  tearDown(AppColors.reset);

  testWidgets('đổi giao diện tối khi Cài đặt đang mở: mọi chữ đổi màu ngay, kể cả tiêu đề nhóm', (tester) async {
    tester.view.physicalSize = const Size(1200, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(TravelConnectApp(authRepository: MockAuthRepository(), persistence: await _signedIn()));
    await tester.pumpAndSettle();
    await tester.tap(find.text(L10n.navMe));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(L10n.settingsDark), 200, scrollable: find.byType(Scrollable).last);

    final activity = find.text(L10n.settingsYourActivity);
    final before = tester.widget<Text>(activity).style!.color;
    await tester.tap(find.text(L10n.settingsDark));
    await tester.pumpAndSettle();
    final after = tester.widget<Text>(activity).style!.color;

    expect(after, isNot(before), reason: 'tiêu đề nhóm "Hoạt động của bạn" phải đổi màu');
    expect(after, AppColorPalette.dark.textPrimary);
    _expectNoStaleColors(tester, 'Cài đặt');
    _expectContrast(tester, 'Cài đặt');
  });

  testWidgets('màn đã dựng sẵn bên dưới Navigator cũng đổi màu khi bật tối', (tester) async {
    tester.view.physicalSize = const Size(1200, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(TravelConnectApp(authRepository: MockAuthRepository(), persistence: await _signedIn()));
    await tester.pumpAndSettle();
    await tester.tap(find.text(L10n.navMe));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(L10n.settingsDark), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text(L10n.settingsDark));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    _expectNoStaleColors(tester, 'Trang cá nhân (mở sẵn dưới Cài đặt)');
    _expectContrast(tester, 'Trang cá nhân');
  });

  testWidgets('các màn chính ở giao diện tối: không còn màu sáng, chữ ≥4.5:1', (tester) async {
    tester.view.physicalSize = const Size(1200, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final persistence = await LaunchPersistence.memory();
    await persistence.save(LaunchStore(
      onboarded: true,
      signedIn: true,
      email: 'hoaian@example.com',
      verified: true,
      darkMode: true,
    ));

    await tester.pumpWidget(TravelConnectApp(authRepository: MockAuthRepository(), persistence: persistence));
    await tester.pumpAndSettle();
    _expectNoStaleColors(tester, 'Trang chủ');
    _expectContrast(tester, 'Trang chủ');

    await tester.tap(find.text(L10n.navMe));
    await tester.pumpAndSettle();
    _expectNoStaleColors(tester, 'Trang cá nhân');

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    _expectNoStaleColors(tester, 'Cài đặt');

    for (final (label, screen) in [
      (L10n.settingsPrivacy, 'Quyền riêng tư'),
      (L10n.settingsBlockedPeople, 'Người đã chặn'),
      (L10n.settingsDeleteAccount, 'Xoá tài khoản'),
      (L10n.settingsOffline, 'Dùng khi mất mạng'),
      (L10n.settingsNotifications, 'Thông báo'),
    ]) {
      await tester.scrollUntilVisible(find.text(label), 200, scrollable: find.byType(Scrollable).last);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      _expectNoStaleColors(tester, screen);
      _expectContrast(tester, screen);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Tạo chuyến đi và Lịch trình ở giao diện tối: không còn màu sáng, chữ ≥4.5:1', (tester) async {
    tester.view.physicalSize = const Size(1200, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState();
    addTearDown(state.dispose);
    final trip = state.addTrip(TripDraft(
      destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
      start: DateTime(2026, 12, 20),
      end: DateTime(2026, 12, 21),
      people: 2,
    ));
    final store = LaunchStore(email: 'hoaian@example.com', verified: true)..darkMode = true;
    AppColors.apply(Brightness.dark);
    for (final (home, where) in [(const TripInfoScreen(), 'Tạo chuyến đi'), (ItineraryScreen(trip: trip), 'Lịch trình')]) {
      await tester.pumpWidget(AppScope(
        state: state,
        child: LaunchScope(
          store: store,
          child: MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: ThemeMode.dark,
            home: home,
          ),
        ),
      ));
      await tester.pumpAndSettle();
      _expectNoStaleColors(tester, where);
      _expectContrast(tester, where);
    }
  });

  testWidgets('màn chào ở giao diện tối: chữ đủ tương phản', (tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final persistence = await LaunchPersistence.memory();
    await persistence.save(LaunchStore(onboarded: true, darkMode: true));
    await tester.pumpWidget(TravelConnectApp(authRepository: MockAuthRepository(), persistence: persistence));
    await tester.pumpAndSettle();
    _expectNoStaleColors(tester, 'Đăng nhập');
    _expectContrast(tester, 'Đăng nhập');
  });
}
