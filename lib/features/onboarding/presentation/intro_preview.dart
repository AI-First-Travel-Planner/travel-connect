import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'intro_screen.dart';

void main() {
  final messenger = GlobalKey<ScaffoldMessengerState>();
  final notice = (String text) => messenger.currentState?.showSnackBar(SnackBar(content: Text(text)));

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      scaffoldMessengerKey: messenger,
      home: IntroScreen(
        onFinish: () => notice('RD-70 xong: mở RD-71 (chưa xây).'),
        onSkip: () => notice('RD-70 bỏ qua: mở RD-71 (chưa xây).'),
      ),
    ),
  );
}
