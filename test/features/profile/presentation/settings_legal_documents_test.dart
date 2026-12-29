// TASK-103: Cài đặt (RD-39), Quyền riêng tư (RD-47) mở chính sách, điều khoản thật và chỉ còn dòng có máy chủ phía sau.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/di/data_overrides.dart' show authRepositoryProvider, legalDocumentsOverride;
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/presentation/privacy_screen.dart';
import 'package:travel_connect/features/profile/presentation/settings_screen.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/profile/state/notification_settings_controller.dart';

import '../../../support/auth_mocks.dart';
import '../../../support/fake_location_service.dart';
import '../../../support/fake_notification_settings_repository.dart';

const _channel = MethodChannel('vn.travelconnect.app/legal');
final _vi = lookupAppLocalizations(const Locale('vi'));

late MockAuthRepository _auth;
late List<Object?> _opened;

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  LaunchStore? store,
  Size size = const Size(400, 1600),
  double scale = 1,
  bool dark = false,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      authRepositoryProvider.overrideWithValue(_auth),
      legalDocumentsOverride,
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      notificationSettingsRepositoryProvider.overrideWithValue(FakeNotificationSettingsRepository()),
      locationServiceProvider.overrideWith(FakeLocationService.new),
    ],
    retry: (_, _) => null,
    child: AppScope(
      state: state,
      child: LaunchScope(
        store: store ?? LaunchStore(email: 'hoaian@example.com', verified: true),
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)),
                child: const Text('mở'),
              ),
            ),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('mở'));
  await tester.pumpAndSettle();
}

void _legal(Future<Result<LegalInfo>> Function() answer) => when(() => _auth.fetchLegal()).thenAnswer((_) => answer());

Future<void> _tapLink(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pump();
  await tester.tap(find.text(label));
  await tester.pump();
}

const _goneFromSettings = [
  'Hoạt động của bạn',
  'Đóng góp địa điểm',
  'Đóng góp của tôi',
  'Lời mời',
  'Yêu cầu',
  'Nhập mã giới thiệu',
  'Đã nhập mã giới thiệu',
  'Góp ý và báo lỗi',
];

const _goneFromPrivacy = ['La Cà nhớ sở thích', 'La Cà đang nhớ', 'Hiện trang cá nhân trên Google'];

const _screens = <(String, Widget)>[('Cài đặt', SettingsScreen()), ('Quyền riêng tư', PrivacyScreen())];
const _policy = 'Chính sách quyền riêng tư';
const _terms = 'Điều khoản sử dụng';

void main() {
  setUp(() {
    _auth = MockAuthRepository();
    _opened = [];
    _legal(() async => const Ok(testLegal));
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger.setMockMethodCallHandler(_channel, (call) async {
      _opened.add(call.arguments);
      return true;
    });
  });
  tearDown(() => TestWidgetsFlutterBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_channel, null));

  for (final (name, screen) in _screens) {
    testWidgets('TC-01, TC-02 · $name: mở đúng trang máy chủ trả, mỗi lần một lượt', (tester) async {
      await _pump(tester, screen);
      await _tapLink(tester, _policy);
      await tester.pumpAndSettle();
      expect(_opened, [testLegal.privacyPolicyUrl]);

      await _tapLink(tester, _terms);
      await tester.pumpAndSettle();
      expect(_opened, [testLegal.privacyPolicyUrl, testLegal.termsUrl]);
      verify(() => _auth.fetchLegal()).called(2);
      expect(find.byWidget(screen), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('TC-03 · $name: đang lấy đường dẫn có vòng chờ, bấm thêm không mở lần hai', (tester) async {
      final gate = Completer<Result<LegalInfo>>();
      _legal(() => gate.future);
      await _pump(tester, screen);
      await _tapLink(tester, _policy);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      // Tên lối vẫn còn cho trình đọc màn hình.
      expect(find.bySemanticsLabel(RegExp(_policy)), findsOneWidget);
      await _tapLink(tester, _policy);
      await _tapLink(tester, _terms);

      gate.complete(const Ok(testLegal));
      await tester.pumpAndSettle();
      verify(() => _auth.fetchLegal()).called(1);
      expect(_opened, [testLegal.privacyPolicyUrl]);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('TC-04 · $name: lỗi rồi Thử lại, lúc thử lại cũng có vòng chờ', (tester) async {
      _legal(() async => const Err(ServerFailure(messageVi: 'Câu của máy chủ')));
      await _pump(tester, screen);
      await _tapLink(tester, _terms);
      await tester.pumpAndSettle();
      expect(find.text(_vi.stateErrorMessage), findsOneWidget);
      expect(_opened, isEmpty);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      final gate = Completer<Result<LegalInfo>>();
      _legal(() => gate.future);
      await tester.tap(find.text(_vi.stateRetry));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      gate.complete(const Ok(testLegal));
      await tester.pumpAndSettle();
      expect(_opened, [testLegal.termsUrl]);
    });

    testWidgets('TC-05 · $name: mất mạng thì báo câu mất mạng, không mở trang', (tester) async {
      _legal(() async => const Err(OfflineFailure()));
      await _pump(tester, screen);
      await _tapLink(tester, _policy);
      await tester.pumpAndSettle();

      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.text(_vi.stateRetry), findsOneWidget);
      expect(_opened, isEmpty);
    });

    testWidgets('TC-08 · $name: rời màn khi đang chờ thì không mở trang', (tester) async {
      final gate = Completer<Result<LegalInfo>>();
      _legal(() => gate.future);
      await _pump(tester, screen);
      await _tapLink(tester, _policy);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      gate.complete(const Ok(testLegal));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(_opened, isEmpty);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('$name: rời màn thì câu báo có Thử lại cũng đóng', (tester) async {
      _legal(() async => const Err(OfflineFailure()));
      await _pump(tester, screen);
      await _tapLink(tester, _policy);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(find.text(_vi.stateRetry), findsNothing);
      verify(() => _auth.fetchLegal()).called(1);
    });
  }

  testWidgets('TC-08 · sang màn khác khi đang chờ rồi quay lại: không tự mở, bấm lại thì mở', (tester) async {
    final gate = Completer<Result<LegalInfo>>();
    _legal(() => gate.future);
    await _pump(tester, const SettingsScreen());
    await _tapLink(tester, _policy);
    await tester.tap(find.text(L10n.settingsNotifications));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    _legal(() async => const Ok(testLegal));
    await _tapLink(tester, _terms);
    await tester.pumpAndSettle();
    gate.complete(const Ok(testLegal));
    await tester.pumpAndSettle();

    expect(_opened, [testLegal.termsUrl]);
  });

  testWidgets('AC-5 · lỗi về lúc tấm trượt đang che màn: đóng tấm vẫn thấy câu báo', (tester) async {
    final gate = Completer<Result<LegalInfo>>();
    _legal(() => gate.future);
    await _pump(tester, const PrivacyScreen());
    await _tapLink(tester, _policy);
    await tester.tap(find.text(L10n.privacyLocation));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(L10n.privacyLocationAllow), findsOneWidget);
    gate.complete(const Err(OfflineFailure()));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();

    expect(find.text(L10n.privacyLocationAllow), findsNothing);
    expect(find.text(_vi.stateRetry), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('đã mở văn bản xong: rời màn không tắt sớm câu báo của việc khác', (tester) async {
    await _pump(tester, const SettingsScreen());
    await _tapLink(tester, _policy);
    await tester.pumpAndSettle();
    await _tapLink(tester, L10n.settingsDark);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(L10n.settingsDarkSaved), findsOneWidget);
  });

  testWidgets('có câu báo khác lúc đang chờ, lỗi về sau: rời màn vẫn đóng câu có Thử lại', (tester) async {
    final gate = Completer<Result<LegalInfo>>();
    _legal(() => gate.future);
    await _pump(tester, const SettingsScreen());
    await _tapLink(tester, _policy);
    await _tapLink(tester, L10n.settingsDark);
    gate.complete(const Err(OfflineFailure()));
    await tester.pump();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text(_vi.stateRetry), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text(_vi.stateRetry), findsNothing);
  });

  testWidgets('đang chờ mà mở Xem lại hướng dẫn rồi quay lại: không còn vòng chờ', (tester) async {
    _legal(() => Completer<Result<LegalInfo>>().future);
    await _pump(tester, const SettingsScreen());
    await _tapLink(tester, _policy);
    await tester.tap(find.text(L10n.settingsReplayGuide));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text(L10n.introSkip));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  for (final url in ['http://travel.example.com/p', '']) {
    testWidgets('TC-06 · đường dẫn "$url" xử lý như lỗi', (tester) async {
      _legal(() async => Ok(LegalInfo(termsVersion: '1', termsUrl: url, privacyPolicyUrl: url)));
      await _pump(tester, const PrivacyScreen());
      await _tapLink(tester, _policy);
      await tester.pumpAndSettle();

      expect(find.text(_vi.stateErrorMessage), findsOneWidget);
      expect(_opened, isEmpty);
    });
  }

  testWidgets('TC-07 · máy không mở được trang thì cho sao chép đúng đường dẫn', (tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_channel, (_) async => false);
    String? copied;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await _pump(tester, const SettingsScreen());
    await _tapLink(tester, _terms);
    await tester.pumpAndSettle();
    expect(find.text(_vi.authLegalOpenFailed), findsOneWidget);
    await tester.tap(find.text(_vi.authCopyLegalLink));
    await tester.pumpAndSettle();

    expect(copied, testLegal.termsUrl);
  });

  testWidgets('TC-12 · bốn cỡ màn, chữ 130%, sáng tối: không tràn, lối mở văn bản ≥48dp', (tester) async {
    for (final size in [const Size(360, 800), const Size(393, 852), const Size(400, 650), const Size(430, 932)]) {
      for (final dark in [false, true]) {
        for (final (name, screen) in _screens) {
          final gate = Completer<Result<LegalInfo>>();
          _legal(() => gate.future);
          await _pump(tester, screen, size: size, scale: 1.3, dark: dark);
          await tester.scrollUntilVisible(find.text(_terms), 200, scrollable: find.byType(Scrollable).first);
          for (final label in [_policy, _terms]) {
            final area = find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first;
            expect(tester.getSize(area).height, greaterThanOrEqualTo(48), reason: '$name $label');
          }
          await _tapLink(tester, _terms);
          expect(tester.takeException(), isNull, reason: '$name $size tối=$dark');
        }
      }
    }
  });

  testWidgets('TC-09 · Cài đặt không còn dòng chưa có máy chủ, các dòng khác đủ', (tester) async {
    await _pump(tester, const SettingsScreen());

    for (final text in _goneFromSettings) {
      expect(find.text(text), findsNothing, reason: text);
    }
    for (final text in [
      L10n.settingsPreferences,
      L10n.settingsNotifications,
      L10n.settingsOffline,
      L10n.settingsSupport,
      L10n.settingsReplayGuide,
      L10n.settingsPrivacy,
      L10n.settingsBlockedPeople,
      L10n.settingsAccount,
      L10n.settingsSignOut,
      L10n.settingsDeleteAccount,
      L10n.settingsPrivacyPolicy,
      L10n.settingsTerms,
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('TC-10 · Quyền riêng tư chỉ còn Gửi báo cáo lỗi trong Lựa chọn của bạn', (tester) async {
    await _pump(tester, const PrivacyScreen());

    for (final text in _goneFromPrivacy) {
      expect(find.text(text), findsNothing, reason: text);
    }
    expect(find.text(L10n.privacyYourChoices), findsOneWidget);
    expect(find.byType(AppSwitchRow), findsOneWidget);
    expect(find.text(L10n.privacyBugReports), findsOneWidget);
  });

  testWidgets('TC-11 · bản lưu cũ có mã giới thiệu, ghi nhớ: mở được, không hiện ra', (tester) async {
    LaunchStore old() => LaunchStore.fromJson({
          ...LaunchStore(email: 'hoaian@example.com', verified: true).toJson(),
          'referralCode': 'INV-minhanh',
          'aiMemory': true,
          'aiNotes': ['Ăn chay'],
          'shareOnGoogle': true,
        });
    expect(old().referralCode, 'INV-minhanh');

    await _pump(tester, const SettingsScreen(), store: old());
    expect(tester.takeException(), isNull);
    expect(find.text('INV-minhanh'), findsNothing);

    await _pump(tester, const PrivacyScreen(), store: old());
    expect(tester.takeException(), isNull);
    for (final text in _goneFromPrivacy) {
      expect(find.text(text), findsNothing, reason: text);
    }
  });
}
