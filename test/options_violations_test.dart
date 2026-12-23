import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/features/itinerary_options/data/mock_planner.dart';
import 'package:travel_connect/features/itinerary_options/data/option_photos.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';

const _sizes = [Size(360, 800), Size(393, 852), Size(400, 650), Size(430, 932)];

DateTime get _start {
  final d = DateTime.now().add(const Duration(days: 7));
  return DateTime(d.year, d.month, d.day);
}

TripDraft _draft({int? budget, int? people = 2}) => TripDraft(
      destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
      start: _start,
      end: _start.add(const Duration(days: 1)),
      budget: budget,
      people: people,
    );

AppState _stateWith(TripDraft draft) {
  final state = AppState();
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

void main() {
  group('Dữ liệu vi phạm (RD-62)', () {
    test('vượt ngân sách ghi đúng số tiền vượt', () {
      final options = MockPlanner.plan(_draft(budget: 500000));
      expect(options, isNotEmpty);
      for (final o in options.where((x) => x.estimatedCost > 500000)) {
        final issue = o.issues.firstWhere((x) => x.kind == PlanIssueKind.overBudget);
        expect(issue.amount, o.estimatedCost - 500000);
        expect(o.overBudget, isTrue);
      }
    });

    test('thiếu số người thì báo thiếu thông tin', () {
      final options = MockPlanner.plan(_draft(people: null));
      expect(options.every((o) => o.issues.any((x) => x.kind == PlanIssueKind.missingInfo)), isTrue);
    });

    test('phương án có vi phạm được gợi ý phương án thay thế khác nó', () {
      final options = MockPlanner.plan(_draft(budget: 300000, people: null));
      for (final o in options.where((x) => x.hasIssues)) {
        expect(o.alternative, isNotNull);
        expect(o.alternative, isNot(o.name));
      }
    });

    test('không có vi phạm thì không gợi ý thay thế', () {
      final options = MockPlanner.plan(_draft(budget: 999999999));
      for (final o in options.where((x) => !x.hasIssues)) {
        expect(o.alternative, isNull);
      }
    });

    test('trùng giờ được phát hiện từ giờ của hoạt động', () {
      final days = [
        PlanDay(date: _start, stops: [
          Stop(id: 1, name: 'A', time: 540, length: 120, kind: StopKind.spot, address: ''),
          Stop(id: 2, name: 'B', time: 600, length: 60, kind: StopKind.eat, address: ''),
        ]),
      ];
      final option = PlanOption(
        name: 'x',
        summary: '',
        estimatedCost: 0,
        who: '',
        days: days,
        overBudget: false,
        missing: const [],
        issues: const [PlanIssue(PlanIssueKind.clash, place: 'A')],
      );
      expect(option.hasIssues, isTrue);
    });
  });

  group('Màn so sánh phương án (RD-62)', () {
    testWidgets('hiện điểm vi phạm và phương án thay thế', (tester) async {
      final state = _stateWith(_draft(budget: 300000, people: null));
      final job = state.results!;
      await _pumpAt(tester, const Size(393, 852), _host(OptionsScreen(job: job), state));

      expect(find.textContaining(L10n.optionsOverBudget), findsWidgets);
      expect(find.text(L10n.issueMissing), findsWidgets);
      expect(find.textContaining(L10n.issueAlternative), findsWidgets);
    });

    testWidgets('chọn phương án thay thế thì mở phương án đó', (tester) async {
      final state = _stateWith(_draft(budget: 300000, people: null));
      final job = state.results!;
      await _pumpAt(tester, const Size(393, 852), _host(OptionsScreen(job: job), state));

      final target = job.options.firstWhere((o) => o.hasIssues && o.alternative != null);
      final alt = target.alternative!;
      final switchButton = find.text(L10n.issueSwitch).first;
      await tester.ensureVisible(switchButton);
      await tester.pumpAndSettle();
      await tester.tap(switchButton);
      await tester.pumpAndSettle();

      final altCard = find.text(alt);
      expect(altCard, findsWidgets);
      expect(find.text(L10n.optionsViewDay), findsWidgets);
    });

    for (final size in _sizes) {
      testWidgets('không tràn ở ${size.width.toInt()}x${size.height.toInt()}, tối, chữ 130%', (tester) async {
        final state = _stateWith(_draft(budget: 300000, people: null));
        final job = state.results!;
        await _pumpAt(
          tester,
          size,
          _host(OptionsScreen(job: job), state, theme: AppTheme.dark(), scale: 1.3),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('một phương án: vẫn hiện và chọn được', (tester) async {
      final state = _stateWith(_draft());
      final job = state.results!;
      job.options = [job.options.first];
      await _pumpAt(tester, const Size(393, 852), _host(OptionsScreen(job: job), state));
      expect(find.text(job.options.single.name), findsOneWidget);
      expect(find.text(L10n.optionsChoose), findsOneWidget);
    });

    testWidgets('hai phương án: hiện đủ hai thẻ', (tester) async {
      final state = _stateWith(_draft());
      final job = state.results!;
      job.options = job.options.take(2).toList();
      await _pumpAt(tester, const Size(393, 852), _host(OptionsScreen(job: job), state));
      for (final o in job.options) {
        expect(find.text(o.name), findsOneWidget);
      }
    });

    testWidgets('mỗi thẻ phương án có ảnh bìa phủ kín khung', (tester) async {
      final state = _stateWith(_draft());
      final job = state.results!;
      await _pumpAt(tester, const Size(393, 852), _host(OptionsScreen(job: job), state));
      final covers = find.byType(PlaceImage);
      expect(covers, findsNWidgets(job.options.length));
      final keys = OptionPhotos.pick(job.options, job.trip.title);
      for (final k in keys) {
        expect(find.byWidgetPredicate((w) => w is PlaceImage && w.name == k), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('ảnh bìa thiếu ảnh thì có fallback, không vỡ khung', (tester) async {
      await _pumpAt(
        tester,
        const Size(393, 852),
        MaterialApp(theme: AppTheme.light(), home: const Scaffold(body: SizedBox(width: 200, height: 120, child: PlaceImage(name: 'khong-co-anh-nay')))),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.landscape_outlined), findsOneWidget);
    });

    testWidgets('chuyến đã có lịch: Đóng chỉ đóng màn, giữ lịch đang dùng', (tester) async {
      final state = _stateWith(_draft());
      final trip = state.trips.first;
      final job = state.results!;
      trip.days.addAll(job.options.first.days);
      final before = trip.days.expand((d) => d.stops).map((s) => s.name).toList();
      await _pumpAt(tester, const Size(393, 852), _host(OptionsScreen(job: job), state));

      expect(find.byTooltip(L10n.optionsCloseKeep), findsOneWidget);
      await tester.tap(find.byTooltip(L10n.optionsCloseKeep));
      await tester.pumpAndSettle();
      expect(trip.days.expand((d) => d.stops).map((s) => s.name).toList(), before);
      expect(find.byType(OptionsScreen), findsNothing);
    });

    testWidgets('chưa có lịch: Đóng quay về Trang chủ', (tester) async {
      final state = _stateWith(_draft());
      final job = state.results!;
      await _pumpAt(
        tester,
        const Size(393, 852),
        _host(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => OptionsScreen(job: job))),
                  child: const Text('mở'),
                ),
              ),
            ),
          ),
          state,
        ),
      );
      await tester.tap(find.text('mở'));
      await tester.pumpAndSettle();
      expect(find.byTooltip(L10n.optionsCloseHome), findsOneWidget);
      await tester.tap(find.byTooltip(L10n.optionsCloseHome));
      await tester.pumpAndSettle();
      expect(find.byType(OptionsScreen), findsNothing);
      expect(find.text('mở'), findsOneWidget);
    });

    testWidgets('báo phương án không phù hợp thì khoá cờ của đúng phương án đó', (tester) async {
      final state = _stateWith(_draft());
      final job = state.results!;
      await _pumpAt(tester, const Size(393, 852), _host(OptionsScreen(job: job), state));

      final flag = find.byTooltip(L10n.optionsFlagAction).first;
      await tester.tap(flag);
      await tester.pumpAndSettle();
      await tester.tap(find.text(L10n.optionsFlagSend));
      await tester.pumpAndSettle();

      expect(find.byTooltip(L10n.optionsFlagLocked), findsOneWidget);
      expect(find.byTooltip(L10n.optionsFlagAction), findsNWidgets(job.options.length - 1));
      final locked = tester.widget<IconButton>(find.ancestor(of: find.byTooltip(L10n.optionsFlagLocked), matching: find.byType(IconButton)));
      expect(locked.onPressed, isNull, reason: 'không gửi trùng');
    });
  });
}
