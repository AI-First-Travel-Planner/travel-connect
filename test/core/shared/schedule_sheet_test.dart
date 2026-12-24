// TASK-032 · TC-11, TC-21: tấm "Thêm vào chuyến đi" (RD-63m, RD-18f) chọn ngày, giờ bắt đầu, thời lượng.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/shared/schedule/schedule_sheet.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

final _d1 = DateTime(2026, 12, 25);
final _d2 = DateTime(2026, 12, 26);

const _six = ['30 phút', '1 giờ', '1 giờ 30 phút', '2 giờ', '3 giờ', '4 giờ'];

final _submit = find.byKey(const ValueKey('schedule-submit'));

Future<List<ScheduleChoice>> _open(
  WidgetTester tester, {
  int? duration,
  bool hasHours = true,
  List<ScheduleDay>? days,
}) async {
  tester.view.physicalSize = const Size(2400, 3600);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final sent = <ScheduleChoice>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: ScheduleSheet(
          tripName: 'Hội An 2 ngày',
          placeName: 'Biển Mỹ Khê',
          durationMinutes: duration,
          hasOpeningHours: hasHours,
          days: days ?? [ScheduleDay(date: _d1, latestEnd: 10 * 60 + 20), ScheduleDay(date: _d2)],
          initialDate: _d1,
          onSubmit: (choice, _) async {
            sent.add(choice);
            return const ScheduleStep.stay();
          },
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return sent;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _chip(String label) => find.widgetWithText(AppChip, label);

AppChip _chipWidget(WidgetTester tester, String label) => tester.widget<AppChip>(_chip(label));

/// Chip ngày cũng là [AppChip]: chỉ lấy chip thời lượng.
List<String> _durationLabels(WidgetTester tester) => [
  for (final chip in tester.widgetList<AppChip>(find.byType(AppChip)))
    if (chip.label.endsWith('phút') || chip.label.endsWith('giờ')) chip.label,
];

String _start(WidgetTester tester) => tester.widget<Text>(find.byKey(const ValueKey('schedule-start'))).data!;

bool _enabled(WidgetTester tester) => tester.widget<AppButton>(_submit).onPressed != null;

Finder _later() => find.byTooltip(_vi.scheduleLater);

IconButton _button(WidgetTester tester, Finder tooltip) =>
    tester.widget<IconButton>(find.ancestor(of: tooltip, matching: find.byType(IconButton)).first);

void main() {
  testWidgets('TC-11, TC-21 (a): nơi thiếu thời lượng: sáu chip chưa chọn, nút khoá tới khi chọn', (tester) async {
    final sent = await _open(tester);

    expect(_durationLabels(tester), _six);
    for (final label in _six) {
      expect(_chipWidget(tester, label).selected, isFalse, reason: label);
    }
    expect(find.text(_vi.scheduleMissingDuration), findsOneWidget);
    expect(_enabled(tester), isFalse);
    expect(_start(tester), '10:30');
    expect(find.text('Chưa xác định ngày giờ'), findsNothing);
    expect(find.text(_vi.scheduleMissingHours), findsNothing);

    await _tap(tester, _chip('1 giờ'));
    expect(_enabled(tester), isTrue);
    await _tap(tester, _submit);

    final choice = sent.single;
    expect((choice.date, choice.startTime, choice.endTime, choice.durationMinutes), (_d1, 630, 690, 60));
  });

  testWidgets('TC-21 (b): nơi 40 phút: thêm đúng một chip, xếp sau "30 phút" và được chọn', (tester) async {
    await _open(tester, duration: 40);

    expect(_durationLabels(tester), ['30 phút', '40 phút', ..._six.skip(1)]);
    expect(_chipWidget(tester, '40 phút').selected, isTrue);
    expect(find.text(_vi.scheduleMissingDuration), findsNothing);
    expect(_enabled(tester), isTrue);
  });

  testWidgets('TC-21 (c): ngày kết thúc 22:50, nơi 60 phút: giờ 22:45, nút tiến khoá', (tester) async {
    await _open(tester, duration: 60, days: [ScheduleDay(date: _d1, latestEnd: 22 * 60 + 50)]);

    expect(_start(tester), '22:45');
    expect(_button(tester, _later()).onPressed, isNull);
  });

  testWidgets('TC-21 (d): thiếu thời lượng, ngày kết thúc 23:40: giờ 23:15, chỉ "30 phút" bấm được', (tester) async {
    await _open(tester, days: [ScheduleDay(date: _d1, latestEnd: 23 * 60 + 40)]);

    expect(_start(tester), '23:15');
    expect(_chipWidget(tester, '30 phút').onPressed, isNotNull);
    for (final label in _six.skip(1)) {
      expect(_chipWidget(tester, label).onPressed, isNull, reason: label);
    }
    expect(_button(tester, _later()).onPressed, isNull);
  });

  testWidgets('TC-21 (e): ngày trống: 09:00; nút lùi, tiến đổi 15 phút', (tester) async {
    await _open(tester, duration: 60, days: [ScheduleDay(date: _d1)]);

    expect(_start(tester), '09:00');
    await _tap(tester, _later());
    expect(_start(tester), '09:15');
    await _tap(tester, find.byTooltip(_vi.scheduleEarlier));
    await _tap(tester, find.byTooltip(_vi.scheduleEarlier));
    expect(_start(tester), '08:45');
  });

  testWidgets('TC-21 (f): đổi ngày: chưa chỉnh giờ thì tính lại, đã chỉnh thì giữ; chọn thời lượng không đổi giờ', (
    tester,
  ) async {
    await _open(
      tester,
      duration: 60,
      days: [ScheduleDay(date: _d1, latestEnd: 10 * 60 + 20), ScheduleDay(date: _d2, latestEnd: 15 * 60 + 5)],
    );
    final day1 = find.byKey(const ValueKey('schedule-day-0'));
    final day2 = find.byKey(const ValueKey('schedule-day-1'));

    expect(_start(tester), '10:30');
    await _tap(tester, day2);
    expect(_start(tester), '15:15');

    await _tap(tester, find.byTooltip(_vi.scheduleEarlier));
    expect(_start(tester), '15:00');
    await _tap(tester, day1);
    expect(_start(tester), '15:00');
    await _tap(tester, _chip('2 giờ'));
    expect(_start(tester), '15:00');
  });

  for (final adjusted in [false, true]) {
    testWidgets('FR-T032-5: ngày đang chọn biến mất, ${adjusted ? 'đã' : 'chưa'} chỉnh giờ', (tester) async {
      final days = ValueNotifier([
        ScheduleDay(date: _d1, latestEnd: 10 * 60 + 20),
        ScheduleDay(date: _d2, latestEnd: 15 * 60 + 5),
      ]);
      addTearDown(days.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: ValueListenableBuilder(
              valueListenable: days,
              builder: (_, value, _) => ScheduleSheet(
                tripName: 'Hội An 2 ngày',
                placeName: 'Biển Mỹ Khê',
                durationMinutes: 60,
                hasOpeningHours: true,
                days: value,
                initialDate: _d1,
                onSubmit: (_, _) async => const ScheduleStep.stay(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (adjusted) await _tap(tester, _later());

      days.value = [days.value[1]];
      await tester.pumpAndSettle();

      expect(_start(tester), adjusted ? '10:45' : '15:15');
    });
  }

  testWidgets('TC-21 (g): thẻ chuyến ghi tên chuyến và khoảng ngày', (tester) async {
    await _open(tester);

    expect(find.text(_vi.scheduleTrip), findsOneWidget);
    expect(find.text('Hội An 2 ngày'), findsOneWidget);
    expect(find.text('25/12 – 26/12/2026'), findsOneWidget);
    expect(find.text('Biển Mỹ Khê'), findsOneWidget);
  });

  testWidgets('TC-11: nơi thiếu giờ mở cửa: nhắc kiểm tra trước khi đi', (tester) async {
    await _open(tester, duration: 60, hasHours: false);

    expect(find.text(_vi.scheduleMissingHours), findsOneWidget);
  });

  testWidgets('rule 04: chip ngày, nút giờ, chip thời lượng, nút thêm ≥ 48dp; chữ 1.3 trên 360×640 không tràn', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(tester, hasHours: false);
    tester.view.physicalSize = const Size(1080, 1920);
    await tester.pumpAndSettle();

    for (final finder in [
      find.byKey(const ValueKey('schedule-day-0')),
      find.ancestor(of: _later(), matching: find.byType(IconButton)).first,
      _chip('1 giờ 30 phút'),
      _submit,
      find.ancestor(of: find.byTooltip(_vi.placeSheetClose), matching: find.byType(IconButton)).first,
    ]) {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      final size = tester.getSize(finder);
      expect(size.height, greaterThanOrEqualTo(48), reason: '$finder');
      expect(size.width, greaterThanOrEqualTo(48), reason: '$finder');
    }
    expect(tester.takeException(), isNull);
  });
}
