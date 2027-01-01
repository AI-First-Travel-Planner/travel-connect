// TASK-210 · TC-T210-3, 8 → 12: RD-31 điền sẵn từ La Cà, hình La Cà và bong bóng nhắc.
// TASK-211 · TC-T211-5, 15: RD-31 mở từ thanh Tạo chuyến với phần đã có.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/community_navigator.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/partial_trip.dart';
import 'package:travel_connect/core/shared/assistant_proposal/domain/planned_trip.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/utils/format.dart' show money;
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/features/trip_create/domain/trip_create_repository.dart';
import 'package:travel_connect/features/trip_create/domain/trip_input.dart';
import 'package:travel_connect/features/trip_create/domain/trip_patch_builder.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/widgets/la_ca_prefilled_hint.dart';
import 'package:travel_connect/features/trip_create/state/destination_order_controller.dart';
import 'package:travel_connect/features/trip_create/state/trip_submit_controller.dart';

import '../../support/fake_destination_order_repository.dart';

const _daNang = (id: 'd-dn', name: 'Đà Nẵng');
const _hoiAn = (id: 'd-ha', name: 'Hội An');
const _hint = 'Mình điền sẵn rồi nè. Bạn xem lại rồi bấm tạo nhé!';

PlannedTrip _plan({
  List<PlannedDestination> destinations = const [_daNang, _hoiAn],
  List<String> interests = const ['food', 'beach'],
  String? intercity = 'train',
}) => PlannedTrip(
  destinations: destinations,
  startDate: DateTime(2027, 1, 8),
  endDate: DateTime(2027, 1, 10),
  budgetVnd: 5000000,
  departureTime: 7 * 60 + 30,
  returnTime: 18 * 60,
  travelerCount: 2,
  interests: interests,
  preferredTransport: 'motorbike',
  intercityTransport: intercity,
);

class _Create implements TripCreateRepository {
  final inputs = <TripInput>[];

  int get calls => inputs.length;

  @override
  Future<Result<CreatedTrip>> create(TripInput input, {required String idempotencyKey}) async {
    inputs.add(input);
    return const Ok(CreatedTrip(id: 'trip-1', version: 1));
  }
}

/// Mở bằng đường đi thật của app từ một màn gốc.
Future<_Create> _open(
  WidgetTester tester,
  void Function(BuildContext context) open, {
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final create = _Create();
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        destinationCatalogProvider.overrideWith((ref) async => const <Destination>[]),
        destinationOrderRepositoryProvider.overrideWithValue(FakeDestinationOrderRepository()),
        tripCreateRepositoryProvider.overrideWithValue(create),
      ],
      retry: (_, _) => null,
      child: AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Builder(
            builder: (context) => TextButton(onPressed: () => open(context), child: const Text('gốc')),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('gốc'));
  await tester.pumpAndSettle();
  return create;
}

void _fromLaCa(BuildContext context) => const AppCommunityNavigator().openPlannedTrip(context, _plan());

final _mascot = find.byKey(const ValueKey('la-ca-prefilled-mascot'));

void main() {
  test('TC-T210-3: đổi sang nháp RD-31 đúng nơi đến, ngày, tiền, giờ, số người, chip', () {
    final draft = draftFromPlannedTrip(_plan());

    expect([for (final d in draft.destinations) (d.id, d.name)], [('d-dn', 'Đà Nẵng'), ('d-ha', 'Hội An')]);
    expect((draft.start, draft.end, draft.budget), (DateTime(2027, 1, 8), DateTime(2027, 1, 10), 5000000));
    expect((draft.goTime, draft.backTime, draft.people), (7 * 60 + 30, 18 * 60, 2));
    expect(draft.likes, {0, 2});
    expect(draft.near, {1});
    expect(draft.far, {1});
  });

  test('TC-T210-3: bỏ mã lạ; một nơi đến thì không có phương tiện giữa các thành phố', () {
    final draft = draftFromPlannedTrip(_plan(destinations: const [_daNang], interests: const ['food', 'karaoke']));

    expect(draft.likes, {0});
    expect(draft.far, isEmpty);
    expect(draft.near, {1});
  });

  testWidgets('TC-T210-8, 12: mở từ La Cà điền sẵn mọi thông tin, chưa gọi mạng, quay lại không hỏi', (tester) async {
    final create = await _open(tester, _fromLaCa);

    expect(find.text(L10n.infoNewTrip), findsOneWidget);
    for (final text in ['Đà Nẵng', 'Hội An', money(5000000), '2 người', 'Đi 07:30, Về 18:00', 'Ẩm thực, Biển']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('3 ngày'), findsOneWidget);
    expect(find.text(_hint), findsOneWidget);
    expect(_mascot, findsOneWidget);
    expect(tester.widget<AppButton>(find.widgetWithText(AppButton, L10n.homePlan)).onPressed, isNotNull);
    expect(create.calls, 0);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('gốc'), findsOneWidget);
    expect(create.calls, 0);
  });

  testWidgets('TC-T210-8: bấm "Lưu, lên lịch sau" thì gọi tạo đúng một lần với đúng thông tin La Cà điền', (
    tester,
  ) async {
    final create = await _open(tester, _fromLaCa);
    await tester.tap(find.text(L10n.saveForLater));
    await tester.pumpAndSettle();

    final input = create.inputs.single;
    expect(input.destinationIds, ['d-dn', 'd-ha']);
    expect((input.startDate, input.endDate, input.budgetVnd), ('2027-01-08', '2027-01-10', 5000000));
    expect((input.departureTime, input.returnTime, input.travelerCount), ('07:30', '18:00', 2));
    expect(input.interests, ['food', 'beach']);
    expect((input.preferredTransport, input.intercityTransport), ('motorbike', 'train'));
  });

  testWidgets('TC-T210-9: chạm bong bóng thì ẩn, hình La Cà còn và không nhận chạm', (tester) async {
    await _open(tester, _fromLaCa);
    await tester.tap(find.text(_hint));
    await tester.pumpAndSettle();

    expect(find.text(_hint), findsNothing);
    expect(_mascot, findsOneWidget);
    expect(_mascot.hitTestable(), findsNothing);
  });

  testWidgets('TC-T210-9: bắt đầu sửa thì ẩn, đóng tấm không hiện lại', (tester) async {
    await _open(tester, _fromLaCa);
    await tester.tap(find.text(L10n.budgetWholeTrip));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 40));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text(_hint), findsNothing);
    expect(_mascot, findsOneWidget);
  });

  testWidgets('TC-T210-9: bong bóng được đọc khi hiện, hình thì không', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(tester, _fromLaCa);
    final node = tester.getSemantics(find.bySemanticsLabel(_hint));
    expect(node.flagsCollection.isLiveRegion, isTrue);
    final silenced = find.ancestor(
      of: _mascot,
      matching: find.descendant(of: find.byType(LaCaPrefilledHint), matching: find.byType(ExcludeSemantics)),
    );
    expect(tester.widget<ExcludeSemantics>(silenced).excluding, isTrue);
    handle.dispose();
  });

  testWidgets('TC-T210-10: 360×640, cỡ chữ 130%: không che hai nút, cuộn hết thì thấy đủ dòng cuối', (tester) async {
    await _open(tester, _fromLaCa, size: const Size(360, 640), textScale: 1.3);
    expect(tester.takeException(), isNull);

    final hint = tester.getRect(find.byKey(const ValueKey('la-ca-prefilled-bubble')));
    final mascot = tester.getRect(_mascot);
    for (final label in [L10n.homePlan, L10n.saveForLater]) {
      final button = tester.getRect(find.widgetWithText(AppButton, label));
      expect(hint.overlaps(button), isFalse, reason: label);
      expect(mascot.overlaps(button), isFalse, reason: label);
    }
    expect(hint.left, greaterThanOrEqualTo(0));

    await tester.drag(find.byType(ListView).first, const Offset(0, -3000), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text(L10n.transport)).bottom, lessThanOrEqualTo(mascot.top));
  });

  test('TC-T211-5: phần đã gom sang nháp RD-31 đúng từng giá trị', () {
    final draft = draftFromPartialTrip(
      PartialTrip(
        destinations: const [_daNang, _hoiAn],
        startDate: DateTime(2027, 1, 8),
        endDate: DateTime(2027, 1, 10),
        budgetVnd: 5000000,
        departureTime: 7 * 60 + 30,
        returnTime: 18 * 60,
        travelerCount: 2,
        interests: const ['food', 'karaoke', 'beach'],
        preferredTransport: 'motorbike',
        intercityTransport: 'train',
      ),
    );

    expect([for (final d in draft.destinations) (d.id, d.name)], [('d-dn', 'Đà Nẵng'), ('d-ha', 'Hội An')]);
    expect((draft.start, draft.end, draft.budget), (DateTime(2027, 1, 8), DateTime(2027, 1, 10), 5000000));
    expect((draft.goTime, draft.backTime, draft.people), (7 * 60 + 30, 18 * 60, 2));
    expect(draft.likes, {0, 2});
    expect(draft.near, {1});
    expect(draft.far, {1});
  });

  test('TC-T211-5: chỉ có nơi đến, không có id thì các mục còn lại trống', () {
    final draft = draftFromPartialTrip(const PartialTrip(destinations: [(id: null, name: 'Đà Lạt')]));

    expect([for (final d in draft.destinations) (d.id, d.name)], [(null, 'Đà Lạt')]);
    expect((draft.start, draft.end, draft.budget, draft.people), (null, null, null, null));
    expect((draft.goTime, draft.backTime), (null, null));
    expect([...draft.likes, ...draft.near, ...draft.far], isEmpty);
  });

  test('TC-T211-5: một nơi đến thì không có phương tiện giữa các thành phố', () {
    final draft = draftFromPartialTrip(
      const PartialTrip(destinations: [_daNang], preferredTransport: 'motorbike', intercityTransport: 'train'),
    );

    expect(draft.far, isEmpty);
    expect(draft.near, {1});
  });

  testWidgets('TC-T211-15: mở từ thanh có nơi đến, số người, không La Cà nhắc, chưa gọi mạng, quay lại không hỏi', (
    tester,
  ) async {
    final create = await _open(
      tester,
      (context) => const AppCommunityNavigator().openPartialTrip(
        context,
        const PartialTrip(destinations: [(id: null, name: 'Đà Lạt')], travelerCount: 2),
      ),
    );

    expect(find.text(L10n.infoNewTrip), findsOneWidget);
    for (final text in ['Đà Lạt', '2 người', L10n.chooseDates, L10n.enterAmount]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text(_hint), findsNothing);
    expect(_mascot, findsNothing);
    expect(tester.widget<AppButton>(find.widgetWithText(AppButton, L10n.homePlan)).onPressed, isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('gốc'), findsOneWidget);
    expect(create.calls, 0);
  });

  testWidgets('TC-T210-11: chuyến mới hoặc nháp từ RD-01 thì không có La Cà', (tester) async {
    for (final screen in [
      const TripInfoScreen(),
      TripInfoScreen(initialDraft: TripDraft(destinations: const [Destination(name: 'Đà Nẵng', province: '')])),
    ]) {
      await _open(tester, (context) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)));
      expect(find.text(L10n.infoNewTrip), findsOneWidget);
      expect(find.text(_hint), findsNothing);
      expect(_mascot, findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
