// BUG-041 · phiên đã đóng (xoá tài khoản, đăng xuất, hết hạn) thì không đọc danh sách chuyến nữa.
// Dựng app thật, trang Tôi và Cài đặt còn chạy hiệu ứng đóng khi phiên kết thúc. Repository giả, không gọi mạng.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/community_navigator.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/di/data_overrides.dart' show avatarOverride;
import 'package:travel_connect/core/l10n/gen/app_localizations_vi.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/notifications/state/notification_inbox_controller.dart';
import 'package:travel_connect/core/shared/trip_list/data/fake_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_job.dart';
import 'package:travel_connect/features/itinerary_options/domain/planner_repository.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/data/fake_travel_profile_repository.dart';
import 'package:travel_connect/features/profile/presentation/me_screen.dart';
import 'package:travel_connect/features/profile/state/account_deletion.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/profile/state/travel_profile_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

import '../support/auth_mocks.dart';
import '../support/fake_location_service.dart';
import '../support/fake_notification_repository.dart';
import '../support/fake_push_client.dart';

const _email = 'a@example.com';

late MockAuthRepository _repo;
late List<String> _log;

final _account = AuthAccount(
  id: 'acc-a',
  displayName: 'Hoài An',
  email: _email,
  signInMethods: const [SignInMethod.emailPassword],
  emailVerification: EmailVerificationStatus.verified,
  consent: AuthConsent(termsVersion: '2026-12', acceptedAt: DateTime.utc(2026, 12, 20)),
  createdAt: DateTime.utc(2026, 12, 20),
);

class _Trips extends FakeTripManageRepository {
  _Trips({required super.source});

  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) {
    _log.add('fetchTrips limit=$limit');
    return super.fetchTrips(phase: phase, limit: limit, offset: offset);
  }
}

/// Hết phiên thì ra bản mới như `data_overrides.dart`, để thấy lần đọc check-in sau khi đóng phiên (TASK-189).
class _People extends MockCommunityRepository {
  _People() : super(latency: Duration.zero);

  @override
  Future<Result<CommunityPage<CheckinPost>>> fetchCheckins(String accountId) {
    _log.add('fetchCheckins');
    return super.fetchCheckins(accountId);
  }
}

/// Lượt AI không bao giờ xong.
class _Planner implements PlannerRepository {
  static const _job =
      PlanJob(id: 'j-1', tripId: 't-1', kind: PlanJobKind.initial, status: PlanJobStatus.running, optionCount: 3);

  @override
  Future<Result<PlanJob>> start(String tripId, {required String idempotencyKey}) async => const Ok(_job);

  @override
  Future<Result<PlanJob>> get(String jobId) async => const Ok(_job);
}

/// Đủ nhịp cho màn trượt xong; không dùng `pumpAndSettle` vì dòng "AI đang lên lịch" quay mãi.
Future<void> _beat(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _openApp(WidgetTester tester, {required bool planning}) async {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      tripManageRepositoryProvider.overrideWith((ref, source) => _Trips(source: source)),
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      avatarOverride,
      locationServiceProvider.overrideWith(FakeLocationService.new),
      communityNavigatorProvider.overrideWithValue(const AppCommunityNavigator()),
      peopleRepositoryProvider.overrideWith((ref) {
        ref.watch(communitySessionProvider);
        return _People();
      }),
      travelProfileRepositoryProvider.overrideWithValue(FakeTravelProfileRepository()),
      accountDeletionProvider.overrideWithValue(() async => _closed()),
      plannerRepositoryProvider.overrideWithValue(_Planner()),
      notificationRepositoryProvider.overrideWithValue(FakeNotificationRepository()),
      ...pushOverrides(
        client: FakePushClient(log: []),
        store: MemorySecureStore(),
        repository: FakePushDeviceRepository(log: []),
      ),
    ],
    retry: (_, _) => null,
    child: TravelConnectApp(
      authRepository: _repo,
      launch: LaunchStore(onboarded: true, signedIn: true, email: _email),
    ),
  ));
  await _beat(tester);
  if (planning) {
    final state = AppScope.read(tester.element(find.byType(Navigator).first));
    final draft = TripDraft(
      destinations: const [Destination(id: 'd1', name: 'Đà Nẵng', province: '')],
      start: DateTime(2026, 12, 28),
      end: DateTime(2026, 12, 30),
    );
    final jobs = ProviderScope.containerOf(tester.element(find.byType(TravelConnectApp)), listen: false)
        .read(planJobControllerProvider.notifier)
      ..bind(app: state, notify: (_) {});
    await jobs.start(
      tripId: 't-1',
      appJob: PlanningJob(draft: draft, trip: state.previewTrip(draft), serverTripId: 't-1'),
    );
    await _beat(tester);
    expect(state.isPlanning, isTrue);
  }
}

Future<void> _openSettings(WidgetTester tester, {required bool planning}) async {
  await _openApp(tester, planning: planning);
  await tester.tap(find.text(L10n.navMe));
  await _beat(tester);
  await tester.tap(find.byIcon(Icons.settings_outlined));
  await _beat(tester);
}

/// Trang chủ → Chuyến đi của tôi → tạo chuyến.
Future<void> _createFromTrips(WidgetTester tester) async {
  final context = tester.element(find.byType(HomeScreen));
  unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TripsScreen())));
  await _beat(tester);
  await tester.tap(find.text(AppLocalizationsVi().tripsFillManually));
  await _beat(tester);
  expect(find.byType(TripInfoScreen), findsOneWidget);
}

/// Trang chủ → Tôi → tạo chuyến.
Future<void> _createFromMe(WidgetTester tester) async {
  await tester.tap(find.text(L10n.navMe));
  await _beat(tester);
  final create = find.descendant(of: find.byType(MeScreen), matching: find.text(L10n.homePlan));
  await tester.ensureVisible(create);
  await tester.tap(create);
  await _beat(tester);
  expect(find.byType(TripInfoScreen), findsOneWidget);
}

/// Quay lại app, máy chủ báo phiên không còn.
Future<void> _expire(WidgetTester tester) async {
  when(() => _repo.fetchAccount(forceRefresh: true))
      .thenAnswer((_) async => const Err(UnauthenticatedFailure(code: 'AUTH_SESSION_REVOKED')));
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await _beat(tester);
}

Result<DateTime?> _closed() {
  _log.add('đóng phiên');
  return Ok(DateTime.utc(2026, 12, 30));
}

Future<void> _tapRow(WidgetTester tester, String label) async {
  await tester.scrollUntilVisible(find.text(label), 200, scrollable: find.byType(Scrollable).last);
  await _beat(tester);
  await tester.tap(find.text(label));
  await _beat(tester);
}

/// Mốc đóng phiên có thật và sau nó không còn lời đọc danh sách chuyến nào.
void _expectNoReadAfterClose(WidgetTester tester, String landing) {
  expect(find.text(landing), findsOneWidget);
  final closed = _log.indexOf('đóng phiên');
  expect(closed, isPositive, reason: 'phiên phải đóng sau lần đọc lúc mở app: $_log');
  expect(_log.sublist(closed + 1), isEmpty, reason: '$_log');
}

void main() {
  setUp(() {
    _log = [];
    _repo = MockAuthRepository();
    when(() => _repo.fetchLegal()).thenAnswer((_) async => const Ok(testLegal));
    when(() => _repo.fetchAccount()).thenAnswer((_) async => Ok(_account));
    when(() => _repo.fetchAccount(forceRefresh: true)).thenAnswer((_) async => Ok(_account));
    when(() => _repo.signOut()).thenAnswer((_) async => _closed());
    when(() => _repo.closeLocalSession()).thenAnswer((_) async {
      _closed();
      return const Ok(null);
    });
  });

  for (final planning in [false, true]) {
    final suffix = planning ? ', AI đang lên lịch' : '';

    testWidgets('BUG-041 · xoá tài khoản xong thì không đọc danh sách chuyến$suffix', (tester) async {
      await _openSettings(tester, planning: planning);
      await _tapRow(tester, L10n.settingsPrivacy);
      await _tapRow(tester, L10n.settingsDeleteAccount);
      await tester.tap(find.widgetWithText(AppButton, L10n.settingsDeleteAccount));
      await _beat(tester);
      await tester.tap(find.text(L10n.deleteConfirm));
      await _beat(tester);

      _expectNoReadAfterClose(tester, L10n.authWelcomeTitle);
    });

    testWidgets('BUG-041 · đăng xuất xong thì không đọc danh sách chuyến$suffix', (tester) async {
      await _openSettings(tester, planning: planning);
      await _tapRow(tester, L10n.settingsSignOut);
      await tester.tap(find.widgetWithText(AppButton, L10n.settingsSignOut).last);
      await _beat(tester);

      _expectNoReadAfterClose(tester, L10n.authWelcomeTitle);
    });

    testWidgets('BUG-041 · phiên hết hạn thì không đọc danh sách chuyến$suffix', (tester) async {
      await _openSettings(tester, planning: planning);
      await _expire(tester);

      _expectNoReadAfterClose(tester, L10n.authSessionExpired);
    });

    // Màn con bị đóng theo phiên, không phải người dùng quay lại: màn cha không đọc lại danh sách.
    testWidgets('BUG-041 · hết hạn khi đang tạo chuyến mở từ Chuyến đi của tôi$suffix', (tester) async {
      await _openApp(tester, planning: planning);
      await _createFromTrips(tester);
      await _expire(tester);

      _expectNoReadAfterClose(tester, L10n.authSessionExpired);
    });

    testWidgets('BUG-041 · hết hạn khi đang tạo chuyến mở từ trang Tôi$suffix', (tester) async {
      await _openApp(tester, planning: planning);
      await _createFromMe(tester);
      await _expire(tester);

      _expectNoReadAfterClose(tester, L10n.authSessionExpired);
    });
  }

  for (final expired in [false, true]) {
    testWidgets('BUG-041 · ${expired ? 'hết hạn' : 'đăng xuất'} rồi đăng nhập lại: Trang chủ đọc danh sách một lần',
        (tester) async {
      when(() => _repo.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => Ok(SignedInAccount(_account)));
      await _openSettings(tester, planning: false);
      if (expired) {
        await _expire(tester);
      } else {
        await _tapRow(tester, L10n.settingsSignOut);
        await tester.tap(find.widgetWithText(AppButton, L10n.settingsSignOut).last);
        await _beat(tester);
        await tester.ensureVisible(find.text(L10n.authLogin));
        await tester.tap(find.text(L10n.authLogin));
        await _beat(tester);
      }
      _log.clear();
      await tester.enterText(find.byType(TextField).at(0), _email);
      await tester.enterText(find.byType(TextField).at(1), 'dulich2026');
      await _beat(tester);
      await tester.ensureVisible(find.text(L10n.authLogin).last);
      await tester.tap(find.text(L10n.authLogin).last);
      await _beat(tester);

      expect(find.text(L10n.homeQuestion), findsOneWidget);
      expect(_log, ['fetchTrips limit=50']);
    });
  }

  // Còn phiên thì màn cha vẫn đọc lại, kể cả khi chính nó cũng bị gỡ khỏi ngăn màn hình.
  for (final (name, open) in [('Chuyến đi của tôi', _createFromTrips), ('trang Tôi', _createFromMe)]) {
    testWidgets('BUG-041 · tạo chuyến mở từ $name, quay lại: đọc danh sách một lần', (tester) async {
      await _openApp(tester, planning: false);
      await open(tester);
      _log.clear();
      Navigator.of(tester.element(find.byType(TripInfoScreen))).pop();
      await _beat(tester);

      expect(_log, ['fetchTrips limit=50']);
    });

    testWidgets('BUG-041 · tạo chuyến mở từ $name, lưu xong sang Chuyến đi của tôi: đọc danh sách một lần',
        (tester) async {
      await _openApp(tester, planning: false);
      await open(tester);
      _log.clear();
      // Đúng lệnh điều hướng của `TripInfoScreen` khi lưu xong.
      unawaited(Navigator.of(tester.element(find.byType(TripInfoScreen))).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const TripsScreen()),
        (route) => route.isFirst,
      ));
      await _beat(tester);

      expect(find.byType(TripsScreen), findsOneWidget);
      expect(_log, ['fetchTrips limit=50']);
    });
  }
}
