// BUG-012: Trang chủ chào bằng tên hiển thị (PRD AC-TK-01.6) và chạm ảnh đại diện hoặc lời chào mở tab Tài khoản.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/di/data_overrides.dart' show displayNameOverride;
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/my_profile.dart';
import 'package:travel_connect/features/profile/presentation/me_screen.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';
import '../../support/profile_scope.dart' show legacyTripOverride;

Future<void> _pumpHome(WidgetTester tester, FakeProfileRepository repo, {bool settle = true}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [profileRepositoryProvider.overrideWithValue(repo), displayNameOverride, legacyTripOverride],
      retry: (_, _) => null,
      child: AppScope(
        state: state,
        child: MaterialApp(theme: AppTheme.light(), home: const HomeScreen()),
      ),
    ),
  );
  settle ? await tester.pumpAndSettle() : await tester.pump();
}

void main() {
  group('BUG-012 lời chào ở Trang chủ', () {
    testWidgets('có tên hiển thị thì chào "Chào {tên}"', (tester) async {
      await _pumpHome(tester, FakeProfileRepository());

      expect(find.text('Chào Hoài An'), findsOneWidget);
      expect(find.text(L10n.homeGreetingYou), findsNothing);
    });

    testWidgets('đang tải hồ sơ thì giữ "Chào bạn", tải xong đổi sang tên', (tester) async {
      final gate = Completer<void>();
      final repo = FakeProfileRepository()..fetchGate = gate;
      await _pumpHome(tester, repo, settle: false);
      expect(find.text(L10n.homeGreetingYou), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Chào Hoài An'), findsOneWidget);
    });

    testWidgets('lỗi tải hồ sơ thì giữ "Chào bạn"', (tester) async {
      final repo = FakeProfileRepository()..fetchFailure = const NetworkFailure();
      await _pumpHome(tester, repo);

      expect(find.text(L10n.homeGreetingYou), findsOneWidget);
    });

    testWidgets('chưa đặt tên (null) hoặc tên toàn dấu cách thì giữ "Chào bạn"', (tester) async {
      for (final name in <String?>[null, '   ']) {
        final repo = FakeProfileRepository(
          profile: MyProfile(accountId: FakeProfileRepository.demoAccountId, displayName: name),
        );
        await _pumpHome(tester, repo);
        expect(find.text(L10n.homeGreetingYou), findsOneWidget, reason: 'displayName = $name');
      }
    });

    testWidgets('tên dài không làm tràn hàng đầu trang', (tester) async {
      final repo = FakeProfileRepository(
        profile: MyProfile(accountId: FakeProfileRepository.demoAccountId, displayName: 'Nguyễn Thị Hoàng Thuỳ Linh ' * 4),
      );
      await _pumpHome(tester, repo);

      expect(tester.takeException(), isNull);
    });

    testWidgets('màn rộng 360dp thì tên ngắn hiện đủ, không bị cắt "…"', (tester) async {
      final repo = FakeProfileRepository(
        profile: MyProfile(accountId: FakeProfileRepository.demoAccountId, displayName: 'QA Tester'),
      );
      await _pumpHome(tester, repo);

      final paragraph = tester.renderObject<RenderParagraph>(find.text('Chào QA Tester'));
      expect(paragraph.didExceedMaxLines, isFalse);
    });

    testWidgets('chạm lời chào mở tab Tài khoản', (tester) async {
      await _pumpHome(tester, FakeProfileRepository());

      await tester.tap(find.text('Chào Hoài An'));
      await tester.pumpAndSettle();

      expect(find.byType(MeScreen), findsOneWidget);
    });

    testWidgets('chạm ảnh đại diện mở tab Tài khoản', (tester) async {
      await _pumpHome(tester, FakeProfileRepository());

      await tester.tap(find.byIcon(Icons.person).first);
      await tester.pumpAndSettle();

      expect(find.byType(MeScreen), findsOneWidget);
    });
  });
}
