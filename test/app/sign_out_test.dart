// TASK-015 · TC-01, 03, 04, 07 → 11: đăng xuất, hết phiên và xoá tài khoản dùng chung một đường kết thúc phiên.
// Repository giả bằng mocktail, không gọi mạng.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/profile_scope.dart' show legacyTripOverride;
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/launch_persistence.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/app/offline_state.dart';
import 'package:travel_connect/core/di/data_overrides.dart' show avatarOverride;
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/notifications/state/notification_inbox_controller.dart';
import 'package:travel_connect/core/shared/push_device/domain/push_device.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/auth/data/auth_api.dart';
import 'package:travel_connect/features/auth/data/dto/auth_dto.dart';
import 'package:travel_connect/features/auth/data/remote_auth_repository.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/domain/identity_client.dart';
import 'package:travel_connect/features/auth/presentation/auth_screen.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';
import 'package:travel_connect/features/itinerary/state/add_to_itinerary_controller.dart';
import 'package:travel_connect/features/itinerary/state/saved_itinerary_controller.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/domain/planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/data/fake_travel_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/my_profile.dart';
import 'package:travel_connect/features/profile/presentation/account_delete_screen.dart';
import 'package:travel_connect/features/profile/presentation/settings_screen.dart';
import 'package:travel_connect/features/profile/state/account_deletion.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/profile/state/travel_profile_controller.dart';
import 'package:travel_connect/features/notifications/presentation/notifications_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

import '../support/auth_mocks.dart';
import '../support/fake_location_service.dart';
import '../support/fake_notification_repository.dart';
import '../support/fake_push_client.dart';

const _a = 'a@example.com';
const _b = 'b@example.com';
const _tripId = '01900000-0000-7000-8000-0000000b0001';
const _jobId = '01900000-0000-7000-8000-0000000c0001';
const _jobReady = 'Có 3 phương án, chọn một';
const _revoked = UnauthenticatedFailure(code: 'AUTH_SESSION_REVOKED');

late MockAuthRepository _repo;
late LaunchStore _launch;
late _Planner _planner;
late _Itineraries _itineraries;
late Future<Result<DateTime?>> Function() _delete;
late FakePushClient _push;
late FakePushDeviceRepository _devices;
late List<String> _log;
late FakeNotificationRepository _inbox;
late FakeProfileRepository _profiles;

AuthAccount _account(String? email, {String? id}) => AuthAccount(
      id: id ?? 'acc-$email',
      displayName: 'Hoài An',
      email: email,
      signInMethods: const [SignInMethod.emailPassword],
      emailVerification: EmailVerificationStatus.unverified,
      consent: AuthConsent(termsVersion: '2026-12', acceptedAt: DateTime.utc(2026, 12, 20)),
      createdAt: DateTime.utc(2026, 12, 20),
    );

PlanJob _job(PlanJobStatus status) =>
    PlanJob(id: _jobId, tripId: _tripId, kind: PlanJobKind.initial, status: status, optionCount: 3);

/// Máy chủ từ chối phiên, ngay ở lần xoá đầu tiên hoặc sau các lỗi [before].
class _RevokedAuthApi extends Mock implements AuthApi {
  _RevokedAuthApi([this.before = const []]);

  final List<Failure> before;
  int _calls = 0;

  @override
  Future<Result<AccountDeletedDto>> deleteMe() async {
    final call = _calls++;
    return Err(call < before.length ? before[call] : _revoked);
  }
}

class _MockIdentityClient extends Mock implements IdentityClient {}

class _Planner implements PlannerRepository {
  Future<Result<PlanJob>> Function() onStart = () async => Ok(_job(PlanJobStatus.running));
  Future<Result<PlanJob>> Function() onGet = () async => Ok(_job(PlanJobStatus.running));

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) => onStart();

  @override
  Future<Result<PlanJob>> get(String jobId) => onGet();
}

class _Itineraries implements ItineraryRepository, ItinerarySaveRepository {
  // Tạo khi dùng lần đầu để nằm trong đồng hồ giả của widget test.
  late final put = Completer<Result<Itinerary>>();

  @override
  Future<Result<Itinerary>> load(String tripId) async => const Err(OfflineFailure());

  @override
  Future<Result<Itinerary>> saveActivities(String tripId, ItinerarySaveDraft draft) => put.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

TripDraft _draft() => TripDraft(
      destinations: const [Destination(id: 'd1', name: 'Đà Nẵng', province: '')],
      start: DateTime(2026, 12, 28),
      end: DateTime(2026, 12, 30),
    );

PlanningJob _planning(AppState state) {
  final draft = _draft();
  return PlanningJob(draft: draft, trip: state.previewTrip(draft), serverTripId: _tripId);
}

UnclearSave _unclear() => UnclearSave(
      baseVersion: 1,
      baseActivityIds: const {},
      placeId: 'p-1',
      placeName: 'Bãi biển Mỹ Khê',
      date: DateTime(2026, 12, 28),
      startTime: 540,
      endTime: 600,
    );

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(TravelConnectApp)), listen: false);

AppState _state(WidgetTester tester) => AppScope.read(tester.element(find.byType(Navigator).first));

/// Một nhịp đủ cho hộp thoại và màn trượt xong; không dùng `pumpAndSettle` khi vòng chờ đang quay.
Future<void> _beat(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _open(WidgetTester tester, {LaunchPersistence? persistence, Size? size}) async {
  tester.view.physicalSize = size == null ? const Size(1200, 3000) : size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      legacyTripOverride,
      profileRepositoryProvider.overrideWithValue(_profiles),
      avatarOverride,
      locationServiceProvider.overrideWith(FakeLocationService.new),
      travelProfileRepositoryProvider.overrideWithValue(FakeTravelProfileRepository()),
      plannerRepositoryProvider.overrideWithValue(_planner),
      itineraryRepositoryProvider.overrideWithValue(_itineraries),
      itinerarySaveRepositoryProvider.overrideWithValue(_itineraries),
      accountDeletionProvider.overrideWithValue(() => _delete()),
      notificationRepositoryProvider.overrideWithValue(_inbox),
      ...pushOverrides(client: _push, store: MemorySecureStore(), repository: _devices),
    ],
    retry: (_, _) => null,
    child: TravelConnectApp(
      authRepository: _repo,
      launch: persistence == null ? _launch : null,
      persistence: persistence,
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.text(L10n.navMe));
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.settings_outlined));
  await tester.pumpAndSettle();
}

// Chờ theo nhịp: vòng chờ của nút Gửi lại email có thể còn chạy ngay trên mép màn, `pumpAndSettle` không dừng được.
Future<void> _askSignOut(WidgetTester tester) async {
  final row = find.text(L10n.settingsSignOut);
  await tester.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).last);
  await _beat(tester);
  await tester.tap(row);
  await _beat(tester);
}

Finder get _confirm => find.widgetWithText(AppButton, L10n.settingsSignOut).last;

Future<void> _signOut(WidgetTester tester) async {
  await _askSignOut(tester);
  await tester.tap(_confirm);
  await _beat(tester);
}

/// Xoá tài khoản nằm ở Quyền riêng tư, không còn ở Cài đặt.
Future<void> _openDelete(WidgetTester tester) async {
  await tester.tap(find.text(L10n.settingsPrivacy));
  await tester.pumpAndSettle();
  final row = find.text(L10n.settingsDeleteAccount);
  await tester.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).last);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Future<void> _confirmDelete(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(AppButton, L10n.settingsDeleteAccount));
  await tester.pumpAndSettle();
  await tester.tap(find.text(L10n.deleteConfirm));
  await _beat(tester);
}

Future<void> _login(WidgetTester tester, String email, {AuthAccount? account}) async {
  when(() => _repo.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
      .thenAnswer((_) async => Ok(SignedInAccount(account ?? _account(email))));
  when(() => _repo.fetchAccount()).thenAnswer((_) async => Ok(account ?? _account(email)));
  if (find.text(L10n.authWelcomeTitle).evaluate().isNotEmpty) {
    await tester.ensureVisible(find.text(L10n.authLogin));
    await tester.tap(find.text(L10n.authLogin));
    await tester.pumpAndSettle();
  }
  await tester.enterText(find.byType(TextField).at(0), email);
  await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
  await tester.pump();
  await tester.ensureVisible(find.text(L10n.authLogin).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(L10n.authLogin).last);
  await tester.pumpAndSettle();
  expect(find.byType(HomeScreen), findsOneWidget);
}

Future<void> _resume(WidgetTester tester) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pump();
}

void _stubRefresh(Future<Result<AuthAccount>> Function() answer) =>
    when(() => _repo.fetchAccount(forceRefresh: true)).thenAnswer((_) => answer());

void main() {
  setUp(() {
    _repo = MockAuthRepository();
    _launch = LaunchStore(onboarded: true, signedIn: true, email: _a);
    _planner = _Planner();
    _itineraries = _Itineraries();
    _delete = () => fail('không được gửi yêu cầu xoá tài khoản');
    _log = [];
    _push = FakePushClient(log: _log);
    _devices = FakePushDeviceRepository(log: _log);
    _inbox = FakeNotificationRepository();
    _profiles = FakeProfileRepository();
    when(() => _repo.fetchLegal()).thenAnswer((_) async => const Ok(testLegal));
    when(() => _repo.fetchAccount()).thenAnswer((_) async => Ok(_account(_a)));
    _stubRefresh(() async => Ok(_account(_a)));
  });

  group('TC-01 · nút Đăng xuất', () {
    testWidgets('Huỷ thì không gọi gì, vẫn ở Cài đặt', (tester) async {
      await _open(tester);
      await _openSettings(tester);
      await _askSignOut(tester);
      await tester.tap(find.widgetWithText(AppButton, L10n.settingsSignOutCancel));
      await tester.pumpAndSettle();

      verifyNever(() => _repo.signOut());
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(_launch.signedIn, isTrue);
    });

    testWidgets('bấm lặp chỉ gọi một lần; có hộp chờ, Back không đóng; xong về màn chào', (tester) async {
      final pending = Completer<Result<DateTime?>>();
      when(() => _repo.signOut()).thenAnswer((_) => pending.future);
      await _open(tester);
      await _openSettings(tester);
      await _askSignOut(tester);
      await tester.tap(_confirm);
      await tester.tap(_confirm, warnIfMissed: false);
      await _beat(tester);

      expect(find.text('Đang đăng xuất…'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await _beat(tester);
      await tester.tapAt(const Offset(5, 5));
      await _beat(tester);
      expect(find.text('Đang đăng xuất…'), findsOneWidget);
      expect(_launch.signedIn, isTrue);

      pending.complete(Ok(DateTime.utc(2026, 12, 25)));
      await tester.pumpAndSettle();

      verify(() => _repo.signOut()).called(1);
      verifyNever(() => _repo.closeLocalSession());
      expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
      expect(find.text(L10n.authSessionExpired), findsNothing);
      expect(_launch.signedIn, isFalse);
      expect(tester.state<NavigatorState>(find.byType(Navigator).first).canPop(), isFalse);
      expect(find.byType(SettingsScreen), findsNothing);
    });
  });

  group('TC-03 · dữ liệu của A không sang B', () {
    testWidgets('dọn dữ liệu tài khoản, giữ lựa chọn của máy', (tester) async {
      _launch
        ..language = 'en'
        ..currency = 'USD'
        ..darkMode = true
        ..autoTranslate = true
        ..sendBugReports = true
        ..notificationsOn = true
        ..locationOn = true
        ..referralCode = 'INV-minhanh'
        ..aiMemory = false
        ..shareOnGoogle = false
        ..aiNotes.add('Ăn chay')
        ..pushKinds.remove('g');
      _launch.offline.copyFrom(OfflineState(on: true, pending: [1]));
      await _open(tester);
      final before = _state(tester);
      before
        ..addTrip(_draft())
        ..finishPlanning(_planning(before));
      final container = _container(tester);
      container.read(unclearSavesProvider(_tripId).notifier).add(_unclear());
      container.read(itineraryNoticeProvider(_tripId).notifier).stillUnclear(_unclear());
      container.read(recentPlaceSearchesProvider(_tripId).notifier).remember('Mỹ Khê');

      await _openSettings(tester);
      await _signOut(tester);
      await tester.pumpAndSettle();

      expect(_launch.referralCode, isNull);
      expect(_launch.aiNotes, isEmpty);
      expect(_launch.aiMemory, isTrue);
      expect(_launch.shareOnGoogle, isTrue);
      expect(_launch.offline.on, isFalse);
      expect(_launch.offline.pending, isEmpty);
      expect(_launch.email, isNull);
      expect(_launch.onboarded, isTrue);
      expect(_launch.language, 'en');
      expect(_launch.currency, 'USD');
      expect(_launch.darkMode, isTrue);
      expect(_launch.autoTranslate, isTrue);
      expect(_launch.sendBugReports, isTrue);
      expect(_launch.notificationsOn, isTrue);
      expect(_launch.locationOn, isTrue);
      expect(_launch.pushKinds, isNot(contains('g')));

      await _login(tester, _b);
      final after = _state(tester);
      expect(after, isNot(same(before)));
      expect(after.trips, isEmpty);
      expect(after.results, isNull);
      expect(find.text(_jobReady), findsNothing);
      expect(container.read(unclearSavesProvider(_tripId)), isEmpty);
      expect(container.read(itineraryNoticeProvider(_tripId)).unclear, isNull);
      expect(container.read(recentPlaceSearchesProvider(_tripId)), isEmpty);
    });

    testWidgets('TC-T171-5: ảnh đại diện của A không hiện ở phiên B, kể cả khi hồ sơ B còn đang tải', (tester) async {
      final photoOfA = find.byWidgetPredicate(
        (w) => w is Image && w.image is NetworkImage && (w.image as NetworkImage).url == 'https://i.test/A?t',
      );
      _profiles.profile = FakeProfileRepository.demo.withAvatar(FakeProfileRepository.avatarFor('A'));
      await _open(tester);
      expect(photoOfA, findsOneWidget);

      await _openSettings(tester);
      await _signOut(tester);
      await tester.pumpAndSettle();
      final gate = Completer<void>();
      _profiles
        ..profile = const MyProfile(accountId: 'acc-b', displayName: 'Bình')
        ..fetchGate = gate;
      await _login(tester, _b);
      expect(photoOfA, findsNothing);
      gate.complete();
      await tester.pumpAndSettle();
      expect(photoOfA, findsNothing);
    });

    testWidgets('đọc tài khoản và gửi lại email của A về muộn: không ghi vào phiên B', (tester) async {
      final read = Completer<Result<AuthAccount>>();
      final resend = Completer<Result<DateTime>>();
      _stubRefresh(() => read.future);
      when(() => _repo.resendVerificationEmail(idempotencyKey: any(named: 'idempotencyKey')))
          .thenAnswer((_) => resend.future);
      await _open(tester);
      await _openSettings(tester);
      await tester.tap(find.widgetWithText(AppButton, L10n.settingsResendEmail));
      await tester.pump();
      await _resume(tester);
      verify(() => _repo.resendVerificationEmail(idempotencyKey: any(named: 'idempotencyKey'))).called(1);
      verify(() => _repo.fetchAccount(forceRefresh: true)).called(1);
      await _signOut(tester);
      await tester.pumpAndSettle();
      await _login(tester, _b);

      read.complete(Ok(_account(_a)));
      resend.complete(Ok(DateTime.utc(2026, 12, 25)));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);

      expect(_launch.email, _b);
      expect(_launch.signedIn, isTrue);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('lượt lên lịch của A xong muộn: không hiện ở B, không báo', (tester) async {
      final start = Completer<Result<PlanJob>>();
      _planner.onStart = () => start.future;
      await _open(tester);
      final before = _state(tester);
      final toasts = <String>[];
      final container = _container(tester);
      final jobs = container.read(planJobControllerProvider.notifier)..bind(app: before, notify: toasts.add);
      unawaited(jobs.start(tripId: _tripId, appJob: _planning(before)));
      jobs.detach();
      await _openSettings(tester);
      await _signOut(tester);
      await tester.pumpAndSettle();
      await _login(tester, _b);

      start.complete(Ok(_job(PlanJobStatus.succeeded)));
      await tester.pumpAndSettle();

      expect(container.read(planJobControllerProvider), isA<PlanIdle>());
      expect(before.running, isNull);
      expect(before.results, isNull);
      expect(_state(tester).results, isNull);
      expect(toasts, isEmpty);
    });

    testWidgets('lần lưu lịch trình của A về muộn: không ném lỗi, không để lại gì', (tester) async {
      await _open(tester);
      final container = _container(tester);
      final record = _unclear();
      final open = container.listen(savedItineraryProvider(_tripId), (_, _) {}, onError: (_, _) {});
      await tester.pumpAndSettle();
      final saving = container
          .read(savedItineraryProvider(_tripId).notifier)
          .save(const ItinerarySaveDraft(version: 1, days: []), unclear: record);
      expect(container.read(unclearSavesProvider(_tripId)), hasLength(1));
      open.close();
      await _openSettings(tester);
      await _signOut(tester);
      await tester.pumpAndSettle();

      // Phiên mới có bản ghi trùng hệt: 4xx của phiên cũ không được xoá nó.
      container.read(unclearSavesProvider(_tripId).notifier).add(record);
      _itineraries.put.complete(const Err(ApiFailure(code: 'ITINERARY_VERSION_CONFLICT')));
      await expectLater(saving, completes);
      expect(container.read(unclearSavesProvider(_tripId)), [record]);
    });

    testWidgets('mở lại app sau khi đăng xuất: vẫn ở màn chào', (tester) async {
      final persistence = await LaunchPersistence.memory();
      await persistence.save(LaunchStore(onboarded: true, signedIn: true, email: _a, referralCode: 'INV-minhanh'));
      await _open(tester, persistence: persistence);
      await _openSettings(tester);
      await _signOut(tester);
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      await _open(tester, persistence: persistence);

      expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
      final saved = await persistence.load();
      expect(saved.signedIn, isFalse);
      expect(saved.referralCode, isNull);
    });
  });

  group('TC-04 · hết phiên', () {
    final reads = <String, (Result<AuthAccount>, bool)>{
      '401': (const Err(_revoked), true),
      '403 ACCOUNT_NOT_REGISTERED': (const Err(ApiFailure(code: 'ACCOUNT_NOT_REGISTERED')), false),
      'đổi mã tài khoản': (Ok(_account(_a, id: 'acc-khac')), true),
    };
    for (final MapEntry(key: name, value: (answer, expired)) in reads.entries) {
      for (final closed in const <Result<void>>[Ok(null), Err(ServerFailure())]) {
        testWidgets('$name, đóng phiên trên máy ${closed is Ok ? 'được' : 'lỗi'}: về đăng nhập', (tester) async {
          when(() => _repo.closeLocalSession()).thenAnswer((_) async => closed);
          _stubRefresh(() async => answer);
          await _open(tester);
          await _resume(tester);
          await tester.pumpAndSettle();

          verify(() => _repo.closeLocalSession()).called(1);
          verifyNever(() => _repo.signOut());
          expect(find.byType(AuthScreen), findsOneWidget);
          expect(find.text(L10n.authSessionExpired), expired ? findsOneWidget : findsNothing);
          expect(_launch.signedIn, isFalse);
        });
      }
    }

    testWidgets('mất mạng khi quay lại app: giữ phiên', (tester) async {
      _stubRefresh(() async => const Err(OfflineFailure()));
      await _open(tester);
      await _resume(tester);
      await tester.pumpAndSettle();

      verifyNever(() => _repo.closeLocalSession());
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('đóng Firebase xong mới mở màn đăng nhập', (tester) async {
      final closing = Completer<Result<void>>();
      when(() => _repo.closeLocalSession()).thenAnswer((_) => closing.future);
      _stubRefresh(() async => const Err(_revoked));
      await _open(tester);
      await _resume(tester);
      await _beat(tester);
      expect(find.byType(AuthScreen), findsNothing);

      closing.complete(const Ok(null));
      await tester.pumpAndSettle();
      expect(find.byType(AuthScreen), findsOneWidget);
    });
  });

  group('TC-07 · chỉ kết thúc phiên một lần, không báo nhầm hết hạn', () {
    testWidgets('quay lại app lúc đang đăng xuất: không đọc tài khoản', (tester) async {
      final pending = Completer<Result<DateTime?>>();
      when(() => _repo.signOut()).thenAnswer((_) => pending.future);
      _stubRefresh(() async => const Err(_revoked));
      await _open(tester);
      await _openSettings(tester);
      await _signOut(tester);
      await _resume(tester);
      await _beat(tester);

      verifyNever(() => _repo.fetchAccount(forceRefresh: true));
      pending.complete(const Ok(null));
      await tester.pumpAndSettle();
      expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
      expect(find.text(L10n.authSessionExpired), findsNothing);
      verifyNever(() => _repo.closeLocalSession());
    });

    testWidgets('lần đọc tài khoản gửi từ trước về 401 giữa lúc đăng xuất: bỏ qua', (tester) async {
      final pending = Completer<Result<DateTime?>>();
      final read = Completer<Result<AuthAccount>>();
      when(() => _repo.signOut()).thenAnswer((_) => pending.future);
      _stubRefresh(() => read.future);
      await _open(tester);
      await _openSettings(tester);
      await _resume(tester);
      await _signOut(tester);
      read.complete(const Err(_revoked));
      await _beat(tester);
      expect(find.text('Đang đăng xuất…'), findsOneWidget);

      pending.complete(const Ok(null));
      await tester.pumpAndSettle();
      expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
      expect(find.text(L10n.authSessionExpired), findsNothing);
      verifyNever(() => _repo.closeLocalSession());
    });

    testWidgets('gửi lại email từ trước về 401 giữa lúc đăng xuất: bỏ qua', (tester) async {
      final pending = Completer<Result<DateTime?>>();
      final resend = Completer<Result<DateTime>>();
      when(() => _repo.signOut()).thenAnswer((_) => pending.future);
      when(() => _repo.resendVerificationEmail(idempotencyKey: any(named: 'idempotencyKey')))
          .thenAnswer((_) => resend.future);
      await _open(tester);
      await _openSettings(tester);
      await tester.tap(find.widgetWithText(AppButton, L10n.settingsResendEmail));
      await tester.pump();
      await _signOut(tester);
      resend.complete(const Err(_revoked));
      await _beat(tester);
      expect(find.text('Đang đăng xuất…'), findsOneWidget);

      pending.complete(const Ok(null));
      await tester.pumpAndSettle();
      expect(find.text(L10n.authSessionExpired), findsNothing);
      verifyNever(() => _repo.closeLocalSession());
    });

    testWidgets('đang đóng phiên hết hạn mà bấm Đăng xuất: không gọi signOut, chỉ về đăng nhập một lần', (tester) async {
      final closing = Completer<Result<void>>();
      when(() => _repo.closeLocalSession()).thenAnswer((_) => closing.future);
      _stubRefresh(() async => const Err(_revoked));
      await _open(tester);
      await _openSettings(tester);
      await _resume(tester);
      await _beat(tester);
      await _signOut(tester);
      closing.complete(const Ok(null));
      await tester.pumpAndSettle();

      verifyNever(() => _repo.signOut());
      verify(() => _repo.closeLocalSession()).called(1);
      expect(find.text('Đang đăng xuất…'), findsNothing);
      expect(find.byType(AuthScreen), findsOneWidget);
    });
  });

  testWidgets('TC-08 · SDK lỗi: ở lại Cài đặt, giữ dữ liệu, đọc lại tài khoản; bấm lại thì xong', (tester) async {
    final answers = <Result<DateTime?>>[const Err(ServerFailure()), const Ok(null)];
    when(() => _repo.signOut()).thenAnswer((_) async => answers.removeAt(0));
    _launch.referralCode = 'INV-minhanh';
    await _open(tester);
    final state = _state(tester)..addTrip(_draft());
    await _openSettings(tester);
    await _signOut(tester);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Chưa đăng xuất được. Vui lòng thử lại.'), findsOneWidget);
    expect(find.text('Đang đăng xuất…'), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(_state(tester), same(state));
    expect(state.trips, hasLength(1));
    expect(_launch.signedIn, isTrue);
    expect(_launch.referralCode, 'INV-minhanh');
    verify(() => _repo.fetchAccount(forceRefresh: true)).called(1);

    await tester.pumpAndSettle(const Duration(seconds: 5));
    await _signOut(tester);
    await tester.pumpAndSettle();
    expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
  });

  group('TC-07, TC-09 · xoá tài khoản', () {
    testWidgets('quay lại app lúc đang xoá: vẫn báo đã xoá, không gọi signOut', (tester) async {
      final pending = Completer<Result<DateTime?>>();
      _delete = () => pending.future;
      _stubRefresh(() async => const Err(_revoked));
      await _open(tester);
      _state(tester).addTrip(_draft());
      await _openSettings(tester);
      await _openDelete(tester);
      await _confirmDelete(tester);
      await _resume(tester);
      await _beat(tester);
      verifyNever(() => _repo.fetchAccount(forceRefresh: true));

      pending.complete(Ok(DateTime.utc(2026, 12, 25)));
      await _beat(tester);
      await _beat(tester);
      expect(find.text(L10n.deleteDone), findsOneWidget);
      expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
      expect(find.text(L10n.authSessionExpired), findsNothing);
      expect(_state(tester).trips, isEmpty);
      verifyNever(() => _repo.signOut());
      verifyNever(() => _repo.closeLocalSession());
    });

    testWidgets('BUG-043 · phiên đã mất, lần xoá đầu nhận 401: không báo đã xoá, về đăng nhập với câu hết hạn',
        (tester) async {
      final identity = _MockIdentityClient();
      when(identity.signOut).thenAnswer((_) async {});
      _delete = RemoteAuthRepository(api: _RevokedAuthApi(), identity: identity).deleteAccount;
      _stubRefresh(() async => const Err(_revoked));
      await _open(tester);
      await _openSettings(tester);
      await _openDelete(tester);
      await _confirmDelete(tester);
      await tester.pumpAndSettle();

      expect(find.text(L10n.deleteDone), findsNothing);
      expect(find.text(L10n.authSessionExpired), findsOneWidget);
      verify(() => _repo.closeLocalSession()).called(1);
    });

    // Máy chủ xoá xong dữ liệu thì `GET /me` nhận 401 ngay, chỉ còn `DELETE` gọi lại được (account-api §2.9).
    for (final (name, failure) in const <(String, Failure)>[
      ('503', ServerFailure(code: 'COMMON_SERVICE_UNAVAILABLE', correlationId: 'ref-503')),
      ('mất phản hồi', NetworkFailure()),
      ('mất mạng', OfflineFailure()),
    ]) {
      testWidgets('BUG-044 · xoá gặp $name rồi đọc tài khoản nhận 401: giữ màn, Thử lại thì xoá nốt', (tester) async {
        final answers = <Result<DateTime?>>[Err(failure), const Ok(null)];
        _delete = () async => answers.removeAt(0);
        _stubRefresh(() async => const Err(_revoked));
        await _open(tester);
        await _openSettings(tester);
        await _openDelete(tester);
        await _confirmDelete(tester);
        await tester.pumpAndSettle();
        await _resume(tester);
        await tester.pumpAndSettle();

        verify(() => _repo.fetchAccount(forceRefresh: true)).called(2);
        expect(find.byType(AccountDeleteScreen), findsOneWidget);
        expect(find.text(L10n.authSessionExpired), findsNothing);
        verifyNever(() => _repo.closeLocalSession());

        await tester.ensureVisible(find.text('Thử lại'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Thử lại'));
        await _beat(tester);
        await _beat(tester);
        expect(answers, isEmpty);
        expect(find.text(L10n.deleteDone), findsOneWidget);
        expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
        expect(find.text(L10n.authSessionExpired), findsNothing);
      });
    }

    testWidgets('BUG-044 · phiên đã bị thu hồi, xoá gặp 503 rồi Thử lại nhận 401: không báo đã xoá, về đăng nhập',
        (tester) async {
      final identity = _MockIdentityClient();
      when(identity.signOut).thenAnswer((_) async {});
      _delete = RemoteAuthRepository(api: _RevokedAuthApi([const ServerFailure()]), identity: identity).deleteAccount;
      _stubRefresh(() async => const Err(_revoked));
      await _open(tester);
      await _openSettings(tester);
      await _openDelete(tester);
      await _confirmDelete(tester);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Thử lại'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      expect(find.text(L10n.deleteDone), findsNothing);
      expect(find.text(L10n.authSessionExpired), findsOneWidget);
      verify(() => _repo.closeLocalSession()).called(1);
    });

    testWidgets('BUG-044 · Thử lại gặp thêm 503, rồi lỗi 4xx: vẫn giữ màn để gửi lại', (tester) async {
      final answers = <Result<DateTime?>>[
        const Err(ServerFailure()),
        const Err(ServerFailure()),
        const Err(ApiFailure(code: 'COMMON_RATE_LIMITED')),
      ];
      _delete = () async => answers.removeAt(0);
      _stubRefresh(() async => const Err(_revoked));
      await _open(tester);
      await _openSettings(tester);
      await _openDelete(tester);
      await _confirmDelete(tester);
      await tester.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        await tester.ensureVisible(find.text('Thử lại'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Thử lại'));
        await tester.pumpAndSettle();
      }

      expect(answers, isEmpty);
      expect(find.byType(AccountDeleteScreen), findsOneWidget);
      verifyNever(() => _repo.closeLocalSession());
    });

    testWidgets('BUG-044 · xoá gặp 503 rồi rời màn, phiên đã mất: về đăng nhập với câu hết hạn', (tester) async {
      _delete = () async => const Err(ServerFailure());
      _stubRefresh(() async => const Err(_revoked));
      await _open(tester);
      await _openSettings(tester);
      await _openDelete(tester);
      await _confirmDelete(tester);
      await tester.pumpAndSettle();
      expect(find.byType(AccountDeleteScreen), findsOneWidget);

      await tester.tap(find.text(L10n.deleteKeep));
      await tester.pumpAndSettle();
      expect(find.text(L10n.authSessionExpired), findsOneWidget);
      verify(() => _repo.closeLocalSession()).called(1);
    });

    testWidgets('BUG-044 · xoá gặp 503 nhưng đọc lại được tài khoản: 401 sau đó là hết phiên', (tester) async {
      _delete = () async => const Err(ServerFailure());
      await _open(tester);
      await _openSettings(tester);
      await _openDelete(tester);
      await _confirmDelete(tester);
      await tester.pumpAndSettle();
      expect(find.byType(AccountDeleteScreen), findsOneWidget);

      _stubRefresh(() async => const Err(_revoked));
      await _resume(tester);
      await tester.pumpAndSettle();
      expect(find.text(L10n.authSessionExpired), findsOneWidget);
    });

    testWidgets('xoá ném lỗi bất ngờ: hộp thoại đóng, không kẹt', (tester) async {
      _delete = () async => throw const FormatException();
      await _open(tester);
      await _openSettings(tester);
      await _openDelete(tester);
      await _confirmDelete(tester);
      await tester.pumpAndSettle();
      expect(find.text(L10n.deleteAskTitle), findsNothing);
      expect(find.byType(AccountDeleteScreen), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
    });

    testWidgets('xoá lỗi: giữ phiên, đọc lại tài khoản có làm mới token; đang thử lại thì không rời màn được',
        (tester) async {
      final retry = Completer<Result<DateTime?>>();
      final answers = <Future<Result<DateTime?>> Function()>[
        () async => const Err(ServerFailure()),
        () => retry.future,
      ];
      _delete = () => answers.removeAt(0)();
      await _open(tester);
      await _openSettings(tester);
      await _openDelete(tester);
      await _confirmDelete(tester);
      await tester.pumpAndSettle();
      verify(() => _repo.fetchAccount(forceRefresh: true)).called(1);
      expect(_launch.signedIn, isTrue);

      await tester.ensureVisible(find.text('Thử lại'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thử lại'));
      await _beat(tester);
      await tester.binding.handlePopRoute();
      await _beat(tester);
      expect(find.byType(AccountDeleteScreen), findsOneWidget);

      retry.complete(const Ok(null));
      await _beat(tester);
      await _beat(tester);
      expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
    });
  });

  group('TC-10 · hộp chờ', () {
    for (final size in const [Size(360, 800), Size(393, 852), Size(400, 650), Size(430, 932)]) {
      for (final dark in [false, true]) {
        testWidgets('${size.width.toInt()}×${size.height.toInt()}, chữ 130%, ${dark ? 'tối' : 'sáng'}: không tràn',
            (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final semantics = tester.ensureSemantics();
          final pending = Completer<Result<DateTime?>>();
          when(() => _repo.signOut()).thenAnswer((_) => pending.future);
          _launch.darkMode = dark;
          await _open(tester, size: size);
          await _openSettings(tester);
          await _signOut(tester);

          expect(tester.takeException(), isNull);
          expect(find.bySemanticsLabel(RegExp('Đang đăng xuất…')), findsOneWidget);
          pending.complete(const Ok(null));
          await tester.pumpAndSettle();
          semantics.dispose();
        });
      }
    }
  });

  group('TC-11 · hết phiên rồi đăng nhập lại', () {
    Future<void> expireWithOptions(WidgetTester tester) async {
      _stubRefresh(() async => const Err(_revoked));
      await _open(tester);
      final state = _state(tester);
      state.finishPlanning(_planning(state)
        ..jobId = _jobId
        ..done = true);
      await _resume(tester);
      await tester.pumpAndSettle();
      expect(find.text(L10n.authSessionExpired), findsOneWidget);
    }

    testWidgets('cùng email (khác hoa thường): phương án đang chờ còn, mở lại được', (tester) async {
      await expireWithOptions(tester);
      await _login(tester, 'A@Example.com', account: _account('A@Example.com', id: 'acc-$_a'));

      await tester.tap(find.text(_jobReady));
      await _beat(tester);
      expect(find.byType(OptionsScreen), findsOneWidget);
    });

    testWidgets('khác email: không còn phương án của A', (tester) async {
      await expireWithOptions(tester);
      final container = _container(tester);
      container.read(unclearSavesProvider(_tripId).notifier).add(_unclear());
      container.read(itineraryNoticeProvider(_tripId).notifier).stillUnclear(_unclear());
      container.read(recentPlaceSearchesProvider(_tripId).notifier).remember('Mỹ Khê');
      await _login(tester, _b);
      expect(find.text(_jobReady), findsNothing);
      expect(_state(tester).results, isNull);
      expect(container.read(unclearSavesProvider(_tripId)), isEmpty);
      expect(container.read(itineraryNoticeProvider(_tripId)).unclear, isNull);
      expect(container.read(recentPlaceSearchesProvider(_tripId)), isEmpty);
    });

    testWidgets('cùng email nhưng là tài khoản đăng ký lại (mã khác): không còn phương án của A', (tester) async {
      await expireWithOptions(tester);
      await _login(tester, _a, account: _account(_a, id: 'acc-moi'));
      expect(find.text(_jobReady), findsNothing);
      expect(_state(tester).results, isNull);
    });

    testWidgets('không biết email phiên cũ: dọn luôn', (tester) async {
      _launch.email = null;
      when(() => _repo.fetchAccount()).thenAnswer((_) async => const Err(OfflineFailure()));
      await expireWithOptions(tester);
      expect(_state(tester).results, isNull);
    });

    testWidgets('mã tài khoản đọc lại khác: dọn luôn', (tester) async {
      _stubRefresh(() async => Ok(_account(_a, id: 'acc-khac')));
      await _open(tester);
      final state = _state(tester);
      state.finishPlanning(_planning(state)..done = true);
      await _resume(tester);
      await tester.pumpAndSettle();
      await _login(tester, _a);
      expect(find.text(_jobReady), findsNothing);
    });

    testWidgets('hết phiên khi AI đang lên lịch: không còn dòng đang chạy, lên lịch chuyến khác được', (tester) async {
      _stubRefresh(() async => const Err(_revoked));
      await _open(tester);
      final state = _state(tester);
      final jobs = _container(tester).read(planJobControllerProvider.notifier)..bind(app: state, notify: (_) {});
      await jobs.start(tripId: _tripId, appJob: _planning(state));
      await tester.pump();
      expect(find.text(L10n.tripWaitingAi), findsOneWidget);
      await _resume(tester);
      await tester.pumpAndSettle();
      await _login(tester, _a);

      expect(find.text(L10n.tripWaitingAi), findsNothing);
      expect(_state(tester).isPlanning, isFalse);
      expect(_container(tester).read(planJobControllerProvider), isA<PlanIdle>());

      _planner.onStart = () async => Ok(_job(PlanJobStatus.succeeded));
      jobs.bind(app: _state(tester), notify: (_) {});
      await jobs.start(tripId: '01900000-0000-7000-8000-0000000b0002', appJob: _planning(_state(tester)));
      await tester.pumpAndSettle();
      expect(find.text(_jobReady), findsOneWidget);
    });
  });
  group('TASK-153 · đăng ký máy nhận đẩy theo phiên', () {
    testWidgets('mở app đã đăng nhập thì PUT một lần; trở lại app sau khi tắt quyền thì PUT lại', (tester) async {
      await _open(tester);
      expect(_log, ['PUT fcm-1']);

      await _resume(tester);
      await tester.pumpAndSettle();
      expect(_log, ['PUT fcm-1']);

      _push.status = PushAuthorization.denied;
      await _resume(tester);
      await tester.pumpAndSettle();
      expect(_devices.puts, hasLength(2));
      expect(_devices.puts.last.permission, PushPermission.unknown);
    });

    final removals = <String, Future<Result<void>> Function()>{
      '200': () async => const Ok(null),
      '404': () async => const Err(ApiFailure(code: 'NOTIFICATION_DEVICE_NOT_FOUND')),
      'mất mạng': () async => const Err(OfflineFailure()),
      'treo quá 5 giây': () => Completer<Result<void>>().future,
    };
    for (final MapEntry(key: name, value: answer) in removals.entries) {
      testWidgets('TC-T153-8 · DELETE $name: gọi trước sign-out, xoá token, đăng xuất xong', (tester) async {
        _devices.onUnregister = answer;
        when(() => _repo.signOut()).thenAnswer((_) async {
          _log.add('signOut');
          return Ok(DateTime.utc(2026, 12, 25));
        });
        await _open(tester);
        await _openSettings(tester);
        await _signOut(tester);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        expect(_log, ['PUT fcm-1', 'DELETE', 'deleteToken', 'signOut']);
        expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
      });
    }

    testWidgets('TC-T153-14 · sign-out lỗi mạng, người dùng ở lại: PUT ngay với token mới', (tester) async {
      when(() => _repo.signOut()).thenAnswer((_) async {
        _log.add('signOut');
        return const Err(OfflineFailure());
      });
      await _open(tester);
      await _openSettings(tester);
      await _signOut(tester);
      await tester.pumpAndSettle();

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(_log, ['PUT fcm-1', 'DELETE', 'deleteToken', 'signOut', 'PUT fcm-2']);
    });

    testWidgets('TC-T153-10 · phiên hết hạn: xoá token, không DELETE', (tester) async {
      when(() => _repo.closeLocalSession()).thenAnswer((_) async => const Ok(null));
      _stubRefresh(() async => const Err(_revoked));
      await _open(tester);
      await _resume(tester);
      await tester.pumpAndSettle();

      expect(find.byType(AuthScreen), findsOneWidget);
      expect(_log, ['PUT fcm-1', 'deleteToken']);
    });

    testWidgets('TC-T153-10 · xoá tài khoản: xoá token, không DELETE', (tester) async {
      _delete = () async => Ok(DateTime.utc(2026, 12, 25));
      await _open(tester);
      await _openSettings(tester);
      await _openDelete(tester);
      await _confirmDelete(tester);
      await tester.pumpAndSettle();

      expect(find.text(L10n.authWelcomeTitle), findsOneWidget);
      expect(_log, ['PUT fcm-1', 'deleteToken']);
    });
  });

  // TASK-150 · TC-T150-11, 11b: số chưa đọc của tài khoản cũ không sang phiên sau.
  group('TC-T150-11 · số chưa đọc khi đổi phiên', () {
    String? bell(WidgetTester tester) {
      final badge = tester.widget<Badge>(
        find.descendant(of: find.byTooltip(L10n.noticeTitle), matching: find.byType(Badge)),
      );
      return badge.isLabelVisible ? (badge.label as Text?)?.data : null;
    }

    testWidgets('A có 4, đăng xuất, đăng nhập B có 0: Trang chủ của B không có huy hiệu', (tester) async {
      _inbox.unreadCount = 4;
      await _open(tester);
      expect(bell(tester), '4');

      await _openSettings(tester);
      await _signOut(tester);
      _inbox.unreadCount = 0;
      await _login(tester, _b);
      await tester.pumpAndSettle();

      expect(bell(tester), isNull);
    });

    testWidgets('A đọc hết ở RD-05, phiên hết hạn, phản hồi về lúc màn đang đóng: B không thấy số của A', (tester) async {
      _inbox
        ..items = [sampleNotification('n1')]
        ..unreadCount = 4;
      final late = Completer<Result<({int markedCount, int unreadCount})>>();
      _inbox.onReadAll = () => late.future;
      _stubRefresh(() async => const Err(_revoked));
      await _open(tester);
      await tester.tap(find.byTooltip(L10n.noticeTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.text(L10n.noticeReadAll));
      await tester.pump();
      expect(_inbox.readAllCalls, 1);

      await _resume(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      // Đúng khe cần thử: phiên đã đóng, RD-05 còn chạy hiệu ứng đóng.
      expect(_launch.signedIn, isFalse);
      expect(find.byType(NotificationsScreen, skipOffstage: false), findsOneWidget);
      late.complete(const Ok((markedCount: 1, unreadCount: 3)));
      await tester.pumpAndSettle();

      _inbox.unreadCount = 0;
      final before = _inbox.unreadCountCalls;
      await _login(tester, _b);
      await tester.pumpAndSettle();

      expect(_inbox.unreadCountCalls, before + 1);
      expect(bell(tester), isNull);
    });

    testWidgets('A có 4, phiên hết hạn, đăng nhập lại A có 1: gọi lại số chưa đọc, chuông "1"', (tester) async {
      _inbox.unreadCount = 4;
      _stubRefresh(() async => const Err(_revoked));
      await _open(tester);
      expect(bell(tester), '4');
      final before = _inbox.unreadCountCalls;

      await _resume(tester);
      await tester.pumpAndSettle();
      expect(find.text(L10n.authSessionExpired), findsOneWidget);
      _inbox.unreadCount = 1;
      _stubRefresh(() async => Ok(_account(_a)));
      await _login(tester, _a);
      await tester.pumpAndSettle();

      expect(_inbox.unreadCountCalls, greaterThan(before));
      expect(bell(tester), '1');
    });
  });
}
