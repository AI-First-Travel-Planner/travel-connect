import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/home/presentation/home_screen.dart';

void main() {
  runApp(const TravelConnectApp());
}

class TravelConnectApp extends StatelessWidget {
  const TravelConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Preview trực tiếp: thêm ?screen=home vào URL (mock, chưa nối API).
    // Chấp nhận thêm dạng fragment #home trong bản debug web.
    final startHome =
        Uri.base.queryParameters['screen'] == 'home' ||
        Uri.base.fragment.contains('home');

    return MaterialApp(
      title: 'AI Travel Planner',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: startHome
          ? const HomeScreen()
          : Builder(
              builder: (context) => LoginScreen(
                onLoginSuccess: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      settings: const RouteSettings(name: HomeScreen.routeName),
                      builder: (_) => const HomeScreen(),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
