// BUG-016: dòng mời thêm giới thiệu không bị cắt, kể cả khi cỡ chữ hệ thống 130% (rule 04, mục Accessibility).

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/my_profile.dart';
import 'package:travel_connect/features/profile/presentation/me_screen.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';

import '../../../support/profile_scope.dart' show legacyTripOverride;

Future<void> _pump(WidgetTester tester, double textScale) async {
  tester.view.physicalSize = const Size(720, 1600);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(
          FakeProfileRepository(profile: const MyProfile(accountId: '01900000-0000-7000-8000-0000000a0003')),
        ),
        legacyTripOverride,
      ],
      retry: (_, _) => null,
      child: AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const MeScreen(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final scale in [1.0, 1.3]) {
    testWidgets('BUG-016: chữ mời thêm giới thiệu hiện đủ các dòng ở cỡ chữ ${(scale * 100).round()}%', (tester) async {
      await _pump(tester, scale);

      final finder = find.text(L10n.meAddBio);
      expect(finder, findsOneWidget);
      final paragraph = tester.renderObject<RenderParagraph>(finder);
      final box = tester.getSize(finder);

      // Chiều cao tự nhiên của đoạn chữ khi dàn đúng bề ngang đang có.
      final natural = TextPainter(
        text: paragraph.text,
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.linear(scale),
      )..layout(maxWidth: box.width);

      expect(
        box.height,
        greaterThanOrEqualTo(natural.height - 0.5),
        reason: 'chữ bị cắt: ${box.height} < ${natural.height}',
      );
      expect(tester.takeException(), isNull);
    });
  }
}
