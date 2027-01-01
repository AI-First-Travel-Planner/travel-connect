// TASK-173 · TC-T173-18, 19, 30 và TASK-174: phiên của tài khoản số trong app. Số chỉ nằm trong bộ nhớ, không ghi xuống máy.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_persistence.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/di/data_overrides.dart' show avatarOverride;
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/domain/identity_client.dart';
import 'package:travel_connect/features/auth/presentation/forgot_password_screen.dart';
import 'package:travel_connect/features/auth/presentation/new_password_screen.dart';
import 'package:travel_connect/features/auth/presentation/phone_code_screen.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/data/fake_travel_profile_repository.dart';
import 'package:travel_connect/features/profile/presentation/account_delete_screen.dart';
import 'package:travel_connect/features/profile/presentation/settings_screen.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/profile/state/travel_profile_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

import '../support/auth_mocks.dart';
import '../support/fake_location_service.dart';
import '../support/fake_community_navigator.dart';
import '../support/profile_scope.dart' show legacyTripOverride;

const _phone = '+84901234567';
const _otherPhone = '+84912345678';
const _oldEmail = 'cu@example.com';

late MockAuthRepository _repo;

AuthAccount _account(String phone, {String? id}) => AuthAccount(
      id: id ?? 'acc-$phone',
      displayName: 'Hoài An',
      phoneNumber: phone,
      signInMethods: const [SignInMethod.phonePassword],
      emailVerification: EmailVerificationStatus.notRequired,
      consent: AuthConsent(termsVersion: '2026-12', acceptedAt: DateTime.utc(2026, 12, 20)),
      createdAt: DateTime.utc(2026, 12, 20),
    );

AppState _state(WidgetTester tester) => AppScope.read(tester.element(find.byType(Navigator).first));

Future<void> _open(WidgetTester tester, {LaunchStore? launch, LaunchPersistence? persistence}) async {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      legacyTripOverride,
      ...communityOverrides(MockCommunityRepository(latency: Duration.zero), FakeCommunityNavigator()),
      avatarOverride,
      locationServiceProvider.overrideWith(FakeLocationService.new),
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      travelProfileRepositoryProvider.overrideWithValue(FakeTravelProfileRepository()),
    ],
    retry: (_, _) => null,
    child: TravelConnectApp(authRepository: _repo, launch: launch, persistence: persistence),
  ));
  await tester.pumpAndSettle();
}

/// [me] là kết quả `GET /account/me` sau khi đăng nhập, mặc định đọc được [account].
Future<void> _login(WidgetTester tester, AuthAccount account, {Result<AuthAccount>? me}) async {
  when(() => _repo.signInWithPhone(phoneNumber: any(named: 'phoneNumber'), password: any(named: 'password')))
      .thenAnswer((_) async => Ok(account));
  when(() => _repo.fetchAccount()).thenAnswer((_) async => me ?? Ok(account));
  if (find.text(L10n.authWelcomeTitle).evaluate().isNotEmpty) {
    await tester.tap(find.text(L10n.authLogin));
    await tester.pumpAndSettle();
  }
  await tester.enterText(find.byType(TextField).at(0), '0${account.phoneNumber!.substring(3)}');
  await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
  await tester.tap(find.widgetWithText(FilledButton, L10n.authLogin));
  await tester.pumpAndSettle();
  expect(find.byType(HomeScreen), findsOneWidget);
}

/// Máy chủ thu hồi phiên, app quay lại màn trước.
Future<void> _expire(WidgetTester tester) async {
  when(() => _repo.fetchAccount(forceRefresh: true))
      .thenAnswer((_) async => const Err(UnauthenticatedFailure(code: 'AUTH_SESSION_REVOKED')));
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pumpAndSettle();
  expect(find.text(L10n.authSessionExpired), findsOneWidget);
}

/// Thêm một chuyến trong máy để biết dữ liệu còn hay đã dọn.
void _addTrip(WidgetTester tester) => _state(tester).addTrip(TripDraft(
      destinations: const [Destination(id: 'd1', name: 'Đà Nẵng', province: '')],
      start: DateTime(2026, 12, 28),
      end: DateTime(2026, 12, 30),
    ));

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _repo = MockAuthRepository();
    when(() => _repo.fetchLegal()).thenAnswer((_) async => const Ok(testLegal));
  });

  group('TC-T173-18 · hết phiên rồi đăng nhập lại', () {
    Future<bool> keepsData(WidgetTester tester, AuthAccount next) async {
      await _open(tester, launch: LaunchStore(onboarded: true));
      await _login(tester, _account(_phone));
      _addTrip(tester);
      final before = _state(tester);
      await _expire(tester);
      await _login(tester, next);
      return identical(_state(tester), before);
    }

    testWidgets('cùng số, cùng tài khoản thì giữ', (tester) async {
      expect(await keepsData(tester, _account(_phone)), isTrue);
    });

    testWidgets('khác số thì dọn', (tester) async {
      expect(await keepsData(tester, _account(_otherPhone)), isFalse);
    });

    testWidgets('cùng số nhưng khác mã tài khoản thì dọn', (tester) async {
      expect(await keepsData(tester, _account(_phone, id: 'acc-moi')), isFalse);
    });

    testWidgets('mở lại app, đọc GET /account/me rồi hết phiên: cùng số vẫn giữ', (tester) async {
      when(() => _repo.fetchAccount()).thenAnswer((_) async => Ok(_account(_phone)));
      await _open(tester, launch: LaunchStore(onboarded: true, signedIn: true));
      _addTrip(tester);
      final before = _state(tester);
      await _expire(tester);
      await _login(tester, _account(_phone));
      expect(_state(tester), same(before));
    });

    /// Đăng nhập bằng [_phone] nhưng `GET /account/me` chưa đọc được, hết phiên rồi đăng nhập lại bằng [next].
    Future<bool> keepsUnread(WidgetTester tester, AuthAccount next) async {
      await _open(tester, launch: LaunchStore(onboarded: true));
      when(() => _repo.signInWithPhone(phoneNumber: any(named: 'phoneNumber'), password: any(named: 'password')))
          .thenAnswer((_) async => Ok(_account(_phone)));
      await tester.tap(find.text(L10n.authLogin));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), '0901234567');
      await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
      await tester.tap(find.widgetWithText(FilledButton, L10n.authLogin));
      await tester.pumpAndSettle();
      _addTrip(tester);
      final before = _state(tester);
      await _expire(tester);
      await _login(tester, next);
      return identical(_state(tester), before);
    }

    testWidgets('chưa đọc được GET /account/me mà hết phiên: cùng số vừa đăng nhập thì giữ', (tester) async {
      expect(await keepsUnread(tester, _account(_phone)), isTrue);
    });

    testWidgets('chưa đọc được GET /account/me mà hết phiên: khác số thì dọn', (tester) async {
      expect(await keepsUnread(tester, _account(_otherPhone)), isFalse);
    });

    testWidgets('sau tài khoản số đăng nhập bằng email thì dọn và không còn nhớ số', (tester) async {
      await _open(tester, launch: LaunchStore(onboarded: true));
      await _login(tester, _account(_phone));
      final before = _state(tester);
      await _expire(tester);
      final account = testAccount();
      when(() => _repo.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => Ok(SignedInAccount(account)));
      when(() => _repo.fetchAccount()).thenAnswer((_) async => const Err(NetworkFailure()));
      await tester.enterText(find.byType(TextField).at(0), account.email!);
      await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
      await tester.tap(find.widgetWithText(FilledButton, L10n.authLogin));
      await tester.pumpAndSettle();
      expect(_state(tester), isNot(same(before)));

      // Phiên email hết hạn, đăng nhập lại bằng số cũ: không được coi là cùng tài khoản.
      final emailState = _state(tester);
      await _expire(tester);
      await _login(tester, _account(_phone));
      expect(_state(tester), isNot(same(emailState)));
    });
  });

  testWidgets('TASK-175 A5 · hết phiên của tài khoản số: ô Đăng nhập điền sẵn số', (tester) async {
    await _open(tester, launch: LaunchStore(onboarded: true));
    await _login(tester, _account(_phone));
    await _expire(tester);
    expect(tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text, '090 123 4567');
  });

  group('TC-T175-40 · 403 ACCOUNT_NOT_REGISTERED giữa phiên', () {
    Future<void> notRegistered(WidgetTester tester) async {
      when(() => _repo.fetchAccount(forceRefresh: true))
          .thenAnswer((_) async => const Err(ApiFailure(code: 'ACCOUNT_NOT_REGISTERED')));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text(L10n.authWelcomeTitle), findsNothing);
      expect(find.text(L10n.authSessionExpired), findsNothing);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text, isEmpty);
    }

    testWidgets('tài khoản số: mở thẳng ô đăng nhập; vào lại rồi đăng xuất thì về trang chào', (tester) async {
      await _open(tester, launch: LaunchStore(onboarded: true));
      await _login(tester, _account(_phone));
      await notRegistered(tester);

      await _login(tester, _account(_phone));
      final signedOut = LaunchScope.maybeOf(tester.element(find.byType(Navigator).first))!.signOut!();
      await tester.pumpAndSettle();
      expect(await signedOut, isTrue);
      expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
    });

    testWidgets('tài khoản email: mở thẳng ô đăng nhập', (tester) async {
      when(() => _repo.fetchAccount()).thenAnswer((_) async => Ok(testAccount()));
      await _open(tester, launch: LaunchStore(onboarded: true, signedIn: true));
      await notRegistered(tester);
    });
  });

  group('TC-T173-19 · số không ghi xuống máy, không hiện ngoài RD-71', () {
    testWidgets('kho preferences không có số', (tester) async {
      final persistence = (await tester.runAsync(LaunchPersistence.open))!;
      await tester.runAsync(() => persistence.save(LaunchStore(onboarded: true)));
      await _open(tester, persistence: persistence);
      await _login(tester, _account(_phone));

      final prefs = await SharedPreferences.getInstance();
      final raw = [for (final key in prefs.getKeys()) '$key=${prefs.get(key)}'].join('\n');
      expect(raw, contains('"signedIn":true'));
      expect(raw, isNot(contains('901234567')));
    });

    testWidgets('Cài đặt, Xoá tài khoản không hiện số hay email của phiên trước', (tester) async {
      final launch = LaunchStore(onboarded: true, email: _oldEmail);
      await _open(tester, launch: launch);
      await _login(tester, _account(_phone));
      expect(launch.email, isNull);

      void hidden() {
        expect(find.textContaining('901234567'), findsNothing);
        expect(find.textContaining('123 4567'), findsNothing);
        expect(find.textContaining(_oldEmail), findsNothing);
      }

      await tester.tap(find.text(L10n.navMe));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.text('090•••4567'), findsOneWidget, reason: 'AC-T174-7');
      hidden();
      await tester.tap(find.text(L10n.settingsPrivacy));
      await tester.pumpAndSettle();
      final row = find.text(L10n.settingsDeleteAccount);
      await tester.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).last);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(AccountDeleteScreen), findsOneWidget);
      hidden();
    });
  });

  testWidgets('TC-T174-14 · vừa đăng nhập bằng số, GET /account/me lỗi: Cài đặt vẫn có số dạng che', (tester) async {
    await _open(tester, launch: LaunchStore(onboarded: true));
    await _login(tester, _account(_phone), me: const Err(ServerFailure()));
    await tester.tap(find.text(L10n.navMe));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.text('090•••4567'), findsOneWidget);
    expect(find.text('Đăng nhập bằng số điện thoại'), findsOneWidget);
  });

  testWidgets('TC-T173-30 · đăng ký bằng số xong: ở Trang chủ, không còn RD-71j', (tester) async {
    when(() => _repo.sendPhoneCode(_phone)).thenAnswer((_) async => Ok(PhoneCodeTicket(
          phoneNumber: _phone,
          resendIn: const Duration(seconds: 60),
          codeSent: true,
          autoVerified: Completer<void>().future,
        )));
    when(() => _repo.verifyPhoneCode(_phone, smsCode: any(named: 'smsCode'))).thenAnswer((_) async => const Ok(null));
    when(() => _repo.registerWithPhone(
          displayName: any(named: 'displayName'),
          password: any(named: 'password'),
          termsVersion: any(named: 'termsVersion'),
          idempotencyKey: any(named: 'idempotencyKey'),
        )).thenAnswer((_) async => Ok(_account(_phone)));
    when(() => _repo.fetchAccount()).thenAnswer((_) async => Ok(_account(_phone)));
    await _open(tester, launch: LaunchStore(onboarded: true));
    await tester.tap(find.text(L10n.authSignupEmail));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Hoài An');
    await tester.enterText(find.byType(TextField).at(1), '0901234567');
    await tester.enterText(find.byType(TextField).at(2), 'dulich2026');
    await tester.tap(find.byKey(const Key('consent')));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, L10n.authCreateAccount));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PhoneCodeScreen), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(PhoneCodeScreen, skipOffstage: false), findsNothing);
    expect(tester.state<NavigatorState>(find.byType(Navigator).first).canPop(), isFalse);
  });

  group('TASK-174 · quên mật khẩu bằng số', () {
    late List<Failure> failures;

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
    }

    /// Từ Đăng nhập, gõ số rồi đi tới RD-72j và bấm lưu.
    Future<void> reset(WidgetTester tester) async {
      when(() => _repo.sendPhoneCode(_phone)).thenAnswer((_) async => Ok(PhoneCodeTicket(
            phoneNumber: _phone,
            resendIn: const Duration(seconds: 60),
            codeSent: true,
            autoVerified: Completer<void>().future,
          )));
      when(() => _repo.verifyPhoneCode(_phone, smsCode: any(named: 'smsCode'))).thenAnswer((_) async => const Ok(null));
      when(() => _repo.resetPasswordWithPhone(
            newPassword: any(named: 'newPassword'),
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((_) async => failures.isEmpty ? Ok(_account(_phone)) : Err(failures.removeAt(0)));
      await tester.enterText(find.byType(TextField).at(0), '0901234567');
      await tester.tap(find.text(L10n.authForgot));
      await settle(tester);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, '0901234567', reason: 'TC-T174-10');
      await tester.tap(find.text('Tiếp tục'));
      await settle(tester);
      await tester.enterText(find.byType(TextField), '123456');
      await settle(tester);
      await tester.enterText(find.byType(TextField).at(0), 'dulich2027');
      await tester.enterText(find.byType(TextField).at(1), 'dulich2027');
      await tester.tap(find.text('Lưu mật khẩu mới'));
      await settle(tester);
    }

    Future<void> openLogin(WidgetTester tester) async {
      await _open(tester, launch: LaunchStore(onboarded: true));
      await tester.tap(find.text(L10n.authLogin));
      await tester.pumpAndSettle();
    }

    setUp(() => failures = []);

    testWidgets('TC-T174-5, 10, 15 · lưu xong: Trang chủ, có câu báo, không còn màn nào phía sau', (tester) async {
      when(() => _repo.fetchAccount()).thenAnswer((_) async => Ok(_account(_phone)));
      await openLogin(tester);
      await reset(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Đã đặt mật khẩu mới'), findsOneWidget);
      for (final screen in [ForgotPasswordScreen, PhoneCodeScreen, NewPasswordScreen]) {
        expect(find.byType(screen, skipOffstage: false), findsNothing);
      }
      expect(tester.state<NavigatorState>(find.byType(Navigator).first).canPop(), isFalse);
      verify(() => _repo.fetchAccount()).called(1);
    });

    testWidgets('BUG-042 · lưu lần đầu mất mạng, bấm lưu lại thì được: Trang chủ chỉ còn câu báo đã đặt', (tester) async {
      when(() => _repo.fetchAccount()).thenAnswer((_) async => Ok(_account(_phone)));
      failures = [const OfflineFailure()];
      await openLogin(tester);
      await reset(tester);
      expect(find.text(L10n.retry), findsOneWidget);
      await tester.tap(find.text('Lưu mật khẩu mới'));
      await settle(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Đã đặt mật khẩu mới'), findsOneWidget);
      expect(find.text(L10n.retry), findsNothing);
    });

    testWidgets('TC-T174-7 · mất mạng rồi 401: Đăng nhập có sẵn số, báo dùng mật khẩu mới', (tester) async {
      failures = [const OfflineFailure(), const UnauthenticatedFailure(code: 'AUTH_SESSION_REVOKED')];
      await openLogin(tester);
      await reset(tester);
      await tester.tap(find.text(L10n.retry));
      await settle(tester);

      const notice = 'Hãy đăng nhập bằng mật khẩu mới. Nếu chưa được, đặt lại lần nữa.';
      expect(find.text(notice), findsOneWidget);
      expect(find.byType(ForgotPasswordScreen, skipOffstage: false), findsNothing);
      expect(tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text, '090 123 4567');
      expect(find.widgetWithText(FilledButton, L10n.authLogin), findsOneWidget);

      // Đăng nhập được rồi thì câu này không quay lại ở lần hết phiên sau.
      await _login(tester, _account(_phone));
      await _expire(tester);
      expect(find.text(notice), findsNothing);
    });

    for (final (label, leave) in <(String, Future<void> Function(WidgetTester))>[
      ('nút quay lại', (tester) => tester.tap(find.byIcon(Icons.arrow_back).last)),
      ('Về đăng nhập', (tester) => tester.tap(find.text(L10n.authBackToLogin))),
      ('nút của máy', (tester) => tester.binding.handlePopRoute()),
    ]) {
      testWidgets('gửi mã mất mạng rồi rời Quên mật khẩu bằng $label: câu báo không theo ra ngoài', (tester) async {
        when(() => _repo.sendPhoneCode(_phone)).thenAnswer((_) async => const Err(OfflineFailure()));
        await openLogin(tester);
        await tester.enterText(find.byType(TextField).at(0), '0901234567');
        await tester.tap(find.text(L10n.authForgot));
        await settle(tester);
        await tester.tap(find.text('Tiếp tục'));
        await settle(tester);
        expect(find.text(L10n.retry), findsOneWidget);

        await leave(tester);
        await settle(tester);
        expect(find.byType(ForgotPasswordScreen), findsNothing);
        expect(find.text(L10n.retry), findsNothing);
      });
    }

    testWidgets('hết phiên rồi đặt lại mật khẩu đúng số đó: giữ dữ liệu trong máy', (tester) async {
      await _open(tester, launch: LaunchStore(onboarded: true));
      await _login(tester, _account(_phone));
      _addTrip(tester);
      final before = _state(tester);
      await _expire(tester);
      await reset(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(_state(tester), same(before));
    });
  });
}
