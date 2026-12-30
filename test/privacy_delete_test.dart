import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/app/location_consent_sync.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/data/fake_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/profile/state/account_deletion.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/notification_settings.dart';
import 'package:travel_connect/features/profile/presentation/account_delete_screen.dart';
import 'package:travel_connect/features/profile/presentation/blocked_people_screen.dart';
import 'package:travel_connect/features/profile/presentation/privacy_screen.dart';
import 'package:travel_connect/features/profile/presentation/settings_screen.dart';
import 'package:travel_connect/features/profile/state/blocked_people_controller.dart';
import 'package:travel_connect/features/profile/state/legal_documents.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/profile/state/notification_settings_controller.dart';

import 'support/fake_blocked_people_repository.dart';
import 'support/fake_location_service.dart';
import 'support/fake_notification_settings_repository.dart';

class _Host extends StatefulWidget {
  const _Host({required this.store, required this.state, required this.home, this.onSignOut});

  final LaunchStore store;
  final AppState state;
  final Widget home;
  final VoidCallback? onSignOut;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.state,
      child: LaunchScope(
        store: widget.store,
        onChanged: () => setState(() {}),
        onSignOut: widget.onSignOut,
        child: LocationConsentSync(
          child: MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: widget.store.darkMode ? ThemeMode.dark : ThemeMode.light,
            home: widget.home,
          ),
        ),
      ),
    );
  }
}

void _test(
  String description,
  Future<void> Function(WidgetTester, AppState, LaunchStore) body, {
  LaunchStore? launch,
  Widget home = const PrivacyScreen(),
  VoidCallback? onSignOut,
  void Function(AppState, LaunchStore)? setup,
  DeleteAccount? deleteAccount,
  FakeBlockedPeopleRepository? blocked,
  FakeNotificationSettingsRepository? push,
  List<LegalDocument>? legal,
  List<TripSummary> trips = const [],
}) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = const Size(1200, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState();
    addTearDown(state.dispose);
    final store = launch ?? LaunchStore(email: 'hoaian@example.com', verified: true);
    setup?.call(state, store);
    // Cài đặt đọc tên ở khối tài khoản từ hồ sơ (TASK-027): cần `ProviderScope` với repository giả.
    await tester.pumpWidget(ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        accountDeletionProvider.overrideWithValue(deleteAccount ?? _noDeleteExpected),
        blockedPeopleRepositoryProvider.overrideWithValue(blocked ?? FakeBlockedPeopleRepository()),
        legalDocumentsProvider.overrideWithValue(
          (document, {required messenger, required isVisible, required onBusy}) async => legal!.add(document),
        ),
        notificationSettingsRepositoryProvider.overrideWithValue(push ?? FakeNotificationSettingsRepository()),
        locationServiceProvider.overrideWith(FakeLocationService.new),
        tripManageRepositoryProvider.overrideWith((ref, _) => FakeTripManageRepository(seed: trips)),
      ],
      retry: (_, _) => null,
      child: _Host(store: store, state: state, home: home, onSignOut: onSignOut),
    ));
    await tester.pumpAndSettle();
    await body(tester, state, store);
  });
}

/// Màn đứng trước RD-47, để kiểm lần đầu mở và mở lại.
class _Opener extends StatelessWidget {
  const _Opener();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PrivacyScreen())),
          child: const Text('mở'),
        ),
      );
}

FakeLocationService _location(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(_Host)), listen: false).read(locationServiceProvider)
        as FakeLocationService;

Future<void> _openPrivacy(WidgetTester tester) async {
  await tester.tap(find.text('mở'));
  await tester.pumpAndSettle();
}

final _vi = lookupAppLocalizations(const Locale('vi'));

Future<Result<DateTime?>> _noDeleteExpected() => fail('không được gửi yêu cầu xoá tài khoản');

/// Ghi lại số lần gọi xoá; mỗi lần trả kết quả kế tiếp trong [results].
class _Deletion {
  _Deletion(this.results);

  final List<FutureOr<Result<DateTime?>>> results;
  var calls = 0;

  Future<Result<DateTime?>> call() async => results[calls++];
}

Trip _trip(int id, {int? people}) =>
    Trip(id: id, destinations: const [], start: DateTime(2026), end: DateTime(2026), people: people);

Future<void> _confirmDelete(WidgetTester tester) async {
  await _tap(tester, find.widgetWithText(AppButton, L10n.settingsDeleteAccount));
  expect(find.text(L10n.deleteAskTitle), findsOneWidget);
  await tester.tap(find.text(L10n.deleteConfirm));
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  _test('a: nhóm lựa chọn, quyền điện thoại, văn bản và tài khoản', (tester, _, _) async {
    expect(find.text(L10n.privacyYourChoices), findsOneWidget);
    expect(find.text(L10n.privacyDevicePermissions), findsOneWidget);
    expect(find.text(L10n.privacyTexts), findsOneWidget);
    expect(find.text(L10n.privacyPolicy), findsOneWidget);
    expect(find.text(L10n.privacyTerms), findsOneWidget);
    expect(find.text(L10n.settingsDeleteAccount), findsOneWidget);
    expect(find.text(L10n.privacyLocationOff), findsOneWidget);
  });

  _test('d: bật, tắt rồi bật lại vị trí, lưu qua LaunchStore', (tester, _, store) async {
    await _tap(tester, find.text(L10n.privacyLocation));
    await _tap(tester, find.text(L10n.privacyLocationAllow));
    expect(store.locationOn, isTrue);
    expect(find.text(L10n.privacyLocationWhileUsing), findsOneWidget);
    final saved = LaunchStore.fromJson(store.toJson());
    expect(saved.locationOn, isTrue);

    await _tap(tester, find.text(L10n.privacyLocation).last);
    await _tap(tester, find.text(L10n.privacyLocationStop));
    expect(store.locationOn, isFalse);
    expect(find.text(L10n.privacyLocationOff), findsOneWidget);
    expect(find.text(L10n.privacyLocationStopped), findsOneWidget);

    await _tap(tester, find.text(L10n.privacyLocation).last);
    await _tap(tester, find.text(L10n.privacyLocationAllow));
    expect(store.locationOn, isTrue);
    expect(find.text(L10n.privacyLocationWhileUsing), findsOneWidget);
  });

  // TASK-160: nút "Cho phép vị trí" gọi seam, nhãn theo quyền thật.
  const notAllowed = 'Chưa bật được vị trí. Các phần khác vẫn dùng được.';
  const serviceOff = 'Định vị của máy đang tắt. Bật trong Cài đặt của máy rồi thử lại.';

  const openSettings = 'Mở Cài đặt';

  for (final (access, notice) in [
    (LocationAccess.granted, L10n.privacyLocationAllowed),
    (LocationAccess.denied, notAllowed),
    (LocationAccess.serviceDisabled, serviceOff),
    (LocationAccess.deniedForever, notAllowed),
  ]) {
    _test('TC-T160-4: Cho phép vị trí → ${access.name}', (tester, _, store) async {
      final location = _location(tester)..requestAccess = access;
      await _tap(tester, find.text(L10n.privacyLocation));
      expect(location.requests, 0);
      await _tap(tester, find.text(L10n.privacyLocationAllow));

      final granted = access == LocationAccess.granted;
      expect(location.requests, 1);
      expect(location.settingsOpened, 0);
      expect(find.text(L10n.privacyLocationAllow), findsNothing);
      expect(find.text(notice), findsOneWidget);
      expect(find.text(openSettings), access == LocationAccess.deniedForever ? findsOneWidget : findsNothing);
      expect(find.text(granted ? L10n.privacyLocationWhileUsing : L10n.privacyLocationOff), findsOneWidget);
      expect(store.locationOn, granted);
    });
  }

  // Type B, Sang chốt 29/12 (TASK-160 §11 A7): từ chối hẳn thì chỉ mở Cài đặt khi bấm nút trong snackbar.
  for (final opens in [true, false]) {
    _test('TC-T160-4: từ chối hẳn, bấm Mở Cài đặt, mở được: $opens', (tester, _, _) async {
      final location = _location(tester)
        ..requestAccess = LocationAccess.deniedForever
        ..opensAppSettings = opens;
      await _tap(tester, find.text(L10n.privacyLocation));
      await _tap(tester, find.text(L10n.privacyLocationAllow));
      await _tap(tester, find.text(openSettings));
      expect(location.settingsOpened, 1);
      expect(find.text(openSettings), findsNothing);
      expect(find.text(notAllowed), opens ? findsNothing : findsOneWidget);
    });
  }

  _test('TC-T160-4: từ chối hẳn, rời màn rồi bấm Mở Cài đặt thì vẫn mở, không lỗi', (tester, _, _) async {
    final location = _location(tester)
      ..requestAccess = LocationAccess.deniedForever
      ..opensAppSettings = false;
    await _openPrivacy(tester);
    await _tap(tester, find.text(L10n.privacyLocation));
    await _tap(tester, find.text(L10n.privacyLocationAllow));
    await _tap(tester, find.byIcon(Icons.arrow_back));
    expect(find.byType(PrivacyScreen), findsNothing);
    await _tap(tester, find.text(openSettings));
    expect(location.settingsOpened, 1);
    expect(tester.takeException(), isNull);
  }, home: const _Opener());

  _test('TC-T160-4: snackbar có nút Mở Cài đặt tự đóng', (tester, _, _) async {
    _location(tester).requestAccess = LocationAccess.deniedForever;
    await _tap(tester, find.text(L10n.privacyLocation));
    await _tap(tester, find.text(L10n.privacyLocationAllow));
    expect(find.text(openSettings), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text(openSettings), findsNothing);
  });

  _test('TC-T160-4: bấm Cho phép vị trí hai lần khi chưa có trả lời thì chỉ hỏi một lần', (tester, _, _) async {
    final location = _location(tester)..requestGate = Completer<void>();
    await _tap(tester, find.text(L10n.privacyLocation));
    await _tap(tester, find.text(L10n.privacyLocationAllow));
    await _tap(tester, find.text(L10n.privacyLocationAllow));
    location.requestGate!.complete();
    await tester.pumpAndSettle();
    expect(location.requests, 1);
    expect(find.byType(PrivacyScreen), findsOneWidget);
    expect(find.text(L10n.privacyLocationWhileUsing), findsOneWidget);
  });

  _test('TC-T160-4: hệ điều hành huỷ hộp quyền không trả lời, quay lại app thì bấm lại được', (tester, _, _) async {
    final location = _location(tester)..requestGate = Completer<void>();
    await _tap(tester, find.text(L10n.privacyLocation));
    await _tap(tester, find.text(L10n.privacyLocationAllow));
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    location.requestGate = null;
    await _tap(tester, find.text(L10n.privacyLocationAllow));
    expect(location.requests, 2);
    expect(find.text(L10n.privacyLocationWhileUsing), findsOneWidget);
  });

  _test('TC-T160-4: đóng tấm trước khi có trả lời thì không đóng nhầm màn', (tester, _, _) async {
    final location = _location(tester)..requestGate = Completer<void>();
    await _tap(tester, find.text(L10n.privacyLocation));
    await _tap(tester, find.text(L10n.privacyLocationAllow));
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text(L10n.privacyLocationAllow), findsNothing);
    location.requestGate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(PrivacyScreen), findsOneWidget);
    expect(find.text(L10n.privacyLocationAllowed), findsOneWidget);
  });

  for (final on in [true, false]) {
    _test(
      'TC-T160-4: quyền chưa đọc xong thì nhãn theo cờ ($on), không hỏi quyền',
      (tester, _, _) async {
        final location = _location(tester)..checkGate = Completer<void>();
        await _openPrivacy(tester);
        expect(location.checks, 1);
        expect(find.text(on ? L10n.privacyLocationWhileUsing : L10n.privacyLocationOff), findsOneWidget);
        location.checkGate!.complete();
        await tester.pumpAndSettle();
        expect(location.requests, 0);
      },
      setup: (_, store) => store.locationOn = on,
      home: const _Opener(),
    );
  }

  _test(
    'TC-T160-5: ngừng dùng rồi mở lại màn thì vẫn tắt, không tự hỏi lại',
    (tester, _, store) async {
      final location = _location(tester);
      await _openPrivacy(tester);
      await _tap(tester, find.text(L10n.privacyLocation));
      await _tap(tester, find.text(L10n.privacyLocationStop));
      expect(store.locationOn, isFalse);
      expect(find.text(L10n.privacyLocationStopped), findsOneWidget);

      await _tap(tester, find.byIcon(Icons.arrow_back));
      expect(find.byType(PrivacyScreen), findsNothing);
      await _openPrivacy(tester);
      expect(find.text(L10n.privacyLocationOff), findsOneWidget);
      expect(location.requests, 0);
      expect(store.locationOn, isFalse);
    },
    setup: (_, store) => store.locationOn = true,
    home: const _Opener(),
  );

  _test(
    'TC-T160-5: thu hồi quyền ở Cài đặt máy rồi quay lại app thì nhãn và tấm về tắt, cờ giữ nguyên',
    (tester, _, store) async {
      expect(find.text(L10n.privacyLocationWhileUsing), findsOneWidget);
      await _tap(tester, find.text(L10n.privacyLocation));
      expect(find.text(L10n.privacyLocationStop), findsOneWidget);

      final location = _location(tester)..access = LocationAccess.denied;
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text(L10n.privacyLocationOff), findsOneWidget);
      expect(find.text(L10n.privacyLocationAllow), findsOneWidget);
      expect(find.text(L10n.privacyLocationStop), findsNothing);
      expect(location.requests, 0);
      expect(store.locationOn, isTrue);
    },
    setup: (_, store) => store.locationOn = true,
  );

  _test(
    'TC-T160-5: cờ còn bật, quyền bị thu hồi rồi được cấp lại thì nhãn về bật',
    (tester, _, _) async {
      final location = _location(tester)..access = LocationAccess.denied;
      await _tap(tester, find.text(L10n.privacyLocation));
      expect(find.text(L10n.privacyLocationOff), findsOneWidget);
      location.access = LocationAccess.granted;
      await _tap(tester, find.text(L10n.privacyLocationAllow));
      expect(location.requests, 1);
      expect(find.text(L10n.privacyLocationWhileUsing), findsOneWidget);
    },
    setup: (_, store) => store.locationOn = true,
  );

  _test(
    'TC-T160-6: tấm đang bật không còn công tắc báo trễ nền',
    (tester, _, _) async {
      await _tap(tester, find.text(L10n.privacyLocation));
      expect(find.text(L10n.privacyLocationStop), findsOneWidget);
      expect(find.text('Báo trễ khi không mở ứng dụng'), findsNothing);
      expect(find.text('Cả khi không mở'), findsNothing);
    },
    setup: (_, store) => store.locationOn = true,
  );

  // TASK-102, Type B Sang duyệt 25/12: nhãn đọc theo máy chủ, không còn theo `LaunchStore.pushKinds`.
  _test('d: hàng Thông báo hiện Đang bật/Đang tắt và mở màn loại thông báo', (tester, _, _) async {
    expect(find.text(L10n.privacyNotificationsOn), findsOneWidget);
    await _tap(tester, find.text(L10n.settingsNotifications));
    expect(find.text(L10n.settingsNotificationsTitle), findsWidgets);
    await _tap(tester, find.byIcon(Icons.arrow_back));
  });

  _test(
    'd: hàng Thông báo hiện Đang tắt khi tắt hết loại',
    (tester, _, _) async {
      expect(find.text(L10n.privacyNotificationsOff), findsOneWidget);
      expect(find.text(L10n.privacyNotificationsOn), findsNothing);
    },
    setup: (_, store) => store.locationOn = true,
    push: FakeNotificationSettingsRepository(const NotificationSettings(tripChanges: false, community: false)),
  );

  // TASK-101, Type B Sang duyệt 25/12: danh sách chặn đọc từ máy chủ, không còn ở `AppState`.
  final blocked = FakeBlockedPeopleRepository([blockedPerson(1, name: 'Nam Phong'), blockedPerson(2, name: 'Lan Chi')]);
  _test('e: bỏ chặn từng người', (tester, _, _) async {
    expect(find.text('Nam Phong'), findsOneWidget);
    await _tap(tester, find.text(L10n.privacyUnblock).first);
    expect(blocked.unblocked, ['acc-1']);
    expect(find.text(L10n.privacyUnblock), findsOneWidget);
  }, home: const BlockedPeopleScreen(), blocked: blocked);

  _test('f: chưa chặn ai', (tester, _, _) async {
    expect(find.text(L10n.privacyBlockedNone), findsOneWidget);
  }, home: const BlockedPeopleScreen());

  // TASK-103, Type B Sang duyệt 25/12: mở trang thật qua provider, không còn màn chữ mẫu.
  final legal = <LegalDocument>[];
  _test('g: chính sách mở đúng văn bản', (tester, _, _) async {
    await _tap(tester, find.text(L10n.privacyPolicy));
    expect(legal, [LegalDocument.privacyPolicy]);
  }, setup: (_, _) => legal.clear(), legal: legal);

  _test('h: điều khoản mở đúng văn bản', (tester, _, _) async {
    await _tap(tester, find.text(L10n.privacyTerms));
    expect(legal, [LegalDocument.terms]);
  }, setup: (_, _) => legal.clear(), legal: legal);

  _test(
    '74 a: nói rõ dữ liệu bị xoá và cảnh báo',
    (tester, _, _) async {
      expect(find.text(L10n.deleteNow), findsOneWidget);
      expect(find.text(L10n.deleteTripCount(1)), findsOneWidget);
      expect(find.text(L10n.deleteWarning), findsOneWidget);
    },
    home: const AccountDeleteScreen(),
    trips: const [TripSummary(id: 't1', membership: TripMembership(status: MembershipStatus.active))],
  );

  _test(
    '74 b: bấm Xoá tài khoản thì hỏi xác nhận lần hai, huỷ thì giữ nguyên',
    (tester, state, _) async {
      await _tap(tester, find.widgetWithText(AppButton, L10n.settingsDeleteAccount));
      expect(find.text(L10n.deleteAskTitle), findsOneWidget);
      await _tap(tester, find.text(L10n.cancel));
      expect(find.text(L10n.deleteAskTitle), findsNothing);
      expect(state.trips, hasLength(1));
    },
    home: const AccountDeleteScreen(),
    setup: (state, _) =>
        state.trips.add(Trip(id: 1, destinations: const [], start: DateTime(2026), end: DateTime(2026))),
  );

  _test(
    '74 a: có email thì dòng mở đầu ghi email',
    (tester, _, _) async {
      expect(find.text('${L10n.deleteIntro}hoaian@example.com'), findsOneWidget);
    },
    home: const AccountDeleteScreen(),
  );

  _test(
    '74 a: không có email thì chỉ ghi "Xoá vĩnh viễn tài khoản"',
    (tester, _, _) async {
      expect(find.text(L10n.deleteIntro.trim()), findsOneWidget);
    },
    launch: LaunchStore(verified: true),
    home: const AccountDeleteScreen(),
  );

  _test(
    '74 a: câu "Người đi cùng cũng mất chuyến đó" luôn ẩn vì contract chưa có chuyến nhóm',
    (tester, _, _) async {
      expect(find.text(L10n.deleteTripsRowSub), findsOneWidget);
      expect(find.textContaining('Người đi cùng'), findsNothing);
    },
    home: const AccountDeleteScreen(),
    setup: (state, _) => state.trips.add(_trip(1, people: 3)),
  );

  // Completer tạo trong thân test (vùng FakeAsync của testWidgets), không tạo lúc đăng ký test.
  final slow = _Deletion([]);
  var signedOutOk = false;
  _test(
    '74 c–d: đang xoá khoá hộp thoại; máy chủ trả 200 thì xoá trên máy, đóng phiên, báo đã xoá',
    (tester, state, _) async {
      final pending = Completer<Result<DateTime?>>();
      slow.results.add(pending.future);
      await _confirmDelete(tester);
      expect(slow.calls, 1);
      expect(find.text(L10n.deleteDeleting), findsOneWidget);
      final buttons = tester.widgetList<AppButton>(
        find.descendant(of: find.byType(AlertDialog), matching: find.byType(AppButton)),
      );
      expect(buttons.every((b) => b.onPressed == null), isTrue);
      // Chạm nền ngoài và nút quay lại đều không đóng hộp thoại khi đang xoá.
      await tester.tapAt(const Offset(4, 4));
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text(L10n.deleteDeleting), findsOneWidget);
      expect(signedOutOk, isFalse);

      pending.complete(Ok(DateTime.utc(2026, 12, 22, 9)));
      await tester.pumpAndSettle();
      expect(slow.calls, 1);
      expect(state.trips, isEmpty);
      expect(signedOutOk, isTrue);
      expect(find.text(L10n.deleteDone), findsOneWidget);
    },
    home: const AccountDeleteScreen(),
    setup: (state, _) => state.trips.add(_trip(1)),
    deleteAccount: slow.call,
    onSignOut: () => signedOutOk = true,
  );

  var signedOutAfter401 = false;
  _test(
    '74 d: gọi lại nhận 401 (repository trả Ok(null)) thì coi như đã xoá',
    (tester, _, _) async {
      await _confirmDelete(tester);
      await tester.pumpAndSettle();
      expect(signedOutAfter401, isTrue);
      expect(find.text(L10n.deleteDone), findsOneWidget);
    },
    home: const AccountDeleteScreen(),
    deleteAccount: _Deletion([const Ok(null)]).call,
    onSignOut: () => signedOutAfter401 = true,
  );

  final flaky = _Deletion([
    const Err(ServerFailure(code: 'COMMON_SERVICE_UNAVAILABLE', correlationId: 'ref-503')),
    Ok(DateTime.utc(2026, 12, 22, 9)),
  ]);
  var signOutsAfterRetry = 0;
  _test(
    '74: lỗi 503 đóng hộp thoại, giữ màn và phiên, có mã tham chiếu; Thử lại gửi lại yêu cầu',
    (tester, state, _) async {
      await _confirmDelete(tester);
      await tester.pumpAndSettle();
      expect(find.text(L10n.deleteAskTitle), findsNothing);
      expect(find.byType(AccountDeleteScreen), findsOneWidget);
      expect(find.text(_vi.stateErrorMessage), findsOneWidget);
      expect(find.text(_vi.stateErrorReference('ref-503')), findsOneWidget);
      expect(find.text(L10n.deleteDone), findsNothing);
      expect(signOutsAfterRetry, 0);
      expect(state.trips, hasLength(1));

      await _tap(tester, find.text(_vi.stateRetry));
      expect(flaky.calls, 2);
      expect(signOutsAfterRetry, 1);
      expect(find.text(L10n.deleteDone), findsOneWidget);
    },
    home: const AccountDeleteScreen(),
    setup: (state, _) => state.trips.add(_trip(1)),
    deleteAccount: flaky.call,
    onSignOut: () => signOutsAfterRetry++,
  );

  var signedOutOffline = false;
  _test(
    '74: mất mạng đóng hộp thoại, giữ màn và phiên, hiện câu mất mạng và Thử lại',
    (tester, _, _) async {
      await _confirmDelete(tester);
      await tester.pumpAndSettle();
      expect(find.text(L10n.deleteAskTitle), findsNothing);
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.text(_vi.stateRetry), findsOneWidget);
      expect(signedOutOffline, isFalse);
    },
    home: const AccountDeleteScreen(),
    deleteAccount: _Deletion([const Err(OfflineFailure())]).call,
    onSignOut: () => signedOutOffline = true,
  );

  _test(
    'Quyền riêng tư: hàng Xoá tài khoản mở RD-74',
    (tester, _, _) async {
      await _tap(tester, find.text(L10n.settingsDeleteAccount));
      expect(find.byType(AccountDeleteScreen), findsOneWidget);
    },
  );

  _test(
    'Cài đặt: hàng Quyền riêng tư, Người đã chặn, Xoá tài khoản mở đúng màn',
    (tester, _, _) async {
      await _tap(tester, find.text(L10n.settingsPrivacy));
      expect(find.byType(PrivacyScreen), findsOneWidget);
      await _tap(tester, find.byIcon(Icons.arrow_back));
      await _tap(tester, find.text(L10n.settingsBlockedPeople));
      expect(find.byType(BlockedPeopleScreen), findsOneWidget);
      await _tap(tester, find.byIcon(Icons.arrow_back));
      // BUG-008: đã nối `DELETE /account/me`, mở lại hàng trước đây tạm khoá.
      await _tap(tester, find.text(L10n.settingsDeleteAccount));
      expect(find.byType(AccountDeleteScreen), findsOneWidget);
    },
    home: const SettingsScreen(),
  );

  // Type B Sang duyệt 26/12: đổi cùng lý do với ca g, h.
  _test(
    'Cài đặt: liên kết chính sách và điều khoản mở đúng văn bản',
    (tester, _, _) async {
      await tester.scrollUntilVisible(find.text(L10n.settingsPrivacyPolicy), 200, scrollable: find.byType(Scrollable).first);
      await _tap(tester, find.text(L10n.settingsPrivacyPolicy));
      await tester.scrollUntilVisible(find.text(L10n.settingsTerms), 200, scrollable: find.byType(Scrollable).first);
      await _tap(tester, find.text(L10n.settingsTerms));
      expect(legal, [LegalDocument.privacyPolicy, LegalDocument.terms]);
    },
    home: const SettingsScreen(),
    setup: (_, _) => legal.clear(),
    legal: legal,
  );

  testWidgets('màn mới ở 4 cỡ màn, chữ 130%, sáng và tối: không tràn', (tester) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    for (final size in [const Size(360, 800), const Size(393, 852), const Size(400, 650), const Size(430, 932)]) {
      tester.view.physicalSize = size * 3;
      for (final dark in [false, true]) {
        for (final home in <Widget>[
          const PrivacyScreen(),
          const BlockedPeopleScreen(),
          const AccountDeleteScreen(),
        ]) {
          final state = AppState();
          final store = LaunchStore(email: 'hoaian@example.com')..darkMode = dark;
          await tester.pumpWidget(ProviderScope(
            overrides: [
              accountDeletionProvider.overrideWithValue(_noDeleteExpected),
              blockedPeopleRepositoryProvider.overrideWithValue(
                FakeBlockedPeopleRepository([blockedPerson(1, name: 'Nam Phong')]),
              ),
              notificationSettingsRepositoryProvider.overrideWithValue(FakeNotificationSettingsRepository()),
              locationServiceProvider.overrideWith(FakeLocationService.new),
            ],
            child: AppScope(
              state: state,
              child: LaunchScope(
                store: store,
                child: MaterialApp(
                  theme: AppTheme.light(),
                  darkTheme: AppTheme.dark(),
                  themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
                    child: child!,
                  ),
                  home: home,
                ),
              ),
            ),
          ));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '${home.runtimeType} tối=$dark ở $size');
          state.dispose();
        }
      }
    }
  });
}
