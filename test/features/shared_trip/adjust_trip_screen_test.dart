import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/shared_trip/presentation/adjust_trip_screen.dart';

import '../../support/fake_community_navigator.dart';
import 'shared_trip_screen_test.dart' show newRepo, pumpTrip, tapVisible;

/// Ghi lại yêu cầu rồi trả như máy chủ hiện tại.
class _AdjustSpy extends MockCommunityRepository {
  _AdjustSpy() : super(latency: Duration.zero);

  final sent = <({int dayCount, String companions, int? budgetVnd, List<String> wishes, String? note, String key})>[];

  @override
  Future<Result<String>> requestAdjustment(
    String sharedTripId, {
    required int dayCount,
    required String companions,
    int? budgetVnd,
    List<String> wishes = const [],
    String? note,
    required String idempotencyKey,
  }) {
    sent.add((
      dayCount: dayCount,
      companions: companions,
      budgetVnd: budgetVnd,
      wishes: wishes,
      note: note,
      key: idempotencyKey,
    ));
    return super.requestAdjustment(sharedTripId,
        dayCount: dayCount, companions: companions, idempotencyKey: idempotencyKey);
  }
}

Future<void> _openAdjust(WidgetTester tester) async {
  await tapVisible(tester, find.text('Dùng lịch này'));
  await tester.tap(find.text('Nhờ AI chỉnh'));
  await tester.pumpAndSettle();
  expect(find.byType(AdjustTripScreen), findsOneWidget);
}

bool _selected(WidgetTester tester, String label) =>
    tester.widget<AppChip>(find.widgetWithText(AppChip, label)).selected;

void main() {
  late FakeCommunityNavigator navigator;
  setUp(() => navigator = FakeCommunityNavigator());

  testWidgets('TC-T093-5 / AC-T093-4: điền sẵn số ngày và nhóm người theo chuyến gốc', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 's1');
    await _openAdjust(tester);

    expect(find.text('4 ngày'), findsOneWidget);
    expect(find.text('Nha Trang'), findsOneWidget);
    expect(find.text('Lịch của Quốc Huy'), findsOneWidget);
    expect(_selected(tester, 'Nhóm bạn'), isTrue);
    expect(_selected(tester, '2 người'), isFalse);
  });

  testWidgets('AC-T093-5: máy chủ chưa có thì báo bản sau và giữ lựa chọn', (tester) async {
    final repo = _AdjustSpy();
    await pumpTrip(tester, repo, navigator, 's1');
    await _openAdjust(tester);
    await tester.tap(find.byIcon(AppIcons.minus));
    await tester.tap(find.text('Cả nhà'));
    await tester.enterText(find.byKey(const Key('adjustTripBudgetField')), '2000000');
    await tapVisible(tester, find.text('Tiết kiệm hơn'));
    await tapVisible(tester, find.text('Ít di chuyển'));
    await tester.enterText(find.byKey(const Key('adjustTripNoteField')), 'Đi cùng bé');

    await tester.tap(find.text('Lên lịch với AI'));
    await tester.pumpAndSettle();

    expect(find.text('Tính năng này sẽ có ở bản sau.'), findsOneWidget);
    expect(find.text('3 ngày'), findsOneWidget);
    expect(_selected(tester, 'Cả nhà'), isTrue);
    expect(_selected(tester, 'Tiết kiệm hơn'), isTrue);
    expect(find.text('Đi cùng bé'), findsOneWidget);
    expect(find.text('2.000.000'), findsOneWidget);

    await tester.tap(find.text('Lên lịch với AI'));
    await tester.pumpAndSettle();

    final first = repo.sent.first;
    expect((first.dayCount, first.companions, first.budgetVnd, first.note), (3, 'family', 2000000, 'Đi cùng bé'));
    expect(first.wishes, ['cheaper', 'lessTravel']);
    expect(repo.sent[1].key, first.key);
  });

  testWidgets('số ngày chỉ từ 1 đến 14', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 's1');
    await _openAdjust(tester);

    for (var i = 0; i < 20; i++) {
      await tester.tap(find.byIcon(AppIcons.plus));
      await tester.pump();
    }
    expect(find.text('14 ngày'), findsOneWidget);
    for (var i = 0; i < 20; i++) {
      await tester.tap(find.byIcon(AppIcons.minus));
      await tester.pump();
    }
    expect(find.text('1 ngày'), findsOneWidget);
  });

  testWidgets('nút Đóng về lại chuyến', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 's1');
    await _openAdjust(tester);

    await tester.tap(find.byIcon(AppIcons.x));
    await tester.pumpAndSettle();

    expect(find.byType(AdjustTripScreen), findsNothing);
  });

  testWidgets('TC-T093-8: rộng 360, chữ 130% không tràn', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 's1', size: const Size(360, 800), textScale: 1.3);
    await _openAdjust(tester);

    await tester.drag(find.byType(SingleChildScrollView).last, const Offset(0, -900));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
