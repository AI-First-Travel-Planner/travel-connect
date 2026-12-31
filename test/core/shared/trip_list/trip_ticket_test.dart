// Nội dung vé một chuyến của mình (RD-11, RD-36).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_list/presentation/trip_ticket.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/core/widgets/ticket.dart';

TripSummary _trip({
  String? title = 'Vũng Tàu cuối tuần',
  String place = 'Vũng Tàu',
  String? start = '2020-12-26',
  String? end = '2020-12-27',
  int? days = 2,
  TripPhase? phase = TripPhase.past,
  ScheduleStatus? status = ScheduleStatus.saved,
}) =>
    TripSummary(
      id: 't',
      title: title,
      destinations: [TripDestinationRef(destinationId: 'd', name: place, order: 0)],
      startDate: start,
      endDate: end,
      calendarDays: days,
      phase: phase,
      scheduleStatus: status,
      membership: const TripMembership(status: MembershipStatus.active),
    );

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: SizedBox(width: 328, height: 240, child: Center(child: child)))),
    ));

void main() {
  testWidgets('tên khác nơi đến: ghi nơi đến, số ngày, ngày đi, tình trạng', (tester) async {
    await _pump(tester, TripTicket(trip: _trip(), onTap: () {}));

    expect(find.text('Vũng Tàu cuối tuần'), findsOneWidget);
    expect(find.text('Vũng Tàu'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('26/12/2020'), findsOneWidget);
    expect(find.text('Đã đi'), findsOneWidget);
  });

  testWidgets('ngày đi trong vòng 11 tháng thì không ghi năm, kể cả khi đã sang năm khác', (tester) async {
    String iso(DateTime d) => d.toIso8601String().substring(0, 10);
    final today = DateTime.now();
    // Luôn rơi vào năm khác: nửa đầu năm thì lùi, nửa sau thì tiến.
    final near = DateTime(today.year, today.month, today.day + (today.month > 6 ? 200 : -200));
    expect(near.year, isNot(today.year));
    await _pump(tester, TripTicket(trip: _trip(start: iso(near), end: iso(near)), onTap: () {}));
    // Sang chốt 31/12/2026 (BUG-060): ngày trên vé ghi đủ hai chữ số.
    String two(int n) => '$n'.padLeft(2, '0');
    expect(find.text('${two(near.day)}/${two(near.month)}'), findsOneWidget);
  });

  testWidgets('tên là nơi đến: dòng dưới ghi khoảng ngày, không lặp tên', (tester) async {
    await _pump(tester, TripTicket(trip: _trip(title: 'Vũng Tàu'), onTap: () {}));

    expect(find.text('Vũng Tàu'), findsOneWidget);
    expect(find.text('26/12 – 27/12/2020'), findsOneWidget);
  });

  testWidgets('BUG-060 · ngày trên vé ghi đủ hai chữ số', (tester) async {
    await _pump(tester, TripTicket(trip: _trip(title: 'Vũng Tàu', start: '2020-01-02', end: '2020-01-05'), onTap: () {}));

    expect(find.text('02/01 – 05/01/2020'), findsOneWidget);
    expect(find.text('02/01/2020'), findsOneWidget);
  });

  testWidgets('chưa có ngày: ghi "chưa xác định" một lần, ẩn số ngày và tình trạng chưa biết', (tester) async {
    for (final title in ['Vũng Tàu', 'Vũng Tàu cuối tuần']) {
      await _pump(
        tester,
        TripTicket(trip: _trip(title: title, start: null, end: null, days: null, phase: TripPhase.unknown), onTap: () {}),
      );
      expect(find.text('chưa xác định'), findsOneWidget, reason: title);
      expect(find.text('Ngày'), findsNothing);
      expect(find.text('Tình trạng'), findsNothing);
    }
  });

  testWidgets('chưa lưu lịch: ghi câu trạng thái, không ghi đã đi hay sắp đi', (tester) async {
    final trip = _trip(status: ScheduleStatus.planning);
    await _pump(tester, TripTicket(trip: trip, onTap: () {}));
    expect(find.text('AI đang lên lịch trình'), findsOneWidget);
    expect(find.text('Đã đi'), findsNothing);

    await _pump(tester, TripTicketTile(trip: trip, onTap: () {}));
    expect(find.text('AI đang lên lịch trình'), findsOneWidget);
  });

  testWidgets('vé đứng tóm tắt số ngày và tình trạng', (tester) async {
    await _pump(tester, TripTicketTile(trip: _trip(), onTap: () {}));
    expect(find.text('2 ngày · Đã đi'), findsOneWidget);
  });

  testWidgets('nơi chưa có ảnh hiện icon, không mượn ảnh nơi khác', (tester) async {
    await _pump(tester, TripTicket(trip: _trip(place: 'Côn Đảo'), onTap: () {}));
    expect(find.byType(PlacePhoto), findsNothing);
    expect(find.byType(TicketNoImage), findsOneWidget);

    await _pump(tester, TripTicket(trip: _trip(), onTap: () {}));
    expect(tester.widget<PlacePhoto>(find.byType(PlacePhoto)).name, 'vungtau');
  });
}
