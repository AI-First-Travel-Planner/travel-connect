// TASK-175 · email liên hệ của tài khoản số: giữ người dùng đăng nhập sau khi máy chủ huỷ phiên cũ (TC-T175-12 đến 45).
// Đi qua cả app với repository giả ghi lại thứ tự lời gọi; đồng hồ giả của test.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/di/data_overrides.dart' show avatarOverride;
import 'package:travel_connect/core/l10n/gen/app_localizations_vi.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/links/incoming_link_source.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/presentation/auth_screen.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/data/fake_travel_profile_repository.dart';
import 'package:travel_connect/features/profile/presentation/settings_screen.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/profile/state/travel_profile_controller.dart';
import 'package:travel_connect/features/shared_trip/presentation/shared_trip_link_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

import '../support/auth_mocks.dart';
import '../support/fake_community_navigator.dart';
import '../support/profile_scope.dart' show legacyTripOverride;

const _phone = '+84901234567';
const _otherPhone = '+84912345678';
const _a = 'a@example.com';
const _b = 'b@example.com';
const _old = 'cu@example.com';

const _offline = Err<Never>(OfflineFailure());
const _timeout = Err<Never>(NetworkFailure());
const _expired = Err<Never>(UnauthenticatedFailure(code: 'AUTH_SESSION_REVOKED'));
const _notRegistered = Err<Never>(ApiFailure(code: 'ACCOUNT_NOT_REGISTERED'));
const _inUseText = 'Email này đã được dùng cho tài khoản khác.';
const _inUse = Err<Never>(ApiFailure(code: 'ACCOUNT_CONTACT_EMAIL_IN_USE', messageVi: _inUseText));
const _notSetText = 'Bạn chưa thêm email liên hệ.';
const _notSet = Err<Never>(ApiFailure(code: 'ACCOUNT_CONTACT_EMAIL_NOT_SET', messageVi: _notSetText));
final _l = AppLocalizationsVi();

AuthAccount _account({String? contact, bool verified = false, String phone = _phone}) => AuthAccount(
      id: 'acc-$phone',
      displayName: 'Hoài An',
      phoneNumber: phone,
      signInMethods: const [SignInMethod.phonePassword],
      emailVerification: EmailVerificationStatus.notRequired,
      consent: AuthConsent(termsVersion: '2026-12', acceptedAt: DateTime.utc(2026, 12, 20)),
      contactEmail: contact,
      contactEmailVerification: contact == null
          ? null
          : verified
              ? EmailVerificationStatus.verified
              : EmailVerificationStatus.unverified,
      createdAt: DateTime.utc(2026, 12, 20),
    );

/// Repository giả. [log] ghi `GET` (đọc bằng token đang có), `GET!` (ép làm mới token), `PUT email`, `DELETE`, `OPEN`
/// (mở phiên bằng customToken), `RESEND khoá`, `SIGNOUT`.
class _Repo extends MockAuthRepository {
  _Repo() {
    when(() => fetchAccount()).thenAnswer((_) {
      log.add('GET');
      return onGet();
    });
    when(() => fetchAccount(forceRefresh: true)).thenAnswer((_) {
      log.add('GET!');
      return onGet();
    });
    when(() => signOut()).thenAnswer((_) async {
      log.add('SIGNOUT');
      return onSignOut();
    });
    when(() => fetchLegal()).thenAnswer((_) async => const Ok(testLegal));
  }

  final log = <String>[];

  /// Tài khoản ở máy chủ; `PUT`, `DELETE` thành công thì đổi theo.
  AuthAccount account = _account();

  late Future<Result<AuthAccount>> Function() onGet = () async => Ok(account);
  Result<DateTime?> Function() onSignOut = () => const Ok(null);

  /// Câu trả lời cho từng lời gọi §2.14, lần lượt; hết thì thành công với [sent].
  final changes = <FutureOr<Result<ContactEmailChange>>>[];
  bool? sent = true;

  /// Như trên, cho từng lần mở phiên; hết thì mở được.
  final opens = <FutureOr<Result<void>>>[];
  final resends = <Result<DateTime>>[];

  Result<ContactEmailChange> saved(String? email, {bool? sent}) {
    account = _account(contact: email, phone: account.phoneNumber!);
    return Ok(ContactEmailChange(account: account, verificationEmailSent: sent));
  }

  Future<Result<ContactEmailChange>> _change(String entry, String? email) async {
    log.add(entry);
    if (changes.isNotEmpty) return changes.removeAt(0);
    final same = account.contactEmail == email;
    return saved(email, sent: email == null || same ? null : sent);
  }

  @override
  Future<Result<ContactEmailChange>> saveContactEmail(String email) => _change('PUT $email', email);

  @override
  Future<Result<ContactEmailChange>> removeContactEmail() => _change('DELETE', null);

  @override
  Future<Result<void>> openContactEmailSession() async {
    log.add('OPEN');
    return opens.isEmpty ? const Ok(null) : opens.removeAt(0);
  }

  @override
  Future<Result<DateTime>> resendContactEmailVerification({required String idempotencyKey}) async {
    log.add('RESEND $idempotencyKey');
    return resends.isEmpty ? Ok(DateTime.utc(2027)) : resends.removeAt(0);
  }

  int count(String prefix) => log.where((entry) => entry.startsWith(prefix)).length;
}

class _Links implements IncomingLinkSource {
  final _tokens = StreamController<String>(sync: true);

  void tap(String token) => _tokens.add(token);

  @override
  Stream<String> get tripTokens => _tokens.stream;
}

/// `by-link` luôn báo hết phiên, để màn mở link nhờ app đọc lại tài khoản.
class _ExpiredLinks extends MockCommunityRepository {
  _ExpiredLinks() : super(latency: Duration.zero);

  int calls = 0;

  @override
  Future<Result<String>> resolveLink(String linkToken) async {
    calls++;
    return _expired;
  }
}

late _Repo _repo;
late _Links _links;
late _ExpiredLinks _community;

/// Đủ cho màn, tấm trượt xong. Không dùng `pumpAndSettle`: nút đang chạy có vòng quay.
Future<void> _beat(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _wait(WidgetTester tester, Duration duration) async {
  await tester.pump(duration);
  await _beat(tester);
}

/// Mở app khi đang đăng nhập bằng số rồi vào Cài đặt.
Future<void> _open(WidgetTester tester, {String? contact, bool verified = false}) async {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  _repo.account = _account(contact: contact, verified: verified);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      legacyTripOverride,
      ...communityOverrides(_community, FakeCommunityNavigator()),
      avatarOverride,
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      travelProfileRepositoryProvider.overrideWithValue(FakeTravelProfileRepository()),
      incomingLinkSourceProvider.overrideWithValue(_links),
    ],
    retry: (_, _) => null,
    child: TravelConnectApp(
      authRepository: _repo,
      launch: LaunchStore(onboarded: true, signedIn: true),
      now: () => tester.binding.clock.now(),
    ),
  ));
  await _beat(tester);
  await _openSettings(tester);
  _repo.log.clear();
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.text(L10n.navMe));
  await _beat(tester);
  await tester.tap(find.byIcon(Icons.settings_outlined));
  await _beat(tester);
  expect(find.byType(SettingsScreen), findsOneWidget);
}

Finder get _sheet => find.byType(BottomSheet);
Finder get _dialog => find.byType(AlertDialog);
Finder get _field => find.byKey(const Key('contact-email-field'));
Finder _button(String label) => find.widgetWithText(AppButton, label);

/// Chữ ở chính màn Cài đặt, không tính tấm đang mở bên trên.
Finder _row(String text) => find.descendant(of: find.byType(SettingsScreen), matching: find.text(text));

bool _enabled(WidgetTester tester, String label) => tester.widget<AppButton>(_button(label)).onPressed != null;
String _typed(WidgetTester tester) => tester.widget<TextField>(_field).controller!.text;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await _beat(tester);
}

/// Mở tấm nhập: thẳng từ hàng khi chưa có email, qua tấm xem khi đã có.
Future<void> _openForm(WidgetTester tester) async {
  await _tap(tester, _row(L10n.contactEmail));
  if (_field.evaluate().isEmpty) await _tap(tester, find.text(L10n.contactEmailChange));
  expect(_field, findsOneWidget);
}

Future<void> _save(WidgetTester tester, String email) async {
  await _openForm(tester);
  await tester.enterText(_field, email);
  await tester.pump();
  await _tap(tester, _button(L10n.contactEmailSave));
}

/// Mở tấm xem rồi hộp thoại Gỡ, bấm "Gỡ".
Future<void> _remove(WidgetTester tester) async {
  await _tap(tester, _row(L10n.contactEmail));
  await _tap(tester, find.text(L10n.contactEmailRemove));
  await _tap(tester, _button(L10n.contactEmailRemoveConfirm));
}

Future<void> _closeSheet(WidgetTester tester) => _tap(tester, find.descendant(of: _sheet, matching: find.byIcon(Icons.close)));

Future<void> _resume(WidgetTester tester) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await _beat(tester);
}

LaunchScope _launchScope(WidgetTester tester) => LaunchScope.maybeOf(tester.element(find.byType(Navigator).first))!;
AppState _state(WidgetTester tester) => AppScope.read(tester.element(find.byType(Navigator).first));

/// Đăng nhập bằng số từ màn Đăng nhập đang mở (hoặc từ trang chào).
Future<void> _login(WidgetTester tester, String phone) async {
  _repo.account = _account(phone: phone);
  when(() => _repo.signInWithPhone(phoneNumber: any(named: 'phoneNumber'), password: any(named: 'password')))
      .thenAnswer((_) async => Ok(_account(phone: phone)));
  if (find.text(L10n.authWelcomeTitle).evaluate().isNotEmpty) await _tap(tester, find.text(L10n.authLogin));
  await tester.enterText(find.byType(TextField).at(0), '0${phone.substring(3)}');
  await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
  await _tap(tester, find.widgetWithText(FilledButton, L10n.authLogin));
  expect(find.byType(HomeScreen), findsOneWidget);
}

/// Chuyển màn dài 450 ms và bắt đầu sau khi có kết quả: thêm một nhịp để màn cũ được gỡ hẳn.
Future<void> _expectExpiredLogin(WidgetTester tester) async {
  await _beat(tester);
  expect(find.byType(AuthScreen), findsOneWidget);
  expect(find.byType(SettingsScreen), findsNothing);
  expect(find.text(L10n.authSessionExpired), findsOneWidget);
  expect(tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text, '090 123 4567');
}

void main() {
  setUp(() {
    _repo = _Repo();
    _links = _Links();
    _community = _ExpiredLinks();
  });

  testWidgets('TC-T175-12 · gửi lại mất mạng rồi bấm lại: cùng khoá; gửi được rồi bấm lần mới: khoá mới', (tester) async {
    await _open(tester, contact: _a);
    _repo.resends.add(_offline);
    await _tap(tester, _row(L10n.contactEmail));
    await _tap(tester, _button(L10n.authResendVerification));
    expect(find.text(_l.stateOfflineMessage), findsOneWidget);
    await _tap(tester, _button(L10n.authResendVerification));
    expect(find.text(_l.authVerificationResentTo(_a)), findsOneWidget);
    expect(_sheet, findsNothing);
    await _tap(tester, _row(L10n.contactEmail));
    await _tap(tester, _button(L10n.authResendVerification));

    final keys = _repo.log.where((e) => e.startsWith('RESEND')).toList();
    expect(keys, hasLength(3));
    expect(keys[1], keys[0]);
    expect(keys[2], isNot(keys[0]));
  });

  testWidgets('TC-T175-13 · lưu quá giờ, bấm lại được: PUT hai lần cùng email, mở phiên một lần', (tester) async {
    await _open(tester);
    _repo.changes.add(_timeout);
    await _save(tester, _a);
    expect(find.text(_l.stateErrorMessage), findsOneWidget);
    // Lần đầu máy chủ đã lưu: lần sau là cùng email, không gửi thư nữa.
    _repo.account = _account(contact: _a);
    await _tap(tester, _button(L10n.contactEmailSave));

    expect(_repo.log, ['PUT $_a', 'PUT $_a', 'OPEN']);
    expect(find.text(L10n.contactEmailSaved), findsOneWidget);
    expect(_sheet, findsNothing);
    expect(_row(_a), findsOneWidget);
  });

  for (final (name, server, renew) in [('có email', _a, 'PUT $_a'), ('chưa có email', null, 'DELETE')]) {
    testWidgets('TC-T175-14 · lưu quá giờ rồi đóng tấm, máy chủ $name: sau 30 giây tự lấy lại phiên', (tester) async {
      await _open(tester);
      _repo.changes.add(_timeout);
      await _save(tester, _a);
      _repo.account = _account(contact: server);
      await _closeSheet(tester);
      await _wait(tester, const Duration(seconds: 25));
      expect(_repo.log, ['PUT $_a']);

      await _wait(tester, const Duration(seconds: 6));
      expect(_repo.log, ['PUT $_a', 'GET', renew, 'OPEN']);
      expect(find.byType(SnackBar), findsNothing);
      expect(server == null ? _row(L10n.contactEmailNone) : _row(server), findsOneWidget);
    });
  }

  testWidgets('TC-T175-15 · mất mạng mãi: thử lại sau 1, 2, 4, 8, 16 phút rồi thôi; quay lại app thì thử ngay', (tester) async {
    await _open(tester);
    _repo.changes.add(_timeout);
    await _save(tester, _a);
    _repo.onGet = () async => _offline;
    await _closeSheet(tester);
    await _wait(tester, const Duration(seconds: 31));
    expect(_repo.count('GET'), 1);
    for (final (i, minutes) in const [1, 2, 4, 8, 16].indexed) {
      // Mỗi vòng dài đúng số phút, kể cả nửa giây của `_wait`.
      await _wait(tester, Duration(minutes: minutes) - const Duration(seconds: 6));
      expect(_repo.count('GET'), 1 + i, reason: 'chưa tới $minutes phút');
      await _wait(tester, const Duration(seconds: 5));
      expect(_repo.count('GET'), 2 + i, reason: 'sau $minutes phút');
    }
    await _wait(tester, const Duration(minutes: 20));
    expect(_repo.count('GET'), 6);

    await _resume(tester);
    expect(_repo.count('GET'), 7);
    expect(_repo.log, isNot(contains('GET!')));
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('TC-T175-16 · lưu quá giờ, bấm lại nhận 409: lỗi dưới ô, phía sau lấy lại phiên', (tester) async {
    await _open(tester, contact: _old);
    _repo.changes.addAll([_timeout, _inUse]);
    await _save(tester, _a);
    await _tap(tester, _button(L10n.contactEmailSave));
    expect(find.text(_inUseText), findsOneWidget);
    await _wait(tester, const Duration(seconds: 31));

    expect(_repo.log, ['PUT $_a', 'PUT $_a', 'GET', 'PUT $_old', 'OPEN']);
    expect(find.text(_inUseText), findsOneWidget, reason: 'lỗi 4xx giữ tới khi gõ lại');
    expect(_row(_old), findsOneWidget);
  });

  testWidgets('TC-T175-11 · gửi lại mà email đã xác minh: nhãn đổi ngay, không đọc tài khoản', (tester) async {
    await _open(tester, contact: _a);
    _repo.resends.add(const Err(ApiFailure(code: 'ACCOUNT_EMAIL_ALREADY_VERIFIED', messageVi: 'Email đã được xác minh.')));
    await _tap(tester, _row(L10n.contactEmail));
    await _tap(tester, _button(L10n.authResendVerification));
    expect(_sheet, findsNothing);
    expect(_row(L10n.settingsVerified), findsOneWidget);
    expect(find.text('Email đã được xác minh.'), findsOneWidget);
    expect(_repo.log, hasLength(1));
    expect(_repo.log.single, startsWith('RESEND'));
  });

  testWidgets('§6 mục 11 · tài khoản không dùng email liên hệ: báo, đọc lại tài khoản, ẩn hàng', (tester) async {
    const text = 'Tài khoản này dùng email đăng nhập, không cần email liên hệ.';
    await _open(tester);
    _repo.changes.add(const Err(ApiFailure(code: 'ACCOUNT_CONTACT_EMAIL_NOT_APPLICABLE', messageVi: text)));
    _repo.onGet = () async => Ok(AuthAccount(
          id: 'acc-$_phone',
          displayName: 'Hoài An',
          email: _old,
          signInMethods: const [SignInMethod.emailPassword],
          emailVerification: EmailVerificationStatus.verified,
          consent: AuthConsent(termsVersion: '2026-12', acceptedAt: DateTime.utc(2026, 12, 20)),
          createdAt: DateTime.utc(2026, 12, 20),
        ));
    await _save(tester, _a);
    expect(_repo.log, ['PUT $_a', 'GET!']);
    expect(find.text(text), findsOneWidget);
    expect(_sheet, findsNothing);
    expect(_row(L10n.contactEmail), findsNothing);
  });

  for (final (code, text) in [
    ('ACCOUNT_CONTACT_EMAIL_IN_USE', _inUseText),
    ('COMMON_RATE_LIMITED', 'Bạn thao tác quá nhanh, vui lòng thử lại sau.'),
  ]) {
    testWidgets('TC-T175-17 · $code ngay lần đầu: phiên không sao, quay lại app đọc như thường', (tester) async {
      await _open(tester);
      _repo.changes.add(Err(ApiFailure(code: code, messageVi: text)));
      await _save(tester, _a);
      expect(find.text(text), findsOneWidget);
      await _wait(tester, const Duration(seconds: 40));
      expect(_repo.log, ['PUT $_a']);
      await _resume(tester);
      expect(_repo.log, ['PUT $_a', 'GET!']);
    });
  }

  group('TC-T175-18 · đã lưu nhưng mở phiên mất mạng hai lần', () {
    Future<void> saveOffline(WidgetTester tester) async {
      await _open(tester);
      _repo.opens.addAll([_offline, _offline]);
      await _save(tester, _a);
      expect(_repo.log, ['PUT $_a', 'OPEN']);
      expect(find.text(L10n.contactEmailSaving), findsOneWidget);
      await _wait(tester, const Duration(seconds: 2));
      expect(_repo.log, ['PUT $_a', 'OPEN', 'OPEN']);
      expect(find.text(_l.stateOfflineMessage), findsOneWidget);
    }

    testWidgets('bấm lại chỉ mở phiên', (tester) async {
      await saveOffline(tester);
      expect(_enabled(tester, L10n.contactEmailSave), isTrue);
      await _tap(tester, _button(L10n.contactEmailSave));
      expect(_repo.log, ['PUT $_a', 'OPEN', 'OPEN', 'OPEN']);
      expect(_sheet, findsNothing);
    });

    testWidgets('đóng tấm: dòng hiện email mới, phía sau mở phiên bằng token đang giữ', (tester) async {
      await saveOffline(tester);
      await _closeSheet(tester);
      expect(_row(_a), findsOneWidget);
      expect(_repo.log, ['PUT $_a', 'OPEN', 'OPEN', 'OPEN']);
    });
  });

  group('TC-T175-19 · đang giữ token của email đầu mà lưu email khác', () {
    Future<void> saveBoth(WidgetTester tester, Result<ContactEmailChange> second) async {
      await _open(tester);
      _repo.opens.addAll([_offline, _offline]);
      await _save(tester, _a);
      await _wait(tester, const Duration(seconds: 2));
      _repo.changes.add(second);
      await tester.enterText(_field, _b);
      await tester.pump();
      await _tap(tester, _button(L10n.contactEmailSave));
    }

    testWidgets('409: bỏ token cũ, xin token mới', (tester) async {
      await saveBoth(tester, _inUse);
      await _resume(tester);
      // Chỉ ép làm mới token sau khi đã có phiên mới.
      expect(_repo.log, ['PUT $_a', 'OPEN', 'OPEN', 'PUT $_b', 'GET', 'PUT $_a', 'OPEN', 'GET!']);
    });

    testWidgets('quá giờ rồi đóng tấm: chờ 30 giây', (tester) async {
      await saveBoth(tester, _timeout);
      await _closeSheet(tester);
      await _resume(tester);
      expect(_repo.log, ['PUT $_a', 'OPEN', 'OPEN', 'PUT $_b']);
      await _wait(tester, const Duration(seconds: 30));
      expect(_repo.log.take(7), ['PUT $_a', 'OPEN', 'OPEN', 'PUT $_b', 'GET', 'PUT $_a', 'OPEN']);
    });
  });

  group('TC-T175-20 · phiên bị từ chối', () {
    testWidgets('401 khi lưu; đăng nhập lại đúng số thì dữ liệu trong máy còn', (tester) async {
      await _open(tester);
      final before = _state(tester);
      _repo.changes.add(_expired);
      await _save(tester, _a);
      await _expectExpiredLogin(tester);
      await _login(tester, _phone);
      expect(_state(tester), same(before));
    });

    testWidgets('401 khi gỡ', (tester) async {
      await _open(tester, contact: _a);
      _repo.changes.add(_expired);
      await _remove(tester);
      await _expectExpiredLogin(tester);
    });

    testWidgets('401 khi gửi lại', (tester) async {
      await _open(tester, contact: _a);
      _repo.resends.add(_expired);
      await _tap(tester, _row(L10n.contactEmail));
      await _tap(tester, _button(L10n.authResendVerification));
      await _expectExpiredLogin(tester);
    });

    testWidgets('401 khi lấy lại phiên ở phía sau', (tester) async {
      await _open(tester);
      _repo.changes.add(_timeout);
      await _save(tester, _a);
      await _closeSheet(tester);
      _repo.onGet = () async => _expired;
      await _wait(tester, const Duration(seconds: 31));
      await _expectExpiredLogin(tester);
    });

    testWidgets('customToken bị từ chối', (tester) async {
      await _open(tester);
      _repo.opens.add(const Err(UnauthenticatedFailure(code: 'AUTH_IDENTITY_CUSTOM_TOKEN_REJECTED')));
      await _save(tester, _a);
      await _expectExpiredLogin(tester);
    });

    testWidgets('403 ACCOUNT_NOT_REGISTERED khi lưu: ở Đăng nhập, không có dải', (tester) async {
      await _open(tester);
      _repo.changes.add(_notRegistered);
      await _save(tester, _a);
      expect(find.byType(AuthScreen), findsOneWidget);
      expect(find.text(L10n.authWelcomeTitle), findsNothing);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.text(L10n.authSessionExpired), findsNothing);
    });
  });

  group('TC-T175-21 · đăng xuất khi đang cần phiên mới', () {
    testWidgets('đang chờ 30 giây: không gọi thêm', (tester) async {
      await _open(tester);
      _repo.changes.add(_timeout);
      await _save(tester, _a);
      await _closeSheet(tester);
      unawaited(_launchScope(tester).signOut!());
      await _beat(tester);
      await _login(tester, _otherPhone);
      _repo.log.clear();
      await _wait(tester, const Duration(minutes: 2));
      expect(_repo.log, isEmpty);
    });

    testWidgets('PUT ở phía sau đang chạy: kết quả về muộn bị bỏ, tài khoản sau không thấy cảnh báo', (tester) async {
      await _open(tester);
      final late = Completer<Result<ContactEmailChange>>();
      _repo.changes.addAll([_timeout, late.future]);
      await _save(tester, _a);
      _repo.account = _account(contact: _a);
      await _closeSheet(tester);
      await _wait(tester, const Duration(seconds: 31));
      expect(_repo.log.last, 'PUT $_a');
      unawaited(_launchScope(tester).signOut!());
      await _beat(tester);
      await _login(tester, _otherPhone);
      late.complete(Ok(ContactEmailChange(account: _account(contact: _a), verificationEmailSent: false)));
      await _beat(tester);
      expect(_repo.log, isNot(contains('OPEN')));
      await _openSettings(tester);
      expect(_row(L10n.contactEmailNone), findsOneWidget);
      expect(find.text('091•••5678'), findsOneWidget);
    });

    testWidgets('câu chưa gửi được thư không theo sang tài khoản sau, kể cả trùng email', (tester) async {
      await _open(tester);
      _repo.sent = false;
      await _save(tester, _a);
      expect(find.text(L10n.contactEmailNotSent), findsOneWidget);
      unawaited(_launchScope(tester).signOut!());
      await _beat(tester);
      await _login(tester, _otherPhone);
      _repo.account = _account(contact: _a, phone: _otherPhone);
      await _resume(tester);
      await _openSettings(tester);
      await _tap(tester, _row(L10n.contactEmail));
      expect(find.text(L10n.contactEmailVerifyGuide), findsOneWidget);
      expect(find.text(L10n.contactEmailNotSent), findsNothing);
    });

    testWidgets('đang mở phiên: chờ mở xong, tối đa 5 giây, rồi mới đăng xuất', (tester) async {
      await _open(tester);
      _repo.opens.add(Completer<Result<void>>().future);
      await _save(tester, _a);
      unawaited(_launchScope(tester).signOut!());
      await _wait(tester, const Duration(seconds: 4));
      expect(_repo.log, isNot(contains('SIGNOUT')));
      await _wait(tester, const Duration(seconds: 1));
      expect(_repo.log, contains('SIGNOUT'));
      expect(find.byType(AuthScreen), findsOneWidget);
      // Hết hạn chờ 10 giây của lần mở phiên đã bỏ.
      await _wait(tester, const Duration(seconds: 10));
      expect(_repo.log.where((e) => e == 'OPEN'), hasLength(1));
    });

    testWidgets('mở phiên xong trước 5 giây: đăng xuất ngay sau đó', (tester) async {
      await _open(tester);
      final opening = Completer<Result<void>>();
      _repo.opens.add(opening.future);
      await _save(tester, _a);
      unawaited(_launchScope(tester).signOut!());
      await _beat(tester);
      expect(_repo.log, isNot(contains('SIGNOUT')));
      opening.complete(const Ok(null));
      await _beat(tester);
      expect(_repo.log, contains('SIGNOUT'));
    });

    testWidgets('đăng xuất lỗi: ở lại, lấy lại phiên bằng token đang giữ', (tester) async {
      await _open(tester);
      _repo.opens.addAll([_offline, _offline]);
      await _save(tester, _a);
      await _wait(tester, const Duration(seconds: 2));
      _repo.onSignOut = () => const Err(ServerFailure());
      _repo.log.clear();
      final signedOut = _launchScope(tester).signOut!();
      await _beat(tester);
      expect(await signedOut, isFalse);
      expect(_repo.log.take(2), ['SIGNOUT', 'OPEN']);
      expect(find.byType(SettingsScreen), findsOneWidget);
    });
  });

  group('TC-T175-22 · xoá tài khoản khi đang cần phiên mới', () {
    /// Lưu quá giờ, đóng tấm rồi xoá. Trả kết quả của lần xoá.
    Future<Result<DateTime?>?> delete(WidgetTester tester, {Future<Result<AuthAccount>> Function()? get}) async {
      await _open(tester);
      _repo.changes.add(_timeout);
      await _save(tester, _a);
      _repo.account = _account(contact: _a);
      await _closeSheet(tester);
      if (get != null) _repo.onGet = get;
      Result<DateTime?>? result;
      unawaited(_launchScope(tester).guardSessionEnd!(() async {
        _repo.log.add('DELETE-ME');
        return const Ok(null);
      }).then((value) => result = value));
      await _wait(tester, const Duration(seconds: 31));
      return result;
    }

    testWidgets('lấy lại được phiên: xoá sau khi mở phiên', (tester) async {
      expect(await delete(tester), isA<Ok<DateTime?>>());
      expect(_repo.log, ['PUT $_a', 'GET', 'PUT $_a', 'OPEN', 'DELETE-ME']);
    });

    testWidgets('mất mạng: không gọi xoá, báo lỗi, vẫn đăng nhập', (tester) async {
      final result = await delete(tester, get: () async => _offline);
      expect((result! as Err).failure, isA<OfflineFailure>());
      expect(_repo.log, ['PUT $_a', 'GET']);
      expect(find.byType(SettingsScreen), findsOneWidget);

      // TC-T175-44: sau đó phiên bị từ chối thì về Đăng nhập, không kẹt vì tưởng đã gọi xoá.
      _repo.onGet = () async => _expired;
      await _resume(tester);
      await _expectExpiredLogin(tester);
    });

    testWidgets('401: về Đăng nhập, không coi là đã xoá', (tester) async {
      final result = await delete(tester, get: () async => _expired);
      expect((result! as Err).failure, isA<UnauthenticatedFailure>());
      expect(_repo.log, isNot(contains('DELETE-ME')));
      await _expectExpiredLogin(tester);
    });
  });

  group('TC-T175-23 · gửi lại khi đang cần phiên mới', () {
    Future<void> resend(WidgetTester tester) async {
      await _open(tester, contact: _old);
      _repo.changes.add(_timeout);
      await _save(tester, _a);
      _repo.account = _account(contact: _a);
      await _closeSheet(tester);
      await _tap(tester, _row(L10n.contactEmail));
      await _tap(tester, _button(L10n.authResendVerification));
      expect(find.text(L10n.authSending), findsOneWidget);
    }

    testWidgets('lấy lại được phiên rồi mới gửi', (tester) async {
      await resend(tester);
      await _wait(tester, const Duration(seconds: 31));
      expect(_repo.log.take(4), ['PUT $_a', 'GET', 'PUT $_a', 'OPEN']);
      expect(_repo.log.last, startsWith('RESEND'));
      expect(find.text(_l.authVerificationResentTo(_a)), findsOneWidget);
    });

    testWidgets('mất mạng: câu mất mạng trên nút, không gửi', (tester) async {
      await resend(tester);
      _repo.onGet = () async => _offline;
      await _wait(tester, const Duration(seconds: 31));
      expect(find.text(_l.stateOfflineMessage), findsOneWidget);
      expect(_enabled(tester, L10n.authResendVerification), isTrue);
      expect(_repo.count('RESEND'), 0);
    });
  });

  group('TC-T175-24 · xác minh trên trình duyệt', () {
    testWidgets('quay lại app: làm mới token rồi đọc, nhãn đổi', (tester) async {
      await _open(tester, contact: _a);
      expect(_row(L10n.contactEmailUnverified), findsOneWidget);
      _repo.account = _account(contact: _a, verified: true);
      await _resume(tester);
      expect(_repo.log, ['GET!']);
      expect(_row(L10n.settingsVerified), findsOneWidget);
    });

    for (final verified in [false, true]) {
      testWidgets('mở Cài đặt khi ${verified ? 'đã' : 'chưa'} xác minh', (tester) async {
        await _open(tester, contact: _a, verified: verified);
        await tester.binding.handlePopRoute();
        // Đóng xong hẳn mới bấm được nút bên dưới.
        await _beat(tester);
        await _beat(tester);
        expect(find.byType(SettingsScreen), findsNothing);
        await tester.tap(find.byIcon(Icons.settings_outlined));
        await _beat(tester);
        expect(find.byType(SettingsScreen), findsOneWidget);
        expect(_repo.log, verified ? isEmpty : ['GET!']);
      });
    }
  });

  testWidgets('TC-T175-25 · đang đọc tài khoản mà bấm Lưu: PUT chờ đọc xong, bản cũ không đè', (tester) async {
    await _open(tester);
    final reading = Completer<Result<AuthAccount>>();
    _repo.onGet = () => reading.future;
    await _resume(tester);
    await _save(tester, _a);
    expect(_repo.log, ['GET!']);
    reading.complete(Ok(_account()));
    await _beat(tester);
    expect(_repo.log, ['GET!', 'PUT $_a', 'OPEN']);
    expect(_row(_a), findsOneWidget);
  });

  testWidgets('TC-T175-26 · cần phiên mới đã 65 phút: đọc tài khoản có làm mới token như thường', (tester) async {
    await _open(tester);
    _repo.changes.add(_timeout);
    await _save(tester, _a);
    _repo.onGet = () async => _offline;
    await _closeSheet(tester);
    await _wait(tester, const Duration(minutes: 65));
    _repo.log.clear();
    await _resume(tester);
    expect(_repo.log, ['GET!']);
  });

  group('TC-T175-32 · đang cần phiên mới mà mở link chia sẻ', () {
    Future<void> openLink(WidgetTester tester) async {
      await _open(tester);
      _repo.changes.add(_timeout);
      await _save(tester, _a);
      _repo.account = _account(contact: _a);
      await _closeSheet(tester);
      _links.tap('tok-1');
      await _beat(tester);
      expect(find.byType(SharedTripLinkScreen), findsOneWidget);
      expect(find.text(_l.stateRetry), findsNothing);
    }

    for (final (name, get, text) in [
      ('lấy lại được phiên', null, _l.stateErrorMessage),
      ('mất mạng', () async => _offline as Result<AuthAccount>, _l.stateOfflineMessage),
    ]) {
      testWidgets('$name: hết chờ, có "Thử lại"', (tester) async {
        await openLink(tester);
        if (get != null) _repo.onGet = get;
        await _wait(tester, const Duration(seconds: 31));
        expect(find.text(text), findsOneWidget);
        expect(_repo.log.indexOf('GET!'), anyOf(-1, greaterThan(_repo.log.indexOf('OPEN'))));
        expect(_community.calls, 1);
        await _tap(tester, find.text(_l.stateRetry));
        expect(_community.calls, 2);
      });
    }

    testWidgets('401: về Đăng nhập', (tester) async {
      await openLink(tester);
      _repo.onGet = () async => _expired;
      await _wait(tester, const Duration(seconds: 31));
      await _expectExpiredLogin(tester);
      expect(_repo.log, isNot(contains('GET!')));
    });
  });

  for (final (name, answer) in [
    ('409', _inUse as Result<ContactEmailChange>),
    ('200', Ok(ContactEmailChange(account: _account(contact: _a), verificationEmailSent: true)) as Result<ContactEmailChange>),
  ]) {
    testWidgets('TC-T175-37 · màn mở link chờ PUT xong ($name) rồi mới đọc tài khoản', (tester) async {
      await _open(tester);
      final change = Completer<Result<ContactEmailChange>>();
      _repo.changes.add(change.future);
      await _save(tester, _a);
      _links.tap('tok-1');
      await _beat(tester);
      expect(_repo.log, ['PUT $_a']);
      change.complete(answer);
      await _beat(tester);
      expect(_repo.log.last, 'GET!');
      expect(find.text(_l.stateRetry), findsOneWidget);

      // Tấm bị màn mở link che lúc có kết quả: quay lại thì lưu xong mới đóng và báo.
      _repo.log.clear();
      await tester.binding.handlePopRoute();
      await _beat(tester);
      await _beat(tester);
      expect(_sheet, name == '200' ? findsNothing : findsOneWidget);
      expect(find.text('Đã gửi email xác minh tới $_a.'), name == '200' ? findsOneWidget : findsNothing);
    });
  }

  group('TC-T175-34 · phiên được lấy lại khi tấm còn mở', () {
    for (final done in [true, false]) {
      testWidgets('lưu: máy chủ ${done ? 'đã' : 'chưa'} lưu email', (tester) async {
        await _open(tester, contact: _old);
        _repo.changes.add(_timeout);
        await _save(tester, _a);
        _repo.account = _account(contact: done ? _a : _old);
        await _resume(tester);
        await _wait(tester, const Duration(seconds: 31));
        expect(_repo.log.take(4), ['PUT $_a', 'GET', 'PUT ${done ? _a : _old}', 'OPEN']);
        expect(_sheet, done ? findsNothing : findsOneWidget);
        expect(find.text(L10n.contactEmailSaved), done ? findsOneWidget : findsNothing);
        if (done) return;
        expect(_typed(tester), _a);
        expect(find.text(_l.stateErrorMessage), findsNothing);
        expect(_enabled(tester, L10n.contactEmailSave), isTrue);
      });

      testWidgets('gỡ: máy chủ ${done ? 'đã' : 'chưa'} gỡ', (tester) async {
        await _open(tester, contact: _a);
        _repo.changes.add(_timeout);
        await _remove(tester);
        expect(find.descendant(of: _dialog, matching: find.text(_l.stateErrorMessage)), findsOneWidget);
        _repo.account = _account(contact: done ? null : _a);
        await _resume(tester);
        await _wait(tester, const Duration(seconds: 31));
        expect(_dialog, done ? findsNothing : findsOneWidget);
        expect(find.text(L10n.contactEmailRemoved), done ? findsOneWidget : findsNothing);
        if (done) return expect(_sheet, findsNothing);
        expect(find.text(_l.stateErrorMessage), findsNothing);
        expect(_enabled(tester, L10n.contactEmailRemoveConfirm), isTrue);
      });
    }
  });

  for (final sent in [true, false]) {
    testWidgets('TC-T175-35 · mở phiên ở lần bấm lại, verificationEmailSent = $sent', (tester) async {
      await _open(tester);
      _repo
        ..sent = sent
        ..opens.addAll([_offline, _offline]);
      await _save(tester, _a);
      await _wait(tester, const Duration(seconds: 2));
      await _tap(tester, _button(L10n.contactEmailSave));
      expect(_repo.count('PUT'), 1);
      if (sent) {
        expect(find.text('Đã gửi email xác minh tới $_a.'), findsOneWidget);
        expect(_sheet, findsNothing);
      } else {
        expect(find.text(L10n.contactEmailNotSent), findsOneWidget);
        expect(_button(L10n.authResendVerification), findsOneWidget);
      }
    });
  }

  for (final verified in [false, true]) {
    testWidgets('TC-T175-36 · lấy lại phiên lúc quay lại app, email ${verified ? 'đã' : 'chưa'} xác minh', (tester) async {
      await _open(tester, contact: _a, verified: verified);
      _repo.changes.add(_timeout);
      await _remove(tester);
      await _tap(tester, _button(L10n.cancel));
      await _closeSheet(tester);
      await _resume(tester);
      // `PUT` lại không làm máy chủ ghi nhận đã xác minh: chỉ lần đọc bằng token mới.
      _repo.changes.add(Ok(ContactEmailChange(account: _account(contact: _a, verified: verified), verificationEmailSent: null)));
      _repo.onGet = () async => Ok(_account(contact: _a, verified: verified || _repo.log.last == 'GET!'));
      await _wait(tester, const Duration(seconds: 31));
      expect(_repo.log, ['DELETE', 'GET', 'PUT $_a', 'OPEN', if (!verified) 'GET!']);
      expect(_row(L10n.settingsVerified), findsOneWidget);
    });
  }

  testWidgets('TC-T175-36 · lượt lúc quay lại app lỗi: phía sau lấy lại được phiên thì vẫn đọc xác minh', (tester) async {
    await _open(tester, contact: _a);
    _repo.changes.add(_timeout);
    await _remove(tester);
    await _tap(tester, _button(L10n.cancel));
    await _closeSheet(tester);
    _repo.onGet = () async => _offline;
    await _resume(tester);
    await _wait(tester, const Duration(seconds: 31));
    expect(_repo.log, ['DELETE', 'GET']);
    _repo.onGet = () async => Ok(_account(contact: _a, verified: _repo.log.last == 'GET!'));
    await _wait(tester, const Duration(minutes: 1));
    expect(_repo.log, ['DELETE', 'GET', 'GET', 'PUT $_a', 'OPEN', 'GET!']);
    expect(_row(L10n.settingsVerified), findsOneWidget);
  });

  testWidgets('TC-T175-39 · tấm Đổi mở lại mà chưa bấm gì: lấy lại phiên xong vẫn để yên', (tester) async {
    await _open(tester, contact: _old);
    _repo.changes.add(_timeout);
    await _save(tester, _a);
    await _closeSheet(tester);
    await _openForm(tester);
    expect(_typed(tester), _old);
    await _wait(tester, const Duration(seconds: 31));
    expect(_repo.log.last, 'OPEN');
    expect(_field, findsOneWidget);
    expect(_typed(tester), _old);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('TC-T175-41 · gỡ quá giờ, bấm Huỷ: phía sau gỡ xong thì tấm xem tự đóng, không báo', (tester) async {
    await _open(tester, contact: _a);
    _repo.changes.add(_timeout);
    await _remove(tester);
    await _tap(tester, _button(L10n.cancel));
    expect(_dialog, findsNothing);
    expect(_sheet, findsOneWidget);
    _repo.account = _account();
    await _wait(tester, const Duration(seconds: 31));
    expect(_repo.log, ['DELETE', 'GET', 'DELETE', 'OPEN']);
    expect(_sheet, findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(_row(L10n.contactEmailNone), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('TC-T175-42 · lần mở phiên cũ xong sau khi phiên mới đã mở: mở lại bằng token mới nhất', (tester) async {
    await _open(tester);
    final first = Completer<Result<void>>();
    final second = Completer<Result<void>>();
    _repo.opens.addAll([first.future, second.future]);
    await _save(tester, _a);
    await _wait(tester, const Duration(seconds: 10));
    await _wait(tester, const Duration(seconds: 2));
    await _wait(tester, const Duration(seconds: 10));
    expect(find.text(_l.stateOfflineMessage), findsOneWidget);
    await tester.enterText(_field, _b);
    await tester.pump();
    await _tap(tester, _button(L10n.contactEmailSave));
    expect(_repo.log, ['PUT $_a', 'OPEN', 'OPEN', 'PUT $_b', 'OPEN']);
    expect(_sheet, findsNothing);

    first.complete(const Ok(null));
    await _beat(tester);
    expect(_repo.log.last, 'OPEN');
    expect(_repo.count('OPEN'), 4);
    expect(_repo.count('PUT'), 2);
    expect(_row(_b), findsOneWidget);
  });

  testWidgets('TC-T175-42 · lần mở cũ về muộn đúng lúc đang lưu lần nữa, lần này bị từ chối: lấy lại phiên', (tester) async {
    await _open(tester);
    final first = Completer<Result<void>>();
    _repo.opens.addAll([first.future, _offline]);
    await _save(tester, _a);
    await _wait(tester, const Duration(seconds: 10));
    await _wait(tester, const Duration(seconds: 2));
    await tester.enterText(_field, _b);
    await tester.pump();
    await _tap(tester, _button(L10n.contactEmailSave));
    expect(_sheet, findsNothing);
    final third = Completer<Result<ContactEmailChange>>();
    _repo.changes.add(third.future);
    await _save(tester, 'c@example.com');
    _repo.log.clear();
    first.complete(const Ok(null));
    await _beat(tester);
    expect(_repo.log, isEmpty);
    third.complete(_inUse);
    await _beat(tester);
    expect(_repo.log, ['GET', 'PUT $_b', 'OPEN']);
    expect(find.text(_inUseText), findsOneWidget);
  });

  group('TC-T175-43 · bấm Lưu khi phía sau đang mở phiên', () {
    Future<void> saveDuringOpen(WidgetTester tester, String email) async {
      await _open(tester, contact: _old);
      _repo.changes.add(_timeout);
      await _save(tester, _a);
      _repo.account = _account(contact: _a);
      await _closeSheet(tester);
      final opening = Completer<Result<void>>();
      _repo.opens.add(opening.future);
      await _wait(tester, const Duration(seconds: 31));
      expect(_repo.log, ['PUT $_a', 'GET', 'PUT $_a', 'OPEN']);
      await _save(tester, email);
      expect(find.text(L10n.contactEmailSaving), findsOneWidget);
      opening.complete(const Ok(null));
      await _beat(tester);
      expect(_sheet, findsNothing);
    }

    testWidgets('ô trùng email đang có: không gọi thêm', (tester) async {
      await saveDuringOpen(tester, _a);
      expect(_repo.count('PUT'), 2);
      expect(find.text(L10n.contactEmailSaved), findsOneWidget);
    });

    testWidgets('ô khác: gọi một lần với email trong ô', (tester) async {
      await saveDuringOpen(tester, _b);
      expect(_repo.log.sublist(4), ['PUT $_b', 'OPEN']);
      expect(_row(_b), findsOneWidget);
    });
  });

  testWidgets('TC-T175-45 · gửi lại mà email đã bị gỡ ở lần quá giờ: tấm chỉ đóng một lần', (tester) async {
    await _open(tester, contact: _a);
    _repo.changes.add(_timeout);
    await _remove(tester);
    await _tap(tester, _button(L10n.cancel));
    _repo.account = _account();
    _repo.resends.add(_notSet);
    await _tap(tester, _button(L10n.authResendVerification));
    await _wait(tester, const Duration(seconds: 31));
    expect(_repo.log.take(4), ['DELETE', 'GET', 'DELETE', 'OPEN']);
    expect(_repo.count('RESEND'), 1);
    expect(_sheet, findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(_row(L10n.contactEmailNone), findsOneWidget);
    expect(find.text(_notSetText), findsOneWidget);
  });
}
