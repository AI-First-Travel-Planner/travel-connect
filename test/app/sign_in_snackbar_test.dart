// BUG-042: đăng nhập lúc mất mạng rồi đăng nhập lại được thì câu báo mất mạng không theo vào Trang chủ.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/di/data_overrides.dart' show avatarOverride;
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/data/fake_travel_profile_repository.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/profile/state/travel_profile_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

import '../support/auth_mocks.dart';
import '../support/fake_community_navigator.dart';
import '../support/profile_scope.dart' show legacyTripOverride;

const _email = 'an@example.com';
const _phone = '+84901234567';

late MockAuthRepository _repo;
late bool _online;

AuthAccount _account({String? email, String? phone, required SignInMethod method}) => AuthAccount(
      id: 'acc-1',
      displayName: 'Hoài An',
      email: email,
      phoneNumber: phone,
      signInMethods: [method],
      emailVerification: email == null ? EmailVerificationStatus.notRequired : EmailVerificationStatus.verified,
      consent: AuthConsent(termsVersion: '2026-12', acceptedAt: DateTime.utc(2026, 12, 20)),
      createdAt: DateTime.utc(2026, 12, 20),
    );

Future<void> _openLogin(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      legacyTripOverride,
      ...communityOverrides(MockCommunityRepository(latency: Duration.zero), FakeCommunityNavigator()),
      avatarOverride,
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      travelProfileRepositoryProvider.overrideWithValue(FakeTravelProfileRepository()),
    ],
    retry: (_, _) => null,
    child: TravelConnectApp(authRepository: _repo, launch: LaunchStore(onboarded: true)),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.text(L10n.authLogin));
  await tester.pumpAndSettle();
}

Future<void> _submit(WidgetTester tester, String login) async {
  await tester.enterText(find.byType(TextField).at(0), login);
  await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
  await tester.tap(find.widgetWithText(FilledButton, L10n.authLogin));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _online = false;
    _repo = MockAuthRepository();
    when(() => _repo.fetchLegal()).thenAnswer((_) async => const Ok(testLegal));

    final byEmail = _account(email: _email, method: SignInMethod.emailPassword);
    when(() => _repo.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
        .thenAnswer((_) async {
      if (!_online) return const Err(OfflineFailure());
      when(() => _repo.fetchAccount()).thenAnswer((_) async => Ok(byEmail));
      return Ok(SignedInAccount(byEmail));
    });
    final byPhone = _account(phone: _phone, method: SignInMethod.phonePassword);
    when(() => _repo.signInWithPhone(phoneNumber: any(named: 'phoneNumber'), password: any(named: 'password')))
        .thenAnswer((_) async {
      if (!_online) return const Err(OfflineFailure());
      when(() => _repo.fetchAccount()).thenAnswer((_) async => Ok(byPhone));
      return Ok(byPhone);
    });
    final byGoogle = _account(email: _email, method: SignInMethod.google);
    when(() => _repo.signInWithGoogle()).thenAnswer((_) async {
      if (!_online) return const Err(OfflineFailure());
      when(() => _repo.fetchAccount()).thenAnswer((_) async => Ok(byGoogle));
      return Ok(SignedInAccount(byGoogle));
    });
  });

  for (final (label, signIn) in <(String, Future<void> Function(WidgetTester))>[
    ('email', (tester) => _submit(tester, _email)),
    ('số điện thoại', (tester) => _submit(tester, '0901234567')),
    ('Google', (tester) => tester.tap(find.text(L10n.authContinueGoogle))),
  ]) {
    for (final times in [1, 2]) {
      testWidgets('$label: mất mạng $times lần rồi đăng nhập được, Trang chủ không còn câu mất mạng', (tester) async {
        await _openLogin(tester);
        for (var i = 0; i < times; i++) {
          await signIn(tester);
          await tester.pumpAndSettle();
        }
        expect(find.text(L10n.retry), findsOneWidget);

        _online = true;
        await signIn(tester);
        await tester.pumpAndSettle();
        // Quá thời gian tự tắt của snackbar thường: còn lại là do có nút "Thử lại".
        await tester.pump(const Duration(seconds: 10));
        await tester.pumpAndSettle();

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.text(L10n.retry), findsNothing);
        expect(find.byType(SnackBar), findsNothing);
      });
    }
  }
}
