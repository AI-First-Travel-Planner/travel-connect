import '../core/shared/trip_list/domain/trip_manage.dart';
import '../core/network/uuid_v7.dart';
import '../core/models/models.dart';
import '../core/utils/format.dart' show clock;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';

import 'app_itinerary_source.dart';
import 'app_state.dart';
import '../core/di/data_overrides.dart' show itineraryRepositoryOverride;
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'launch_persistence.dart';
import 'launch_store.dart';
import '../core/l10n/gen/app_localizations.dart';
import '../core/design_system/app_theme.dart';
import '../core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/domain/auth_repository.dart';
import '../core/result/failure.dart';
import '../core/result/result.dart';
import 'package:travel_connect/features/auth/presentation/auth_legal_documents.dart';
import 'package:travel_connect/features/auth/presentation/auth_screen.dart';
import 'package:travel_connect/features/auth/presentation/forgot_password_screen.dart';
import 'package:travel_connect/features/auth/presentation/verify_email_screen.dart';
import 'package:travel_connect/features/onboarding/presentation/intro_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

/// Điểm vào ứng dụng Travel Connect UI v2.
class TravelConnectApp extends StatefulWidget {
  const TravelConnectApp({super.key, required this.authRepository, this.launch, this.persistence});

  /// Đăng nhập, quên mật khẩu, xác minh email đi qua Firebase + backend.
  final AuthRepository authRepository;

  /// Trạng thái khởi động có sẵn (dùng cho test, preview).
  final LaunchStore? launch;

  /// Nơi lưu trạng thái khởi động; bỏ trống thì tự mở tệp dữ liệu của app.
  final LaunchPersistence? persistence;

  @override
  State<TravelConnectApp> createState() => _TravelConnectAppState();
}

enum _Stage { loading, onboarding, auth, home }

class _TravelConnectAppState extends State<TravelConnectApp> {
  final _appState = AppState();
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _legalDocuments = AuthLegalDocuments();
  late LaunchStore _launch = widget.launch ?? LaunchStore();
  LaunchPersistence? _persistence;
  _Stage _stage = _Stage.loading;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  Future<void> _prepare() async {
    if (widget.launch != null) {
      AppColors.apply(_launch.darkMode ? Brightness.dark : Brightness.light);
      _stage = _resolve(_launch);
      return;
    }
    final persistence = widget.persistence ?? await LaunchPersistence.open();
    final launch = await persistence.load();
    if (!mounted) return;
    // Đã từng đăng nhập là đã vào app: ghi bù cờ hướng dẫn để lần sau khỏi xét lại (BUG-018).
    if (launch.signedIn && !launch.onboarded) {
      launch.onboarded = true;
      persistence.save(launch);
    }
    AppColors.apply(launch.darkMode ? Brightness.dark : Brightness.light);
    setState(() {
      _persistence = persistence;
      _launch = launch;
      _stage = _resolve(launch);
    });
    // Cờ đăng nhập lưu được nhưng phiên IdP có thể đã mất: hỏi backend, email cũng lấy lại từ đây.
    if (_stage == _Stage.home) _syncAccount(expireIfUnauthenticated: true);
  }

  _Stage _resolve(LaunchStore launch) {
    // Hướng dẫn chỉ cho lần đầu: đã xem hoặc đã đăng nhập thì bỏ qua (BUG-018).
    if (!launch.onboarded && !launch.signedIn) return _Stage.onboarding;
    if (launch.expired || !launch.signedIn) return _Stage.auth;
    return _Stage.home;
  }

  void _go(_Stage stage, {bool onboarded = false, bool signedIn = false}) {
    setState(() {
      if (onboarded) _launch.onboarded = true;
      if (signedIn) {
        _launch.signedIn = true;
        _launch.expired = false;
      }
      _stage = stage;
    });
    _persistence?.save(_launch);
  }

  void _finishIntro() => _go(_Stage.auth, onboarded: true);

  void _signIn() => _go(_Stage.home, signedIn: true);

  /// Ghi tài khoản vừa đăng nhập để Cài đặt biết email, cách đăng nhập và đã
  /// xác minh hay chưa; `google` và `verified` lấy từ backend (`GET /account/me`).
  void _rememberAccount(String email) {
    _launch.email = email;
    _persistence?.save(_launch);
    _syncAccount();
  }

  Future<void> _syncAccount({bool expireIfUnauthenticated = false}) async {
    final result = await widget.authRepository.fetchAccount();
    if (!mounted) return;
    // Mất mạng hay lỗi máy chủ thì giữ nguyên Trang chủ. 401 (phiên IdP không còn) và 403
    // ACCOUNT_NOT_REGISTERED (tài khoản app chưa hoàn tất, mọi API khác cũng 403) thì về đăng nhập;
    // đăng nhập lại sẽ tới trang Hoàn tất đăng ký (BUG-011).
    if (expireIfUnauthenticated && result is Err<AuthAccount> && _needsSignInAgain(result.failure)) {
      _expireSession();
      return;
    }
    if (result is! Ok<AuthAccount>) return;
    final account = result.value;
    setState(() {
      _launch
        ..email = account.email ?? _launch.email
        ..google = account.signInMethods.contains(SignInMethod.google)
        ..verified = account.emailVerification == EmailVerificationStatus.verified ||
            account.emailVerification == EmailVerificationStatus.notRequired;
    });
    _persistence?.save(_launch);
  }

  static bool _needsSignInAgain(Failure failure) => switch (failure) {
        UnauthenticatedFailure() => true,
        ApiFailure(code: 'ACCOUNT_NOT_REGISTERED') => true,
        _ => false,
      };

  /// Phiên hết hạn hoặc không còn: về màn đăng nhập kèm lời nhắc, giữ cờ đã xem hướng dẫn.
  void _expireSession() {
    if (_stage != _Stage.home) return;
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    setState(() {
      _launch.expired = true;
      _stage = _Stage.auth;
    });
    _persistence?.save(_launch);
  }

  /// Đăng xuất thật: xoá phiên, về màn chào RD-71 a; chuyến đi vẫn còn.
  void _signOut() {
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    // Bản đang sửa hồ sơ chỉ sống trong phiên đăng nhập (TASK-016 FR-T016-3): đăng nhập lại không thấy bản cũ.
    ProviderScope.containerOf(context, listen: false).invalidate(profileDraftProvider);
    setState(() {
      _launch
        ..signedIn = false
        ..expired = false
        ..email = null
        ..verified = false
        ..google = false;
      _stage = _Stage.auth;
    });
    _persistence?.save(_launch);
  }

  void _saveLaunch() {
    setState(() {});
    _persistence?.save(_launch);
  }

  void _openLegalDocument({required bool terms}) {
    final messenger = _messengerKey.currentState;
    if (messenger == null) return;
    _legalDocuments.open(
      repository: widget.authRepository,
      messenger: messenger,
      terms: terms,
      isAuthVisible: () =>
          mounted &&
          _stage == _Stage.auth &&
          _navigatorKey.currentState?.canPop() == false,
    );
  }

  /// Màn phụ của nhánh xác thực (RD-72): đẩy chồng lên khung hiện tại.
  void _push(Widget screen) {
    _navigatorKey.currentState?.push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _pop() => _navigatorKey.currentState?.pop();

  void _forgotPassword(String email) => _push(ForgotPasswordScreen(
        initialEmail: email,
        repository: widget.authRepository,
        onBack: _pop,
        onLogin: () {
          _pop();
          _go(_Stage.auth);
        },
      ));

  Future<bool> _verifyEmail(String email) async {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return false;
    late final MaterialPageRoute<bool> route;
    void close(bool proceed) {
      if (route.isCurrent) navigator.pop(proceed);
    }

    route = MaterialPageRoute<bool>(
      builder: (_) => VerifyEmailScreen(
        email: email,
        repository: widget.authRepository,
        hasSession: false,
        onContinue: () => close(true),
        onBackToLogin: () => close(false),
      ),
    );
    return await navigator.push(route) == true;
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = _launch.darkMode;
    AppColors.apply(dark ? Brightness.dark : Brightness.light);
    // Scope con: lịch trình giả sửa chuyến trong [_appState] (TASK-028); repository dựng lại để đọc nguồn này.
    return ProviderScope(
      overrides: [
        localItinerarySourceProvider.overrideWithValue(AppItinerarySource.of(_appState)),
        itineraryRepositoryOverride,
      ],
      child: AppScope(
        state: _appState,
        child: LaunchScope(
          store: _launch,
          onChanged: _saveLaunch,
          onSignOut: _signOut,
          child: MaterialApp(
            title: 'Travel Connect',
            debugShowCheckedModeBanner: false,
            locale: const Locale('vi'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            scaffoldMessengerKey: _messengerKey,
            navigatorKey: _navigatorKey,
            home: switch (_stage) {
              _Stage.loading => const Scaffold(body: SizedBox.shrink()),
              _Stage.onboarding => IntroScreen(onFinish: _finishIntro, onSkip: _finishIntro),
              _Stage.auth => AuthScreen(
                  repository: widget.authRepository,
                  sessionExpired: _launch.expired,
                  onGoogle: _signIn,
                  onLogin: _signIn,
                  onAccount: _rememberAccount,
                  onForgotPassword: _forgotPassword,
                  onVerifyEmail: _verifyEmail,
                  onTerms: () => _openLegalDocument(terms: true),
                  onPrivacy: () => _openLegalDocument(terms: false),
                ),
              _Stage.home => const HomeScreen(),
            },
          ),
        ),
      ),
    );
  }
}

/// Các màn cũ thay cả đối tượng khi sửa, nhưng giữ nguyên ID trong phiên.
class AppTripSource implements LocalTripSource {
  AppTripSource(this.state, {this.today});
  final AppState state;
  final DateTime? today;
  static final _sessions = Expando<AppTripSource>();
  static AppTripSource of(AppState state) => _sessions[state] ??= AppTripSource(state);
  final _ids = <int, String>{};

  Trip? resolve(String id) => state.trips.where((t) => _ids[t.id] == id).firstOrNull;
  @override
  void addListener(VoidCallback listener) => state.addListener(listener);
  @override
  void removeListener(VoidCallback listener) => state.removeListener(listener);

  @override
  List<TripSummary> snapshot() {
    final now = today ?? vietnamTime();
    return [for (final trip in state.trips) _summary(trip, now)];
  }

  TripSummary _summary(Trip trip, DateTime now) {
    String date(DateTime d) => d.toIso8601String().substring(0, 10);
    final day = date(now);
    final start = date(trip.start);
    final end = date(trip.end);
    final phase = day.compareTo(start) < 0
        ? TripPhase.upcoming
        : day.compareTo(end) > 0
        ? TripPhase.past
        : TripPhase.ongoing;
    var status = trip.hasPlan ? ScheduleStatus.saved : ScheduleStatus.none;
    if (state.running?.trip.id == trip.id) status = ScheduleStatus.planning;
    if (state.results?.trip.id == trip.id) status = ScheduleStatus.optionsReady;
    final schedule = trip.days.where((d) => date(d.date) == day).firstOrNull;
    final next = schedule?.stops.where((s) => s.time >= now.hour * 60 + now.minute).firstOrNull;
    return TripSummary(
      id: _ids.putIfAbsent(trip.id, generateUuidV7),
      title: trip.title,
      destinations: [
        for (final (index, d) in trip.destinations.indexed)
          TripDestinationRef(destinationId: d.name, name: d.name, order: index + 1),
      ],
      startDate: start,
      endDate: end,
      calendarDays: trip.dayCount,
      phase: phase,
      scheduleStatus: status,
      myRole: TripRole.owner,
      membership: const TripMembership(status: MembershipStatus.active),
      nextActivity: phase != TripPhase.ongoing || next == null
          ? null
          : TripNextActivity(date: day, startTime: clock(next.time), placeName: next.name),
    );
  }

  @override
  TripDeletionPreview? preview(String id) {
    final trip = resolve(id);
    if (trip == null) return null;
    return TripDeletionPreview(
      tripId: id,
      otherMemberCount: 0,
      planningInProgress: state.running?.trip.id == trip.id,
      willDelete: TripWillDelete(
        itinerary: trip.hasPlan,
        activityCount: trip.days.expand((d) => d.stops).length,
        expenseCount: 0,
        memoryCount: 0,
        noteCount: 0,
        pollCount: 0,
      ),
    );
  }

  @override
  bool remove(String id) {
    final trip = resolve(id);
    if (trip == null) return false;
    if (state.running?.trip.id == trip.id) state.running = null;
    if (state.results?.trip.id == trip.id) state.results = null;
    _ids.remove(trip.id);
    state.deleteTrip(trip);
    return true;
  }
}

