// RD-62 theo artboard (cỡ S, journal 2026-12-23-rd-62-so-sanh-theo-artboard.md): chỉ kiểm hình.
// Hành vi chọn, báo, lên lịch lại do options_screen_remote_test.dart (TASK-022) giữ.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_options_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_options_controller.dart';

PlanOption _option(int rank, {bool alternative = false, List<String> places = const ['Phố cổ']}) => PlanOption(
  name: 'Phương án $rank',
  summary: '',
  estimatedCost: 1175000,
  who: 'cho 2 người',
  days: [
    PlanDay(
      date: DateTime(2026, 12, 1),
      stops: [
        for (var i = 0; i < places.length; i++)
          Stop(id: rank * 10 + i, name: places[i], time: 510 + i * 60, length: 60, kind: StopKind.spot, address: ''),
      ],
    ),
  ],
  overBudget: false,
  missing: const [],
  rank: rank,
  isAlternative: alternative,
);

class _Options implements PlanOptionsRepository {
  _Options(this.options);

  final List<PlanOption> options;

  @override
  Future<Result<List<PlanOption>>> list(String jobId) async => Ok(options);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

Future<void> _open(WidgetTester tester, {List<PlanOption>? options, double textScale = 1}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState();
  final draft = TripDraft(
    destinations: const [Destination(id: 'd-1', name: 'Hội An', province: '')],
    start: DateTime(2026, 12, 1),
    end: DateTime(2026, 12, 2),
  );
  final job = PlanningJob(draft: draft, trip: state.previewTrip(draft), serverTripId: 'trip-1', jobId: 'job-1')
    ..done = true;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        planOptionsRepositoryProvider.overrideWithValue(_Options(options ?? [_option(1), _option(2), _option(3)])),
      ],
      child: AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: OptionsScreen(job: job),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC1: đầu màn không có AppBar, tiêu đề chữ lớn, nút đóng tròn 48dp', (tester) async {
    await _open(tester);

    expect(find.byType(AppBar), findsNothing);
    final title = tester.widget<Text>(find.text(L10n.optionsQuestion));
    expect(title.style?.fontSize, 27);
    final close = find.byTooltip('Đóng, về Trang chủ');
    expect(close, findsOneWidget);
    final size = tester.getSize(close);
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(tester.getTopRight(close).dx, greaterThan(tester.getTopRight(find.text(L10n.optionsQuestion)).dx));

    // Màu đặt ở IconButton, không đặt cứng trên Icon: khi khoá (đang gửi Chọn) nút xám theo theme.
    final button = tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.close));
    expect(button.color, AppColors.textPrimary);
    expect((button.icon as Icon).color, isNull);
  });

  testWidgets('Chữ hệ thống 130%: không tràn, nhãn "Ngày 1" một dòng, nơi trong ngày tối đa 2 dòng', (tester) async {
    final places = ['Phố cổ', 'Chùa Cầu', 'Làng rau Trà Quế', 'Biển An Bàng', 'Rừng dừa Bảy Mẫu'];
    await _open(
      tester,
      textScale: 1.3,
      options: [_option(1, places: places), _option(2, alternative: true), _option(3)],
    );

    expect(tester.takeException(), isNull);
    final label = find.text('Ngày 1');
    final lineHeight = tester.getSize(find.text(L10n.optionsChoose)).height;
    expect(tester.getSize(label).height, lessThanOrEqualTo(lineHeight * 1.5), reason: 'nhãn ngày không bị bẻ dòng');
    final placesText = tester.widget<Text>(find.text(places.join(', ')));
    expect(placesText.maxLines, 2);
  });

  testWidgets('Nhãn "Phương án thay thế" nằm trên nền cảnh báo', (tester) async {
    await _open(tester, options: [_option(1, alternative: true), _option(2)]);

    final chip = find.ancestor(of: find.text(L10n.optionsAlternativeLabel), matching: find.byType(DecoratedBox)).first;
    final decoration = tester.widget<DecoratedBox>(chip).decoration as BoxDecoration;
    expect(decoration.color, AppColors.warningContainer);
  });

  testWidgets('AC2, AC3: mỗi thẻ có ảnh điểm đến cắt góc khác nhau, chữ trắng; thẻ thu cao 104dp', (tester) async {
    await _open(tester);

    final images = tester.widgetList<PlaceImage>(find.byType(PlaceImage)).toList();
    expect(images, hasLength(3));
    expect(images.map((i) => i.name).toSet(), {PlaceImage.keyFor('Hội An')});
    expect(images.map((i) => i.alignment).toSet(), hasLength(3), reason: 'ba góc cắt khác nhau');

    final name = tester.widget<Text>(find.text('Phương án 2'));
    expect(name.style?.color, AppColors.onPrimary);

    final sizes = [for (var i = 0; i < 3; i++) tester.getSize(find.byType(PlaceImage).at(i))];
    expect(sizes[1].height, 104);
    expect(sizes[2].height, 104);
    expect(sizes[0].height, greaterThan(104), reason: 'thẻ mở có ảnh cao hơn');
  });

  testWidgets('AC4: chỉ thẻ đang mở có nút cờ, icon trắng trên nền tròn tối', (tester) async {
    await _open(tester);

    expect(find.byTooltip(L10n.optionsFlagTooltip), findsOneWidget, reason: 'thẻ thu không có cờ');
    final icon = tester.widget<Icon>(find.byIcon(Icons.flag_outlined));
    expect(icon.color, AppColors.onPrimary);

    await tester.tap(find.text('Phương án 2'));
    await tester.pumpAndSettle();
    expect(find.byTooltip(L10n.optionsFlagTooltip), findsOneWidget, reason: 'cờ đi theo thẻ vừa mở');
  });

  testWidgets('AC5: "Ngày 1" chữ xanh, hai nút ngang cao ít nhất 48dp', (tester) async {
    await _open(tester);

    final day = tester.widget<Text>(find.text('Ngày 1'));
    expect(day.style?.color, AppColors.primary);
    final view = tester.getRect(find.text(L10n.optionsViewDay));
    final choose = tester.getRect(find.text(L10n.optionsChoose));
    expect((view.center.dy - choose.center.dy).abs(), lessThan(1));
    for (final label in [L10n.optionsViewDay, L10n.optionsChoose]) {
      final button = find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first;
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    }
  });
}
