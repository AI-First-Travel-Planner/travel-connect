import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';

import '../../../support/auth_mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('vn.travelconnect.app/legal');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late MockAuthRepository repository;
  late List<MethodCall> requests;

  setUp(() {
    repository = MockAuthRepository();
    requests = [];
    when(() => repository.fetchLegal())
        .thenAnswer((_) async => const Ok(testLegal));
    messenger.setMockMethodCallHandler(channel, (call) async {
      requests.add(call);
      return true;
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Future<void> openApp(WidgetTester tester) => tester.pumpWidget(
    ProviderScope(
      child: TravelConnectApp(
        authRepository: repository,
        launch: LaunchStore(onboarded: true),
      ),
    ),
  );

  testWidgets('màn chào mở URL chính sách nhận từ backend', (tester) async {
    await openApp(tester);
    await tester.tap(find.text(L10n.authPrivacy));
    await tester.pumpAndSettle();

    verify(() => repository.fetchLegal()).called(1);
    expect(requests.single.method, 'open');
    expect(requests.single.arguments, testLegal.privacyPolicyUrl);
    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
  });

  testWidgets('mở điều khoản và giữ dữ liệu đã nhập ở form đăng ký', (
    tester,
  ) async {
    await openApp(tester);
    await tester.tap(find.text(L10n.authSignupEmail));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Hoài An');
    await tester.ensureVisible(find.byKey(const Key('consent')));
    await tester.tapOnText(find.textRange.ofSubstring(L10n.authTerms));
    await tester.pumpAndSettle();

    expect(requests.single.arguments, testLegal.termsUrl);
    expect(find.text('Hoài An'), findsOneWidget);
    expect(find.text(L10n.authSignupSub), findsOneWidget);
  });

  testWidgets('không tải được URL thì có thể thử lại', (tester) async {
    var firstRequest = true;
    when(() => repository.fetchLegal()).thenAnswer((_) async {
      if (firstRequest) {
        firstRequest = false;
        return const Err(OfflineFailure());
      }
      return const Ok(testLegal);
    });

    await openApp(tester);
    await tester.tap(find.text(L10n.authPrivacy));
    await tester.pumpAndSettle();
    expect(requests, isEmpty);
    await tester.tap(find.text(L10n.retry));
    await tester.pumpAndSettle();

    expect(requests.single.arguments, testLegal.privacyPolicyUrl);
  });

  testWidgets('Android không mở được thì cho sao chép URL đã tải', (
    tester,
  ) async {
    messenger.setMockMethodCallHandler(channel, (_) async => false);
    await openApp(tester);
    await tester.tap(find.text(L10n.authPrivacy));
    await tester.pumpAndSettle();

    expect(find.text('Sao chép đường dẫn'), findsOneWidget);
  });
}
