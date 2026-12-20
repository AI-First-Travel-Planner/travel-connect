import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_persistence.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/l10n/strings.dart';

void main() {
  testWidgets('mở app lần đầu: RD-70 rồi tới màn chào RD-71', (tester) async {
    await tester.pumpWidget(TravelConnectApp(launch: LaunchStore()));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(L10n.introSkip), findsOneWidget);

    await tester.tap(find.text(L10n.introSkip));
    await tester.pumpAndSettle();
    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
  });

  testWidgets('đã xem onboarding, chưa đăng nhập: mở thẳng màn chào', (tester) async {
    await tester.pumpWidget(TravelConnectApp(launch: LaunchStore(onboarded: true)));
    await tester.pump();
    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
    expect(find.text(L10n.introSkip), findsNothing);
  });

  testWidgets('đã đăng nhập: mở thẳng Trang chủ', (tester) async {
    await tester.pumpWidget(TravelConnectApp(launch: LaunchStore(onboarded: true, signedIn: true)));
    await tester.pump();
    expect(find.text(L10n.homeQuestion), findsOneWidget);
  });

  testWidgets('đăng nhập hợp lệ chuyển về Trang chủ', (tester) async {
    final launch = LaunchStore(onboarded: true);
    await tester.pumpWidget(TravelConnectApp(launch: launch));

    await tester.tap(find.text(L10n.authLogin));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'hoaian@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
    await tester.tap(find.widgetWithText(FilledButton, L10n.authLogin));
    await tester.pumpAndSettle();

    expect(find.text(L10n.homeQuestion), findsOneWidget);
    expect(launch.signedIn, isTrue);
  });

  testWidgets('chọn tài khoản Google ở màn chào vào Trang chủ', (tester) async {
    final launch = LaunchStore(onboarded: true);
    await tester.pumpWidget(TravelConnectApp(launch: launch));

    await tester.tap(find.text(L10n.authContinueGoogle));
    await tester.pumpAndSettle();
    expect(find.text(L10n.authGooglePickTitle), findsOneWidget);
    await tester.tap(find.byKey(const Key('google-an.nguyen@example.com')));
    await tester.pumpAndSettle();
    expect(find.text(L10n.homeQuestion), findsOneWidget);
    expect(launch.signedIn, isTrue);
  });

  testWidgets('phiên hết hạn mở đăng nhập kèm lời nhắc, đăng nhập lại thì vào Trang chủ', (tester) async {
    final launch = LaunchStore(onboarded: true, signedIn: true, expired: true);
    await tester.pumpWidget(TravelConnectApp(launch: launch));
    await tester.pumpAndSettle();

    expect(find.text(L10n.authSessionExpired), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'hoaian@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
    await tester.tap(find.widgetWithText(FilledButton, L10n.authLogin));
    await tester.pumpAndSettle();

    expect(find.text(L10n.homeQuestion), findsOneWidget);
    expect(launch.expired, isFalse);
  });

  testWidgets('đăng ký hợp lệ không vào Trang chủ, chỉ báo xác minh email', (tester) async {
    final launch = LaunchStore(onboarded: true);
    await tester.pumpWidget(TravelConnectApp(launch: launch));

    await tester.tap(find.text(L10n.authSignupEmail));
    await tester.pumpAndSettle();
    expect(find.text(L10n.authSignupSub), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Hoài An');
    await tester.enterText(find.byType(TextField).at(1), 'hoaian@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'dulich2026');
    await tester.enterText(find.byType(TextField).at(3), 'dulich2026');
    await tester.ensureVisible(find.byKey(const Key('consent')));
    await tester.tap(find.byKey(const Key('consent')));
    await tester.ensureVisible(find.text(L10n.authCreateAccount));
    await tester.tap(find.text(L10n.authCreateAccount));
    await tester.pump();

    expect(find.textContaining(L10n.authEmailSent), findsOneWidget);
    expect(find.text(L10n.homeQuestion), findsNothing);
    expect(launch.signedIn, isFalse);
  });

  testWidgets('quay lại từ đăng ký về màn chào', (tester) async {
    await tester.pumpWidget(TravelConnectApp(launch: LaunchStore(onboarded: true)));
    await tester.tap(find.text(L10n.authSignupEmail));
    await tester.pumpAndSettle();
    expect(find.text(L10n.authSignupSub), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
  });

  testWidgets('trạng thái onboarding được giữ sau khi khởi động lại', (tester) async {
    final persistence = await LaunchPersistence.memory();
    await tester.pumpWidget(TravelConnectApp(persistence: persistence));
    await tester.pumpAndSettle();

    expect(find.text(L10n.introSkip), findsOneWidget);
    await tester.tap(find.text(L10n.introSkip));
    await tester.pumpAndSettle();
    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(TravelConnectApp(persistence: persistence));
    await tester.pumpAndSettle();

    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
    expect(find.text(L10n.introSkip), findsNothing);
  });
}
