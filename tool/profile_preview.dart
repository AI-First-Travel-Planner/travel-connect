// Entrypoint xem trước tạm cho Hồ sơ du lịch (RD-73), KHÔNG nằm trong code sản phẩm.
// Chạy: flutter run -d chrome --target tool/profile_preview.dart
// Trạng thái "đã điền": thêm --dart-define=PREFILL=true
import 'package:flutter/material.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/features/profile/presentation/profile_screen.dart';

void main() {
  const prefilled = bool.fromEnvironment('PREFILL');
  final state = AppState();
  if (prefilled) {
    state.profile
      ..likes.addAll({0, 2, 6})
      ..style = 1
      ..far.addAll({0, 1})
      ..near.add(1)
      ..money = 5000000
      ..age = 28;
  }
  runApp(AppScope(
    state: state,
    child: MaterialApp(
      title: 'RD-73 preview',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const ProfileScreen(),
    ),
  ));
}
