import 'package:flutter/material.dart';

import 'app_state.dart';
import 'launch_persistence.dart';
import 'launch_store.dart';
import '../core/theme/app_theme.dart';
import 'package:travel_connect/features/auth/presentation/auth_screen.dart';
import 'package:travel_connect/features/onboarding/presentation/intro_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

/// Điểm vào ứng dụng Travel Connect UI v2.
class TravelConnectApp extends StatefulWidget {
  const TravelConnectApp({super.key, this.launch, this.persistence});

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
      _stage = _resolve(_launch);
      return;
    }
    final persistence = widget.persistence ?? await LaunchPersistence.open();
    final launch = await persistence.load();
    if (!mounted) return;
    setState(() {
      _persistence = persistence;
      _launch = launch;
      _stage = _resolve(launch);
    });
  }

  _Stage _resolve(LaunchStore launch) {
    if (!launch.onboarded) return _Stage.onboarding;
    if (!launch.signedIn) return _Stage.auth;
    return _Stage.home;
  }

  void _go(_Stage stage, {bool onboarded = false, bool signedIn = false}) {
    setState(() {
      if (onboarded) _launch.onboarded = true;
      if (signedIn) _launch.signedIn = true;
      _stage = stage;
    });
    _persistence?.save(_launch);
  }

  void _finishIntro() => _go(_Stage.auth, onboarded: true);

  void _signIn() => _go(_Stage.home, signedIn: true);

  void _notice(String text) {
    _messengerKey.currentState?.showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _appState,
      child: LaunchScope(
        store: _launch,
        child: MaterialApp(
          title: 'Travel Connect',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          scaffoldMessengerKey: _messengerKey,
          home: switch (_stage) {
            _Stage.loading => const Scaffold(body: SizedBox.shrink()),
            _Stage.onboarding => IntroScreen(onFinish: _finishIntro, onSkip: _finishIntro),
            _Stage.auth => AuthScreen(
                onGoogle: _signIn,
                onLogin: _signIn,
                onForgotPassword: () => _notice('Quên mật khẩu: chuyển RD-72.'),
                onVerifyEmail: (email) => _notice('Đã gửi email xác minh tới $email'),
                onTerms: () => _notice('Điều khoản sử dụng'),
                onPrivacy: () => _notice('Chính sách quyền riêng tư'),
              ),
            _Stage.home => const HomeScreen(),
          },
        ),
      ),
    );
  }
}

