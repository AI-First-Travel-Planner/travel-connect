import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/profile/state/account_deletion.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/notification_settings.dart';
import 'package:travel_connect/features/profile/presentation/account_delete_screen.dart';
import 'package:travel_connect/features/profile/presentation/blocked_people_screen.dart';
import 'package:travel_connect/features/profile/presentation/privacy_screen.dart';
import 'package:travel_connect/features/profile/presentation/settings_screen.dart';
import 'package:travel_connect/features/profile/presentation/text_page_screen.dart';
import 'package:travel_connect/features/profile/state/blocked_people_controller.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/profile/state/notification_settings_controller.dart';

import 'support/fake_blocked_people_repository.dart';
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
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: widget.store.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: widget.home,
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
        notificationSettingsRepositoryProvider.overrideWithValue(push ?? FakeNotificationSettingsRepository()),
      ],
      retry: (_, _) => null,
      child: _Host(store: store, state: state, home: home, onSignOut: onSignOut),
    ));
    await tester.pumpAndSettle();
    await body(tester, state, store);
  });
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

  _test('b: bật ghi nhớ thì hiện hàng La Cà đang nhớ', (tester, _, store) async {
    expect(find.text(L10n.privacyAiNotes), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    await _tap(tester, find.text(L10n.privacyAiMemory));
    expect(store.aiMemory, isFalse);
    expect(store.aiNotes, isEmpty);
    expect(find.text(L10n.privacyAiNotes), findsNothing);
  }, setup: (_, store) => store.aiNotes.addAll(['Ăn chay', 'Đi chậm']));

  _test('c: xoá từng điều đã nhớ, hoàn tác được, xoá hết thì rỗng', (tester, _, store) async {
    await _tap(tester, find.text(L10n.privacyAiNotes));
    expect(find.text('Ăn chay'), findsOneWidget);
    await _tap(tester, find.byIcon(Icons.delete_outline).first);
    expect(store.aiNotes, ['Đi chậm']);
    expect(find.text('Ăn chay'), findsNothing);
    await _tap(tester, find.text(L10n.undo));
    expect(store.aiNotes, ['Ăn chay', 'Đi chậm']);
    await _tap(tester, find.byIcon(Icons.delete_outline).first);
    await _tap(tester, find.byIcon(Icons.delete_outline).first);
    expect(store.aiNotes, isEmpty);
    expect(find.text(L10n.privacyAiNotesEmpty), findsOneWidget);
  }, setup: (_, store) => store.aiNotes.addAll(['Ăn chay', 'Đi chậm']));

  _test('d: bật, tắt rồi bật lại vị trí, lưu qua LaunchStore', (tester, _, store) async {
    await _tap(tester, find.text(L10n.privacyLocation));
    await _tap(tester, find.text(L10n.privacyLocationAllow));
    expect(store.locationOn, isTrue);
    expect(find.text(L10n.privacyLocationWhileUsing), findsOneWidget);
    final saved = LaunchStore.fromJson(store.toJson());
    expect(saved.locationOn, isTrue);

    await _tap(tester, find.text(L10n.privacyLocation).last);
    await _tap(tester, find.text(L10n.privacyLocationBackground));
    expect(store.locationBackground, isTrue);
    expect(find.text(L10n.privacyLocationAlways), findsOneWidget);

    await _tap(tester, find.text(L10n.privacyLocation).last);
    await _tap(tester, find.text(L10n.privacyLocationStop));
    expect(store.locationOn, isFalse);
    expect(store.locationBackground, isFalse);
    expect(find.text(L10n.privacyLocationOff), findsOneWidget);
    expect(find.text(L10n.privacyLocationStopped), findsOneWidget);

    await _tap(tester, find.text(L10n.privacyLocation).last);
    await _tap(tester, find.text(L10n.privacyLocationAllow));
    expect(store.locationOn, isTrue);
    expect(find.text(L10n.privacyLocationWhileUsing), findsOneWidget);
  });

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

  _test('g: chính sách mở và xổ từng mục', (tester, _, _) async {
    await _tap(tester, find.text(L10n.privacyPolicy));
    expect(find.byType(TextPageScreen), findsOneWidget);
    final first = L10n.policySections.first.$1;
    expect(find.text(L10n.policySections.first.$2.first), findsNothing);
    await _tap(tester, find.text(first));
    expect(find.text(L10n.policySections.first.$2.first), findsOneWidget);
  });

  _test('h: điều khoản mở và xổ từng mục', (tester, _, _) async {
    await _tap(tester, find.text(L10n.privacyTerms));
    expect(find.byType(TextPageScreen), findsOneWidget);
    final first = L10n.termsSections.first.$1;
    await _tap(tester, find.text(first));
    expect(find.text(L10n.termsSections.first.$2.first), findsOneWidget);
  });

  _test(
    '74 a: nói rõ dữ liệu bị xoá và cảnh báo',
    (tester, state, _) async {
      state.trips.add(Trip(id: 1, destinations: const [], start: DateTime(2026), end: DateTime(2026)));
      await tester.pump();
      expect(find.text(L10n.deleteNow), findsOneWidget);
      expect(find.text(L10n.deleteTripCount(1)), findsOneWidget);
      expect(find.text(L10n.deleteWarning), findsOneWidget);
    },
    home: const AccountDeleteScreen(),
    setup: (state, _) =>
        state.trips.add(Trip(id: 1, destinations: const [], start: DateTime(2026), end: DateTime(2026))),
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

  _test(
    'Cài đặt: liên kết chính sách và điều khoản mở đúng màn',
    (tester, _, _) async {
      await tester.scrollUntilVisible(find.text(L10n.settingsPrivacyPolicy), 200, scrollable: find.byType(Scrollable).first);
      await _tap(tester, find.text(L10n.settingsPrivacyPolicy));
      expect(find.byType(TextPageScreen), findsOneWidget);
      await _tap(tester, find.byIcon(Icons.close));
      await tester.scrollUntilVisible(find.text(L10n.settingsTerms), 200, scrollable: find.byType(Scrollable).first);
      await _tap(tester, find.text(L10n.settingsTerms));
      expect(find.byType(TextPageScreen), findsOneWidget);
    },
    home: const SettingsScreen(),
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
          const TextPageScreen(kind: TextPageKind.policy),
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
