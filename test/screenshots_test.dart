import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/theme/app_theme.dart';
import 'package:travel_connect/features/auth/presentation/register_screen.dart';
import 'package:travel_connect/features/auth/presentation/verified_email_screen.dart';
import 'package:travel_connect/features/auth/presentation/verify_email_screen.dart';

/// Render màn hình thành ảnh PNG (golden) để xem trước giao diện.
///
/// Chạy: flutter test test/screenshots_test.dart --update-goldens
/// Ảnh được ghi vào test/goldens/.
Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final bytes = File(path).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    const fonts = 'C:/src/flutter/bin/cache/artifacts/material_fonts';
    await _loadFont('Roboto', [
      '$fonts/roboto-regular.ttf',
      '$fonts/roboto-medium.ttf',
      '$fonts/roboto-bold.ttf',
    ]);
    await _loadFont('MaterialIcons', ['$fonts/materialicons-regular.otf']);
  });

  Future<void> capture(
    WidgetTester tester, {
    required Size size,
    required String name,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const RegisterScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  testWidgets('Screen 10 ở 393x852', (tester) async {
    await capture(
      tester,
      size: const Size(393, 852),
      name: 'screen10-393x852',
    );
  });

  testWidgets('Screen 10 ở 400x626', (tester) async {
    await capture(
      tester,
      size: const Size(400, 626),
      name: 'screen10-400x626',
    );
  });

  testWidgets('Screen 17 ở 393x852', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const VerifyEmailScreen(email: 'an@example.com'),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/screen17-393x852.png'),
    );
  });

  testWidgets('Screen 41 ở 393x852', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const VerifiedEmailScreen(email: 'an@example.com'),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/screen41-393x852.png'),
    );
  });
}
