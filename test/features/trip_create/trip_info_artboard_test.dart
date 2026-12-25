// RD-31 theo artboard (journal 2026-12-25-rd-31-giao-dien-theo-artboard.md, AC 1–10).

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trip_create/state/destination_order_controller.dart';

import '../../support/fake_destination_order_repository.dart';

const _hue = Destination(id: 'd1', name: 'Huế', province: '');
const _nhaTrang = Destination(id: 'd2', name: 'Nha Trang', province: '');
const _saPa = Destination(id: 'd3', name: 'Sa Pa', province: '');

Future<void> _pump(
  WidgetTester tester, {
  List<Destination> places = const [],
  Widget? home,
  double textScale = 1,
  Size size = const Size(360, 780),
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        destinationCatalogProvider.overrideWith((ref) async => const [_hue, _nhaTrang, _saPa]),
        destinationOrderRepositoryProvider.overrideWithValue(FakeDestinationOrderRepository()),
      ],
      retry: (_, _) => null,
      child: AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: home ??
              TripInfoScreen(
                initialDraft: TripDraft(
                  destinations: places,
                  start: DateTime(2027, 1, 10),
                  end: DateTime(2027, 1, 15),
                  budget: 12000000,
                ),
              ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _tile(String label) => find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first;
Finder _photo(String key) => find.byWidgetPredicate((w) => w is PlacePhoto && w.name == key);

void main() {
  testWidgets('AC1: chưa chọn nơi nào thì thẻ "Chọn điểm đến" rộng hết lề', (tester) async {
    await _pump(tester);
    expect(tester.getSize(_tile(L10n.chooseDestination)), const Size(328, 184));
  });

  testWidgets('AC1: một nơi rộng 236dp, không số; hai nơi rộng 148dp, có số', (tester) async {
    await _pump(tester, places: const [_hue]);
    expect(tester.getSize(_tile('Huế')), const Size(236, 184));
    expect(find.text('1'), findsNothing);

    await _pump(tester, places: const [_hue, _nhaTrang]);
    expect(tester.getSize(_tile('Huế')), const Size(148, 184));
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('AC2: dòng cao ít nhất 68dp, icon màu primary', (tester) async {
    await _pump(tester, places: const [_hue]);
    expect(tester.getSize(_tile(L10n.dates)).height, greaterThanOrEqualTo(68));
    expect(tester.widget<Icon>(find.byIcon(AppIcons.calendar)).color, AppColors.primary);
  });

  testWidgets('AC3: nút chính cao ít nhất 54dp', (tester) async {
    await _pump(tester, places: const [_hue]);
    expect(tester.getSize(find.widgetWithText(AppButton, L10n.homePlan)).height, greaterThanOrEqualTo(54));
  });

  testWidgets('AC4: ngân sách tự chèn dấu chấm, giá trị trả về đúng', (tester) async {
    await _pump(tester, places: const [_hue]);
    await tester.tap(find.text(L10n.budgetWholeTrip));
    await tester.pumpAndSettle();
    final field = find.byType(TextField);
    expect(tester.widget<TextField>(field).controller!.text, '12.000.000');

    await tester.enterText(field, '7500000');
    expect(tester.widget<TextField>(field).controller!.text, '7.500.000');
    await tester.tap(find.widgetWithText(AppButton, L10n.done));
    await tester.pumpAndSettle();
    expect(find.textContaining('7.500.000'), findsOneWidget);
  });

  testWidgets('AC5: Chọn điểm đến có ảnh, nơi chưa có ảnh hiện ghim, chip có dấu ×', (tester) async {
    await _pump(tester, home: const WhereScreen(initial: [_hue]));
    expect(_photo('hue'), findsOneWidget);
    expect(
      find.descendant(of: find.widgetWithText(ListTile, 'Sa Pa'), matching: find.byIcon(AppIcons.mapPin)),
      findsOneWidget,
    );
    expect(find.byIcon(AppIcons.close), findsOneWidget);
  });

  testWidgets('AC5: Thứ tự điểm đến có ảnh của từng nơi', (tester) async {
    await _pump(tester, home: const DestinationOrderScreen(initial: [_hue, _nhaTrang]));
    expect(_photo('hue'), findsOneWidget);
    expect(_photo('nhatrang'), findsOneWidget);
  });

  testWidgets('AC7: mục bắt buộc còn thiếu gợi ý bằng màu primary, mục phụ thì mờ', (tester) async {
    await _pump(tester, home: const TripInfoScreen());
    Color? colorOf(Finder f) => tester.widget<Text>(f).style?.color;
    expect(colorOf(find.text(L10n.chooseDates)), AppColors.primary);
    expect(colorOf(find.text(L10n.enterAmount)), AppColors.primary);
    expect(colorOf(find.text(L10n.notChosen).first), AppColors.textMuted);
  });

  testWidgets('AC8: mục phụ có nhãn và giá trị cùng hàng, cao ít nhất 56dp', (tester) async {
    await _pump(tester, home: const TripInfoScreen(), size: const Size(412, 780));
    final row = _tile(L10n.people);
    final value = find.descendant(of: row, matching: find.text(L10n.notChosen));
    expect(tester.getCenter(value).dy, moreOrLessEquals(tester.getCenter(find.text(L10n.people)).dy, epsilon: 2));
    expect(tester.getSize(row).height, greaterThanOrEqualTo(56));
  });

  testWidgets('AC8: giá trị dài hiện đủ, không cắt "và 2 mục khác"', (tester) async {
    await _pump(
      tester,
      home: TripInfoScreen(initialDraft: TripDraft(likes: {3, 5, 0, 1})),
      size: const Size(360, 640),
      textScale: 1.3,
    );
    final value = find.textContaining('và 2 mục khác');
    await tester.scrollUntilVisible(
      value,
      80,
      scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first,
    );
    expect(tester.renderObject<RenderParagraph>(find.descendant(of: value, matching: find.byType(RichText))).didExceedMaxLines, isFalse);
    expect(tester.widget<Text>(value).maxLines, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC4: xoá lùi qua dấu chấm không bị kẹt', (tester) async {
    await _pump(tester, places: const [_hue]);
    await tester.tap(find.text(L10n.budgetWholeTrip));
    await tester.pumpAndSettle();
    final controller = tester.widget<TextField>(find.byType(TextField)).controller!;
    controller.value = const TextEditingValue(text: '1.234.567', selection: TextSelection.collapsed(offset: 6));
    await tester.pump();
    // Bàn phím xoá đúng dấu chấm thứ hai: chữ số 4 đứng trước nó mất theo.
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(text: '1.234567', selection: TextSelection.collapsed(offset: 5)),
    );
    await tester.pump();
    expect(controller.text, '123.567');
    // Xoá tiếp vẫn mất thêm một chữ số, không đứng yên.
    final at = controller.selection.end;
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: controller.text.replaceRange(at - 1, at, ''),
        selection: TextSelection.collapsed(offset: at - 1),
      ),
    );
    await tester.pump();
    expect(controller.text, '12.567');
  });

  testWidgets('AC4: chọn hết rồi dán đè cùng số tiền thì số giữ nguyên', (tester) async {
    await _pump(tester, places: const [_hue]);
    await tester.tap(find.text(L10n.budgetWholeTrip));
    await tester.pumpAndSettle();
    final controller = tester.widget<TextField>(find.byType(TextField)).controller!;
    controller.selection = TextSelection(baseOffset: 0, extentOffset: controller.text.length);
    await tester.pump();
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(text: '12000000', selection: TextSelection.collapsed(offset: 8)),
    );
    await tester.pump();
    expect(controller.text, '12.000.000');
  });

  testWidgets('AC6: Chọn điểm đến và Thứ tự điểm đến không tràn ở chữ 130%', (tester) async {
    for (final home in const [
      WhereScreen(initial: [_hue, _nhaTrang]),
      DestinationOrderScreen(initial: [_hue, _nhaTrang, _saPa]),
    ]) {
      await _pump(tester, home: home, size: const Size(360, 640), textScale: 1.3);
      expect(tester.takeException(), isNull, reason: '$home');
    }
  });

  testWidgets('AC9: nơi chưa có ảnh dùng chữ tối trên nền nhạt', (tester) async {
    await _pump(tester, places: const [_saPa]);
    expect(tester.widget<Text>(find.text('Sa Pa')).style?.color, AppColors.onPrimaryContainer);
  });

  testWidgets('TASK-099 TC-24 · 360×640, chữ 130%: dòng giờ có câu báo không tràn, cao ≥48dp', (tester) async {
    await _pump(
      tester,
      home: TripInfoScreen(
        initialDraft: TripDraft(
          destinations: const [_hue],
          start: DateTime(2027, 1, 10),
          end: DateTime(2027, 1, 10),
          budget: 12000000,
          goTime: 1080,
          backTime: 480,
        ),
      ),
      size: const Size(360, 640),
      textScale: 1.3,
    );
    final error = find.text('Đi trong ngày thì giờ về phải sau giờ đi.');
    await tester.scrollUntilVisible(
      error,
      80,
      scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first,
    );
    expect(find.text('Đi 18:00, Về 08:00'), findsOneWidget);
    expect(find.byIcon(AppIcons.clock), findsOneWidget);
    expect(tester.getSize(_tile(L10n.goBackTime)).height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
  });

  testWidgets('TASK-100 TC-17 · 360×640, chữ 130%: tấm hỏi số người mở từ RD-31 không tràn, hai nút ≥48dp', (tester) async {
    await _pump(tester, places: const [_hue], size: const Size(360, 640), textScale: 1.3);
    await tester.tap(find.widgetWithText(AppButton, L10n.homePlan));
    await tester.pumpAndSettle();
    expect(find.text('Chuyến đi có bao nhiêu người?'), findsOneWidget);
    expect(tester.takeException(), isNull);
    for (final label in ['Lên lịch', 'Bỏ qua']) {
      final button = find.widgetWithText(AppButton, label);
      expect(button.hitTestable(), findsOneWidget, reason: label);
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48), reason: label);
    }
  });

  testWidgets('AC6: 360×640, chữ 130%: màn và các tấm trượt không tràn', (tester) async {
    await _pump(tester, places: const [_hue, _nhaTrang], size: const Size(360, 640), textScale: 1.3);
    final list = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;
    for (final row in [L10n.budgetWholeTrip, L10n.people, L10n.goBackTime, L10n.interests, L10n.transport]) {
      await tester.scrollUntilVisible(find.text(row), 80, scrollable: list);
      await tester.ensureVisible(find.text(row));
      await tester.pumpAndSettle();
      await tester.tap(find.text(row));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget, reason: row);
      expect(tester.takeException(), isNull, reason: row);
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await tester.pumpAndSettle();
    }
  });
}
