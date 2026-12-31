// TASK-156 · TC-T156-5, 6, 9, 10: RD-62 tên thẻ theo nhịp đi (`pace`) và câu ngân sách khi ước tính chưa đủ.
// Dữ liệu theo itinerary-api v0.14 §3.2, §3.8, qua DTO và mapper thật.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/activity_extras/domain/activity_extras_lookup.dart';
import 'package:travel_connect/core/shared/activity_extras/state/activity_extras_provider.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/features/itinerary_options/data/dto/plan_option_dto.dart';
import 'package:travel_connect/features/itinerary_options/data/plan_option_mapper.dart';
import 'package:travel_connect/features/itinerary_options/domain/plan_options_repository.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';
import 'package:travel_connect/features/itinerary_options/state/plan_options_controller.dart';

const _within = 'Phần đã tính nằm trong ngân sách';

PlanOption _option(int rank, String? pace, {bool incomplete = false, bool over = false, int overVnd = 0}) =>
    PlanOptionDto.fromJson({
      'id': 'o-$rank',
      'jobId': 'job-1',
      'rank': rank,
      'kind': 'valid',
      'pace': pace,
      'violations': <Object?>[],
      'calendarDays': 1,
      'days': [
        {
          'date': '2026-12-01',
          'dayIndex': 1,
          'activities': [
            {
              'id': 'a-$rank',
              'startTime': '09:00',
              'endTime': '10:00',
              'place': {'id': 'p-$rank', 'type': 'attraction', 'name': 'Phố cổ'},
              'isPinned': false,
            },
          ],
        },
      ],
      'costEstimate': {
        'totalVnd': 1175000,
        'budgetVnd': 2000000,
        'isOverBudget': over,
        'overBudgetVnd': overVnd,
        'isIncomplete': incomplete,
        'excludesIntercityTransport': false,
        'notIncluded': incomplete ? ['attraction_tickets'] : <String>[],
        'travelerCountUsed': 2,
        'isTravelerCountAssumed': false,
      },
    }).toPlanOption();

/// Chuyến chưa có lịch: hộp hỏi lại không báo thêm gì.
class _NoExtras implements ActivityExtrasLookup {
  @override
  Future<Result<List<ActivityWithExtras>>> of(String tripId) async => const Ok([]);
}

class _Options implements PlanOptionsRepository {
  _Options(this.options);

  final List<PlanOption> options;

  @override
  Future<Result<List<PlanOption>>> list(String jobId) async => Ok(options);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

Future<void> _open(
  WidgetTester tester,
  List<PlanOption> options, {
  Size size = const Size(1080, 2400),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState();
  final draft = TripDraft(
    destinations: const [Destination(id: 'd-1', name: 'Hội An', province: '')],
    start: DateTime(2026, 12, 1),
    end: DateTime(2026, 12, 1),
    budget: 2000000,
  );
  final job = PlanningJob(draft: draft, trip: state.previewTrip(draft), serverTripId: 'trip-1', jobId: 'job-1')
    ..done = true;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        planOptionsRepositoryProvider.overrideWithValue(_Options(options)),
        activityExtrasLookupProvider.overrideWithValue(_NoExtras()),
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

/// Phông thật của app (Roboto, theme không đặt `fontFamily`) lấy từ Flutter SDK: phông mặc định của test là ô
/// vuông, đo bề rộng tên nhịp không đúng.
Future<void> _loadRoboto() async {
  final dir = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final file in ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf']) {
    loader.addFont(File('$dir/$file').readAsBytes().then(ByteData.sublistView));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadRoboto);

  testWidgets('TC-T156-5: ba thẻ mang tên nhịp theo rank; Chọn ở thẻ đầu hỏi “Khám phá nhiều”', (tester) async {
    await _open(tester, [_option(1, 'packed'), _option(2, 'balanced'), _option(3, 'relaxed')]);

    final tops = [for (final n in ['Khám phá nhiều', 'Vừa phải', 'Thong thả']) tester.getTopLeft(find.text(n)).dy];
    expect(tops, orderedEquals([...tops]..sort()), reason: 'thứ tự trên màn theo rank');

    final choose = find.widgetWithText(AppButton, L10n.optionsChoose).first;
    await tester.ensureVisible(choose);
    await tester.pumpAndSettle();
    await tester.tap(choose);
    await tester.pumpAndSettle();

    // Câu hộp thoại giữ nguyên, chỉ kiểm phần tên (Sang chốt 28/12, journal TASK-156).
    expect(find.textContaining('“Khám phá nhiều”'), findsOneWidget);
  });

  group('TC-T156-6: dòng ngân sách của thẻ đang mở', () {
    testWidgets('(a) chưa đủ, không vượt → có câu phần đã tính trong ngân sách', (tester) async {
      await _open(tester, [_option(1, 'packed', incomplete: true)]);

      expect(find.text(_within), findsOneWidget);
      expect(find.textContaining(L10n.optionsOverBudget), findsNothing);
      expect(find.text(L10n.optionsIncomplete), findsOneWidget);
      // Ở chỗ dòng vượt, tức trên dòng "Ước tính chưa đủ" (FR-T156-4).
      expect(
        tester.getTopLeft(find.text(_within)).dy,
        lessThan(tester.getTopLeft(find.text(L10n.optionsIncomplete)).dy),
      );
    });

    testWidgets('(b) chưa đủ, vượt 500.000 → chỉ dòng vượt', (tester) async {
      await _open(tester, [_option(1, 'packed', incomplete: true, over: true, overVnd: 500000)]);

      expect(find.text('Vượt ngân sách của bạn 500.000 đ'), findsOneWidget);
      expect(find.text(_within), findsNothing);
      expect(find.text(L10n.optionsIncomplete), findsOneWidget);
    });

    testWidgets('(c) đủ, không vượt → không có cả hai', (tester) async {
      await _open(tester, [_option(1, 'packed')]);

      expect(find.text(_within), findsNothing);
      expect(find.textContaining(L10n.optionsOverBudget), findsNothing);
    });
  });

  for (final size in const [Size(1080, 2400), Size(1290, 2796)]) {
    testWidgets('TC-T156-9: ${size.width ~/ 3}dp, chữ 130% → tên đủ một dòng, dòng mới không tràn, đọc tên nhịp', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _open(tester, [_option(1, 'packed', incomplete: true)], size: size, textScale: 1.3);

      expect(tester.takeException(), isNull);
      final paragraph = tester.renderObject<RenderParagraph>(find.text('Khám phá nhiều'));
      expect(paragraph.didExceedMaxLines, isFalse, reason: 'tên không bị cắt');
      expect(find.text(_within), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Khám phá nhiều')), findsWidgets);
      semantics.dispose();
    });
  }

  testWidgets('TC-T156-10: rank 1 relaxed, rank 2 packed → giữ thứ tự máy chủ, không sắp lại', (tester) async {
    await _open(tester, [_option(1, 'relaxed'), _option(2, 'packed')]);

    expect(
      tester.getTopLeft(find.text('Thong thả')).dy,
      lessThan(tester.getTopLeft(find.text('Khám phá nhiều')).dy),
    );
  });
}
