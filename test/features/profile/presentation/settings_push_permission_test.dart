// TASK-155 · TC-T155-4, 5, 11, 12: dòng "Thông báo" ở Cài đặt (RD-39) theo quyền thật của máy.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/shared/push_device/domain/push_device.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/presentation/settings_screen.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/profile/state/notification_settings_controller.dart';

import '../../../support/fake_notification_settings_repository.dart';
import '../../../support/fake_push_client.dart';
import '../../../support/profile_scope.dart' show legacyTripOverride;

/// Lần đọc quyền chỉ trả lời khi [gate] xong.
class _SlowReadClient extends FakePushClient {
  _SlowReadClient() : super(status: PushAuthorization.denied);

  final gate = Completer<void>();

  @override
  Future<PushAuthorization?> authorization() async {
    await gate.future;
    return super.authorization();
  }
}

Future<void> _pump(
  WidgetTester tester,
  FakePushClient client, {
  Map<String, String>? stored,
  Size size = const Size(400, 1400),
  double scale = 1,
  bool dark = false,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  AppColors.apply(dark ? Brightness.dark : Brightness.light);
  addTearDown(AppColors.reset);
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      notificationSettingsRepositoryProvider.overrideWithValue(FakeNotificationSettingsRepository()),
      legacyTripOverride,
      ...pushOverrides(client: client, store: MemorySecureStore(stored), repository: FakePushDeviceRepository()),
    ],
    retry: (_, _) => null,
    child: AppScope(
      state: state,
      child: LaunchScope(
        store: LaunchStore(email: 'hoaian@example.com', verified: true),
        onChanged: () {},
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const SettingsScreen(),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

final _row = find.ancestor(of: find.text(L10n.settingsNotifications), matching: find.byType(AppRowLayout));
final _off = find.descendant(of: _row, matching: find.text(L10n.settingsNotificationsOff));

Future<void> _openPush(WidgetTester tester) async {
  await tester.ensureVisible(_row);
  await tester.tap(_row);
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.arrow_back));
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, status, stored, matcher) in [
    ('được phép: không nhãn', PushAuthorization.authorized, <String, String>{}, findsNothing),
    ('đã từ chối: Đang tắt', PushAuthorization.denied, {'push.permissionAsked': 'true'}, findsOneWidget),
    ('chưa từng hỏi: Đang tắt', PushAuthorization.denied, <String, String>{}, findsOneWidget),
  ]) {
    testWidgets('TC-T155-4 · $name', (tester) async {
      await _pump(tester, FakePushClient(status: status), stored: stored);
      expect(_off, matcher);
    });
  }

  testWidgets('TC-T155-4 · đang đọc lần đầu: không nhãn', (tester) async {
    final client = _SlowReadClient();
    await _pump(tester, client);
    expect(_off, findsNothing);

    client.gate.complete();
    await tester.pumpAndSettle();
    expect(_off, findsOneWidget);
  });

  testWidgets('TC-T155-5 · bật ở màn con rồi quay lại thì hết nhãn; tắt ở Cài đặt Android thì có lại', (tester) async {
    final client = FakePushClient(status: PushAuthorization.denied, requestResult: PushAuthorization.authorized);
    await _pump(tester, client);
    expect(_off, findsOneWidget);
    await _openPush(tester);
    await tester.tap(find.text(L10n.noticePermissionTurnOn));
    await tester.pumpAndSettle();
    await _back(tester);
    expect(_off, findsNothing);

    client.status = PushAuthorization.denied;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(_off, findsOneWidget);
  });

  testWidgets('AC-T155-3 · quay lại từ màn con thì đọc lại quyền', (tester) async {
    final client = FakePushClient(status: PushAuthorization.denied);
    await _pump(tester, client);
    await _openPush(tester);
    client.status = PushAuthorization.authorized;
    await _back(tester);
    expect(_off, findsNothing);
  });

  testWidgets('TC-T155-11 · mở Cài đặt rồi màn con, không bấm gì: không hỏi quyền', (tester) async {
    final client = FakePushClient(status: PushAuthorization.denied);
    await _pump(tester, client);
    await _openPush(tester);
    expect(find.text(L10n.settingsPushOffTitle), findsOneWidget);
    expect(client.requestCalls, 0);
  });

  testWidgets('NFR-11 · nhãn "Đang tắt" đọc cùng tên dòng', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, FakePushClient(status: PushAuthorization.denied));
    expect(
      find.bySemanticsLabel(RegExp('^${L10n.settingsNotifications}\\s+${L10n.settingsNotificationsOff}\$')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('TC-T155-12 · RD-39 khi chưa có quyền: bốn cỡ màn, chữ 130%, sáng tối', (tester) async {
    for (final size in [const Size(360, 800), const Size(393, 852), const Size(400, 650), const Size(430, 932)]) {
      for (final dark in [false, true]) {
        await _pump(tester, FakePushClient(status: PushAuthorization.denied), size: size, scale: 1.3, dark: dark);
        await tester.scrollUntilVisible(_row, 200, scrollable: find.byType(Scrollable).first);
        expect(tester.takeException(), isNull, reason: '$size tối=$dark');
        expect(_off, findsOneWidget);
        expect(tester.getSize(_row).height, greaterThanOrEqualTo(48));
      }
    }
  });
}
