// TASK-102 · TC-01 → TC-13: màn Loại thông báo (RD-39e) và nhãn ở Quyền riêng tư (RD-47).
// TASK-155 · TC-T155-6 → 12, 15: khối "Thông báo đang tắt" và hỏi quyền khi bật công tắc đầu.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/shared/push_device/domain/push_device.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/profile/domain/notification_settings.dart';
import 'package:travel_connect/features/profile/presentation/notifications_settings_screen.dart';
import 'package:travel_connect/features/profile/presentation/privacy_screen.dart';
import 'package:travel_connect/features/profile/state/notification_settings_controller.dart';

import '../../../support/fake_location_service.dart';
import '../../../support/fake_notification_settings_repository.dart';
import '../../../support/fake_push_client.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));
const _trip = 'Thay đổi trong chuyến';
const _follow = 'Người theo dõi và bài mới';

/// Quyền và hộp xin quyền chỉ trả lời khi cổng tương ứng xong. Hộp trả "được phép".
class _GatedClient extends FakePushClient {
  _GatedClient({this.readGate, this.askGate})
    : super(status: PushAuthorization.denied, requestResult: PushAuthorization.authorized);

  final Completer<void>? readGate;
  final Completer<void>? askGate;

  @override
  Future<PushAuthorization?> authorization() async {
    await readGate?.future;
    return super.authorization();
  }

  @override
  Future<PushAuthorization?> requestPermission() async {
    requestCalls++;
    await askGate?.future;
    return status = requestResult;
  }
}

/// Máy chưa có quyền; hộp xin quyền trả [answer].
FakePushClient _denied([PushAuthorization answer = PushAuthorization.denied]) =>
    FakePushClient(status: PushAuthorization.denied, requestResult: answer);

const _asked = {'push.permissionAsked': 'true'};

/// [push] mặc định đã có quyền: các ca của TASK-102 không liên quan tới quyền của máy.
Future<void> _pump(
  WidgetTester tester,
  FakeNotificationSettingsRepository repo, {
  FakePushClient? push,
  Map<String, String> stored = const {},
  LaunchStore? launch,
  Widget screen = const NotificationsSettingsScreen(),
  Size size = const Size(400, 800),
  double scale = 1,
  bool dark = false,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      notificationSettingsRepositoryProvider.overrideWithValue(repo),
      locationServiceProvider.overrideWith(FakeLocationService.new),
      ...pushOverrides(
        client: push ?? FakePushClient(),
        store: MemorySecureStore({...stored}),
        repository: FakePushDeviceRepository(),
      ),
    ],
    retry: (_, _) => null,
    child: LaunchScope(
      store: launch ?? LaunchStore(),
      onChanged: () {},
      child: MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)),
              child: const Text('mở'),
            ),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('mở'));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Finder _row(String title) => find.ancestor(of: find.text(title), matching: find.byType(AppRowLayout));

Switch _switch(WidgetTester tester, String title) =>
    tester.widget(find.descendant(of: _row(title), matching: find.byType(Switch)));

Future<void> _tapSwitch(WidgetTester tester, String title) async {
  await tester.tap(find.descendant(of: _row(title), matching: find.byType(Switch)), warnIfMissed: false);
  await tester.pump();
}

void main() {
  testWidgets('TC-01 · hai công tắc theo máy chủ, bốn loại chưa có thì không hiện', (tester) async {
    await _pump(tester, FakeNotificationSettingsRepository());

    expect(_switch(tester, _trip).value, isTrue);
    expect(_switch(tester, _follow).value, isFalse);
    expect(find.text('Đi cùng nhau'), findsOneWidget);
    expect(find.text('Cộng đồng'), findsOneWidget);
    expect(find.text('Khi AI lên xong lịch trình'), findsOneWidget);
    expect(find.text('Người theo dõi mới, lượt thích, bình luận'), findsOneWidget);
    expect(find.text(L10n.settingsPushNote), findsOneWidget);
    for (final hidden in ['Trên đường đi', 'Nhắc lịch', 'Trễ giờ và thời tiết', 'Lời mời và yêu cầu', 'Tin nhắn']) {
      expect(find.text(hidden), findsNothing, reason: hidden);
    }
  });

  testWidgets('TC-02 · công tắc vắng thì ẩn cả nhóm, không coi là tắt', (tester) async {
    await _pump(tester, FakeNotificationSettingsRepository(const NotificationSettings(tripChanges: true)));

    expect(find.byType(Switch), findsOneWidget);
    expect(find.text(_trip), findsOneWidget);
    expect(find.text('Cộng đồng'), findsNothing);
  });

  testWidgets('TC-03 · đang tải thì chưa có công tắc', (tester) async {
    final repo = FakeNotificationSettingsRepository()..fetchGate = Completer();
    await _pump(tester, repo);
    expect(find.byType(StateView), findsOneWidget);
    expect(find.byType(Switch), findsNothing);

    repo.fetchGate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(Switch), findsNWidgets(2));
  });

  for (final (name, settings, failure, message) in [
    ('rỗng', const NotificationSettings(), null, _vi.stateErrorMessage),
    ('lỗi', const NotificationSettings(tripChanges: true), const ServerFailure(), _vi.stateErrorMessage),
    ('mất mạng', const NotificationSettings(tripChanges: true), const OfflineFailure(), _vi.stateOfflineMessage),
  ]) {
    testWidgets('TC-03 · $name: Thử lại đọc lại', (tester) async {
      final repo = FakeNotificationSettingsRepository(settings)..fetchFailure = failure;
      await _pump(tester, repo);
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(find.byType(Switch), findsNothing);

      repo
        ..fetchFailure = null
        ..settings = const NotificationSettings(tripChanges: true, community: false);
      await tester.tap(find.text(_vi.stateRetry));
      await tester.pumpAndSettle();
      expect(find.byType(Switch), findsNWidgets(2));
      expect(repo.fetches, 2);
    });
  }

  testWidgets('TC-04 · bật công tắc thì đổi ngay, gửi đúng công tắc đó', (tester) async {
    final repo = FakeNotificationSettingsRepository()..updateGate = Completer();
    await _pump(tester, repo);
    await _tapSwitch(tester, _follow);
    expect(_switch(tester, _follow).value, isTrue);

    repo.updateGate!.complete();
    await tester.pumpAndSettle();
    expect(_switch(tester, _follow).value, isTrue);
    expect(repo.updates, [(NotificationKind.community, true)]);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('TC-05 · bấm vào chữ cũng đổi', (tester) async {
    final repo = FakeNotificationSettingsRepository();
    await _pump(tester, repo);
    await tester.tap(find.text(_trip));
    await tester.pumpAndSettle();

    expect(_switch(tester, _trip).value, isFalse);
    expect(repo.updates, [(NotificationKind.tripChanges, false)]);
  });

  testWidgets('TC-06 · đang gửi thì cả hai công tắc khoá', (tester) async {
    final repo = FakeNotificationSettingsRepository()..updateGate = Completer();
    await _pump(tester, repo);
    await _tapSwitch(tester, _follow);
    expect(_switch(tester, _follow).onChanged, isNull);
    expect(_switch(tester, _trip).onChanged, isNull);
    await _tapSwitch(tester, _follow);
    await tester.tap(find.text(_trip), warnIfMissed: false);

    repo.updateGate!.complete();
    await tester.pumpAndSettle();
    expect(repo.updates, hasLength(1));
    expect(_switch(tester, _trip).onChanged, isNotNull);
  });

  testWidgets('TC-07 · lưu lỗi: về như cũ, Thử lại gửi đúng lựa chọn cũ', (tester) async {
    final repo = FakeNotificationSettingsRepository()
      ..updateFailure = const ServerFailure(messageVi: 'Câu của máy chủ');
    await _pump(tester, repo);
    await _tapSwitch(tester, _follow);
    await tester.pumpAndSettle();
    expect(_switch(tester, _follow).value, isFalse);
    // 5xx dùng câu chung của app (phiếu §7).
    expect(find.text(_vi.stateErrorMessage), findsOneWidget);

    repo.updateFailure = null;
    await tester.tap(find.text(_vi.stateRetry));
    await tester.pumpAndSettle();
    expect(repo.updates, [(NotificationKind.community, true), (NotificationKind.community, true)]);
    expect(_switch(tester, _follow).value, isTrue);
    expect(find.byType(SnackBar), findsNothing);
  });

  for (final (name, failure, message) in [
    ('mất mạng', const OfflineFailure(), _vi.stateOfflineMessage),
    (
      '422',
      const ApiFailure(code: 'COMMON_VALIDATION_FAILED', messageVi: 'Dữ liệu chưa hợp lệ.'),
      'Dữ liệu chưa hợp lệ.',
    ),
  ]) {
    testWidgets('TC-08 · $name: về như cũ và báo đúng câu', (tester) async {
      final repo = FakeNotificationSettingsRepository()..updateFailure = failure;
      await _pump(tester, repo);
      await _tapSwitch(tester, _trip);
      await tester.pumpAndSettle();

      expect(_switch(tester, _trip).value, isTrue);
      expect(find.text(message), findsOneWidget);
      expect(find.text(_vi.stateRetry), findsOneWidget);
    });
  }

  testWidgets('TC-09 · theo giá trị máy chủ trả', (tester) async {
    final repo = FakeNotificationSettingsRepository()
      ..updateReply = const NotificationSettings(tripChanges: false, community: false);
    await _pump(tester, repo);
    await _tapSwitch(tester, _follow);
    await tester.pumpAndSettle();

    expect(_switch(tester, _follow).value, isFalse);
    expect(_switch(tester, _trip).value, isFalse);
  });

  group('TC-10 · nhãn ở Quyền riêng tư', () {
    for (final (name, settings, label) in [
      ('một bật', const NotificationSettings(tripChanges: false, community: true), L10n.privacyNotificationsOn),
      ('tắt hết', const NotificationSettings(tripChanges: false, community: false), L10n.privacyNotificationsOff),
    ]) {
      testWidgets(name, (tester) async {
        await _pump(tester, FakeNotificationSettingsRepository(settings), screen: const PrivacyScreen());
        expect(find.descendant(of: _row(L10n.settingsNotifications), matching: find.text(label)), findsOneWidget);
      });
    }

    testWidgets('đang tải, lỗi: không có nhãn', (tester) async {
      final repo = FakeNotificationSettingsRepository()
        ..fetchGate = Completer()
        ..fetchFailure = const OfflineFailure();
      await _pump(tester, repo, screen: const PrivacyScreen());
      void noLabel() {
        for (final label in [L10n.privacyNotificationsOn, L10n.privacyNotificationsOff]) {
          expect(find.descendant(of: _row(L10n.settingsNotifications), matching: find.text(label)), findsNothing);
        }
      }

      noLabel();
      repo.fetchGate!.complete();
      await tester.pumpAndSettle();
      noLabel();
    });
  });

  testWidgets('TC-11 · mở từ Quyền riêng tư, tắt hết rồi quay lại: Đang tắt, chỉ đọc một lần', (tester) async {
    final repo = FakeNotificationSettingsRepository();
    await _pump(tester, repo, screen: const PrivacyScreen());
    await tester.tap(find.text(L10n.settingsNotifications));
    await tester.pumpAndSettle();
    await _tapSwitch(tester, _trip);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: _row(L10n.settingsNotifications), matching: find.text(L10n.privacyNotificationsOff)),
      findsOneWidget,
    );
    expect(repo.fetches, 1);
  });

  testWidgets('TC-12 · rời màn khi đang lưu: không exception, không báo gì', (tester) async {
    final repo = FakeNotificationSettingsRepository()
      ..updateGate = Completer()
      ..updateFailure = const ServerFailure();
    await _pump(tester, repo);
    await _tapSwitch(tester, _follow);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    repo.updateGate!.complete();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('rời màn thì câu báo lỗi và Thử lại đi theo màn', (tester) async {
    final repo = FakeNotificationSettingsRepository()..updateFailure = const ServerFailure();
    await _pump(tester, repo);
    await _tapSwitch(tester, _follow);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(_vi.stateRetry), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(_vi.stateRetry), findsNothing);
  });

  testWidgets('NFR-11 · trình đọc màn hình đọc tên và bật hay tắt trên cùng một dòng', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, FakeNotificationSettingsRepository());

    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^$_trip'))),
      isSemantics(hasToggledState: true, isToggled: true, hasTapAction: true, isEnabled: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^$_follow'))),
      isSemantics(hasToggledState: true, isToggled: false, hasTapAction: true, isEnabled: true),
    );
    handle.dispose();
  });

  testWidgets('TC-13 · bốn cỡ màn, chữ 130%, sáng tối: không tràn, dòng ≥48dp', (tester) async {
    for (final size in [const Size(360, 800), const Size(393, 852), const Size(400, 650), const Size(430, 932)]) {
      for (final dark in [false, true]) {
        await _pump(tester, FakeNotificationSettingsRepository(), size: size, scale: 1.3, dark: dark);
        expect(tester.takeException(), isNull, reason: '$size tối=$dark');
        for (final title in [_trip, _follow]) {
          expect(tester.getSize(_row(title)).height, greaterThanOrEqualTo(48));
        }
      }
    }
  });

  group('TC-T155-6 · chưa có quyền: khối ở trên cùng trong mọi trạng thái', () {
    final card = find.text(L10n.settingsPushOffTitle);

    testWidgets('có dữ liệu: công tắc vẫn bấm được', (tester) async {
      await _pump(tester, FakeNotificationSettingsRepository(), push: _denied());
      expect(card, findsOneWidget);
      expect(find.text(L10n.settingsPushOffBody), findsOneWidget);
      expect(tester.getTopLeft(card).dy, lessThan(tester.getTopLeft(find.text(_trip)).dy));
      expect(_switch(tester, _trip).onChanged, isNotNull);
      expect(_switch(tester, _follow).onChanged, isNotNull);
    });

    testWidgets('đang tải', (tester) async {
      final repo = FakeNotificationSettingsRepository()..fetchGate = Completer();
      await _pump(tester, repo, push: _denied());
      expect(card, findsOneWidget);
      expect(tester.getTopLeft(card).dy, lessThan(tester.getTopLeft(find.byType(StateView)).dy));
      repo.fetchGate!.complete();
      await tester.pumpAndSettle();
      expect(card, findsOneWidget);
    });

    for (final (name, settings, failure) in [
      ('rỗng', const NotificationSettings(), null),
      ('lỗi', const NotificationSettings(tripChanges: true), const ServerFailure()),
      ('mất mạng', const NotificationSettings(tripChanges: true), const OfflineFailure()),
    ]) {
      testWidgets(name, (tester) async {
        final repo = FakeNotificationSettingsRepository(settings)..fetchFailure = failure;
        await _pump(tester, repo, push: _denied());
        await tester.pumpAndSettle();
        expect(card, findsOneWidget);
        expect(tester.getTopLeft(card).dy, lessThan(tester.getTopLeft(find.text(_vi.stateRetry)).dy));
      });
    }

    testWidgets('được phép: không khối', (tester) async {
      await _pump(tester, FakeNotificationSettingsRepository());
      expect(card, findsNothing);
      expect(find.text(L10n.noticePermissionTurnOn), findsNothing);
    });
  });

  testWidgets('TC-T155-7 · Bật thông báo, cho phép: khối ẩn, báo và lưu cờ', (tester) async {
    final push = _denied(PushAuthorization.authorized);
    final launch = LaunchStore();
    await _pump(tester, FakeNotificationSettingsRepository(), push: push, launch: launch);
    await tester.tap(find.text(L10n.noticePermissionTurnOn));
    await tester.pumpAndSettle();

    expect(push.requestCalls, 1);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text(L10n.settingsPushOffTitle), findsNothing);
    expect(find.text(L10n.noticePermissionOnToast), findsOneWidget);
    expect(launch.notificationsOn, isTrue);
  });

  for (final (name, stored) in [('không cho phép', const <String, String>{}), ('đã từ chối hẳn', _asked)]) {
    testWidgets('TC-T155-7 · Bật thông báo, $name: giữ khối, bấm lại được', (tester) async {
      final push = _denied();
      final launch = LaunchStore(notificationsOn: true);
      await _pump(tester, FakeNotificationSettingsRepository(), push: push, stored: stored, launch: launch);
      await tester.tap(find.text(L10n.noticePermissionTurnOn));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text(L10n.settingsPushOffTitle), findsOneWidget);
      expect(find.text(L10n.noticePermissionOffToast), findsOneWidget);
      expect(launch.notificationsOn, isFalse);

      await tester.tap(find.text(L10n.noticePermissionTurnOn));
      await tester.pumpAndSettle();
      expect(push.requestCalls, 2);
    });
  }

  testWidgets('TC-T155-8 · bật công tắc lần đầu thì hỏi quyền một lần, sau đó chỉ lưu', (tester) async {
    final repo = FakeNotificationSettingsRepository();
    final push = _denied();
    await _pump(tester, repo, push: push);
    await _tapSwitch(tester, _follow);
    await tester.pumpAndSettle();
    expect(repo.updates, [(NotificationKind.community, true)]);
    expect(push.requestCalls, 1);
    expect(find.text(L10n.noticePermissionOffToast), findsOneWidget);
    expect(_switch(tester, _follow).value, isTrue);

    for (final on in [false, true]) {
      await _tapSwitch(tester, _trip);
      await tester.pumpAndSettle();
      expect(repo.updates.last, (NotificationKind.tripChanges, on));
    }
    expect(repo.updates, hasLength(3));
    expect(push.requestCalls, 1);
  });

  for (final (name, status, stored, title) in [
    ('đã từng xin', PushAuthorization.denied, _asked, _follow),
    ('đã có quyền', PushAuthorization.authorized, const <String, String>{}, _follow),
    ('tắt công tắc', PushAuthorization.denied, const <String, String>{}, _trip),
  ]) {
    testWidgets('TC-T155-9 · $name: chỉ lưu, không hỏi quyền', (tester) async {
      final repo = FakeNotificationSettingsRepository();
      final push = FakePushClient(status: status);
      await _pump(tester, repo, push: push, stored: stored);
      await _tapSwitch(tester, title);
      await tester.pumpAndSettle();
      expect(repo.updates, hasLength(1));
      expect(push.requestCalls, 0);
    });
  }

  for (final permissionFirst in [true, false]) {
    testWidgets(
      'TC-T155-10 · lưu lỗi, ${permissionFirst ? 'quyền trả trước' : 'lỗi lưu tới trước'}: câu còn lại là lỗi lưu',
      (tester) async {
        final repo = FakeNotificationSettingsRepository()
          ..updateFailure = const ServerFailure()
          ..updateGate = Completer();
        final push = _GatedClient(askGate: Completer());
        await _pump(tester, repo, push: push);
        await _tapSwitch(tester, _follow);
        await tester.pump();
        expect(push.requestCalls, 1);

        final gates = [push.askGate!, repo.updateGate!];
        for (final gate in permissionFirst ? gates : gates.reversed) {
          gate.complete();
          await tester.pump();
          // Câu cũ rút xuống xong thì câu mới mới lên.
          await tester.pump(const Duration(seconds: 1));
          await tester.pump(const Duration(seconds: 1));
        }

        expect(_switch(tester, _follow).value, isFalse);
        expect(find.text(_vi.stateErrorMessage), findsOneWidget);
        expect(find.text(_vi.stateRetry), findsOneWidget);
        expect(find.text(L10n.noticePermissionOnToast), findsNothing);
        expect(find.text(L10n.settingsPushOffTitle), findsNothing);
      },
    );
  }

  testWidgets('câu lỗi đang hiện lại mà đổi công tắc khác: câu cũ không trồi lên', (tester) async {
    final repo = FakeNotificationSettingsRepository()..updateFailure = const ServerFailure();
    final push = _GatedClient(askGate: Completer());
    await _pump(tester, repo, push: push);
    await _tapSwitch(tester, _follow);
    await tester.pumpAndSettle();
    expect(find.text(_vi.stateRetry), findsOneWidget);

    push.askGate!.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    repo.updateFailure = null;
    await _tapSwitch(tester, _trip);
    await tester.pumpAndSettle();
    expect(repo.updates.last, (NotificationKind.tripChanges, false));
    expect(find.text(_vi.stateRetry), findsNothing);
  });

  testWidgets('trở lại app sau khi đổi quyền ở Cài đặt Android: khối đổi theo', (tester) async {
    final push = FakePushClient(status: PushAuthorization.denied);
    await _pump(tester, FakeNotificationSettingsRepository(), push: push);
    expect(find.text(L10n.settingsPushOffTitle), findsOneWidget);
    push.status = PushAuthorization.authorized;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text(L10n.settingsPushOffTitle), findsNothing);
    expect(push.requestCalls, 0);
  });

  testWidgets('TC-T155-15a · đang đọc quyền: lưu ngay, đọc xong mới hỏi đúng một lần', (tester) async {
    final repo = FakeNotificationSettingsRepository();
    final push = _GatedClient(readGate: Completer());
    await _pump(tester, repo, push: push);
    await _tapSwitch(tester, _follow);
    await tester.pumpAndSettle();
    expect(repo.updates, hasLength(1));
    expect(push.requestCalls, 0);

    push.readGate!.complete();
    await tester.pumpAndSettle();
    expect(push.requestCalls, 1);
  });

  testWidgets('TC-T155-15b · lưu chưa xong: hỏi quyền ngay', (tester) async {
    final repo = FakeNotificationSettingsRepository()..updateGate = Completer();
    final push = _denied(PushAuthorization.authorized);
    await _pump(tester, repo, push: push);
    await _tapSwitch(tester, _follow);
    await tester.pump();
    expect(push.requestCalls, 1);
    expect(_switch(tester, _follow).onChanged, isNull);
    repo.updateGate!.complete();
    await tester.pumpAndSettle();
    expect(_switch(tester, _follow).value, isTrue);
  });

  testWidgets('rời màn khi đang đọc quyền: không mở hộp quyền ở màn khác', (tester) async {
    final push = _GatedClient(readGate: Completer());
    await _pump(tester, FakeNotificationSettingsRepository(), push: push);
    await _tapSwitch(tester, _follow);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    push.readGate!.complete();
    await tester.pumpAndSettle();
    expect(push.requestCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TC-T155-12 · khối quyền: bốn cỡ màn, chữ 130%, sáng tối, có dữ liệu và lỗi', (tester) async {
    for (final size in [const Size(360, 800), const Size(393, 852), const Size(400, 650), const Size(430, 932)]) {
      for (final dark in [false, true]) {
        for (final failure in [null, const OfflineFailure()]) {
          final repo = FakeNotificationSettingsRepository()..fetchFailure = failure;
          await _pump(tester, repo, push: _denied(), size: size, scale: 1.3, dark: dark);
          expect(tester.takeException(), isNull, reason: '$size tối=$dark lỗi=$failure');
          final button = find.widgetWithText(AppButton, L10n.noticePermissionTurnOn);
          expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
        }
      }
    }
  });
}
