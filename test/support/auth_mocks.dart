// Đồ dùng chung cho test auth ở tầng màn hình: repository giả bằng mocktail, khung MaterialApp
// và dữ liệu mẫu theo account-api.md. Test gọi backend thật nằm ở integration_test/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/domain/auth_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

/// Bọc một màn trong MaterialApp dùng theme sáng của app.
Widget authHost(Widget child) => MaterialApp(theme: AppTheme.light(), home: child);

const testLegal = LegalInfo(termsVersion: '2026-12', termsUrl: 'https://x/terms', privacyPolicyUrl: 'https://x/privacy');

AuthAccount testAccount({
  String email = 'hoaian@example.com',
  List<SignInMethod> methods = const [SignInMethod.emailPassword],
  EmailVerificationStatus verification = EmailVerificationStatus.unverified,
}) =>
    AuthAccount(
      id: 'acc-1',
      displayName: 'Hoài An',
      email: email,
      signInMethods: methods,
      emailVerification: verification,
      consent: AuthConsent(termsVersion: '2026-12', acceptedAt: DateTime.utc(2026, 12, 20)),
      createdAt: DateTime.utc(2026, 12, 20),
    );

/// Nhập email vào ô duy nhất của màn quên mật khẩu rồi bấm gửi.
Future<void> submitResetEmail(WidgetTester tester, String email, {required String sendLabel}) async {
  await tester.enterText(find.byType(TextField), email);
  final button = find.text(sendLabel);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}
