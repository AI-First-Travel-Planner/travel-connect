import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/features/assistant/data/assistant_data.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';

const _sizes = [Size(360, 800), Size(393, 852), Size(400, 650), Size(430, 932)];

Widget _host(Widget child, {ThemeData? theme, double scale = 1}) => AppScope(
      state: AppState(),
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

    testWidgets('hỏi gợi ý nơi đi thì trả lời, hiện thẻ nơi và trừ lượt', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen()));
      await _ask(tester, L10n.askStartWeekend);

      expect(find.text(L10n.askStartWeekend), findsWidgets);
      expect(find.text(L10n.askAnyIntro), findsOneWidget);
      expect(find.text(L10n.askLeft(AssistantData.maxTurns - 1)), findsOneWidget);
    });

    testWidgets('đang chờ trả lời thì hiện trạng thái đang nghĩ', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen()));
      await tester.enterText(find.byType(TextField), L10n.askStartSea);
      await tester.pump();
      await tester.tap(find.byTooltip(L10n.askSend));
      await tester.pump();

      expect(find.text('•••'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pumpAndSettle();
      expect(find.text('•••'), findsNothing);
    });

    testWidgets('chưa gõ gì thì nút gửi bị khoá', (tester) async {
      await _pumpAt(tester, const Size(393, 852), _host(const AssistantScreen()));
      final send = tester.widget<IconButton>(find.ancestor(
        of: find.byIcon(Icons.send),
        matching: find.byType(IconButton),
      ));
      expect(send.onPressed, isNull);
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

    test('dữ liệu trả lời: gợi ý biển, lạnh, ăn chay, không hiểu', () {
      expect(AssistantData.reply('Tháng này đi biển ở đâu?').say, L10n.askSeaIntro);
      expect(AssistantData.reply('muốn se lạnh').say, L10n.askCoolIntro);
      expect(AssistantData.reply('Mình ăn chay').note, 'Ăn chay');
      expect(AssistantData.reply('xyz').say, L10n.askNoIdea);
      expect(AssistantData.reply('xyz', trip: 'Đà Lạt').say, L10n.askNoChange);
      expect(AssistantData.reply('chi phí bao nhiêu', trip: 'Đà Lạt').go, L10n.askTripCost);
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
