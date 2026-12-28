// TASK-018 · TC-04, TC-05, TC-06: trạng thái tài khoản trong phiên, gửi lại thư, đọc lại khi quay về app,
// hết phiên và chưa có tài khoản ATP. Repository giả bằng mocktail, không gọi mạng.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/profile_scope.dart' show legacyTripOverride;
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/presentation/auth_screen.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/data/fake_travel_profile_repository.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/profile/state/travel_profile_controller.dart';

import '../support/auth_mocks.dart';

const _email = 'moi@example.com';
const _sent = 'Đã gửi lại email xác minh tới moi@example.com.';

late MockAuthRepository _repo;
late LaunchStore _launch;

AuthAccount _account({String id = 'acc-1', EmailVerificationStatus verification = EmailVerificationStatus.unverified}) =>
    AuthAccount(
      id: id,
      displayName: 'Hoài An',
      email: _email,
      signInMethods: const [SignInMethod.emailPassword],
      emailVerification: verification,
      consent: AuthConsent(termsVersion: '2026-12', acceptedAt: DateTime.utc(2026, 12, 20)),
      createdAt: DateTime.utc(2026, 12, 20),
    );

Finder get _banner => find.text(L10n.settingsVerifyBanner);
Finder get _resendButton => find.widgetWithText(AppButton, L10n.settingsResendEmail);

/// Mở app đã đăng nhập (lần đọc đầu trả [_account] chưa xác minh) rồi vào Cài đặt RD-39.
Future<void> _openSettings(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      legacyTripOverride,
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      travelProfileRepositoryProvider.overrideWithValue(FakeTravelProfileRepository()),
    ],
    retry: (_, _) => null,
    child: TravelConnectApp(authRepository: _repo, launch: _launch),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.text(L10n.navMe));
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.settings_outlined));
  await tester.pumpAndSettle();
  expect(_banner, findsOneWidget);
}

Future<void> _tapResend(WidgetTester tester) async {
  await tester.ensureVisible(_resendButton);
  await tester.pumpAndSettle();
  await tester.tap(_resendButton, warnIfMissed: false);
}

Future<void> _resume(WidgetTester tester) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pump();
}

void _stubResend(Future<Result<DateTime>> Function() answer) {
  when(() => _repo.resendVerificationEmail(idempotencyKey: any(named: 'idempotencyKey'))).thenAnswer((_) => answer());
}

List<String?> _sentKeys() => verify(() => _repo.resendVerificationEmail(idempotencyKey: captureAny(named: 'idempotencyKey')))
    .captured
    .cast<String?>();

void _expectBannerUsable(WidgetTester tester) {
  expect(_banner, findsOneWidget);
  final button = tester.widget<AppButton>(_resendButton);
  expect(button.busy, isFalse);
  expect(button.onPressed, isNotNull);
}

void main() {
  setUp(() {
    _repo = MockAuthRepository();
    _launch = LaunchStore(onboarded: true, signedIn: true, email: _email);
    when(() => _repo.fetchLegal()).thenAnswer((_) async => const Ok(testLegal));
    when(() => _repo.fetchAccount()).thenAnswer((_) async => Ok(_account()));
  });

  group('TC-04 · gửi lại thư', () {
    testWidgets('202: gọi đúng 1 lần dù bấm hai lần, báo đã gửi tới email thật, dải nhắc còn', (tester) async {
      final pending = Completer<Result<DateTime>>();
      _stubResend(() => pending.future);
      await _openSettings(tester);

      await _tapResend(tester);
      await tester.pump();
      expect(tester.widget<AppButton>(_resendButton).busy, isTrue);
      await tester.tap(_resendButton, warnIfMissed: false);
      await tester.pump();
      pending.complete(Ok(DateTime.utc(2026, 12, 21, 3)));
      await tester.pumpAndSettle();

      verify(() => _repo.resendVerificationEmail(idempotencyKey: any(named: 'idempotencyKey'))).called(1);
      expect(find.text(_sent), findsOneWidget);
      _expectBannerUsable(tester);
    });

    testWidgets('mất mạng rồi bấm lại dùng cùng key; 202 xong bấm lần mới dùng key mới', (tester) async {
      final answers = <Result<DateTime>>[
        const Err(OfflineFailure()),
        Ok(DateTime.utc(2026, 12, 21, 3)),
        Ok(DateTime.utc(2026, 12, 21, 4)),
      ];
      _stubResend(() async => answers.removeAt(0));
      await _openSettings(tester);

      for (var i = 0; i < 3; i++) {
        await _tapResend(tester);
        await tester.pumpAndSettle();
      }

      final keys = _sentKeys();
      expect(keys, hasLength(3));
      expect(keys.every((k) => k != null && k.isNotEmpty), isTrue);
      expect(keys[1], keys[0]);
      expect(keys[2], isNot(keys[1]));
    });

    testWidgets('NetworkFailure (quá giờ) cũng giữ key', (tester) async {
      final answers = <Result<DateTime>>[const Err(NetworkFailure()), Ok(DateTime.utc(2026, 12, 21, 3))];
      _stubResend(() async => answers.removeAt(0));
      await _openSettings(tester);

      await _tapResend(tester);
      await tester.pumpAndSettle();
      await _tapResend(tester);
      await tester.pumpAndSettle();

      final keys = _sentKeys();
      expect(keys[1], keys[0]);
    });

    testWidgets('409 COMMON_IDEMPOTENCY_IN_PROGRESS: báo đang xử lý, lần bấm sau dùng cùng key', (tester) async {
      final answers = <Result<DateTime>>[
        const Err(ApiFailure(code: 'COMMON_IDEMPOTENCY_IN_PROGRESS')),
        Ok(DateTime.utc(2026, 12, 21, 3)),
      ];
      _stubResend(() async => answers.removeAt(0));
      await _openSettings(tester);

      await _tapResend(tester);
      await tester.pumpAndSettle();
      expect(find.text('Yêu cầu trước đang được xử lý, vui lòng chờ.'), findsOneWidget);
      _expectBannerUsable(tester);

      await _tapResend(tester);
      await tester.pumpAndSettle();
      final keys = _sentKeys();
      expect(keys[1], keys[0]);
    });

    final errors = <String, (Failure, String)>{
      '503 ACCOUNT_EMAIL_SEND_FAILED': (
        const ServerFailure(code: 'ACCOUNT_EMAIL_SEND_FAILED'),
        'Chưa gửi được email, vui lòng thử lại.',
      ),
      '503 COMMON_SERVICE_UNAVAILABLE': (
        const ServerFailure(code: 'COMMON_SERVICE_UNAVAILABLE'),
        'Dịch vụ tạm thời gián đoạn, vui lòng thử lại.',
      ),
      '429 COMMON_RATE_LIMITED': (
        const ApiFailure(code: 'COMMON_RATE_LIMITED'),
        'Bạn thao tác quá nhanh, vui lòng thử lại sau.',
      ),
      'OfflineFailure': (const OfflineFailure(), 'Không gửi được email. Kiểm tra kết nối rồi thử lại.'),
      'NetworkFailure': (const NetworkFailure(), 'Không gửi được email. Kiểm tra kết nối rồi thử lại.'),
    };
    for (final entry in errors.entries) {
      testWidgets('${entry.key}: đúng câu, dải nhắc còn, bấm lại được', (tester) async {
        final (failure, message) = entry.value;
        _stubResend(() async => Err(failure));
        await _openSettings(tester);

        await _tapResend(tester);
        await tester.pumpAndSettle();

        expect(find.text(message), findsOneWidget);
        _expectBannerUsable(tester);
      });
    }

    // Cùng key thì backend trả lại response cũ (account-api.md, Idempotency), nên sau 503/429 phải đổi key.
    final freshKey = <String, Failure>{
      '503 ACCOUNT_EMAIL_SEND_FAILED': const ServerFailure(code: 'ACCOUNT_EMAIL_SEND_FAILED'),
      '503 COMMON_SERVICE_UNAVAILABLE': const ServerFailure(code: 'COMMON_SERVICE_UNAVAILABLE'),
      '429 COMMON_RATE_LIMITED': const ApiFailure(code: 'COMMON_RATE_LIMITED'),
    };
    for (final entry in freshKey.entries) {
      testWidgets('${entry.key} rồi bấm lại dùng key mới', (tester) async {
        final answers = <Result<DateTime>>[Err(entry.value), Ok(DateTime.utc(2026, 12, 21, 3))];
        _stubResend(() async => answers.removeAt(0));
        await _openSettings(tester);

        await _tapResend(tester);
        await tester.pumpAndSettle();
        await _tapResend(tester);
        await tester.pumpAndSettle();

        final keys = _sentKeys();
        expect(keys, hasLength(2));
        expect(keys[1], isNot(keys[0]));
      });
    }
  });

  group('TC-05 · đọc lại trạng thái', () {
    testWidgets('409 đã xác minh: đọc lại có làm mới token, dải nhắc mất, báo đã xác minh', (tester) async {
      _stubResend(() async => const Err(ApiFailure(code: 'ACCOUNT_EMAIL_ALREADY_VERIFIED')));
      when(() => _repo.fetchAccount(forceRefresh: true))
          .thenAnswer((_) async => Ok(_account(verification: EmailVerificationStatus.verified)));
      await _openSettings(tester);

      await _tapResend(tester);
      await tester.pumpAndSettle();

      verify(() => _repo.fetchAccount(forceRefresh: true)).called(1);
      expect(_banner, findsNothing);
      expect(find.text('Email đã được xác minh.'), findsOneWidget);
    });

    testWidgets('409 không cần xác minh: đọc lại, dải nhắc mất, không snackbar', (tester) async {
      _stubResend(() async => const Err(ApiFailure(code: 'ACCOUNT_EMAIL_VERIFICATION_NOT_REQUIRED')));
      when(() => _repo.fetchAccount(forceRefresh: true))
          .thenAnswer((_) async => Ok(_account(verification: EmailVerificationStatus.notRequired)));
      await _openSettings(tester);

      await _tapResend(tester);
      await tester.pumpAndSettle();

      verify(() => _repo.fetchAccount(forceRefresh: true)).called(1);
      expect(_banner, findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('quay lại app (resumed) gọi fetchAccount(forceRefresh: true) và cập nhật dải nhắc', (tester) async {
      when(() => _repo.fetchAccount(forceRefresh: true))
          .thenAnswer((_) async => Ok(_account(verification: EmailVerificationStatus.verified)));
      await _openSettings(tester);

      await _resume(tester);
      await tester.pumpAndSettle();

      verify(() => _repo.fetchAccount(forceRefresh: true)).called(1);
      expect(_banner, findsNothing);
      expect(find.text(L10n.settingsVerified), findsOneWidget);
    });

    testWidgets('409 về khi đang có lần đọc chạy từ trước: đọc thêm một lần sau khi lần đó xong', (tester) async {
      final send = Completer<Result<DateTime>>();
      final firstRead = Completer<Result<AuthAccount>>();
      var reads = 0;
      _stubResend(() => send.future);
      when(() => _repo.fetchAccount(forceRefresh: true)).thenAnswer((_) {
        reads++;
        return reads == 1 ? firstRead.future : Future.value(Ok(_account(verification: EmailVerificationStatus.verified)));
      });
      await _openSettings(tester);

      await _tapResend(tester);
      await tester.pump();
      await _resume(tester);
      send.complete(const Err(ApiFailure(code: 'ACCOUNT_EMAIL_ALREADY_VERIFIED')));
      await tester.pump();
      // Lần đọc đầu mang claim cũ.
      firstRead.complete(Ok(_account()));
      await tester.pumpAndSettle();

      expect(reads, 2);
      expect(_banner, findsNothing);
    });

    for (final failure in const <Failure>[NetworkFailure(), OfflineFailure()]) {
      testWidgets('mất mạng khi đọc lại (${failure.runtimeType}): giữ account và dải nhắc, không ra đăng nhập',
          (tester) async {
        when(() => _repo.fetchAccount(forceRefresh: true)).thenAnswer((_) async => Err(failure));
        await _openSettings(tester);

        await _resume(tester);
        await tester.pumpAndSettle();

        expect(_banner, findsOneWidget);
        expect(find.byType(AuthScreen), findsNothing);
        expect(_launch.signedIn, isTrue);
        expect(_launch.expired, isFalse);
        expect(find.byType(SnackBar), findsNothing);
      });
    }
  });

  group('TC-06 · đổi phiên, hết phiên, chưa có tài khoản ATP', () {
    testWidgets('đăng xuất khi đang chờ gửi: không snackbar, account xoá, expired vẫn false', (tester) async {
      final pending = Completer<Result<DateTime>>();
      _stubResend(() => pending.future);
      await _openSettings(tester);

      await _tapResend(tester);
      await tester.pump();
      await tester.scrollUntilVisible(find.text(L10n.settingsSignOut), 200, scrollable: find.byType(Scrollable).last);
      // Chờ theo nhịp: vòng chờ của nút Gửi lại email còn chạy ngay trên mép màn, `pumpAndSettle` không dừng được.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text(L10n.settingsSignOut));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.widgetWithText(AppButton, L10n.settingsSignOut).last);
      await tester.pumpAndSettle();
      pending.complete(Ok(DateTime.utc(2026, 12, 21, 3)));
      await tester.pumpAndSettle();

      expect(find.byType(AuthScreen), findsOneWidget);
      expect(find.text(_sent), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(_launch.signedIn, isFalse);
      expect(_launch.expired, isFalse);
      expect(_banner, findsNothing);
    });

    final expired = <String, Result<AuthAccount>>{
      'AUTH_TOKEN_EXPIRED sau làm mới': const Err(UnauthenticatedFailure(code: 'AUTH_TOKEN_EXPIRED')),
      'AUTH_TOKEN_MISSING (làm mới token không được)': const Err(UnauthenticatedFailure(code: 'AUTH_TOKEN_MISSING')),
      'account.id đọc lại khác': Ok(_account(id: 'acc-2')),
    };
    for (final entry in expired.entries) {
      testWidgets('hết phiên khi đọc lại — ${entry.key}', (tester) async {
        when(() => _repo.fetchAccount(forceRefresh: true)).thenAnswer((_) async => entry.value);
        await _openSettings(tester);

        await _resume(tester);
        await tester.pumpAndSettle();

        expect(find.byType(AuthScreen), findsOneWidget);
        expect(find.text(L10n.authSessionExpired), findsOneWidget);
        expect(_launch.expired, isTrue);
        expect(_launch.signedIn, isFalse);
        expect(_banner, findsNothing);
      });
    }

    testWidgets('hết phiên khi gửi lại (401)', (tester) async {
      _stubResend(() async => const Err(UnauthenticatedFailure(code: 'AUTH_SESSION_REVOKED')));
      await _openSettings(tester);

      await _tapResend(tester);
      await tester.pumpAndSettle();

      expect(find.byType(AuthScreen), findsOneWidget);
      expect(find.text(L10n.authSessionExpired), findsOneWidget);
      expect(_launch.expired, isTrue);
      expect(_launch.signedIn, isFalse);
    });

    testWidgets('403 ACCOUNT_NOT_REGISTERED khi đọc lại: về đăng nhập, không câu hết phiên', (tester) async {
      when(() => _repo.fetchAccount(forceRefresh: true))
          .thenAnswer((_) async => const Err(ApiFailure(code: 'ACCOUNT_NOT_REGISTERED')));
      await _openSettings(tester);

      await _resume(tester);
      await tester.pumpAndSettle();

      expect(find.byType(AuthScreen), findsOneWidget);
      expect(find.text(L10n.authSessionExpired), findsNothing);
      expect(_launch.expired, isFalse);
      expect(_launch.signedIn, isFalse);
      expect(_banner, findsNothing);
    });

    testWidgets('403 ACCOUNT_NOT_REGISTERED khi gửi lại: về đăng nhập, không câu hết phiên', (tester) async {
      _stubResend(() async => const Err(ApiFailure(code: 'ACCOUNT_NOT_REGISTERED')));
      await _openSettings(tester);

      await _tapResend(tester);
      await tester.pumpAndSettle();

      expect(find.byType(AuthScreen), findsOneWidget);
      expect(find.text(L10n.authSessionExpired), findsNothing);
      expect(_launch.expired, isFalse);
      expect(_launch.signedIn, isFalse);
      expect(_banner, findsNothing);
    });
  });
}
