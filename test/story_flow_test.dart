import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/story_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

const _sizes = [Size(360, 800), Size(393, 852), Size(400, 650), Size(430, 932)];

Widget _host(Widget child, {ThemeData? theme, double scale = 1, AppState? state}) => AppScope(
      state: state ?? AppState(),
      child: MaterialApp(
        theme: theme ?? AppTheme.light(),
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: child,
        ),
      ),
    );

Future<void> _pumpAt(WidgetTester tester, Size size, Widget child) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(child);
  await tester.pumpAndSettle();
}

Future<void> _tapAt(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('Kể cho AI nghe (RD-31n)', () {
    testWidgets('từ Chuyến đi của tôi mở màn kể chuyện', (tester) async {
      final state = AppState();
      state.addTrip(TripDraft());
      await _pumpAt(tester, const Size(393, 852), _host(const TripsScreen(), state: state));

      await _tapAt(tester, find.byType(FloatingActionButton));
      expect(find.text(L10n.tellAi), findsOneWidget);
      expect(find.text(L10n.fillInfo), findsOneWidget);
      await _tapAt(tester, find.text(L10n.tellAi));

      expect(find.byType(StoryScreen), findsOneWidget);
      expect(find.text(L10n.homeDays), findsOneWidget);
      expect(find.text(L10n.homePeople), findsOneWidget);
      expect(find.text(L10n.homeBudget), findsOneWidget);
    });

    testWidgets('bấm Lên lịch với AI mở màn chờ RD-61', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const StoryScreen()));

      await tester.enterText(find.byType(TextField), 'Hội An, đi chậm');
      await tester.pumpAndSettle();
      await _tapAt(tester, find.text(L10n.homePlan));

      expect(find.byType(TripInfoScreen), findsOneWidget);
      await _tapAt(tester, find.text(L10n.homePlan));
      expect(find.byType(PlanningScreen), findsOneWidget);
    });

    testWidgets('chưa kể gì thì nút Lên lịch bị khoá', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const StoryScreen()));
      final button = tester.widget<AppButton>(find.byType(AppButton));
      expect(button.onPressed, isNull);
    });

    for (final size in _sizes) {
      testWidgets('không tràn ở ${size.width.toInt()}x${size.height.toInt()}, tối, chữ 130%', (tester) async {
        await _pumpAt(tester, size, _host(const StoryScreen(), theme: AppTheme.dark(), scale: 1.3));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
