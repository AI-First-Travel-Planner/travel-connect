import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/widgets/app_mascot.dart';
import 'package:travel_connect/features/assistant/data/assistant_data.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';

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

Future<void> _ask(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
  await tester.tap(find.byTooltip(L10n.askSend));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pumpAndSettle();
}

void main() {
  group('Trợ lý La Cà (RD-28)', () {
    testWidgets('mở từ Trang chủ hiện lời chào và gợi ý bắt đầu', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen()));

      expect(find.text(L10n.askHiHome), findsOneWidget);
      expect(find.text(L10n.askStartWeekend), findsOneWidget);
      expect(find.text(L10n.askStartSea), findsOneWidget);
      expect(find.text(L10n.askStartPhoto), findsOneWidget);
      expect(find.text(L10n.askLeft(AssistantData.maxTurns)), findsOneWidget);
    });

    testWidgets('mascot và tiêu đề trạng thái trống canh giữa', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen()));
      final width = tester.getSize(find.byType(Scaffold)).width;
      final mascot = tester.getRect(find.byType(AppMascot).last);
      final title = tester.getRect(find.text(L10n.askHiHome));
      expect(mascot.center.dx, moreOrLessEquals(width / 2, epsilon: 1));
      expect(title.center.dx, moreOrLessEquals(width / 2, epsilon: 1));
      expect(mascot.top, lessThan(title.top));
    });

    testWidgets('gợi ý nhanh là thẻ trắng bo góc, không viền xanh, icon xanh', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen()));
      final material = tester.widget<Material>(
        find.ancestor(of: find.text(L10n.askStartWeekend), matching: find.byType(Material)).first,
      );
      expect(material.color, AppColors.surface);
      expect(material.shape, isNull, reason: 'thẻ gợi ý có viền');
      final icon = tester.widget<Icon>(find.byIcon(Icons.explore_outlined).first);
      expect(icon.color, AppColors.primary);
      final rect = tester.getRect(find.ancestor(of: find.text(L10n.askStartWeekend), matching: find.byType(InkWell)).first);
      expect(rect.height, greaterThanOrEqualTo(48));
    });

    testWidgets('header có mũi tên xổ xuống mở sheet 28h', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen()));
      expect(find.byIcon(Icons.keyboard_arrow_down), findsOneWidget);
      await tester.tap(find.byIcon(Icons.keyboard_arrow_down));
      await tester.pumpAndSettle();
      expect(find.text(L10n.askSettings), findsOneWidget);
      expect(find.text(L10n.askRememberTitle), findsOneWidget);
      expect(find.textContaining('20'), findsWidgets);
    });

    testWidgets('thanh nhập liền: icon ảnh, ô nhập, nút gửi cùng một khung', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen()));
      final box = tester.getRect(find.byKey(const ValueKey('askComposer')));
      final pic = tester.getRect(find.byTooltip(L10n.askPic));
      final field = tester.getRect(find.byType(TextField));
      final send = tester.getRect(find.byTooltip(L10n.askSend));
      for (final r in [pic, field, send]) {
        expect(r.left, greaterThanOrEqualTo(box.left));
        expect(r.right, lessThanOrEqualTo(box.right));
        expect(r.top, greaterThanOrEqualTo(box.top));
        expect(r.bottom, lessThanOrEqualTo(box.bottom));
      }
      expect(pic.right, lessThanOrEqualTo(field.left));
      expect(field.right, lessThanOrEqualTo(send.left));
      expect(pic.width, greaterThanOrEqualTo(48));
      expect(pic.height, greaterThanOrEqualTo(48));
      expect(send.width, greaterThanOrEqualTo(48));
      expect(send.height, greaterThanOrEqualTo(48));
    });

    testWidgets('nút gửi mờ khi trống, xanh khi có chữ', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen()));
      IconButton send() => tester.widget<IconButton>(find.ancestor(of: find.byIcon(Icons.send), matching: find.byType(IconButton)));
      expect(send().onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'xin chào');
      await tester.pump();
      expect(send().onPressed, isNotNull);
    });

    testWidgets('hỏi gợi ý nơi đi thì trả lời, hiện thẻ nơi và trừ lượt', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen()));
      await _ask(tester, L10n.askStartWeekend);

      expect(find.text(L10n.askAnyIntro), findsOneWidget);
      expect(find.text('Đà Lạt'), findsOneWidget);
      expect(find.text(L10n.askLeft(AssistantData.maxTurns - 1)), findsOneWidget);
    });

    testWidgets('đang chờ trả lời thì hiện trạng thái đang nghĩ', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen()));
      await tester.enterText(find.byType(TextField), L10n.askStartSea);
      await tester.pump();
      await tester.tap(find.byTooltip(L10n.askSend));
      await tester.pump();

      expect(find.text(L10n.askThinking), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pumpAndSettle();
      expect(find.text(L10n.askThinking), findsNothing);
    });

    testWidgets('bong bóng La Cà trắng canh trái, người dùng canh phải khi gửi', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen()));
      await _ask(tester, L10n.askStartWeekend);
      final width = tester.getSize(find.byType(Scaffold)).width;
      final la = tester.getRect(find.text(L10n.askAnyIntro));
      expect(la.center.dx, lessThan(width / 2));
      final laBox = tester.widget<Container>(
        find.ancestor(of: find.text(L10n.askAnyIntro), matching: find.byType(Container)).first,
      );
      expect((laBox.decoration as BoxDecoration).color, AppColors.surface);

      await tester.enterText(find.byType(TextField), 'Mình muốn đi biển');
      await tester.pump();
      await tester.tap(find.byTooltip(L10n.askSend));
      await tester.pump();
      final me = tester.getRect(find.text('Mình muốn đi biển'));
      expect(me.center.dx, greaterThan(width / 2));
      final meBox = tester.widget<Container>(
        find.ancestor(of: find.text('Mình muốn đi biển'), matching: find.byType(Container)).first,
      );
      expect((meBox.decoration as BoxDecoration).color, AppColors.primary);
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pumpAndSettle();
    });

    testWidgets('hết lượt thì khoá ô nhắn và hiện lời nhắn', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen()));
      for (var i = 0; i < AssistantData.maxTurns; i++) {
        await _ask(tester, 'câu $i');
      }

      expect(find.text(L10n.askOutTitle), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text(L10n.askOut), findsOneWidget);
    });

    testWidgets('mở từ một chuyến thì gợi ý về chuyến đó', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen(tripName: 'Đà Lạt')));
      expect(find.text(L10n.askHiTripFor('Đà Lạt')), findsOneWidget);
      expect(find.text(L10n.askStartLate), findsOneWidget);
      expect(find.text(L10n.askHintTrip), findsOneWidget);
    });

    testWidgets('nhớ sở thích khi chạm Nhớ cho lần sau', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen()));
      await _ask(tester, 'Mình ăn chay');
      expect(find.text(L10n.askRememberOff), findsOneWidget);
      await tester.tap(find.text(L10n.askRemember));
      await tester.pumpAndSettle();
      expect(find.textContaining(L10n.askRememberToast), findsOneWidget);

      await tester.tap(find.text(L10n.askTitle).first);
      await tester.pumpAndSettle();
      expect(find.text('Ăn chay'), findsOneWidget);
    });

    testWidgets('gửi ảnh mẫu thì La Cà đoán nơi trong ảnh', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen()));
      await tester.tap(find.byTooltip(L10n.askPic));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pumpAndSettle();
      expect(find.textContaining('Trông giống'), findsOneWidget);
    });

    testWidgets('thẻ đề xuất: Giữ nguyên đổi sang lịch giữ nguyên, Đồng ý hiện Xem lịch trình', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen(tripName: 'Hội An')));
      await _ask(tester, L10n.askStartEat);
      expect(find.text(L10n.askSuggest), findsOneWidget);
      expect(find.text(L10n.askHold), findsOneWidget);
      expect(find.text(L10n.askAgree), findsOneWidget);

      await tester.tap(find.text(L10n.askAgree));
      await tester.pumpAndSettle();
      expect(find.text(L10n.askChanged), findsOneWidget);
      expect(find.text(L10n.askViewPlan), findsOneWidget);

      await _ask(tester, L10n.askStartLate);
      await tester.ensureVisible(find.text(L10n.askHold));
      await tester.pumpAndSettle();
      await tester.tap(find.text(L10n.askHold));
      await tester.pumpAndSettle();
      expect(find.text(L10n.askKeep), findsOneWidget);
    });

    testWidgets('Xem lịch trình gọi mở lịch trình chuyến đang xét', (tester) async {
      var opened = 0;
      await _pumpAt(
        tester,
        const Size(393, 852),
        _host(AssistantScreen(tripName: 'Hội An', onViewPlan: () => opened++)),
      );
      await _ask(tester, L10n.askStartEat);
      await tester.tap(find.text(L10n.askAgree));
      await tester.pumpAndSettle();
      await tester.tap(find.text(L10n.askViewPlan));
      await tester.pumpAndSettle();
      expect(opened, 1);
    });

    test('dữ liệu trả lời: gợi ý biển, lạnh, ăn chay, không hiểu', () {
      expect(AssistantData.reply('Tháng này đi biển ở đâu?').say, L10n.askSeaIntro);
      expect(AssistantData.reply('muốn se lạnh').say, L10n.askCoolIntro);
      expect(AssistantData.reply('Mình ăn chay').note, 'Ăn chay');
      expect(AssistantData.reply('xyz').say, L10n.askNoIdea);
      expect(AssistantData.reply('xyz', trip: 'Đà Lạt').say, L10n.askNoChange);
      expect(AssistantData.reply('chi phí bao nhiêu', trip: 'Đà Lạt').go, L10n.askTripCost);
      expect(AssistantData.reply('Đà Lạt 3 ngày').cards.first.$1, 'Đà Lạt');
    });

    testWidgets('ảnh bìa có nút mascot mở trợ lý gắn với chuyến', (tester) async {
      final state = AppState();
      final trip = state.addTrip(TripDraft(
        destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
        start: DateTime(2026, 12, 20),
        end: DateTime(2026, 12, 21),
        people: 2,
      ));
      trip.days.add(PlanDay(date: DateTime(2026, 12, 20), stops: [
        Stop(id: 1, name: 'Phố cổ', time: 540, length: 90, kind: StopKind.spot, address: 'Hội An'),
      ]));
      await _pumpAt(tester, const Size(393, 852), _host(ItineraryScreen(trip: trip), state: state));

      final ask = find.bySemanticsLabel(L10n.askEditPlan);
      expect(ask, findsOneWidget);
      final rect = tester.getRect(ask);
      expect(rect.width, greaterThanOrEqualTo(48));
      expect(rect.height, greaterThanOrEqualTo(48));
      await tester.tap(ask);
      await tester.pumpAndSettle();
      expect(find.text(L10n.askHiTripFor(trip.title)), findsOneWidget);
      expect(find.text(L10n.askStartLate), findsOneWidget);
    });

    for (final size in _sizes) {
      for (final dark in const [false, true]) {
        testWidgets('không tràn ở ${size.width.toInt()}x${size.height.toInt()}, tối=$dark, chữ 130%', (tester) async {
          await _pumpAt(
            tester,
            size,
            _host(const AssistantScreen(tripName: 'Đà Lạt'), theme: dark ? AppTheme.dark() : AppTheme.light(), scale: 1.3),
          );
          expect(tester.takeException(), isNull);
          await _ask(tester, 'đi biển');
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
