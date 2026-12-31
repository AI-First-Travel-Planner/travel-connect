import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
// BUG-001: nhóm Đang đi / Sắp đi / Đã đi của RD-11 phải tính theo "hôm nay" tiêm được,
// không theo giờ máy, để test không đổi kết quả theo ngày chạy.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

import 'support/legacy_trip_overrides.dart';
import 'support/sample_plan.dart';

/// Chuyến 2 ngày: 20/12 và 21/12/2026.
final _start = DateTime(2026, 12, 20);

AppState _stateWithTrip() {
  final state = AppState();
  final draft = TripDraft(
    destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
    start: _start,
    end: _start.add(const Duration(days: 1)),
    people: 2,
  );
  final trip = state.addTrip(draft);
  state.savePlan(trip, samplePlan(draft).first);
  return state;
}

Future<void> _pump(WidgetTester tester, DateTime today) async {
  tester.view.physicalSize = const Size(2400, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    appRoot(
      remoteOverrides,
      child: withLegacyTrips(
        AppScope(
          state: _stateWithTrip(),
          child: MaterialApp(
            theme: AppTheme.light(),
            home: TripsScreen(today: today),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('BUG-001 · TripsScreen tiêm "hôm nay"', () {
    testWidgets('trước ngày bắt đầu: nhóm Sắp đi, thẻ có nút menu', (tester) async {
      await _pump(tester, DateTime(2026, 12, 10));

      // Sang chốt 31/12/2026 (BUG-060): vé có ô "Tình trạng", nên chữ có ở tiêu đề nhóm và trên vé.
      expect(find.text(L10n.tripsNext), findsNWidgets(2));
      expect(find.text(L10n.tripsGoing), findsNothing);
      expect(find.byIcon(Icons.more_vert), findsOneWidget);
    });

    testWidgets('đúng ngày bắt đầu: nhóm Đang đi, không có Sắp đi', (tester) async {
      await _pump(tester, _start);

      expect(find.text(L10n.tripsGoing), findsOneWidget);
      expect(find.text(L10n.tripsNext), findsNothing);
    });

    testWidgets('sau ngày kết thúc: nhóm Đã đi', (tester) async {
      await _pump(tester, DateTime(2026, 12, 23));

      expect(find.text(L10n.tripsPast), findsNWidgets(2));
      expect(find.text(L10n.tripsGoing), findsNothing);
    });
  });
}
