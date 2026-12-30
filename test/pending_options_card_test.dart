import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary/presentation/detail_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary_options/data/mock_planner.dart';
import 'package:travel_connect/features/itinerary_options/presentation/pending_options_card.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

const _sizes = [Size(360, 800), Size(393, 852), Size(400, 650), Size(430, 932)];

DateTime get _start {
  final d = DateTime.now().add(const Duration(days: 7));
  return DateTime(d.year, d.month, d.day);
}

TripDraft _draft() => TripDraft(
      destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
      start: _start,
      end: _start.add(const Duration(days: 1)),
      people: 2,
    );

AppState _stateWithPending() {
  final state = AppState();
  final draft = _draft();
  final trip = state.addTrip(draft);
  final job = PlanningJob(draft: draft, trip: trip)
    ..options = MockPlanner.plan(draft)
    ..done = true;
  state.results = job;
  return state;
}

Widget _host(Widget child, AppState state, {ThemeData? theme, double scale = 1}) => AppScope(
      state: state,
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
  group('Thẻ lớn chờ chọn phương án (RD-01)', () {
    testWidgets('có job xong: hiện tiêu đề, giá, ngày và nút', (tester) async {
      final state = _stateWithPending();
      await _pumpAt(tester, const Size(393, 852), _host(const HomeScreen(), state));

      expect(find.byType(PendingOptionsCard), findsOneWidget);
      expect(find.text(L10n.optionsQuestion), findsOneWidget);
      expect(find.text(L10n.optionsViewDay), findsOneWidget);
      expect(find.text(L10n.optionsChoose), findsOneWidget);
      expect(find.text(L10n.optionsRedo), findsOneWidget);
    });

    testWidgets('đóng thẻ thì ẩn nhưng job vẫn còn', (tester) async {
      final state = _stateWithPending();
      await _pumpAt(tester, const Size(393, 852), _host(const HomeScreen(), state));

      await tester.tap(find.descendant(of: find.byType(PendingOptionsCard), matching: find.byIcon(Icons.close)));
      await tester.pumpAndSettle();

      expect(find.byType(PendingOptionsCard), findsNothing);
      expect(state.results, isNotNull);
    });

    testWidgets('Chọn: xác nhận rồi lưu lịch trình và ẩn thẻ', (tester) async {
      final state = _stateWithPending();
      final job = state.results!;
      await _pumpAt(tester, const Size(393, 852), _host(const HomeScreen(), state));

      await _tapAt(tester, find.text(L10n.optionsChoose));
      expect(find.textContaining(L10n.optionsPickTitle), findsOneWidget);
      await _tapAt(tester, find.text(L10n.optionsChoose).last);

      expect(job.trip.hasPlan, isTrue);
      expect(find.byType(PendingOptionsCard), findsNothing);
      expect(find.byType(ItineraryScreen), findsOneWidget);
      expect(find.text(L10n.optionsSaved), findsOneWidget);
    });

    testWidgets('Xem và chỉnh: mở chi tiết của phương án đang xem', (tester) async {
      final state = _stateWithPending();
      await _pumpAt(tester, const Size(393, 852), _host(const HomeScreen(), state));

      await _tapAt(tester, find.text(L10n.optionsViewDay));
      expect(find.byType(DetailScreen), findsOneWidget);
    });

    testWidgets('đổi phương án đang xem bằng chip', (tester) async {
      final state = _stateWithPending();
      final job = state.results!;
      await _pumpAt(tester, const Size(393, 852), _host(const HomeScreen(), state));

      final second = job.options[1].name;
      await tester.ensureVisible(find.text(second));
      await tester.pumpAndSettle();
      await tester.tap(find.text(second));
      await tester.pumpAndSettle();
      expect(find.textContaining(job.options[1].who), findsWidgets);
    });

    testWidgets('Chưa ưng: mở tấm mong muốn rồi quay lại màn chờ', (tester) async {
      final state = _stateWithPending();
      await _pumpAt(tester, const Size(393, 852), _host(const HomeScreen(), state));

      await _tapAt(tester, find.text(L10n.optionsRedo));
      expect(find.text(L10n.optionsWishTitle), findsOneWidget);
      expect(find.text(MockPlanner.wishes.first), findsOneWidget);
    });

    testWidgets('job đã chọn phương án xong không còn thẻ', (tester) async {
      final state = _stateWithPending();
      final job = state.results!;
      state.savePlan(job.trip, job.options.first);
      await _pumpAt(tester, const Size(393, 852), _host(const HomeScreen(), state));
      expect(find.byType(PendingOptionsCard), findsNothing);
    });

    for (final size in _sizes) {
      testWidgets('không tràn ở ${size.width.toInt()}x${size.height.toInt()}, tối, chữ 130%', (tester) async {
        final state = _stateWithPending();
        await _pumpAt(
          tester,
          size,
          _host(const HomeScreen(), state, theme: AppTheme.dark(), scale: 1.3),
        );
        expect(tester.takeException(), isNull);
        expect(find.byType(PendingOptionsCard), findsOneWidget);
      });
    }

    testWidgets('nút trên thẻ đủ 48dp', (tester) async {
      final state = _stateWithPending();
      await _pumpAt(tester, const Size(393, 852), _host(const HomeScreen(), state));
      for (final label in [L10n.optionsViewDay, L10n.optionsChoose]) {
        final rect = tester.getRect(find.widgetWithText(AppButton, label));
        expect(rect.height, greaterThanOrEqualTo(48));
      }
    });
  });
}
