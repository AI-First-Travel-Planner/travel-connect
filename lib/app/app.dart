import 'package:flutter/material.dart';
import 'dart:async';

import 'app_state.dart';
import 'launch_persistence.dart';
import 'launch_store.dart';
import '../core/l10n/strings.dart';
import '../core/design_system/app_theme.dart';
import '../core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/features/auth/data/account_scope.dart';
import 'package:travel_connect/features/auth/data/account_service.dart';
import 'package:travel_connect/features/auth/data/deep_link_service.dart';
import 'package:travel_connect/features/auth/presentation/auth_screen.dart';
import 'package:travel_connect/features/auth/presentation/email_link_screen.dart';
import 'package:travel_connect/features/auth/presentation/forgot_password_screen.dart';
import 'package:travel_connect/features/auth/presentation/unverified_email_screen.dart';
import 'package:travel_connect/features/auth/presentation/verify_email_screen.dart';
import 'package:travel_connect/features/onboarding/presentation/intro_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

/// Điểm vào ứng dụng Travel Connect UI v2.
class TravelConnectApp extends StatefulWidget {
  const TravelConnectApp({super.key, this.launch, this.persistence, this.accounts});

  /// Trạng thái khởi động có sẵn (dùng cho test, preview).
  final LaunchStore? launch;

  /// Nơi lưu trạng thái khởi động; bỏ trống thì tự mở tệp dữ liệu của app.
  final LaunchPersistence? persistence;

  /// Tài khoản dùng cho test; bỏ trống thì tạo bộ tài khoản trong bộ nhớ.
  final LocalAccountService? accounts;

  @override
  State<TravelConnectApp> createState() => _TravelConnectAppState();
}

enum _Stage { loading, onboarding, auth, home }

class _TravelConnectAppState extends State<TravelConnectApp> {
  final _appState = AppState();
  late final _accounts = widget.accounts ?? LocalAccountService();
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _deepLinks = DeepLinkService();
  StreamSubscription<EmailDeepLink>? _linkSub;
  late LaunchStore _launch = widget.launch ?? LaunchStore();
  LaunchPersistence? _persistence;
  late bool _dark = _launch.darkMode;
  _Stage _stage = _Stage.loading;

  @override
  void initState() {
    super.initState();
    _prepare();
    _listenLinks();
  }

  EmailDeepLink? _pendingLink;

  Future<void> _listenLinks() async {
    final first = await _deepLinks.initialLink();
    if (!mounted) return;
    if (first != null) {
      _pendingLink = first;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final link = _pendingLink;
        _pendingLink = null;
        if (link != null && mounted) _openEmailLink(link);
      });
    }
    _linkSub = _deepLinks.links().listen((link) {
      if (mounted) _openEmailLink(link);
    });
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
    AppColors.apply(launch.darkMode ? Brightness.dark : Brightness.light);
    setState(() {
      _persistence = persistence;
      _launch = launch;
      _dark = launch.darkMode;
      _stage = _resolve(launch);
    });
  }

  _Stage _resolve(LaunchStore launch) {
    if (!launch.onboarded) return _Stage.onboarding;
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
  /// xác minh hay chưa.
  void _rememberAccount(String email) {
    final account = _accounts.account(email);
    _launch
      ..email = email
      ..google = account?.google ?? false
      ..verified = account?.verified ?? false;
    _persistence?.save(_launch);
  }

  /// Đăng xuất thật: xoá phiên, về màn chào RD-71 a; chuyến đi vẫn còn.
  void _signOut() {
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    _appState.resetMe();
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
    final dark = _launch.darkMode;
    final themeChanged = dark != _dark;
    _dark = dark;
    setState(() {});
    _persistence?.save(_launch);
    if (themeChanged) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        WidgetsBinding.instance.reassembleApplication();
      });
    }
  }

  void _notice(String text) {
    _messengerKey.currentState?.showSnackBar(SnackBar(content: Text(text)));
  }

  /// Màn phụ của nhánh xác thực (RD-72): đẩy chồng lên khung hiện tại.
  Future<void> _push(Widget screen) async {
    await _navigatorKey.currentState?.push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _pop() => _navigatorKey.currentState?.pop();

  void _forgotPassword() => _push(ForgotPasswordScreen(
        service: _accounts,
        onBack: _pop,
        onLogin: () {
          _pop();
          _go(_Stage.auth);
        },
        onGoogle: () {
          _pop();
          _signIn();
        },
        onUnverified: _unverifiedEmail,
        onOpenLink: _openEmailLink,
      ));

  void _unverifiedEmail(String email) {
    _push(UnverifiedEmailScreen(
      email: email,
      service: _accounts,
      onBack: _pop,
      onBackToVerification: _pop,
      onLogin: () {
        _pop();
        _go(_Stage.auth);
      },
    ));
  }

  void _openEmailLink(EmailDeepLink link) {
    _push(EmailLinkScreen(
      service: _accounts,
      token: link.token,
      kind: link.kind,
      onBackToApp: _pop,
      onLogin: () {
        _pop();
        _go(_Stage.auth);
      },
    )).then((_) => _syncVerified());
  }

  void _syncVerified() {
    final email = _launch.email;
    final account = email == null ? null : _accounts.account(email);
    if (account == null || !account.verified || _launch.verified) return;
    setState(() => _launch.verified = true);
    _persistence?.save(_launch);
  }

  void _verifyEmail(String email) {
    _notice('${L10n.authEmailSent} $email');
    _push(VerifyEmailScreen(
      email: email,
      service: _accounts,
      onContinue: _pop,
      onBackToLogin: _pop,
    ));
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    _deepLinks.dispose();
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = _launch.darkMode;
    AppColors.apply(dark ? Brightness.dark : Brightness.light);
    return AppScope(
      state: _appState,
      child: LaunchScope(
        store: _launch,
        onChanged: _saveLaunch,
        onSignOut: _signOut,
        child: AccountScope(
          service: _accounts,
          child: MaterialApp(
          title: 'Travel Connect',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          scaffoldMessengerKey: _messengerKey,
          navigatorKey: _navigatorKey,
          home: switch (_stage) {
            _Stage.loading => const Scaffold(body: SizedBox.shrink()),
            _Stage.onboarding => IntroScreen(onFinish: _finishIntro, onSkip: _finishIntro),
            _Stage.auth => AuthScreen(
                service: _accounts,
                sessionExpired: _launch.expired,
                onGoogle: _signIn,
                onLogin: _signIn,
                onAccount: _rememberAccount,
                onForgotPassword: _forgotPassword,
                onVerifyEmail: _verifyEmail,
                onTerms: () => _notice('Điều khoản sử dụng'),
                onPrivacy: () => _notice('Chính sách quyền riêng tư'),
              ),
            _Stage.home => const HomeScreen(),
          },
          ),
        ),
      ),
    );
  }
}

