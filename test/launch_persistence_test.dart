// BUG-009: trạng thái khởi động phải còn sau khi tắt và mở lại app trên Android.
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_persistence.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';

import 'support/auth_mocks.dart';
import 'support/profile_scope.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('LaunchPersistence.open lưu bằng shared_preferences', () {
    test('mở lại vẫn thấy đã xem hướng dẫn, đã đăng nhập và tuỳ chọn Cài đặt', () async {
      final first = await LaunchPersistence.open();
      await first.save(LaunchStore(
        onboarded: true,
        signedIn: true,
        darkMode: true,
        currency: 'USD',
        autoTranslate: true,
      ));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), isNotEmpty, reason: 'phải ghi vào shared_preferences, không phụ thuộc APPDATA/HOME');

      final loaded = await (await LaunchPersistence.open()).load();
      expect(loaded.onboarded, isTrue);
      expect(loaded.signedIn, isTrue);
      expect(loaded.darkMode, isTrue);
      expect(loaded.currency, 'USD');
      expect(loaded.autoTranslate, isTrue);
    });

    test('không ghi email vào preferences, mở lại thì email trống', () async {
      final persistence = await LaunchPersistence.open();
      await persistence.save(LaunchStore(onboarded: true, signedIn: true, email: 'hoaian@example.com'));

      final prefs = await SharedPreferences.getInstance();
      final raw = [for (final key in prefs.getKeys()) '$key=${prefs.get(key)}'].join('\n');
      expect(raw, isNotEmpty);
      expect(raw, isNot(contains('hoaian@example.com')));
      expect((await (await LaunchPersistence.open()).load()).email, isNull);
    });

    test('chưa lưu gì thì mở ra trạng thái mặc định', () async {
      final loaded = await (await LaunchPersistence.open()).load();
      expect(loaded.onboarded, isFalse);
      expect(loaded.signedIn, isFalse);
    });
  });

  group('mở app đã đăng nhập thì đối chiếu phiên với backend', () {
    late MockAuthRepository repo;
    late LaunchPersistence persistence;

    setUp(() async {
      repo = MockAuthRepository();
      persistence = await LaunchPersistence.memory();
      await persistence.save(LaunchStore(onboarded: true, signedIn: true));
    });

    Future<void> openApp(WidgetTester tester) async {
      await tester.pumpWidget(withFakeProfile(TravelConnectApp(authRepository: repo, persistence: persistence)));
      await tester.pumpAndSettle();
    }

    testWidgets('phiên IdP không còn (401) thì về đăng nhập kèm lời nhắc hết phiên', (tester) async {
      when(() => repo.fetchAccount())
          .thenAnswer((_) async => const Err(UnauthenticatedFailure(code: 'AUTH_TOKEN_MISSING')));
      await openApp(tester);

      expect(find.text(L10n.authSessionExpired), findsOneWidget);
      expect(find.text(L10n.homeQuestion), findsNothing);
      expect((await persistence.load()).expired, isTrue);
    });

    testWidgets('tài khoản app chưa hoàn tất (403 ACCOUNT_NOT_REGISTERED) thì về đăng nhập, không kẹt ở Trang chủ', (tester) async {
      when(() => repo.fetchAccount())
          .thenAnswer((_) async => const Err(ApiFailure(code: 'ACCOUNT_NOT_REGISTERED')));
      await openApp(tester);

      expect(find.text(L10n.authSessionExpired), findsOneWidget);
      expect(find.text(L10n.homeQuestion), findsNothing);
      expect((await persistence.load()).expired, isTrue);
    });

    testWidgets('mất mạng thì vẫn ở Trang chủ, không đá ra đăng nhập', (tester) async {
      when(() => repo.fetchAccount()).thenAnswer((_) async => const Err(OfflineFailure()));
      await openApp(tester);

      expect(find.text(L10n.homeQuestion), findsOneWidget);
      expect(find.text(L10n.authSessionExpired), findsNothing);
    });

    testWidgets('phiên còn thì lấy lại email từ GET /account/me', (tester) async {
      when(() => repo.fetchAccount()).thenAnswer((_) async => Ok(testAccount(email: 'lai@example.com')));
      await openApp(tester);

      expect(find.text(L10n.homeQuestion), findsOneWidget);
      expect((await persistence.load()).email, 'lai@example.com');
    });
  });
}
