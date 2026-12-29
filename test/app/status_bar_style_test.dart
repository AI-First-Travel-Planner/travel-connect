import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/onboarding/presentation/intro_screen.dart';

import '../support/auth_mocks.dart';
import '../support/profile_scope.dart';

// Màn có ảnh bìa đổi biểu tượng giờ, pin sang màu sáng. Màn không tự đặt phải có mặc định, nếu không màu của màn trước
// dính lại trên nền sáng (journal 2026-12-29-rd-63-dai-goi-y).

void main() {
  late MockAuthRepository repo;

  setUp(() {
    repo = MockAuthRepository();
    when(() => repo.fetchLegal()).thenAnswer((_) async => const Ok(testLegal));
    when(() => repo.fetchAccount()).thenAnswer((_) async => Ok(testAccount()));
  });
  tearDown(AppColors.reset);

  testWidgets('hướng dẫn lần đầu nền ảnh tối → biểu tượng màu sáng ở giao diện sáng', (tester) async {
    await tester.pumpWidget(withFakeProfile(TravelConnectApp(authRepository: repo, launch: LaunchStore())));
    await tester.pump();
    await tester.pump();
    expect(find.byType(IntroScreen), findsOneWidget);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
  });

  for (final dark in [false, true]) {
    testWidgets('rời màn đặt màu riêng → biểu tượng về theo giao diện ${dark ? 'tối' : 'sáng'}', (tester) async {
      final launch = LaunchStore(onboarded: true, signedIn: true, darkMode: dark);
      await tester.pumpWidget(withFakeProfile(TravelConnectApp(authRepository: repo, launch: launch)));
      await tester.pump();
      final own = dark ? Brightness.dark : Brightness.light;
      final byTheme = dark ? Brightness.light : Brightness.dark;

      final navigator = Navigator.of(tester.element(find.text(L10n.homeQuestion)));
      navigator.push(
        PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (_, _, _) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(statusBarIconBrightness: own),
            child: const SizedBox.expand(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(SystemChrome.latestStyle?.statusBarIconBrightness, own);

      navigator.pop();
      await tester.pump();
      await tester.pump();
      expect(SystemChrome.latestStyle?.statusBarIconBrightness, byTheme);
    });
  }
}
