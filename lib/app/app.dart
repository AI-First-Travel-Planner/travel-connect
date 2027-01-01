import 'dart:async';

import '../core/shared/notifications/state/unread_count_controller.dart';
import '../core/shared/trip_list/domain/trip_manage.dart';
import '../core/network/uuid_v7.dart';
import '../core/models/models.dart';
import '../core/utils/format.dart' show clock;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';

import 'account_scope.dart';
import 'app_state.dart';
import 'contact_email_session.dart';
import 'launch_persistence.dart';
import 'launch_store.dart';
import 'location_consent_sync.dart';
import '../core/di/debug_hooks.dart';
import '../core/l10n/gen/app_localizations.dart';
import '../core/l10n/l10n_context.dart';
import '../core/l10n/strings.dart';
import '../core/design_system/app_palette_host.dart';
import '../core/design_system/app_theme.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/domain/auth_repository.dart';
import 'package:travel_connect/features/auth/domain/phone_number.dart';
import '../core/result/failure.dart';
import '../core/result/result.dart';
import '../core/shared/community/state/community_providers.dart';
import '../core/shared/community/state/trip_link_controller.dart';
import '../core/shared/notifications/state/notification_inbox_controller.dart';
import '../core/shared/push_device/state/push_banner_controller.dart';
import '../core/shared/push_device/state/push_open_controller.dart';
import '../core/shared/push_device/state/push_registration_controller.dart';
import 'package:travel_connect/features/auth/presentation/auth_legal_documents.dart';
import 'package:travel_connect/features/auth/presentation/auth_screen.dart';
import 'package:travel_connect/features/auth/presentation/forgot_password_screen.dart';
import 'package:travel_connect/features/auth/presentation/verify_email_screen.dart';
import 'package:travel_connect/features/itinerary/state/add_to_itinerary_controller.dart';
import 'package:travel_connect/features/itinerary/state/saved_itinerary_controller.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_job_controller.dart';
import 'package:travel_connect/features/notifications/presentation/notifications_screen.dart';
import 'package:travel_connect/features/onboarding/presentation/intro_screen.dart';
import 'package:travel_connect/features/shared_trip/presentation/shared_trip_link_screen.dart';
import 'package:travel_connect/features/shared_trip/state/shared_trip_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';
import 'package:travel_connect/features/trips/state/trip_deletion_controller.dart';

/// Điểm vào ứng dụng Travel Connect UI v2.
class TravelConnectApp extends StatefulWidget {
  const TravelConnectApp({
    super.key,
    required this.authRepository,
    this.launch,
    this.persistence,
    this.debugHooks,
    this.now = DateTime.now,
  });

  /// Đăng nhập, quên mật khẩu, xác minh email đi qua Firebase + backend.
  final AuthRepository authRepository;

  /// Trạng thái khởi động có sẵn (dùng cho test, preview).
  final LaunchStore? launch;

  /// Nơi lưu trạng thái khởi động; bỏ trống thì tự mở tệp dữ liệu của app.
  final LaunchPersistence? persistence;

  /// Màn log lắc máy; `null` ở bản prod.
  final DebugHooks? debugHooks;

  /// Giờ hiện tại, để test đi cùng đồng hồ giả.
  final DateTime Function() now;

  @override
  State<TravelConnectApp> createState() => _TravelConnectAppState();
}

enum _Stage { loading, onboarding, auth, home }

/// Lần đọc `GET /me` vì lý do gì: quyết có làm mới token và lỗi phiên xử lý ra sao.
enum _Read {
  /// Ngay sau khi đăng nhập, đăng ký: lỗi giữ nguyên màn như trước.
  afterSignIn,

  /// Mở app với cờ đã đăng nhập (BUG-009).
  launch,

  /// Quay lại app, hoặc sau khi gửi lại báo đã xác minh: làm mới token trước (TASK-018).
  again,
}

class _TravelConnectAppState extends State<TravelConnectApp> with WidgetsBindingObserver {
  /// Dữ liệu trong máy của tài khoản đang dùng; đổi tài khoản thì thay bằng bản mới.
  AppState _appState = AppState();
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _legalDocuments = AuthLegalDocuments();
  late LaunchStore _launch = widget.launch ?? LaunchStore();
  LaunchPersistence? _persistence;
  _Stage _stageValue = _Stage.loading;
  _Stage get _stage => _stageValue;
  set _stage(_Stage value) {
    if (value == _stageValue) return;
    _stageValue = value;
    widget.debugHooks?.onRootScreenChanged();
    _syncHome();
  }

  /// Bấm thông báo đẩy chỉ mở hộp khi đang ở màn chính và không đóng phiên (TASK-154 FR-T154-3).
  PushOpenController get _pushOpen =>
      ProviderScope.containerOf(context, listen: false).read(pushOpenControllerProvider);

  /// Link chia sẻ chuyến: cũng chỉ mở ở màn chính, chưa vào được thì giữ lại (TASK-195 FR-T195-3).
  TripLinkController get _tripLink =>
      ProviderScope.containerOf(context, listen: false).read(tripLinkControllerProvider);

  /// RD-05 do lần bấm mở, để lần bấm sau không chồng thêm.
  Route<void>? _inboxRoute;

  /// Các màn mở từ link chia sẻ còn trong ngăn xếp, cũ trước.
  final _linkRoutes = <Route<void>, SharedTripLink>{};

  /// Báo cho thông báo đẩy và link chia sẻ biết đang ở màn chính hay không.
  void _syncHome() {
    if (_stage == _Stage.loading) return;
    if (_stage != _Stage.home || _ending) {
      _pushOpen.close();
      _tripLink.leaveHome();
      return;
    }
    // Đợi màn chính dựng xong mới có chỗ đẩy màn khác lên.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _stage != _Stage.home || _ending) return;
      _pushOpen.enterHome();
      _tripLink.enterHome();
    });
  }

  void _openTripLink(String linkToken) {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;
    // Bấm lại đúng link đang mở ở trên cùng.
    if (_linkRoutes.entries.any((e) => e.key.isCurrent && e.value.token == linkToken)) return;
    late final Route<void> route;
    final link = SharedTripLink(linkToken, recheckSession: () => _recheckAccount(route));
    route = MaterialPageRoute<void>(builder: (_) => SharedTripLinkScreen(link: link));
    _linkRoutes[route] = link;
    navigator.push(route).then((_) => _linkRoutes.remove(route));
  }

  void _openInbox() {
    // Đã có RD-05 trong ngăn xếp (kể cả mở từ chuông) thì nó giữ danh sách cũ: bắt tải lại (TASK-154 §6).
    ProviderScope.containerOf(context, listen: false).invalidate(notificationInboxControllerProvider);
    final navigator = _navigatorKey.currentState;
    if (navigator == null || _inboxRoute?.isCurrent == true) return;
    final route = MaterialPageRoute<void>(builder: (_) => const NotificationsScreen());
    _inboxRoute = route;
    navigator.push(route).then((_) {
      // Trang chủ chỉ hỏi lại số chưa đọc khi RD-05 mở từ chuông (TASK-150 AC-T150-3). Phiên đang đóng thì thôi.
      if (!mounted || _stage != _Stage.home || _ending) return;
      ProviderScope.containerOf(context, listen: false).read(unreadCountControllerProvider.notifier).refresh();
    });
  }


  // Tài khoản của phiên (TASK-018): chỉ nằm trong bộ nhớ, nguồn là GET /me.
  AuthAccount? _account;
  int _session = 0;
  bool _refreshing = false;
  bool _refreshAfterConflict = false;

  /// Lần đọc `GET /me` đang chạy; xong thì lời gọi đổi email liên hệ mới được gửi (TASK-175 §6 mục 2).
  Completer<void>? _reading;

  /// Lần đọc lại đang chờ email liên hệ lấy lại phiên; [_verifyAfterRenew] là lần đó do quay lại app hoặc mở Cài đặt.
  bool _renewing = false;
  bool _verifyAfterRenew = false;

  late final _contactEmail = ContactEmailSession(
    repository: widget.authRepository,
    readAccount: () => _account,
    onAccount: _useContactAccount,
    onRejected: (failure) => _endSessionOn(failure, _Read.again),
    readsDone: () async {
      while (_reading != null) {
        await _reading!.future;
      }
    },
    refresh: () => _refresh(verify: true),
    onRenewed: _verifyOnceRenewed,
    now: widget.now,
  );

  /// Màn mở link đang chờ kết quả đọc tài khoản (TASK-195 §6 mục 4).
  final _readWaiters = <Completer<Failure?>>[];
  bool _resending = false;
  String? _resendKey;

  /// Đang đăng xuất, xoá tài khoản hoặc đóng phiên hết hạn (TASK-015 §6).
  bool _ending = false;

  /// Màn Xoá tài khoản còn mở sau lần xoá gặp lỗi khác `401`. Khi đó đọc tài khoản nhận `401` có thể vì dữ liệu đã
  /// xoá: giữ phiên để gọi lại `DELETE` (account-api §2.9, BUG-044).
  bool _deletionUnclear = false;

  /// Số `+84…` của tài khoản đang dùng, khi đăng nhập bằng số. Chỉ nằm trong bộ nhớ, không vào [LaunchStore] (TASK-173).
  String? _phone;

  /// Email hoặc số của phiên vừa hết hạn: đăng nhập lại đúng nó thì giữ dữ liệu trong máy. Chỉ nằm trong bộ nhớ.
  String? _keptLogin;

  /// Số điền sẵn ở Đăng nhập khi phiên của tài khoản số vừa hết hạn (TASK-175 §11 A5). Chỉ nằm trong bộ nhớ.
  String? _expiredPhone;

  /// Phiên vừa đóng vì tài khoản chưa hoàn tất đăng ký: mở thẳng ô đăng nhập, không dừng ở trang chào (TASK-175 Q3).
  bool _openLogin = false;

  /// Mã tài khoản của phiên vừa hết hạn: cùng email hoặc số mà mã khác (xoá rồi đăng ký lại) thì vẫn là tài khoản mới.
  String? _keptId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Gắn trước `_prepare`: màn đầu tiên quyết định lần bấm lúc khởi động được mở hay bỏ.
    _pushOpen.bind(_openInbox);
    _tripLink.bind(_openTripLink);
    // Dựng một lần để bắt đầu nghe đẩy lúc app đang mở (TASK-152).
    ProviderScope.containerOf(context, listen: false).read(pushBannerControllerProvider);
    _prepare();
  }

  /// Đăng ký máy nhận đẩy theo vòng đời phiên (TASK-153).
  PushRegistrationController get _pushRegistration =>
      ProviderScope.containerOf(context, listen: false).read(pushRegistrationControllerProvider.notifier);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _stage == _Stage.home) {
      _refresh(verify: true);
      unawaited(_pushRegistration.onResume());
    }
  }

  Future<void> _prepare() async {
    if (widget.launch != null) {
      _stage = _resolve(_launch);
      if (_stage == _Stage.home) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _stage == _Stage.home) _refresh(read: _Read.launch);
        });
      }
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
    setState(() {
      _persistence = persistence;
      _launch = launch;
      _stage = _resolve(launch);
    });
    // Cờ đăng nhập lưu được nhưng phiên IdP có thể đã mất: hỏi backend, email cũng lấy lại từ đây.
    if (_stage == _Stage.home) _refresh(read: _Read.launch);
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

  void _signIn() {
    // Phản hồi đọc thông báo về lúc RD-05 đang đóng có thể đặt lại số của tài khoản cũ sau khi [_endSession] đã dọn
    // (TASK-150 AC-T150-7). Lúc này chưa ai nghe provider nên dọn thêm không gọi thừa; Trang chủ dựng lên mới đọc.
    ProviderScope.containerOf(context, listen: false).invalidate(unreadCountControllerProvider);
    // Câu mất mạng của lần đăng nhập trước có nút "Thử lại" nên không tự tắt, sẽ theo vào Trang chủ (BUG-042).
    _messengerKey.currentState?.clearSnackBars();
    _signInAgainPhone = null;
    _expiredPhone = null;
    _openLogin = false;
    _go(_Stage.home, signedIn: true);
  }

  /// Ghi tài khoản vừa đăng nhập để Cài đặt biết email, cách đăng nhập và đã
  /// xác minh hay chưa; `google` và `verified` lấy từ backend (`GET /account/me`).
  /// [login] là email, hoặc số `+84…` với tài khoản số.
  void _rememberAccount(String login) {
    final kept = _keptLogin;
    _keptLogin = null;
    if (kept != null && kept.toLowerCase() != login.trim().toLowerCase()) {
      _keptId = null;
      setState(_wipe);
    }
    _resetAccount();
    final byPhone = readAccountInput(login) is PhoneInput;
    _phone = byPhone ? login : null;
    _launch.email = byPhone ? null : login;
    _persistence?.save(_launch);
    _refresh(read: _Read.afterSignIn);
  }

  /// Đổi tài khoản hoặc đăng xuất: bỏ mọi kết quả về muộn của phiên trước.
  void _resetAccount() {
    _session++;
    _account = null;
    _phone = null;
    _refreshing = false;
    _refreshAfterConflict = false;
    _renewing = _verifyAfterRenew = false;
    _contactEmail.reset();
    _readWaiters.clear();
    _resending = false;
    _resendKey = null;
    _deletionUnclear = false;
  }

  /// `by-link` báo hết phiên: đọc lại tài khoản, có làm mới token. Đang có lượt đọc thì chờ lượt đó; phiên đang đóng dở
  /// mà bị huỷ thì [_cancelEnding] đọc lại. Phiên đóng thì không trả lời.
  Future<Failure?> _recheckAccount(Route<void> route) {
    final waiter = Completer<Failure?>();
    // Màn đã đóng (quay lại, hết phiên) mà `by-link` mới về: bỏ. Đọc lại lúc này có thể đóng nhầm phiên vừa đăng nhập.
    if (route.isActive) {
      _readWaiters.add(waiter);
      _refresh();
    }
    return waiter.future;
  }

  /// Lượt đọc đã xong. Phiên đang đóng vì chính lượt này thì thôi.
  void _answerReadWaiters([Failure? failure]) {
    if (_ending) return;
    for (final waiter in _readWaiters) {
      waiter.complete(failure);
    }
    _readWaiters.clear();
  }

  /// Đọc `GET /me`. Đang đọc thì lần gọi mới không chạy thêm (TASK-018 §6).
  /// [verify]: quay lại app hoặc mở Cài đặt, người dùng có thể vừa bấm liên kết xác minh.
  Future<void> _refresh({_Read read = _Read.again, bool verify = false}) async {
    if (_refreshing || _ending) return;
    // Đang đổi email liên hệ thì phiên có thể đã bị huỷ: làm mới token lúc này là mất phiên (TASK-175 §6 mục 3).
    if (_contactEmail.holdsRefresh) return _refreshAfterRenew(verify: verify);
    if (read == _Read.again) _verifyAfterRenew = false;
    final session = _session;
    setState(() => _refreshing = true);
    final reading = _reading = Completer<void>();
    final Result<AuthAccount> result;
    try {
      result = await widget.authRepository.fetchAccount(forceRefresh: read == _Read.again);
    } finally {
      if (identical(_reading, reading)) _reading = null;
      reading.complete();
    }
    if (!mounted || session != _session) return;
    setState(() => _refreshing = false);
    // 409 "đã xác minh" về khi lần đọc này đang chạy: lần này có thể mang claim cũ, đọc thêm một lần.
    if (_refreshAfterConflict) {
      _refreshAfterConflict = false;
      if (result case Err(:final failure) when _endSessionOn(failure, read)) return _answerReadWaiters(failure);
      return _refresh();
    }
    switch (result) {
      case Ok(value: final account):
        _deletionUnclear = false;
        final previous = _account;
        if (previous != null && previous.id != account.id) {
          _closeSession(expired: true, keepData: false);
          return;
        }
        _useAccount(account);
        // Lần đọc được đầu tiên của phiên: máy này nhận đẩy của tài khoản này (FR-T153-2a).
        if (previous == null) unawaited(_pushRegistration.activate());
        _answerReadWaiters();
      case Err(:final failure):
        // Mất mạng, lỗi máy chủ: giữ account cũ, không báo gì.
        _endSessionOn(failure, read);
        _answerReadWaiters(failure);
    }
  }

  /// Chờ việc lưu, gỡ email liên hệ; còn cần phiên mới thì lấy lại phiên một lượt thay cho đọc tài khoản.
  Future<void> _refreshAfterRenew({required bool verify}) async {
    _verifyAfterRenew |= verify;
    if (_renewing) return;
    _renewing = true;
    final session = _session;
    RenewResult? result;
    do {
      await _contactEmail.changesDone();
      if (!mounted || session != _session) return;
      result = _contactEmail.holdsRefresh ? await _contactEmail.renew(restart: true) : null;
      if (!mounted || session != _session) return;
    } while (result is RenewPreempted);
    final readAgain = result == null || (_verifyAfterRenew && (_account?.contactEmailUnverified ?? false));
    _renewing = false;
    // Lượt này lỗi thì giữ yêu cầu: phía sau lấy lại được phiên thì [_verifyOnceRenewed] đọc.
    if (result is! RenewFailed) _verifyAfterRenew = false;
    switch (result) {
      case RenewFailed(:final failure):
        _answerReadWaiters(failure);
      case RenewEnded():
        break;
      case _ when readAgain:
        await _refresh();
      case _:
        _answerReadWaiters();
    }
  }

  /// Lần quay lại app trước đó chưa đọc được vì chưa lấy lại được phiên: giờ có phiên mới thì đọc một lần.
  void _verifyOnceRenewed() {
    if (_renewing || !_verifyAfterRenew) return;
    _verifyAfterRenew = false;
    if (_account?.contactEmailUnverified ?? false) _refresh();
  }

  /// Tài khoản trong phản hồi của email liên hệ. `false`: là tài khoản khác, đóng phiên.
  bool _useContactAccount(AuthAccount account) {
    if (_account case final current? when current.id != account.id) {
      _closeSession(expired: true, keepData: false);
      return false;
    }
    _useAccount(account);
    return true;
  }

  void _useAccount(AuthAccount account) {
    final keptId = _keptId;
    _keptId = null;
    setState(() {
      if (keptId != null && keptId != account.id) _wipe();
      _account = account;
      _phone = account.phoneNumber;
      _launch
        ..email = account.email ?? _launch.email
        ..google = account.signInMethods.contains(SignInMethod.google)
        ..verified = account.emailVerification == EmailVerificationStatus.verified ||
            account.emailVerification == EmailVerificationStatus.notRequired;
    });
    _persistence?.save(_launch);
  }

  /// 401 (phiên IdP không còn) thì hết phiên. 403 ACCOUNT_NOT_REGISTERED (tài khoản app chưa hoàn tất,
  /// mọi API khác cũng 403) thì về đăng nhập; đăng nhập lại tới trang Hoàn tất đăng ký (BUG-011).
  /// Giữa phiên, 403 không kèm câu hết phiên (TASK-018 Q7 b) và mở thẳng ô đăng nhập (TASK-175 Q3).
  /// `true` là lỗi phiên đã xử lý xong ở đây, nơi gọi không làm gì thêm.
  bool _endSessionOn(Failure failure, _Read read) {
    if (read == _Read.afterSignIn) return false;
    switch (failure) {
      case UnauthenticatedFailure() when _deletionUnclear:
        return true;
      case UnauthenticatedFailure():
        _closeSession(expired: true);
        return true;
      case ApiFailure(code: 'ACCOUNT_NOT_REGISTERED'):
        _closeSession(expired: read == _Read.launch, openLogin: read != _Read.launch);
        return true;
      default:
        return false;
    }
  }

  /// Gửi lại thư xác minh (RD-72d). Chuỗi lấy từ [source] vì app state nằm trên `MaterialApp`.
  Future<void> _resend(BuildContext source) async {
    final account = _account;
    if (_ending || _resending || _refreshing || account == null || !account.needsEmailVerification || account.isGoogleOnly) {
      return;
    }
    final email = account.email;
    if (email == null || email.isEmpty) return;
    final l = source.l10n;
    final session = _session;
    setState(() => _resending = true);
    final result = await widget.authRepository.resendVerificationEmail(idempotencyKey: _resendKey ??= generateUuidV7());
    if (!mounted || session != _session) return;
    setState(() => _resending = false);
    // Chưa rõ kết quả thì giữ key: lần bấm sau là cùng một thao tác (rule 04).
    final unsettled = switch (result) {
      Err(failure: OfflineFailure() || NetworkFailure() || ApiFailure(code: 'COMMON_IDEMPOTENCY_IN_PROGRESS')) => true,
      _ => false,
    };
    if (!unsettled) _resendKey = null;
    if (result case Err(:final failure) when _endSessionOn(failure, _Read.again)) return;
    if (result
        case Err(failure: ApiFailure(code: 'ACCOUNT_EMAIL_ALREADY_VERIFIED' || 'ACCOUNT_EMAIL_VERIFICATION_NOT_REQUIRED'))) {
      if (_refreshing) {
        _refreshAfterConflict = true;
      } else {
        _refresh();
      }
    }
    final message = switch (result) {
      Ok() => l.authVerificationResentTo(email),
      Err(failure: ApiFailure(code: 'ACCOUNT_EMAIL_ALREADY_VERIFIED')) => l.authEmailAlreadyVerified,
      Err(failure: ApiFailure(code: 'ACCOUNT_EMAIL_VERIFICATION_NOT_REQUIRED')) => null,
      Err(failure: ServerFailure(code: 'ACCOUNT_EMAIL_SEND_FAILED')) => l.authEmailSendFailed,
      Err(failure: ServerFailure(code: 'COMMON_SERVICE_UNAVAILABLE')) => l.commonServiceUnavailable,
      Err(failure: ApiFailure(code: 'COMMON_RATE_LIMITED')) => l.commonRateLimited,
      Err(failure: ApiFailure(code: 'COMMON_IDEMPOTENCY_IN_PROGRESS')) => l.commonIdempotencyInProgress,
      Err() => L10n.authResendFailed,
    };
    // Màn đã đóng hoặc đã bị che thì không hiện kết quả ở màn khác.
    if (message == null || !source.mounted || ModalRoute.of(source)?.isCurrent == false) return;
    _messengerKey.currentState
      ?..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Phiên sắp đóng: bỏ kết quả của các yêu cầu đang bay, kể cả `401`, và không gửi thêm.
  void _beginEnding() {
    setState(() {
      _ending = true;
      _session++;
      _refreshing = false;
      _resending = false;
      _refreshAfterConflict = false;
      _renewing = _verifyAfterRenew = false;
      _contactEmail.suspend();
    });
    _syncHome();
  }

  /// Phiên vẫn còn: chạy lại như thường. Làm mới token vì máy chủ có thể đã thu hồi token cũ.
  void _cancelEnding() {
    _contactEmail.resume();
    setState(() => _ending = false);
    _syncHome();
    _refresh();
  }

  /// Đăng xuất từ Cài đặt: về màn chào RD-71 a; chuyến đi trên máy chủ vẫn còn.
  Future<bool> _signOut() async {
    // Phiên đang đóng vì lý do khác: lần đó sẽ đưa về màn đăng nhập.
    if (_ending) return true;
    _beginEnding();
    // Phiên đang mở dở mà đăng xuất trước thì nó mở lại sau khi đã đăng xuất.
    await _contactEmail.openingDone();
    if (!mounted) return true;
    // Gỡ máy trước khi phiên đóng: sau đó không còn token để gọi `DELETE` (notification-api §2.5).
    await _pushRegistration.unregister();
    if (!mounted) return true;
    final result = await widget.authRepository.signOut();
    if (!mounted) return true;
    if (result is Err) {
      _cancelEnding();
      // Token vừa bị xoá: đăng ký lại ngay, không đợi lần mở app sau.
      unawaited(_pushRegistration.activate());
      return false;
    }
    _endSession(expired: false);
    return true;
  }

  /// Phiên đã đóng ở nơi khác (xoá tài khoản): chỉ còn dọn trên máy.
  void _endClosedSession() {
    unawaited(_pushRegistration.clearToken());
    _endSession(expired: false);
  }

  Future<Result<DateTime?>> _guardSessionEnd(Future<Result<DateTime?>> Function() run) async {
    const ended = Err<DateTime?>(UnauthenticatedFailure(code: 'AUTH_SESSION_REVOKED'));
    if (_ending) return ended;
    // Token cũ của phiên đã bị huỷ mà hết hạn thì `401` sẽ bị hiểu nhầm là đã xoá: có phiên mới rồi mới gọi xoá.
    // Chưa gọi xoá nên không bật `_deletionUnclear` (TASK-175 §6 mục 8).
    if (_contactEmail.holdsRefresh) {
      final session = _session;
      final failure = await _contactEmail.sessionReady();
      if (!mounted || _ending || session != _session) return ended;
      if (failure != null) return Err(failure);
    }
    _beginEnding();
    Result<DateTime?> result;
    try {
      result = await run();
    } catch (_) {
      // Lỗi bất ngờ: không để cờ và hộp thoại kẹt.
      result = const Err(ServerFailure());
    }
    // Xong thì màn Xoá tài khoản gọi `onSignOut`, cờ gỡ ở đó.
    if (result case Err(:final failure) when mounted) {
      // `401` ở chính lần xoá thì gọi lại cũng vậy (BUG-043); lỗi khác thì còn gọi lại được.
      _deletionUnclear = failure is! UnauthenticatedFailure;
      _cancelEnding();
    }
    return result;
  }

  /// Rời màn Xoá tài khoản khi chưa xoá xong: hỏi lại máy chủ, phiên mất thật thì về đăng nhập (BUG-044).
  void _leaveDeletion() {
    if (!_deletionUnclear) return;
    _deletionUnclear = false;
    _refresh();
  }

  /// Máy chủ không nhận phiên này nữa. Đóng Firebase xong mới mở màn đăng nhập, để không đóng nhầm phiên mới.
  Future<void> _closeSession({required bool expired, bool keepData = true, bool openLogin = false}) async {
    if (_ending) return;
    _beginEnding();
    unawaited(_pushRegistration.clearToken());
    // Đóng lỗi thì vẫn về đăng nhập: lần đăng nhập sau thay phiên cũ.
    await widget.authRepository.closeLocalSession();
    if (mounted) _endSession(expired: expired, keepData: keepData, openLogin: openLogin);
  }

  /// Thay dữ liệu trong máy bằng bản trống. Bản cũ không `dispose`: màn đang đóng còn có thể ghi vào sau khung hình.
  /// Không làm mới `tripManageRepositoryProvider`: khoá của nó theo [AppState] nên phiên sau có bản riêng, còn trang
  /// Tôi đang đóng thì đọc lại máy chủ khi phiên đã hết (BUG-041).
  void _wipe() {
    _appState = AppState();
    final container = ProviderScope.containerOf(context, listen: false);
    widget.debugHooks?.onSessionReset();
    void clear() => container
      ..invalidate(unclearSavesProvider)
      ..invalidate(itineraryNoticeProvider)
      ..invalidate(recentPlaceSearchesProvider)
      ..invalidate(tripDeletionControllerProvider);
    if (_stage == _Stage.auth) return clear();
    // Chờ Trang chủ gỡ khỏi cây rồi mới dọn.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) clear();
    });
  }

  /// Dọn phiên rồi về màn đăng nhập, giữ cờ đã xem hướng dẫn. [expired] thì màn đăng nhập
  /// kèm câu "Phiên đăng nhập đã hết hạn". [keepData] giữ dữ liệu trong máy và link chia sẻ chưa mở được tới lần đăng
  /// nhập sau.
  void _endSession({required bool expired, bool keepData = false, bool openLogin = false}) {
    final login = _account?.email ?? _launch.email ?? _phone;
    final phone = _account?.phoneNumber ?? _phone;
    final kept = keepData && login != null && login.isNotEmpty ? login : null;
    final keptId = kept == null ? null : _account?.id ?? _keptId;
    // Xét trước khi đóng các màn, chỉ link mới nhất: nó đã xong thì không lùi về link cũ còn mở bên dưới. Màn người dùng
    // đã bấm quay lại thì không còn `isActive`.
    final latest = _linkRoutes.entries.where((e) => e.key.isActive).lastOrNull?.value;
    if (keepData && latest != null && !latest.settled) _tripLink.giveBack(latest.token);
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    _messengerKey.currentState?.clearSnackBars();
    // Bản đang sửa hồ sơ chỉ sống trong phiên đăng nhập (TASK-016 FR-T016-3): đăng nhập lại không thấy bản cũ.
    final container = ProviderScope.containerOf(context, listen: false)
      ..invalidate(profileDraftProvider)
      ..invalidate(communitySessionProvider);
    // Số chưa đọc của tài khoản cũ (TASK-150 FR-T150-6), với mọi [keepData]: phiên hết hạn giữ dữ liệu nên `_wipe`
    // không chạy. Chờ Trang chủ gỡ khỏi cây, không thì provider dựng lại ngay và gọi máy chủ khi phiên đã đóng.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) container.invalidate(unreadCountControllerProvider);
    });
    container.read(planJobControllerProvider.notifier).endSession();
    // Gán thẳng, không báo người nghe: báo thì danh sách chuyến của màn đang đóng đọc lại máy chủ (BUG-041).
    _appState.running = null;
    setState(() {
      _ending = false;
      _keptLogin = kept;
      _keptId = keptId;
      _expiredPhone = expired ? phone : null;
      _openLogin = openLogin;
      if (kept == null) _wipe();
      _resetAccount();
      _launch
        ..clearAccountData()
        ..expired = expired;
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

  /// Số vừa đặt mật khẩu mới mà chưa vào được app (TASK-174 §6 mục 3). Chỉ nằm trong bộ nhớ, vào app thì bỏ.
  String? _signInAgainPhone;
  int _signInAgainCount = 0;

  void _forgotPassword(String email) => _push(ForgotPasswordScreen(
        initialEmail: email,
        repository: widget.authRepository,
        onBack: _pop,
        onLogin: () {
          _pop();
          _go(_Stage.auth);
        },
        onPasswordSet: (phone) {
          _pop();
          _rememberAccount(phone);
          _signIn();
          _messengerKey.currentState?.showSnackBar(const SnackBar(content: Text(L10n.authPasswordDoneTitle)));
        },
        onSignInAgain: (phone) {
          _pop();
          setState(() {
            _signInAgainPhone = phone;
            _signInAgainCount++;
          });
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
    WidgetsBinding.instance.removeObserver(this);
    _contactEmail.dispose();
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final debugHooks = widget.debugHooks;
    final dark = _launch.darkMode;
    // Lịch trình đọc repository nối backend của scope gốc (TASK-051), không còn scope con thay repository.
    return AppScope(
      state: _appState,
      child: LaunchScope(
        store: _launch,
        onChanged: _saveLaunch,
        onSignOut: _endClosedSession,
        signOut: _signOut,
        guardSessionEnd: _guardSessionEnd,
        onDeletionLeft: _leaveDeletion,
        child: LocationConsentSync(
          child: AccountScope(
            account: _account,
            phoneNumber: _phone,
            busy: _refreshing || _resending,
            resend: _resend,
            contactEmail: _contactEmail,
            // Bảng màu tĩnh đổi cùng khung hình với theme, không nội suy (BUG-030).
            child: AppPaletteHost(
              brightness: dark ? Brightness.dark : Brightness.light,
              child: MaterialApp(
                title: 'Travel Connect',
                debugShowCheckedModeBanner: false,
                locale: const Locale('vi'),
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                themeAnimationDuration: Duration.zero,
                scaffoldMessengerKey: _messengerKey,
                navigatorKey: _navigatorKey,
                navigatorObservers: debugHooks?.navigatorObservers ?? const [],
                // Mặc định cho màn không tự đặt: thiếu nó thì màu của màn có ảnh bìa vừa đóng dính lại.
                builder: (_, child) {
                  final body = child ?? const SizedBox.shrink();
                  return AnnotatedRegion<SystemUiOverlayStyle>(
                    value: SystemUiOverlayStyle(
                      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
                      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
                    ),
                    child: debugHooks == null ? body : debugHooks.wrap(body, navigatorKey: _navigatorKey),
                  );
                },
                home: switch (_stage) {
                  _Stage.loading => const Scaffold(body: SizedBox.shrink()),
                  // Nền ảnh tối ở cả hai giao diện.
                  _Stage.onboarding => AnnotatedRegion<SystemUiOverlayStyle>(
                      value: const SystemUiOverlayStyle(
                        statusBarIconBrightness: Brightness.light,
                        statusBarBrightness: Brightness.dark,
                      ),
                      child: IntroScreen(onFinish: _finishIntro, onSkip: _finishIntro),
                    ),
                  _Stage.auth => AuthScreen(
                      // Đổi khoá để màn dựng lại ở Đăng nhập với số điền sẵn.
                      key: ValueKey(_signInAgainCount),
                      initialPage: _openLogin ? AuthPage.login : AuthPage.welcome,
                      signInAgainPhone: _signInAgainPhone,
                      expiredPhone: _expiredPhone,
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

