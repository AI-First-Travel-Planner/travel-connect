// Trạng thái đang tải của màn đăng nhập, đăng ký, Google (rule 04: mọi màn có dữ liệu máy chủ hiện đủ 4 trạng thái).
// Thao tác mạng chạy chậm thì nút hiện vòng chờ và khoá bấm, xong thì trả về như cũ.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/presentation/auth_screen.dart';
import 'package:travel_connect/features/auth/presentation/widgets/google_button.dart';

import '../../../support/auth_mocks.dart';

void main() {
  late MockAuthRepository repository;
  var loggedIn = 0;

  setUp(() {
    repository = MockAuthRepository();
    loggedIn = 0;
    when(() => repository.fetchLegal()).thenAnswer((_) async => const Ok(testLegal));
  });

  Widget host(AuthPage page) => authHost(AuthScreen(
        initialPage: page,
        repository: repository,
        onLogin: () => loggedIn++,
        onVerifyEmail: (_) {},
      ));

  Future<void> tapOnce(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pump();
  }

  Finder spinner() => find.byType(CircularProgressIndicator);

  Future<void> fillLogin(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).at(0), 'hoaian@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
    await tester.pump();
  }

  testWidgets('đăng nhập: chờ backend thì nút hiện vòng chờ, khoá bấm, xong thì vào app', (tester) async {
    final pending = Completer<Result<SignInOutcome>>();
    when(() => repository.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
        .thenAnswer((_) => pending.future);
    await tester.pumpWidget(host(AuthPage.login));
    await fillLogin(tester);

    await tapOnce(tester, find.widgetWithText(FilledButton, L10n.authLogin));

    expect(spinner(), findsOneWidget);
    expect(find.bySemanticsLabel(L10n.loading), findsOneWidget);
    expect(find.widgetWithText(FilledButton, L10n.authLogin), findsNothing, reason: 'chữ nút nhường chỗ cho vòng chờ');
    expect(tester.widget<FilledButton>(find.ancestor(of: spinner(), matching: find.byType(FilledButton))).onPressed, isNull);

    pending.complete(Ok(SignedInAccount(testAccount())));
    await tester.pumpAndSettle();

    expect(loggedIn, 1);
  });

  testWidgets('đăng nhập: lỗi thì vòng chờ biến mất và nút bấm lại được', (tester) async {
    final pending = Completer<Result<SignInOutcome>>();
    when(() => repository.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
        .thenAnswer((_) => pending.future);
    await tester.pumpWidget(host(AuthPage.login));
    await fillLogin(tester);

    await tapOnce(tester, find.widgetWithText(FilledButton, L10n.authLogin));
    expect(spinner(), findsOneWidget);

    pending.complete(const Err(ApiFailure(code: 'AUTH_IDENTITY_INVALID_CREDENTIAL', messageVi: 'Sai.')));
    await tester.pumpAndSettle();

    expect(spinner(), findsNothing);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, L10n.authLogin)).onPressed, isNotNull);
  });

  testWidgets('đăng ký: chờ backend thì nút hiện vòng chờ và khoá bấm', (tester) async {
    final pending = Completer<Result<AuthAccount>>();
    when(() => repository.registerWithEmail(
          displayName: any(named: 'displayName'),
          email: any(named: 'email'),
          password: any(named: 'password'),
          termsVersion: any(named: 'termsVersion'),
        )).thenAnswer((_) => pending.future);
    await tester.pumpWidget(host(AuthPage.signup));
    await tester.enterText(find.byType(TextField).at(0), 'Hoài An');
    await tester.enterText(find.byType(TextField).at(1), 'hoaian@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'dulich2026');
    await tester.enterText(find.byType(TextField).at(3), 'dulich2026');
    await tester.ensureVisible(find.byKey(const Key('consent')));
    await tester.tap(find.byKey(const Key('consent')));
    await tester.pump();

    await tapOnce(tester, find.widgetWithText(FilledButton, L10n.authCreateAccount));

    expect(spinner(), findsOneWidget);
    expect(tester.widget<FilledButton>(find.ancestor(of: spinner(), matching: find.byType(FilledButton))).onPressed, isNull);

    pending.complete(Ok(testAccount()));
    await tester.pumpAndSettle();
    expect(spinner(), findsNothing);
  });

  testWidgets('Google: chờ hộp chọn tài khoản thì nút Google khoá bấm', (tester) async {
    final pending = Completer<Result<SignInOutcome>>();
    when(() => repository.signInWithGoogle()).thenAnswer((_) => pending.future);
    await tester.pumpWidget(host(AuthPage.login));

    await tapOnce(tester, find.byType(GoogleButton));

    expect(tester.widget<GoogleButton>(find.byType(GoogleButton)).onPressed, isNull);

    pending.complete(const Ok(NeedsConsent(email: 'hoaian@example.com', displayName: 'Hoài An')));
    await tester.pumpAndSettle();
  });
}
