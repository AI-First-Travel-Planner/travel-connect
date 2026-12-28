// Trang chủ theo artboard RD-01 (journal 2026-12-23-rd-01-trang-chu-theo-artboard.md, AC 1–4).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/shell/placeholder_screen.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';
import '../../support/profile_scope.dart' show legacyTripsAt;

Future<AppState> _pumpHome(WidgetTester tester, {void Function(AppState)? seed}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState();
  seed?.call(state);
  addTearDown(state.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [profileRepositoryProvider.overrideWithValue(FakeProfileRepository()), legacyTripsAt(DateTime(2026, 12, 1))],
      retry: (_, _) => null,
      child: AppScope(
        state: state,
        child: MaterialApp(theme: AppTheme.light(), home: const HomeScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return state;
}

void main() {
  group('RD-01 đầu trang', () {
    testWidgets('AC1: có nút "Hỏi La Cà" kèm hình La Cà xách vali', (tester) async {
      await _pumpHome(tester);

      expect(find.text(L10n.homeAskAi), findsOneWidget);
      final vali = find.byWidgetPredicate(
        (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/mascot/la_ca_vali.png',
      );
      expect(vali, findsOneWidget);
    });

    testWidgets('AC1: ảnh đại diện 44dp', (tester) async {
      await _pumpHome(tester);

      final avatar = find.ancestor(of: find.byIcon(Icons.person).first, matching: find.byType(Container)).first;
      expect(tester.getSize(avatar), const Size(44, 44));
    });

    // TASK-121 TC-T121-18 thay kỳ vọng "mở màn chờ RD-28" (§11 Q1, Sang duyệt 27/12).
    testWidgets('AC2: bấm "Hỏi La Cà" mở RD-28 hỏi chung', (tester) async {
      await _pumpHome(tester);

      await tester.tap(find.text(L10n.homeAskAi));
      await tester.pumpAndSettle();

      final screen = tester.widget<AssistantScreen>(find.byType(AssistantScreen));
      expect(screen.tripId, isNull);
      expect(find.byType(PlaceholderScreen), findsNothing);
    });
  });

  group('RD-01 Chuyến của bạn', () {
    void seedTrip(AppState state) => state.addTrip(TripDraft(
          destinations: const [Destination(name: 'Huế', province: 'Huế')],
          start: DateTime(2026, 12, 20),
          end: DateTime(2026, 12, 22),
        ));

    testWidgets('AC3: tiêu đề có nút mũi tên "Chuyến đi của tôi", không còn nút chữ', (tester) async {
      await _pumpHome(tester, seed: seedTrip);

      expect(find.byTooltip(L10n.homeSeeTrips), findsOneWidget);
      expect(find.text(L10n.homeSeeTrips), findsNothing);
    });

    testWidgets('AC4: dòng chuyến hiện "{điểm đến}, {n} ngày" và trạng thái, không hiện khoảng ngày', (tester) async {
      await _pumpHome(tester, seed: seedTrip);

      expect(find.text('Huế, 3 ngày'), findsOneWidget);
      expect(find.text(L10n.tripIdle), findsOneWidget);
      expect(find.textContaining('20/12'), findsNothing);
    });
  });
}
