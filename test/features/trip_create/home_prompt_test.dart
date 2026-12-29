// TASK-134 · TC-T134-11, 16: Trang chủ nhận chữ điền sẵn từ RD-02, và đường đi thật về Trang chủ, tới chuyến.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/community_navigator.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/home_prompt/home_prompt_provider.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/trip_create/domain/trip_detail.dart';
import 'package:travel_connect/features/trip_create/domain/trip_edit_repository.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trip_create/state/trip_edit_controller.dart';

import '../../support/profile_scope.dart' show legacyTripOverride;

class _Itineraries implements ItineraryRepository {
  @override
  Future<Result<Itinerary>> load(String tripId) async => const Err(OfflineFailure());

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _TripEdits implements TripEditRepository {
  @override
  Future<Result<TripDetail>> fetch(String id) async => const Err(OfflineFailure());

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

const _navigator = AppCommunityNavigator();

Future<void> _pumpHome(WidgetTester tester, {Size size = const Size(1080, 1500)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(ProviderScope(
    retry: (_, _) => null,
    overrides: [
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      legacyTripOverride,
      itineraryRepositoryProvider.overrideWithValue(_Itineraries()),
      tripEditRepositoryProvider.overrideWithValue(_TripEdits()),
    ],
    child: AppScope(
      state: state,
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const HomeScreen(),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

/// Mở một màn che kín phía trên, trả ngữ cảnh của màn đó.
Future<BuildContext> _cover(WidgetTester tester, String name) async {
  Navigator.of(tester.element(find.byType(Scaffold).last))
      .push(MaterialPageRoute<void>(builder: (_) => Scaffold(body: Text(name))));
  await tester.pumpAndSettle();
  return tester.element(find.text(name));
}

EditableText _composer(WidgetTester tester) => tester.widget<EditableText>(find.byType(EditableText));

void main() {
  testWidgets('TC-T134-11, 16: từ màn chồng hai lớp về Trang chủ, ô kể có chữ, con trỏ cuối, chip cũ bị xoá',
      (tester) async {
    await _pumpHome(tester);
    await tester.enterText(find.byType(TextField), 'Huế, xem di tích');
    const picks = [(L10n.homeDays, '2 ngày'), (L10n.homePeople, '2 người'), (L10n.homeBudget, 'Vừa phải')];
    for (final (chip, value) in picks) {
      await tester.tap(find.text(chip));
      await tester.pumpAndSettle();
      await tester.tap(find.text(value));
      await tester.pumpAndSettle();
      expect(find.text(chip), findsNothing);
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pumpAndSettle();
    final scrolled = tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;
    expect(scrolled, greaterThan(0));

    await _cover(tester, 'lớp 1');
    final context = await _cover(tester, 'lớp 2');
    await _navigator.openHomeWithPrompt(context, 'Hội An, ');
    await tester.pumpAndSettle();

    expect(find.text('lớp 1'), findsNothing);
    expect(find.text('lớp 2'), findsNothing);
    final field = _composer(tester);
    expect(field.controller.text, 'Hội An, ');
    expect(field.controller.selection, const TextSelection.collapsed(offset: 8));
    expect(field.focusNode.hasFocus, isTrue);
    expect(tester.getRect(find.byType(EditableText)).top, greaterThanOrEqualTo(0));
    expect(tester.getRect(find.byType(EditableText)).bottom, lessThanOrEqualTo(500));
    for (final (chip, value) in picks) {
      expect(find.text(chip), findsOneWidget);
      expect(find.text(value), findsNothing);
    }

    // Dùng một lần: rời rồi quay lại không điền nữa.
    await tester.enterText(find.byType(TextField), 'Chữ khác');
    final again = await _cover(tester, 'lớp 3');
    if (!again.mounted) return;
    Navigator.of(again).pop();
    await tester.pumpAndSettle();
    expect(_composer(tester).controller.text, 'Chữ khác');
    expect(ProviderScope.containerOf(tester.element(find.byType(HomeScreen))).read(homePromptProvider), isNull);
  });

  testWidgets('điền sẵn hai lần cùng một chữ vẫn nhận', (tester) async {
    await _pumpHome(tester);
    for (var i = 0; i < 2; i++) {
      await tester.enterText(find.byType(TextField), 'khác');
      final context = await _cover(tester, 'lớp');
      await _navigator.openHomeWithPrompt(context, 'Hội An, ');
      await tester.pumpAndSettle();
      expect(_composer(tester).controller.text, 'Hội An, ');
    }
  });

  TripSummary trip({required bool? hasItinerary, ScheduleStatus? status}) => TripSummary(
        id: 't1',
        title: 'Hội An',
        phase: TripPhase.ongoing,
        startDate: '2026-12-28',
        endDate: '2026-12-30',
        hasItinerary: hasItinerary,
        scheduleStatus: status,
        destinations: const [TripDestinationRef(destinationId: 'd2', name: 'Hội An', order: 1)],
        membership: const TripMembership(status: MembershipStatus.active),
      );

  for (final (name, summary, screen) in [
    ('có lịch', trip(hasItinerary: true), ItineraryScreen),
    ('chưa có lịch', trip(hasItinerary: false), TripInfoScreen),
    ('nguồn không báo, trạng thái đã lưu', trip(hasItinerary: null, status: ScheduleStatus.saved), ItineraryScreen),
  ]) {
    testWidgets('TC-T134-16: openTripSummary, chuyến $name', (tester) async {
      await _pumpHome(tester, size: const Size(1500, 3900));
      final context = await _cover(tester, 'lớp 1');
      _navigator.openTripSummary(context, summary);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(screen), findsOneWidget);
    });
  }
}
