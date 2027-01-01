// TASK-088 · TC-16, TC-25, TC-37 → TC-39: mục "Chưa xếp giờ" ở RD-63 và tấm RD-18, đưa một nơi vào ngày bằng tấm RD-63m.
// TASK-241: vuốt một dòng ở RD-63 để xoá.
// Kho giả chỉ ở test; nó bỏ gợi ý khi nhận nơi đó trong `PUT`, như `ItineraryEditService` của backend.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/domain/destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/shared/schedule/schedule_sheet.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary/data/dto/itinerary_dto.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mapper.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _trip = '01900000-0000-7000-8000-0000000b0001';
const _destId = '01900000-0000-7000-8000-000000000002';

final _d1 = DateTime(2026, 12, 25);
final _d2 = DateTime(2026, 12, 26);
final _d3 = DateTime(2026, 12, 27);

ActivityPlace _place(String id, String name, {int? visit = 60, ActivityKind type = ActivityKind.attraction}) =>
    ActivityPlace(
      id: id,
      origin: PlaceOrigin.unknown,
      type: type,
      name: name,
      destinationId: _destId,
      visitMinutes: visit,
      openingHours: const OpeningHours(status: DataStatus.unknown),
      price: const PlacePrice(status: DataStatus.unknown),
    );

UnscheduledSuggestion _idea(String id, String name, {DateTime? date, int? visit = 60}) =>
    UnscheduledSuggestion(id: 's-$id', place: _place(id, name, visit: visit), date: date);

final _linhUng = _place('p-lu', 'Chùa Linh Ứng');

ItineraryActivity _act(String id, ActivityPlace place, DateTime date, int start, int end) => ItineraryActivity(
  id: id,
  version: 1,
  position: 1,
  kind: place.type,
  date: date,
  startTime: start,
  endTime: end,
  durationMinutes: end - start,
  place: place,
  isPinned: false,
  warnings: const [],
);

/// Ba ngày 25, 26, 27/12; chỉ ngày đầu có một hoạt động; `version` 5.
Itinerary _itinerary(List<UnscheduledSuggestion> ideas) => Itinerary(
  tripId: _trip,
  version: 5,
  days: [
    ItineraryDay(
      date: _d1,
      dayIndex: 1,
      destinationId: _destId,
      activities: [_act('a-1', _linhUng, _d1, 540, 620)],
      legs: const [],
    ),
    ItineraryDay(date: _d2, dayIndex: 2, destinationId: _destId, activities: const [], legs: const []),
    ItineraryDay(date: _d3, dayIndex: 3, destinationId: _destId, activities: const [], legs: const []),
  ],
  unscheduledSuggestions: ideas,
);

class _Server implements ItineraryRepository, ItinerarySaveRepository, PlaceSearchRepository {
  _Server(List<UnscheduledSuggestion> ideas) : current = _itinerary(ideas);

  Itinerary current;
  final sent = <ItinerarySaveDraft>[];
  final puts = <FutureOr<Result<Itinerary>> Function(ItinerarySaveDraft)>[];
  final loads = <FutureOr<Result<Itinerary>> Function()>[];
  final removals = <({String id, int version})>[];
  final removeReplies = <Result<Itinerary>>[];
  var _next = 0;

  Result<Itinerary> apply(ItinerarySaveDraft draft) {
    final base = current;
    final introduced = <String>{};
    final days = [
      for (var i = 0; i < base.days.length; i++)
        base.days[i].copyWith(
          activities: [
            for (final a in draft.days[i].activities)
              if (a.id == null)
                () {
                  introduced.add(a.placeId);
                  final place = base.unscheduledSuggestions.where((s) => s.place.id == a.placeId).first.place;
                  return _act('new-${_next++}', place, base.days[i].date, a.startTime, a.endTime);
                }()
              else
                base.find(a.id!)!.activity,
          ],
        ),
    ];
    return Ok(
      current = base.copyWith(
        version: base.version + 1,
        days: days,
        unscheduledSuggestions: [for (final s in base.unscheduledSuggestions) if (!introduced.contains(s.place.id)) s],
      ),
    );
  }

  @override
  Future<Result<Itinerary>> load(String tripId) async => loads.isEmpty ? Ok(current) : loads.removeAt(0)();

  @override
  Future<Result<Itinerary>> saveActivities(String tripId, ItinerarySaveDraft draft) async {
    sent.add(draft);
    return puts.isEmpty ? apply(draft) : puts.removeAt(0)(draft);
  }

  @override
  Future<Result<Itinerary>> removeSuggestion(String tripId, String suggestionId, int version) async {
    removals.add((id: suggestionId, version: version));
    if (removeReplies.isNotEmpty) return removeReplies.removeAt(0);
    return Ok(
      current = current.copyWith(
        version: current.version + 1,
        unscheduledSuggestions: [for (final s in current.unscheduledSuggestions) if (s.id != suggestionId) s],
      ),
    );
  }

  @override
  Future<Result<List<ActivityPlace>>> search(String destinationId, {ActivityKind? type, String? q}) async =>
      const Ok([]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Catalog implements DestinationCatalogRepository {
  @override
  Future<Result<List<Destination>>> fetchAll() async =>
      const Ok([Destination(id: _destId, name: 'Đà Nẵng', province: '')]);
}

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: TextButton(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ItineraryScreen.server(tripId: _trip, title: 'Đà Nẵng 3 ngày', city: 'Đà Nẵng'),
        ),
      ),
      child: const Text('Mở chuyến'),
    ),
  );
}

Widget _app(_Server server) => ProviderScope(
  retry: (_, _) => null,
  overrides: [
    itineraryRepositoryProvider.overrideWithValue(server),
    itinerarySaveRepositoryProvider.overrideWithValue(server),
    placeSearchRepositoryProvider.overrideWithValue(server),
    destinationCatalogRepositoryProvider.overrideWithValue(_Catalog()),
  ],
  child: AppScope(
    state: AppState(),
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const _Home(),
    ),
  ),
);

void _test(String description, Future<void> Function(WidgetTester) body) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = const Size(2400, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await body(tester);
    await tester.pumpWidget(const SizedBox());
  });
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<_Server> _open(WidgetTester tester, List<UnscheduledSuggestion> ideas) async {
  final server = _Server(ideas);
  await tester.pumpWidget(_app(server));
  await _tap(tester, find.text('Mở chuyến'));
  return server;
}

final _page = find.byKey(const ValueKey('unscheduled-page'));
final _sheet = find.byKey(const ValueKey('unscheduled-sheet'));
final _submit = find.byKey(const ValueKey('schedule-submit'));

Finder _pageAction(String placeId) => find.descendant(
  of: find.byKey(ValueKey('unscheduled-page-$placeId')),
  matching: find.text(_vi.unscheduledAction),
);

/// Ngày đang chọn ở tấm RD-63m: chỉ số trong hàng chip ngày.
int _chosenDay(WidgetTester tester) {
  for (var i = 0; i < 3; i++) {
    final chip = find.descendant(of: find.byKey(ValueKey('schedule-day-$i')), matching: find.byType(AppChip));
    if (tester.widget<AppChip>(chip).selected) return i;
  }
  return -1;
}

Future<void> _openAddSheet(WidgetTester tester, {int day = 1}) async {
  await _tap(tester, find.byTooltip(_vi.itineraryAddToDay(day)));
  await _tap(tester, find.text(_vi.addMenuAttraction));
}

Map<String, Object?> _json({Object? ideas = const <Object?>[]}) => {
  'tripId': _trip,
  'version': 5,
  'days': [
    {'date': '2026-12-25', 'dayIndex': 1, 'destinationId': _destId, 'activities': <Object?>[], 'legs': <Object?>[]},
    {'date': '2026-12-26', 'dayIndex': 2, 'destinationId': _destId, 'activities': <Object?>[], 'legs': <Object?>[]},
  ],
  'unscheduledSuggestions': ideas,
};

void main() {
  group('TC-37 · đọc gợi ý chưa xếp giờ', () {
    test('bỏ dòng hỏng, giữ dòng có reason lạ, các ngày còn đủ', () {
      final it = ItineraryDto.fromJson(
        _json(
          ideas: [
            {
              'place': {'id': 'p-1', 'name': 'Biển Mỹ Khê', 'type': 'attraction'},
              'reason': 'no_time_slot',
              'date': '2026-12-26',
            },
            {
              'place': {'id': 'p-2'},
              'reason': 'visit_duration_unknown',
              'date': null,
            },
            {
              'place': {'id': 'p-3', 'name': 'Cầu Rồng'},
              'reason': 'ly_do_la_tu_tuong_lai',
              'date': null,
            },
            {'place': null, 'reason': 'no_time_slot'},
            {'place': {'name': 'Thiếu mã'}},
            {'place': {'id': '', 'name': 'Mã rỗng'}},
            {'place': {'id': 'p-4', 'name': '   '}},
            'không phải đối tượng',
          ],
        ),
      ).toDomain();

      expect([for (final s in it.unscheduledSuggestions) s.place.name], ['Biển Mỹ Khê', 'Cầu Rồng']);
      expect(it.unscheduledSuggestions[0].date, DateTime(2026, 12, 26));
      expect(it.unscheduledSuggestions[1].date, isNull);
      expect(it.days, hasLength(2));
    });

    test('không có khoá, hoặc `null`, thì rỗng', () {
      final none = _json()..remove('unscheduledSuggestions');
      expect(ItineraryDto.fromJson(none).toDomain().unscheduledSuggestions, isEmpty);
      expect(ItineraryDto.fromJson(_json(ideas: null)).toDomain().unscheduledSuggestions, isEmpty);
    });

    test('`date` sai định dạng thì coi như không có ngày, vẫn giữ nơi', () {
      final it = ItineraryDto.fromJson(
        _json(
          ideas: [
            {
              'place': {'id': 'p-1', 'name': 'Biển Mỹ Khê'},
              'date': '26/12',
            },
          ],
        ),
      ).toDomain();
      expect(it.unscheduledSuggestions.single.date, isNull);
    });

    test('giờ mở cửa thiếu phần phút làm hỏng riêng dòng đó, không làm hỏng lịch', () {
      final it = ItineraryDto.fromJson(
        _json(
          ideas: [
            {
              'place': {
                'id': 'p-1',
                'name': 'Giờ hỏng',
                'openingHours': {
                  'status': 'known',
                  'weekly': [
                    {
                      'dayOfWeek': 1,
                      'isClosed': false,
                      'periods': [
                        {'open': '12', 'close': '13:00'},
                      ],
                    },
                  ],
                },
              },
            },
            {
              'place': {'id': 'p-2', 'name': 'Cầu Rồng'},
            },
          ],
        ),
      ).toDomain();
      expect([for (final s in it.unscheduledSuggestions) s.place.name], ['Cầu Rồng']);
      expect(it.days, hasLength(2));
    });

    test('cùng một nơi hai dòng thì giữ dòng đầu', () {
      final it = ItineraryDto.fromJson(
        _json(
          ideas: [
            {
              'place': {'id': 'p-1', 'name': 'Biển Mỹ Khê'},
              'date': '2026-12-25',
            },
            {
              'place': {'id': 'p-1', 'name': 'Biển Mỹ Khê'},
              'date': '2026-12-26',
            },
          ],
        ),
      ).toDomain();
      expect(it.unscheduledSuggestions, hasLength(1));
      expect(it.unscheduledSuggestions.single.date, DateTime(2026, 12, 25));
    });

    test('đọc thời lượng tham quan của nơi; thiếu thì chưa biết', () {
      final it = ItineraryDto.fromJson(
        _json(
          ideas: [
            {
              'place': {
                'id': 'p-1',
                'name': 'Biển Mỹ Khê',
                'visitDuration': {'minutes': 90, 'status': 'known'},
              },
            },
            {
              'place': {
                'id': 'p-2',
                'name': 'Cầu Rồng',
                'visitDuration': {'minutes': null, 'status': 'unknown'},
              },
            },
          ],
        ),
      ).toDomain();
      expect([for (final s in it.unscheduledSuggestions) s.place.visitMinutes], [90, null]);
    });
  });

  group('TC-16 · hiện và ẩn mục', () {
    _test('RD-63: có gợi ý thì hiện tiêu đề, tên, câu hướng dẫn và nút; không có thì ẩn', (tester) async {
      await _open(tester, [_idea('p-cr', 'Cầu Rồng', visit: null)]);

      expect(_page, findsOneWidget);
      expect(find.descendant(of: _page, matching: find.text(_vi.unscheduledTitle)), findsOneWidget);
      expect(find.descendant(of: _page, matching: find.text('Cầu Rồng')), findsOneWidget);
      expect(find.descendant(of: _page, matching: find.text(_vi.unscheduledHint)), findsOneWidget);
      expect(_pageAction('p-cr'), findsOneWidget);
    });

    _test('RD-63: lịch không có gợi ý thì ẩn mục', (tester) async {
      await _open(tester, const []);

      expect(_page, findsNothing);
      expect(find.text(_vi.unscheduledTitle), findsNothing);
    });

    _test('RD-18: hiện ở chip Tham quan và Ăn uống khi chưa gõ, ẩn ở Chỗ ở, Tour và khi đang gõ', (tester) async {
      await _open(tester, [_idea('p-cr', 'Cầu Rồng')]);
      await _openAddSheet(tester);

      expect(_sheet, findsOneWidget);
      expect(find.descendant(of: _sheet, matching: find.text(_vi.unscheduledTitle)), findsOneWidget);
      expect(find.descendant(of: _sheet, matching: find.text(_vi.unscheduledHint)), findsOneWidget);
      // Mục trong tấm là dòng chạm cả hàng, không có nút "Đưa vào lịch".
      expect(find.descendant(of: _sheet, matching: find.text(_vi.unscheduledAction)), findsNothing);

      await _tap(tester, find.widgetWithText(AppChip, _vi.placeChipDining));
      expect(_sheet, findsOneWidget);

      await _tap(tester, find.widgetWithText(AppChip, _vi.placeChipLodging));
      expect(_sheet, findsNothing);

      await _tap(tester, find.widgetWithText(AppChip, _vi.placeChipTour));
      expect(_sheet, findsNothing);

      await _tap(tester, find.widgetWithText(AppChip, _vi.placeChipAttraction));
      expect(_sheet, findsOneWidget);
      await tester.enterText(find.byType(TextField), 'cầu');
      await tester.pumpAndSettle();
      expect(_sheet, findsNothing);
    });

    _test('RD-18: lịch không có gợi ý thì ẩn mục', (tester) async {
      await _open(tester, const []);
      await _openAddSheet(tester);

      expect(_sheet, findsNothing);
    });

    _test('RD-63: "Đưa vào lịch" → chọn giờ → nơi vào ngày, mục ẩn', (tester) async {
      final server = await _open(tester, [_idea('p-cr', 'Cầu Rồng')]);

      await _tap(tester, _pageAction('p-cr'));
      expect(find.byType(ScheduleSheet), findsOneWidget);
      await _tap(tester, _submit);

      expect(server.sent, hasLength(1));
      expect(_page, findsNothing);
      expect(find.byType(ScheduleSheet), findsNothing);
      expect(find.text('Cầu Rồng'), findsOneWidget);
    });

    _test('RD-18: chạm dòng gợi ý → chọn giờ → nơi vào ngày, mục ẩn ở cả hai nơi', (tester) async {
      final server = await _open(tester, [_idea('p-cr', 'Cầu Rồng')]);
      await _openAddSheet(tester);

      await _tap(tester, find.descendant(of: _sheet, matching: find.text('Cầu Rồng')));
      expect(find.byType(ScheduleSheet), findsOneWidget);
      await _tap(tester, _submit);

      expect(server.sent, hasLength(1));
      expect(_sheet, findsNothing);
      expect(_page, findsNothing);
    });
  });

  group('TC-25 · ngày chọn sẵn là ngày của gợi ý', () {
    _test('gợi ý có ngày 26/12: ngày 2 chọn sẵn, `PUT` có nơi của gợi ý, phản hồi hết gợi ý thì mục ẩn', (tester) async {
      final server = await _open(tester, [_idea('p-cr', 'Cầu Rồng', date: _d2)]);

      await _tap(tester, _pageAction('p-cr'));
      expect(_chosenDay(tester), 1);
      await _tap(tester, _submit);

      final draft = server.sent.single;
      expect([for (final a in draft.days[1].activities) a.placeId], ['p-cr']);
      expect(draft.days[0].activities.single.placeId, 'p-lu');
      expect(draft.version, 5);
      expect(_page, findsNothing);
    });

    _test('mở từ RD-18 thì ngày của gợi ý cũng chọn sẵn', (tester) async {
      await _open(tester, [_idea('p-cr', 'Cầu Rồng', date: _d3)]);
      await _openAddSheet(tester);

      await _tap(tester, find.descendant(of: _sheet, matching: find.text('Cầu Rồng')));
      expect(_chosenDay(tester), 2);
    });
  });

  group('TC-38 · không có ngày hoặc ngày không còn trong lịch', () {
    _test('đang xem ngày 3: gợi ý `date = null` và gợi ý có ngày ngoài lịch đều chọn sẵn ngày 3', (tester) async {
      await _open(tester, [_idea('p-a', 'Cầu Rồng'), _idea('p-b', 'Bà Nà', date: DateTime(2026, 12, 31))]);
      await _tap(tester, find.text('27 thg 12'));

      await _tap(tester, _pageAction('p-a'));
      expect(_chosenDay(tester), 2);
      await _tap(tester, find.byTooltip(_vi.placeSheetClose).last);

      await _tap(tester, _pageAction('p-b'));
      expect(_chosenDay(tester), 2);
    });

    _test('đang xem ngày 1, gợi ý không có ngày: chọn sẵn ngày 1', (tester) async {
      await _open(tester, [_idea('p-a', 'Cầu Rồng')]);

      await _tap(tester, _pageAction('p-a'));
      expect(_chosenDay(tester), 0);
    });
  });

  group('TC-39 · lưu lỗi thì giữ dòng gợi ý và lựa chọn', () {
    _test('mất mạng: banner kèm "Thử lại", dòng gợi ý và ngày đã chọn còn', (tester) async {
      final server = await _open(tester, [_idea('p-cr', 'Cầu Rồng', date: _d2)]);
      server.puts.add((_) => const Err<Itinerary>(NetworkFailure()));

      await _tap(tester, _pageAction('p-cr'));
      await _tap(tester, find.byKey(const ValueKey('schedule-day-2')));
      await _tap(tester, _submit);

      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.text(_vi.stateRetry), findsOneWidget);
      expect(_chosenDay(tester), 2);
      expect(_pageAction('p-cr'), findsOneWidget);
      expect(server.current.unscheduledSuggestions, hasLength(1));

      await _tap(tester, find.byTooltip(_vi.placeSheetClose).last);
      expect(find.byType(ScheduleSheet), findsNothing);
      expect(_pageAction('p-cr'), findsOneWidget);
    });

    _test('`ITINERARY_PLACE_NOT_ALLOWED`: banner không có "Thử lại", dòng gợi ý còn', (tester) async {
      final server = await _open(tester, [_idea('p-cr', 'Cầu Rồng')]);
      server.puts.add(
        (_) => const Err<Itinerary>(
          ApiFailure(
            code: 'ITINERARY_VALIDATION_FAILED',
            messageVi: 'Chỉnh sửa chưa hợp lệ.',
            fieldErrors: [
              FieldError(
                field: 'days[0].activities[1].placeId',
                code: 'ITINERARY_PLACE_NOT_ALLOWED',
                messageVi: 'Địa điểm không thuộc điểm đến của chuyến đi.',
              ),
            ],
          ),
        ),
      );

      await _tap(tester, _pageAction('p-cr'));
      await _tap(tester, _submit);

      expect(find.text('Địa điểm không thuộc điểm đến của chuyến đi.'), findsOneWidget);
      expect(find.text(_vi.stateRetry), findsNothing);
      expect(_pageAction('p-cr'), findsOneWidget);
      expect(find.byType(ScheduleSheet), findsOneWidget);

      await _tap(tester, find.byTooltip(_vi.placeSheetClose).last);
      expect(find.byType(ScheduleSheet), findsNothing);
      expect(find.byType(BottomSheet), findsNothing);
      expect(_pageAction('p-cr'), findsOneWidget);
    });

    _test('chưa rõ kết quả, đọc lại cũng lỗi, rồi đóng tấm: RD-63 báo, tấm giữ chỗ không ở lại, "Tải lại" không kẹt', (
      tester,
    ) async {
      final server = await _open(tester, [_idea('p-cr', 'Cầu Rồng')]);
      server.puts.add((_) => const Err<Itinerary>(NetworkFailure()));
      // Lần đọc lại lúc đóng tấm lỗi nên còn "chưa rõ"; "Tải lại" sau đó đọc được và không thấy lần lưu.
      server.loads.add(() => const Err<Itinerary>(NetworkFailure()));

      await _tap(tester, _pageAction('p-cr'));
      await _tap(tester, _submit);
      expect(find.text(_vi.stateRetry), findsOneWidget);

      await _tap(tester, find.byTooltip(_vi.placeSheetClose).last);

      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text(_vi.itineraryAddUnclear('Cầu Rồng')), findsOneWidget);
      expect(_pageAction('p-cr'), findsOneWidget);

      // Đọc lại được mà không thấy lần lưu: không còn gì để báo, và không có tấm nào chắn màn.
      await _tap(tester, find.text(L10n.reload));
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text(_vi.itineraryAddUnclear('Cầu Rồng')), findsNothing);
      expect(_pageAction('p-cr'), findsOneWidget);
      expect(server.sent, hasLength(1));
    });
  });

  group('TASK-241 · vuốt để xoá gợi ý', () {
    Future<void> swipe(WidgetTester tester, String placeId) async {
      final row = find.byKey(ValueKey('unscheduled-page-$placeId'));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.drag(row, const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(find.text(_vi.unscheduledRemoveTitle('Cầu Rồng')), findsOneWidget);
    }

    _test('Huỷ thì không gửi; Xoá thì gửi mã dòng kèm `version`, chỉ dòng đó mất', (tester) async {
      final server = await _open(tester, [_idea('p-cr', 'Cầu Rồng'), _idea('p-bn', 'Bà Nà')]);

      await swipe(tester, 'p-cr');
      await _tap(tester, find.text(L10n.cancel));
      expect(server.removals, isEmpty);
      expect(_pageAction('p-cr'), findsOneWidget);

      await swipe(tester, 'p-cr');
      await _tap(tester, find.text(L10n.delete).last);

      expect(server.removals, [(id: 's-p-cr', version: 5)]);
      expect(_pageAction('p-cr'), findsNothing);
      expect(_pageAction('p-bn'), findsOneWidget);
      expect(find.text(L10n.activityDeleted), findsOneWidget);
    });

    _test('máy chủ lỗi, đọc lại vẫn còn gợi ý: báo lỗi, giữ dòng', (tester) async {
      final server = await _open(tester, [_idea('p-cr', 'Cầu Rồng')]);
      server.removeReplies.add(const Err<Itinerary>(ServerFailure()));

      await swipe(tester, 'p-cr');
      await _tap(tester, find.text(L10n.delete).last);

      expect(server.removals, hasLength(1));
      expect(find.text(_vi.stateErrorMessage), findsOneWidget);
      expect(_pageAction('p-cr'), findsOneWidget);
    });

    _test('409: giữ dòng, không gửi lại, "Tải lại" đọc lịch mới', (tester) async {
      final server = await _open(tester, [_idea('p-cr', 'Cầu Rồng')]);
      server.removeReplies.add(
        const Err<Itinerary>(
          ApiFailure(code: 'ITINERARY_VERSION_CONFLICT', messageVi: 'Lịch vừa được sửa ở thiết bị khác.'),
        ),
      );

      await swipe(tester, 'p-cr');
      await _tap(tester, find.text(L10n.delete).last);
      expect(find.text('Lịch vừa được sửa ở thiết bị khác.'), findsOneWidget);
      expect(_pageAction('p-cr'), findsOneWidget);

      server.current = server.current.copyWith(version: 6, unscheduledSuggestions: const []);
      await _tap(tester, find.text(L10n.activityReload));
      expect(server.removals, hasLength(1));
      expect(_page, findsNothing);
    });
  });
}
