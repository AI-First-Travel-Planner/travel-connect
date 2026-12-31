// TASK-235 · TC-T235-11: link dán trong app mở cùng luồng.
// TASK-195 · TC-T195-11 đến 14, 19, 21 đến 23: khung app mở chuyến từ link chia sẻ và giữ link qua lần hết phiên.
// Repository giả, không gọi mạng.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/di/data_overrides.dart' show avatarOverride;
import 'package:travel_connect/core/l10n/gen/app_localizations_vi.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/links/incoming_link_source.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/community/state/trip_link_controller.dart';
import 'package:travel_connect/core/shared/notifications/state/notification_inbox_controller.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/onboarding/presentation/intro_screen.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/shared_trip/presentation/shared_trip_link_screen.dart';
import 'package:travel_connect/features/shared_trip/presentation/shared_trip_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

import '../support/auth_mocks.dart';
import '../support/fake_community_navigator.dart';
import '../support/fake_notification_repository.dart';
import '../support/fake_push_client.dart';
import '../support/profile_scope.dart' show legacyTripOverride;

const _email = 'hoaian@example.com';
const _expired = UnauthenticatedFailure(code: 'AUTH_SESSION_REVOKED');
const _notRegistered = ApiFailure(code: 'ACCOUNT_NOT_REGISTERED');
final _l = AppLocalizationsVi();

final _linkScreens = find.byType(SharedTripLinkScreen, skipOffstage: false);
final _tripScreens = find.byType(SharedTripScreen, skipOffstage: false);

class _Links implements IncomingLinkSource {
  final _tokens = StreamController<String>(sync: true);

  void tap(String token) => _tokens.add(token);

  @override
  Stream<String> get tripTokens => _tokens.stream;
}

/// `by-link` của máy chủ giả: ghi token từng lượt gọi, `tok-n` ra chuyến `c000n`.
class _Server {
  final calls = <String>[];
  Future<Result<String>> Function(String token) answer = _found;

  static Future<Result<String>> _found(String token) async => Ok(token.replaceFirst('tok-', 'c000'));

  void works() => answer = _found;
  void fails(Failure failure) => answer = (_) async => Err(failure);

  /// Lượt gọi treo tới khi `complete`.
  Completer<Result<String>> hangs() {
    final gate = Completer<Result<String>>();
    answer = (_) => gate.future;
    return gate;
  }
}

class _Gate extends MockCommunityRepository {
  _Gate(this.server) : super(latency: Duration.zero);

  final _Server server;

  @override
  Future<Result<String>> resolveLink(String linkToken) {
    server.calls.add(linkToken);
    return server.answer(linkToken);
  }

  @override
  Future<Result<SharedTripDetail>> fetchSharedTrip(String sharedTripId) =>
      super.fetchSharedTrip(sharedTripId.replaceFirst('c000', 't'));
}

late MockAuthRepository _repo;
late _Links _links;
late _Server _server;

Future<void> _beat(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _open(WidgetTester tester, {bool signedIn = true, bool onboarded = true, String? link}) async {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final community = MockCommunityRepository(latency: Duration.zero);
  if (link != null) _links.tap(link);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      legacyTripOverride,
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      avatarOverride,
      notificationRepositoryProvider.overrideWithValue(FakeNotificationRepository()),
      ...pushOverrides(client: FakePushClient(), store: MemorySecureStore(), repository: FakePushDeviceRepository()),
      feedRepositoryProvider.overrideWithValue(community),
      peopleRepositoryProvider.overrideWithValue(community),
      commentRepositoryProvider.overrideWithValue(community),
      safetyRepositoryProvider.overrideWithValue(community),
      communityNavigatorProvider.overrideWithValue(FakeCommunityNavigator()),
      // Dựng lại theo phiên như bản thật (`data_overrides.dart`).
      sharedTripRepositoryProvider.overrideWith((ref) {
        ref.watch(communitySessionProvider);
        return _Gate(_server);
      }),
      incomingLinkSourceProvider.overrideWithValue(_links),
    ],
    retry: (_, _) => null,
    child: TravelConnectApp(
      authRepository: _repo,
      launch: LaunchStore(onboarded: onboarded, signedIn: signedIn, email: signedIn ? _email : null),
    ),
  ));
  await _beat(tester);
}

Future<void> _tapLink(WidgetTester tester, String token) async {
  _links.tap(token);
  await _beat(tester);
}

Future<void> _login(WidgetTester tester) async {
  if (find.text(L10n.authWelcomeTitle).evaluate().isNotEmpty) {
    await tester.ensureVisible(find.text(L10n.authLogin));
    await tester.tap(find.text(L10n.authLogin));
    await _beat(tester);
  }
  await tester.enterText(find.byType(TextField).at(0), _email);
  await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
  await tester.pump();
  await tester.ensureVisible(find.text(L10n.authLogin).last);
  await tester.tap(find.text(L10n.authLogin).last);
  await _beat(tester);
}

/// Lượt đọc lúc mở app và ngay sau đăng nhập.
void _onRead(Future<Result<AuthAccount>> Function() answer) =>
    when(() => _repo.fetchAccount()).thenAnswer((_) => answer());

/// Lượt đọc có làm mới token: quay lại app, hoặc do màn mở link nhờ.
void _onRefresh(Future<Result<AuthAccount>> Function() answer) =>
    when(() => _repo.fetchAccount(forceRefresh: true)).thenAnswer((_) => answer());

Future<void> _resume(WidgetTester tester) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await _beat(tester);
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await _beat(tester);
}

Future<bool> _signOut(WidgetTester tester) =>
    LaunchScope.maybeOf(tester.element(find.byType(Navigator).first))!.signOut!();

/// Mã các chuyến đang mở ở RD-10.
List<String> _openTrips(WidgetTester tester) =>
    tester.widgetList<SharedTripScreen>(_tripScreens).map((screen) => screen.sharedTripId).toList();

void _expectLogin() {
  expect(find.byType(HomeScreen, skipOffstage: false), findsNothing);
  expect(find.text(L10n.authLogin), findsWidgets);
  expect(_linkScreens, findsNothing);
}

void main() {
  setUp(() {
    _links = _Links();
    _server = _Server();
    _repo = MockAuthRepository();
    when(() => _repo.fetchLegal()).thenAnswer((_) async => const Ok(testLegal));
    when(() => _repo.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
        .thenAnswer((_) async => Ok(SignedInAccount(testAccount())));
    _onRead(() async => Ok(testAccount()));
    _onRefresh(() async => Ok(testAccount()));
  });

  testWidgets('TC-T195-11: mở một màn; bấm lại link đang mở không chồng thêm; link khác thì đẩy thêm', (tester) async {
    await _open(tester);
    await _tapLink(tester, 'tok-1');
    expect(_linkScreens, findsOneWidget);
    expect(_openTrips(tester), ['c0001']);

    await _tapLink(tester, 'tok-1');
    expect(_linkScreens, findsOneWidget);
    expect(_server.calls, ['tok-1']);

    await _tapLink(tester, 'tok-2');
    expect(_linkScreens, findsNWidgets(2));
    expect(_openTrips(tester), unorderedEquals(['c0001', 'c0002']));
    expect(_server.calls, ['tok-1', 'tok-2']);

    // Về màn của `tok-1` rồi bấm lại nó: vẫn là màn trên cùng nên không mở thêm.
    await _back(tester);
    await _tapLink(tester, 'tok-1');
    expect(_linkScreens, findsOneWidget);

    await _back(tester);
    expect(_linkScreens, findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('TC-T235-11: token đưa qua `open` mở một màn của link; gọi lại khi màn đang ở trên cùng không chồng thêm',
      (tester) async {
    await _open(tester);
    final app = tester.element(find.byType(TravelConnectApp));
    final links = ProviderScope.containerOf(app).read(tripLinkControllerProvider);
    links.open('tok-1');
    await _beat(tester);
    expect(_linkScreens, findsOneWidget);
    expect(_openTrips(tester), ['c0001']);

    links.open('tok-1');
    await _beat(tester);
    expect(_linkScreens, findsOneWidget);
    expect(_server.calls, ['tok-1']);
  });

  testWidgets('AC-T195-1: app đang tắt, đã đăng nhập: vào Trang chủ rồi mở chuyến', (tester) async {
    await _open(tester, link: 'tok-1');
    expect(_tripScreens, findsOneWidget);
    expect(_server.calls, ['tok-1']);

    await _back(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('TC-T195-12: chưa đăng nhập thì qua hướng dẫn, đăng nhập trước, xong mới mở chuyến', (tester) async {
    await _open(tester, signedIn: false, onboarded: false, link: 'tok-1');
    expect(find.byType(IntroScreen), findsOneWidget);
    tester.widget<IntroScreen>(find.byType(IntroScreen)).onSkip!();
    await _beat(tester);
    _expectLogin();
    expect(_server.calls, isEmpty);

    await _login(tester);
    expect(_tripScreens, findsOneWidget);
    expect(_server.calls, ['tok-1']);
  });

  for (final failure in <Failure>[_expired, _notRegistered]) {
    testWidgets('TC-T195-13: by-link và lượt đọc lại đều báo ${failure.runtimeType}: đăng nhập lại thì mở chuyến',
        (tester) async {
      await _open(tester);
      _server.fails(failure);
      _onRefresh(() async => Err(failure));
      await _tapLink(tester, 'tok-1');
      _expectLogin();
      expect(_server.calls, ['tok-1']);

      _server.works();
      await _login(tester);
      expect(_tripScreens, findsOneWidget);
      expect(_server.calls, ['tok-1', 'tok-1']);
    });
  }

  testWidgets('TC-T195-14: đang tải thì tự đăng xuất: đăng nhập lại không mở chuyến đó', (tester) async {
    await _open(tester);
    _server.hangs();
    await _tapLink(tester, 'tok-1');
    unawaited(_signOut(tester));
    await _beat(tester);
    _expectLogin();

    _server.works();
    await _login(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(_linkScreens, findsNothing);
    expect(_server.calls, ['tok-1']);
  });

  for (final (name, read, message) in [
    ('đọc được', Ok<AuthAccount>(testAccount()) as Result<AuthAccount>, _l.stateErrorMessage),
    ('mất mạng', const Err<AuthAccount>(OfflineFailure()), _l.stateOfflineMessage),
  ]) {
    testWidgets('TC-T195-19: by-link báo hết phiên mà đọc lại tài khoản $name: ở lại màn, chờ bấm "Thử lại"',
        (tester) async {
      await _open(tester);
      _server.fails(_expired);
      _onRefresh(() async => read);
      await _tapLink(tester, 'tok-1');
      expect(find.text(message), findsOneWidget);
      verify(() => _repo.fetchAccount(forceRefresh: true)).called(1);

      _server.works();
      await _beat(tester);
      expect(_server.calls, ['tok-1']);

      await tester.tap(find.text(_l.stateRetry));
      await _beat(tester);
      expect(_tripScreens, findsOneWidget);
      expect(_server.calls, ['tok-1', 'tok-1']);

      await _back(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(_linkScreens, findsNothing);
    });
  }

  testWidgets('TC-T195-21: by-link còn treo, lượt đọc lúc mở app báo hết phiên: đăng nhập lại mở đúng một lần',
      (tester) async {
    final launchRead = Completer<Result<AuthAccount>>();
    _onRead(() => launchRead.future);
    final late = _server.hangs();
    await _open(tester, link: 'tok-1');
    expect(_linkScreens, findsOneWidget);

    launchRead.complete(const Err(_expired));
    await _beat(tester);
    _expectLogin();
    expect(find.text(L10n.authSessionExpired), findsOneWidget);
    expect(_server.calls, ['tok-1']);

    // Kết quả của lượt cũ về lúc đang ở màn đăng nhập.
    late.complete(const Ok('c0002'));
    await _beat(tester);
    _expectLogin();

    _server.works();
    _onRead(() async => Ok(testAccount()));
    await _login(tester);
    expect(_linkScreens, findsOneWidget);
    expect(_tripScreens, findsOneWidget);
    expect(_server.calls, ['tok-1', 'tok-1']);

    await _back(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(_linkScreens, findsNothing);
  });

  // Ở màn đăng nhập mà còn đọc lại tài khoản thì lượt đọc đó đóng phiên lần nữa, có thể trúng phiên vừa đăng nhập.
  testWidgets('§6 mục 5: phiên đã đóng, by-link mới về với lỗi hết phiên thì bị bỏ, không đọc lại tài khoản',
      (tester) async {
    await _open(tester);
    final late = _server.hangs();
    await _tapLink(tester, 'tok-1');
    _onRefresh(() async => const Err(_expired));
    await _resume(tester);
    _expectLogin();
    clearInteractions(_repo);

    late.complete(const Err(_expired));
    await _beat(tester);
    verifyNever(() => _repo.fetchAccount(forceRefresh: any(named: 'forceRefresh')));
    verifyNever(() => _repo.closeLocalSession());
  });

  testWidgets('§6 mục 5: bấm quay lại rồi by-link mới báo hết phiên thì không đọc lại tài khoản', (tester) async {
    await _open(tester);
    final late = _server.hangs();
    await _tapLink(tester, 'tok-1');
    await _back(tester);
    clearInteractions(_repo);

    late.complete(const Err(_expired));
    await _beat(tester);
    verifyNever(() => _repo.fetchAccount(forceRefresh: any(named: 'forceRefresh')));
  });

  testWidgets('TC-T195-21: màn mở link đang ở Lỗi, quay lại app thì hết phiên: đăng nhập lại mở đúng một lần',
      (tester) async {
    await _open(tester);
    _server.fails(const ServerFailure());
    await _tapLink(tester, 'tok-1');
    expect(find.text(_l.stateErrorMessage), findsOneWidget);

    _onRefresh(() async => const Err(_expired));
    await _resume(tester);
    _expectLogin();
    expect(_server.calls, ['tok-1']);

    _server.works();
    await _login(tester);
    expect(_tripScreens, findsOneWidget);
    expect(_server.calls, ['tok-1', 'tok-1']);
  });

  testWidgets('§6 mục 4: đã ra chuyến rồi mới hết phiên thì đăng nhập lại không mở lại', (tester) async {
    await _open(tester);
    await _tapLink(tester, 'tok-1');
    expect(_tripScreens, findsOneWidget);

    _onRefresh(() async => const Err(_expired));
    await _resume(tester);
    _expectLogin();
    await _login(tester);
    expect(_linkScreens, findsNothing);
    expect(_server.calls, ['tok-1']);
  });

  testWidgets('§6 mục 4: link cũ ở Lỗi, link mới đã ra chuyến rồi hết phiên: đăng nhập lại không mở link cũ',
      (tester) async {
    await _open(tester);
    _server.fails(const ServerFailure());
    await _tapLink(tester, 'tok-1');
    _server.works();
    await _tapLink(tester, 'tok-2');
    expect(_openTrips(tester), ['c0002']);

    _onRefresh(() async => const Err(_expired));
    await _resume(tester);
    _expectLogin();
    await _login(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(_linkScreens, findsNothing);
    expect(_server.calls, ['tok-1', 'tok-2']);
  });

  testWidgets('§6 mục 4: đã quay lại từ link mới, link cũ còn ở Lỗi rồi hết phiên: đăng nhập lại mở link cũ',
      (tester) async {
    await _open(tester);
    _server.fails(const ServerFailure());
    await _tapLink(tester, 'tok-1');
    _server.works();
    await _tapLink(tester, 'tok-2');
    await _back(tester);
    expect(find.text(_l.stateErrorMessage), findsOneWidget);

    _onRefresh(() async => const Err(_expired));
    await _resume(tester);
    _expectLogin();
    await _login(tester);
    expect(_openTrips(tester), ['c0001']);
    expect(_server.calls, ['tok-1', 'tok-2', 'tok-1']);
  });

  testWidgets('TC-T195-22: máy chủ trả tài khoản có mã khác thì bỏ link', (tester) async {
    await _open(tester);
    _server.hangs();
    await _tapLink(tester, 'tok-1');
    _onRefresh(() async => Ok(AuthAccount(
          id: 'acc-khac',
          displayName: 'Người khác',
          email: _email,
          signInMethods: const [SignInMethod.emailPassword],
          emailVerification: EmailVerificationStatus.verified,
          consent: AuthConsent(termsVersion: '2026-12', acceptedAt: DateTime.utc(2026, 12, 20)),
          createdAt: DateTime.utc(2026, 12, 20),
        )));
    await _resume(tester);
    _expectLogin();

    _server.works();
    await _login(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(_linkScreens, findsNothing);
    expect(_server.calls, ['tok-1']);
  });

  testWidgets('TC-T195-22: đang tải thì bấm quay lại, sau đó hết phiên: đăng nhập lại không mở', (tester) async {
    await _open(tester);
    _server.hangs();
    await _tapLink(tester, 'tok-1');
    await _back(tester);
    expect(_linkScreens, findsNothing);

    _onRefresh(() async => const Err(_expired));
    await _resume(tester);
    _expectLogin();

    _server.works();
    await _login(tester);
    expect(_linkScreens, findsNothing);
    expect(_server.calls, ['tok-1']);
  });

  testWidgets('TC-T195-23: lượt đọc ngay sau đăng nhập còn treo khi by-link báo hết phiên: chờ nó, rồi hiện Lỗi',
      (tester) async {
    final firstRead = Completer<Result<AuthAccount>>();
    _onRead(() => firstRead.future);
    _server.fails(_expired);
    await _open(tester, signedIn: false, link: 'tok-1');
    await _login(tester);
    expect(_linkScreens, findsOneWidget);
    expect(find.text(_l.stateErrorMessage), findsNothing);

    firstRead.complete(const Err(_expired));
    await _beat(tester);
    expect(find.text(_l.stateErrorMessage), findsOneWidget);
    expect(find.text(_l.stateRetry), findsOneWidget);
    expect(_server.calls, ['tok-1']);
    verifyNever(() => _repo.fetchAccount(forceRefresh: true));
  });

  testWidgets('TC-T195-23: xoá tài khoản vừa gặp lỗi, by-link và lượt đọc lại báo hết phiên: giữ phiên, hiện Lỗi',
      (tester) async {
    await _open(tester);
    _onRefresh(() async => const Err(_expired));
    final scope = LaunchScope.maybeOf(tester.element(find.byType(Navigator).first))!;
    await scope.guardSessionEnd!(() async => const Err(ServerFailure()));
    await _beat(tester);

    _server.fails(_expired);
    await _tapLink(tester, 'tok-1');
    expect(find.text(_l.stateErrorMessage), findsOneWidget);
    expect(_server.calls, ['tok-1']);
    verifyNever(() => _repo.closeLocalSession());

    _server.works();
    await tester.tap(find.text(_l.stateRetry));
    await _beat(tester);
    expect(_openTrips(tester), ['c0001']);
  });

  testWidgets('§6 mục 4: by-link báo hết phiên khi phiên đang đóng dở thì chờ đóng xong, giữ link', (tester) async {
    await _open(tester);
    final answer = _server.hangs();
    await _tapLink(tester, 'tok-1');
    final closing = Completer<Result<void>>();
    when(() => _repo.closeLocalSession()).thenAnswer((_) => closing.future);
    _onRefresh(() async => const Err(_expired));
    await _resume(tester);

    answer.complete(const Err(_expired));
    await _beat(tester);
    expect(find.text(_l.stateErrorMessage), findsNothing);

    closing.complete(const Ok(null));
    await _beat(tester);
    _expectLogin();
    _server.works();
    await _login(tester);
    expect(_tripScreens, findsOneWidget);
    expect(_server.calls, ['tok-1', 'tok-1']);
  });

  testWidgets('§6 mục 4: phiên đang đóng dở mà đăng xuất lỗi thì xét theo lượt đọc ngay sau đó', (tester) async {
    await _open(tester);
    final answer = _server.hangs();
    await _tapLink(tester, 'tok-1');
    final signingOut = Completer<Result<DateTime?>>();
    when(() => _repo.signOut()).thenAnswer((_) => signingOut.future);
    unawaited(_signOut(tester));
    await _beat(tester);

    answer.complete(const Err(_expired));
    await _beat(tester);
    expect(find.text(_l.stateErrorMessage), findsNothing);

    signingOut.complete(const Err(OfflineFailure()));
    await _beat(tester);
    expect(find.text(_l.stateErrorMessage), findsOneWidget);
    expect(_server.calls, ['tok-1']);
  });
}
