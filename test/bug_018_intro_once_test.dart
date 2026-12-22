// BUG-018: hướng dẫn chỉ hiện lần đầu mở app; đã xem hoặc đã từng đăng nhập thì mở lại không hiện.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_persistence.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/result.dart';

import 'support/auth_mocks.dart';
import 'support/profile_scope.dart';

void main() {
  late MockAuthRepository repo;

  setUp(() {
    repo = MockAuthRepository();
    when(() => repo.fetchAccount()).thenAnswer((_) async => Ok(testAccount()));
  });

  Future<void> openApp(WidgetTester tester, LaunchPersistence persistence) async {
    await tester.pumpWidget(withFakeProfile(TravelConnectApp(authRepository: repo, persistence: persistence)));
    await tester.pumpAndSettle();
  }

  testWidgets('lần đầu mở app thì hiện hướng dẫn', (tester) async {
    await openApp(tester, await LaunchPersistence.memory());

    expect(find.text(L10n.introSkip), findsOneWidget);
  });

  testWidgets('bỏ qua hướng dẫn rồi mở lại app thì không hiện nữa', (tester) async {
    final persistence = await LaunchPersistence.memory();
    await openApp(tester, persistence);
    await tester.tap(find.text(L10n.introSkip));
    await tester.pumpAndSettle();

    // Dựng lại cây từ đầu, như tắt hẳn rồi mở lại.
    await tester.pumpWidget(const SizedBox.shrink());
    await openApp(tester, persistence);

    expect(find.text(L10n.introSkip), findsNothing);
  });

  testWidgets('đã đăng nhập mà cờ đã xem hướng dẫn chưa lưu thì vẫn vào Trang chủ, không hiện hướng dẫn',
      (tester) async {
    final persistence = await LaunchPersistence.memory();
    await persistence.save(LaunchStore(signedIn: true));

    await openApp(tester, persistence);

    expect(find.text(L10n.introSkip), findsNothing);
    expect(find.text(L10n.homeQuestion), findsOneWidget);
    expect((await persistence.load()).onboarded, isTrue);
  });

  testWidgets('dữ liệu cũ đã đăng nhập, đăng xuất rồi mở lại thì vào màn đăng nhập, không hiện hướng dẫn',
      (tester) async {
    final persistence = await LaunchPersistence.memory();
    await persistence.save(LaunchStore(signedIn: true));
    await openApp(tester, persistence);

    LaunchScope.maybeOf(tester.element(find.text(L10n.homeQuestion)))!.onSignOut!();
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await openApp(tester, persistence);

    expect(find.text(L10n.introSkip), findsNothing);
    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
  });

  testWidgets('đăng xuất rồi mở lại app thì vào màn đăng nhập, không hiện hướng dẫn', (tester) async {
    final persistence = await LaunchPersistence.memory();
    await persistence.save(LaunchStore(onboarded: true));

    await openApp(tester, persistence);

    expect(find.text(L10n.introSkip), findsNothing);
    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
  });
}
