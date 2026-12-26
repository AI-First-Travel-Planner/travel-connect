// TASK-033 · TC-03 → TC-06, TC-11, TC-13, TC-16, TC-17, TC-19 → TC-25, TC-36 → TC-38: tấm "Nhập thủ công" của RD-18,
// lưu nơi tự nhập bằng `POST …/itinerary/activities`. Máy chủ giả chỉ ở test.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/domain/destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/shared/schedule/schedule_sheet.dart';
import 'package:travel_connect/core/utils/format.dart' show bare, long;
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary/state/saved_itinerary_controller.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _tripA = '01900000-0000-7000-8000-0000000b0001';
const _destId = '01900000-0000-7000-8000-000000000002';
const _name = 'Thăm nhà cô Ba';
const _invalidText = 'Cần nhập tên nơi; nơi ghim cần có vị trí.';

final _d1 = DateTime(2026, 12, 25);
final _d2 = DateTime(2026, 12, 26);

const _timeout = Err<Itinerary>(NetworkFailure());
const _conflict = Err<Itinerary>(
  ApiFailure(
    code: 'ITINERARY_VERSION_CONFLICT',
    messageVi: 'Vừa sửa ở máy khác.',
  ),
);
const _inProgress = Err<Itinerary>(
  ApiFailure(
    code: 'COMMON_IDEMPOTENCY_IN_PROGRESS',
    messageVi: 'Lần trước còn đang xử lý.',
  ),
);
const _invalid = Err<Itinerary>(
  ApiFailure(
    code: 'ITINERARY_VALIDATION_FAILED',
    messageVi: 'Chỉnh sửa chưa hợp lệ.',
    fieldErrors: [
      FieldError(
        field: 'custom.name',
        code: 'ITINERARY_CUSTOM_PLACE_INVALID',
        messageVi: _invalidText,
      ),
    ],
  ),
);

ActivityPlace _place(
  String id,
  String name, {
  ActivityKind type = ActivityKind.attraction,
}) => ActivityPlace(
  id: id,
  origin: PlaceOrigin.catalog,
  type: type,
  name: name,
  destinationId: _destId,
  visitMinutes: 60,
  openingHours: const OpeningHours(status: DataStatus.unknown),
  price: const PlacePrice(status: DataStatus.unknown),
);

final _places = [
  _place('p-mk', 'Biển Mỹ Khê'),
  _place('p-mq', 'Mì Quảng Bà Mua', type: ActivityKind.dining),
];

ItineraryActivity _act(
  String id,
  ActivityPlace place,
  DateTime date,
  int start,
  int end,
) => ItineraryActivity(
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

/// Ngày 25/12 kết thúc 10:20 (giờ mặc định 10:30), ngày 26/12 trống; `version` 5.
Itinerary _itinerary() => Itinerary(
  tripId: _tripA,
  version: 5,
  days: [
    ItineraryDay(
      date: _d1,
      dayIndex: 1,
      destinationId: _destId,
      activities: [_act('a-1', _places[1], _d1, 480, 620)],
      legs: const [],
    ),
    ItineraryDay(
      date: _d2,
      dayIndex: 2,
      destinationId: _destId,
      activities: const [],
      legs: const [],
    ),
  ],
);

typedef _Post = ({CustomActivityRequest request, String key});

/// Máy chủ giả: `POST` khớp `version` thì ghi hoạt động `user_manual` và tăng `version`, lệch thì 409.
class _Server
    implements
        ItineraryRepository,
        ItinerarySaveRepository,
        PlaceSearchRepository,
        CustomActivityRepository {
  Itinerary current = _itinerary();
  final calls = <String>[];
  final posts = <_Post>[];
  final sent = <ItinerarySaveDraft>[];
  final loads = <FutureOr<Result<Itinerary>> Function()>[];
  final postReplies = <FutureOr<Result<Itinerary>> Function(_Post)>[];
  final searchReplies = <FutureOr<Result<List<ActivityPlace>>> Function()>[];
  var _next = 0;

  int count(String call) => calls.where((c) => c == call).length;

  Iterable<ItineraryActivity> get customs => current.days
      .expand((d) => d.activities)
      .where((a) => a.place.origin == PlaceOrigin.userManual);

  Result<Itinerary> apply(_Post post) {
    final request = post.request;
    if (request.itineraryVersion != current.version) return _conflict;
    final place = ActivityPlace(
      id: 'u-${_next++}',
      origin: PlaceOrigin.userManual,
      type: request.kind,
      name: request.name,
      destinationId: _destId,
      openingHours: const OpeningHours(status: DataStatus.unknown),
      price: const PlacePrice(status: DataStatus.unknown),
    );
    current = current.copyWith(
      version: current.version + 1,
      days: [
        for (final day in current.days)
          if (isSameDate(day.date, request.date))
            day.copyWith(
              activities: [
                ...day.activities,
                _act(
                  'new-$_next',
                  place,
                  day.date,
                  request.startTime,
                  request.endTime,
                ),
              ],
            )
          else
            day,
      ],
    );
    return Ok(current);
  }

  /// Máy chủ nhận và ghi, nhưng câu trả lời không tới app.
  FutureOr<Result<Itinerary>> Function(_Post) get savedButLost => (post) {
    apply(post);
    return _timeout;
  };

  @override
  Future<Result<Itinerary>> load(String tripId) async {
    calls.add('GET');
    return loads.isEmpty ? Ok(current) : loads.removeAt(0)();
  }

  @override
  Future<Result<Itinerary>> saveActivities(
    String tripId,
    ItinerarySaveDraft draft,
  ) async {
    calls.add('PUT');
    sent.add(draft);
    return Ok(current);
  }

  @override
  Future<Result<Itinerary>> add(
    String tripId,
    CustomActivityRequest request,
    String idempotencyKey,
  ) async {
    calls.add('POST');
    final post = (request: request, key: idempotencyKey);
    posts.add(post);
    return postReplies.isEmpty ? apply(post) : postReplies.removeAt(0)(post);
  }

  @override
  Future<Result<List<ActivityPlace>>> search(
    String destinationId, {
    ActivityKind? type,
    String? q,
  }) async {
    calls.add('SEARCH');
    if (searchReplies.isNotEmpty) return searchReplies.removeAt(0)();
    return Ok([
      for (final p in _places)
        if ((type == null || p.type == type) &&
            (q == null || bare(p.name).contains(bare(q))))
          p,
    ]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Catalog implements DestinationCatalogRepository {
  @override
  Future<Result<List<Destination>>> fetchAll() async =>
      const Ok([Destination(id: _destId, name: 'Đà Nẵng', province: '')]);
}

Widget _app(_Server server) => ProviderScope(
  retry: (_, _) => null,
  overrides: [
    itineraryRepositoryProvider.overrideWithValue(server),
    itinerarySaveRepositoryProvider.overrideWithValue(server),
    placeSearchRepositoryProvider.overrideWithValue(server),
    customActivityRepositoryProvider.overrideWithValue(server),
    destinationCatalogRepositoryProvider.overrideWithValue(_Catalog()),
  ],
  child: AppScope(
    state: AppState(),
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const ItineraryScreen.server(
        tripId: _tripA,
        title: 'Hội An 2 ngày',
        city: 'Hội An',
      ),
    ),
  ),
);

void _test(
  String description,
  Future<void> Function(WidgetTester) body, {
  Size size = const Size(2400, 2400),
}) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await body(tester);
    await tester.pumpWidget(const SizedBox());
  });
}

Future<_Server> _open(WidgetTester tester, {_Server? server}) async {
  final repo = server ?? _Server();
  await tester.pumpWidget(_app(repo));
  await tester.pumpAndSettle();
  return repo;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openSheet(WidgetTester tester, {String? menu}) async {
  await _tap(tester, find.byTooltip(_vi.itineraryAddToDay(1)));
  await _tap(tester, find.text(menu ?? _vi.addMenuAttraction));
}

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

final _footer = find.byKey(const ValueKey('manual-footer'));
final _emptyState = find.byKey(const ValueKey('manual-empty'));
final _nameField = find.byKey(const ValueKey('manual-name'));
final _choose = find.byKey(const ValueKey('manual-schedule'));
final _submitButton = find.byKey(const ValueKey('schedule-submit'));
final _sheet63m = find.byType(ScheduleSheet);

String _nameText(WidgetTester tester) =>
    tester.widget<TextField>(_nameField).controller!.text;

bool _chooseEnabled(WidgetTester tester) =>
    tester.widget<AppButton>(_choose).onPressed != null;

Future<void> _typeName(WidgetTester tester, String text) async {
  await tester.enterText(_nameField, text);
  await tester.pumpAndSettle();
}

/// Mở tấm "Nhập thủ công" từ nút chân, gõ [name], chọn giờ bắt đầu mặc định và 1 giờ, chưa bấm thêm.
Future<void> _toSchedule(WidgetTester tester, {String name = _name}) async {
  await _tap(tester, _footer);
  await _typeName(tester, name);
  await _tap(tester, _choose);
  await _tap(tester, find.widgetWithText(AppChip, long(60)));
}

Future<void> _submit(WidgetTester tester) => _tap(tester, _submitButton);

Future<void> _closeTop(WidgetTester tester) =>
    _tap(tester, find.byTooltip(_vi.placeSheetClose).last);

/// Snackbar che nút cộng: chờ nó tắt trước khi mở lại tấm.
Future<void> _snackGone(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

final _added = find.text(_vi.itineraryAdded('25 thg 12'));

void main() {
  group('TC-03 · mở "Nhập thủ công"', () {
    _test('gõ "zzz" không có kết quả → tên điền sẵn "zzz"', (tester) async {
      await _open(tester);
      await _openSheet(tester);
      await _type(tester, 'zzz');

      await _tap(tester, _footer);

      expect(_nameText(tester), 'zzz');
      expect(find.text(_vi.placeManual), findsOneWidget);
      expect(find.text(_vi.itineraryAddToDay(1)), findsOneWidget);
    });

    _test(
      'mở từ nút chân khi ô tìm trống → tên trống, "Chọn ngày và giờ" khoá',
      (tester) async {
        await _open(tester);
        await _openSheet(tester);

        await _tap(tester, _footer);

        expect(_nameText(tester), isEmpty);
        expect(find.text(_vi.manualChooseTime), findsOneWidget);
        expect(_chooseEnabled(tester), isFalse);
      },
    );

    _test('chữ tìm có kết quả → không điền sẵn', (tester) async {
      await _open(tester);
      await _openSheet(tester);
      await _type(tester, 'bien');

      await _tap(tester, _footer);

      expect(_nameText(tester), isEmpty);
    });

    _test(
      'chữ tìm dài hơn 60 ký tự, có khoảng trắng hai đầu → cắt rồi lấy 60 ký tự đầu',
      (tester) async {
        await _open(tester);
        await _openSheet(tester);
        await _type(tester, '  ${'z' * 80}  ');

        await _tap(tester, _footer);

        expect(_nameText(tester), 'z' * 60);
      },
    );

    _test('tìm đang lỗi → tên trống', (tester) async {
      final server = _Server()
        ..searchReplies.add(() => const Err(ServerFailure()));
      await _open(tester, server: server);
      await _openSheet(tester);

      await _tap(tester, _footer);

      expect(_nameText(tester), isEmpty);
    });
  });

  group('TC-04 · chip điền nhanh', () {
    _test('"Mua sắm" điền tên và mở nút; xoá hết tên thì nút khoá', (
      tester,
    ) async {
      await _open(tester);
      await _openSheet(tester);
      await _tap(tester, _footer);

      await _tap(tester, find.widgetWithText(AppChip, _vi.manualChipShop));

      expect(_nameText(tester), _vi.manualChipShop);
      expect(_chooseEnabled(tester), isTrue);
      await _typeName(tester, '');
      expect(_chooseEnabled(tester), isFalse);
    });

    _test('"Đi dạo", "Gặp bạn bè" điền đúng chữ của chip', (tester) async {
      await _open(tester);
      await _openSheet(tester);
      await _tap(tester, _footer);

      await _tap(tester, find.widgetWithText(AppChip, _vi.manualChipWalk));
      expect(_nameText(tester), _vi.manualChipWalk);
      await _tap(tester, find.widgetWithText(AppChip, _vi.manualChipFriends));
      expect(_nameText(tester), _vi.manualChipFriends);
    });

    _test('chỉ có khoảng trắng → nút khoá (AC-2)', (tester) async {
      await _open(tester);
      await _openSheet(tester);
      await _tap(tester, _footer);

      await _typeName(tester, '    ');

      expect(_chooseEnabled(tester), isFalse);
    });
  });

  _test('TC-05: tên 61 ký tự → ô dừng ở 60', (tester) async {
    await _open(tester);
    await _openSheet(tester);
    await _tap(tester, _footer);

    await _typeName(tester, 'a' * 61);

    expect(_nameText(tester), hasLength(60));
  });

  _test('TC-06: "Quay lại tìm kiếm" → tấm RD-18, ô tìm còn "zzz"', (
    tester,
  ) async {
    await _open(tester);
    await _openSheet(tester);
    await _type(tester, 'zzz');
    await _tap(tester, _footer);

    await _tap(tester, find.text(_vi.manualBack));

    expect(_nameField, findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'zzz',
    );
    expect(find.text(_vi.placeNotFound('Đà Nẵng')), findsOneWidget);
  });

  _test(
    'TC-38: nút quay lại của máy → về nội dung tìm, còn chữ tìm; lần nữa thì đóng tấm',
    (tester) async {
      await _open(tester);
      await _openSheet(tester);
      await _type(tester, 'zzz');
      await _tap(tester, _footer);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(_nameField, findsNothing);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'zzz',
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(_vi.placeSearchHint), findsNothing);
      expect(find.byTooltip(_vi.itineraryAddToDay(1)), findsOneWidget);
    },
  );

  _test('nút đóng ở "Nhập thủ công" đóng cả tấm về RD-63, không đổi lịch', (
    tester,
  ) async {
    final server = await _open(tester);
    await _openSheet(tester);
    await _tap(tester, _footer);
    await _typeName(tester, _name);

    await _closeTop(tester);

    expect(_nameField, findsNothing);
    expect(find.text(_vi.placeSearchHint), findsNothing);
    expect(server.calls.where((c) => c == 'POST' || c == 'PUT'), isEmpty);
  });

  group('TC-23 · nút "Nhập thủ công" ở hai trạng thái trống', () {
    _test('loại chưa có dữ liệu: câu cũ còn nguyên, nút mở tấm', (
      tester,
    ) async {
      final server = _Server()..searchReplies.add(() => const Ok([]));
      await _open(tester, server: server);
      await _openSheet(tester);

      expect(find.text(_vi.placeNoData('Đà Nẵng')), findsOneWidget);
      await _tap(tester, _emptyState);

      expect(_nameField, findsOneWidget);
      expect(_nameText(tester), isEmpty);
    });

    _test(
      'không thấy kết quả "zzz": câu cũ còn nguyên, nút mở tấm, tên điền "zzz"',
      (tester) async {
        await _open(tester);
        await _openSheet(tester);
        await _type(tester, 'zzz');

        expect(find.text(_vi.placeNotFound('Đà Nẵng')), findsOneWidget);
        await _tap(tester, _emptyState);

        expect(_nameText(tester), 'zzz');
      },
    );
  });

  group('TC-11 · thêm nơi tự nhập', () {
    _test(
      'không cảnh báo giờ mở cửa; POST source manual; snackbar "Đã thêm vào {ngày}"',
      (tester) async {
        final server = await _open(tester);
        await _openSheet(tester);

        await _toSchedule(tester);
        expect(_sheet63m, findsOneWidget);
        expect(find.text(_vi.scheduleMissingHours), findsNothing);
        await _submit(tester);

        expect(_sheet63m, findsNothing);
        expect(server.count('POST'), 1);
        final request = server.posts.single.request;
        expect(
          (request.name, request.kind, request.itineraryVersion),
          (_name, ActivityKind.attraction, 5),
        );
        expect(
          (request.date, request.startTime, request.endTime),
          (_d1, 630, 690),
        );
        expect(server.posts.single.key, isNotEmpty);
        expect(_added, findsOneWidget);
        expect(server.customs.single.place.name, _name);
      },
    );

    _test('tên cắt hai đầu và gộp khoảng trắng; tên đưa sang RD-63m', (
      tester,
    ) async {
      final server = await _open(tester);
      await _openSheet(tester);

      await _toSchedule(tester, name: '  Thăm   nhà  cô Ba ');

      expect(find.text(_name), findsWidgets);
      await _submit(tester);
      expect(server.posts.single.request.name, _name);
    });

    _test('đóng RD-63m → về "Nhập thủ công" còn tên', (tester) async {
      await _open(tester);
      await _openSheet(tester);
      await _tap(tester, _footer);
      await _typeName(tester, _name);
      await _tap(tester, _choose);

      await _closeTop(tester);

      expect(_sheet63m, findsNothing);
      expect(_nameText(tester), _name);
    });

    _test(
      'TC-22: chip Ăn uống, Chỗ ở, Tour → kind dining, lodging, attraction',
      (tester) async {
        for (final (chip, kind) in [
          (_vi.placeChipDining, ActivityKind.dining),
          (_vi.placeChipLodging, ActivityKind.lodging),
          (_vi.placeChipTour, ActivityKind.attraction),
        ]) {
          final server = await _open(tester);
          await _openSheet(tester);
          await _tap(tester, find.widgetWithText(AppChip, chip));

          await _toSchedule(tester);
          await _submit(tester);

          expect(server.posts.single.request.kind, kind, reason: chip);
          await tester.pumpWidget(const SizedBox());
        }
      },
    );

    _test('TC-24: tên lấy từ ô tìm "zzz" → "Tìm gần đây" không có "zzz"', (
      tester,
    ) async {
      await _open(tester);
      await _openSheet(tester);
      await _type(tester, 'zzz');
      await _tap(tester, _emptyState);
      await _tap(tester, _choose);
      await _tap(tester, find.widgetWithText(AppChip, long(60)));
      await _submit(tester);
      await _snackGone(tester);

      await _openSheet(tester);

      expect(find.text(_vi.placeRecent), findsNothing);
      expect(find.text('zzz'), findsNothing);
    });
  });

  group('TC-13 · máy chủ từ chối tên', () {
    _test(
      '422 ITINERARY_CUSTOM_PLACE_INVALID → về "Nhập thủ công", giữ tên, câu của máy chủ dưới ô tên',
      (tester) async {
        final server = _Server()..postReplies.add((_) => _invalid);
        await _open(tester, server: server);
        await _openSheet(tester);

        await _toSchedule(tester);
        await _submit(tester);

        expect(_sheet63m, findsNothing);
        expect(_nameText(tester), _name);
        expect(find.text(_invalidText), findsOneWidget);
        expect(server.count('POST'), 1);
        // Gõ thì câu mất.
        await _typeName(tester, '$_name 2');
        expect(find.text(_invalidText), findsNothing);
      },
    );
  });

  group('chống thêm trùng', () {
    _test(
      'TC-16: hết giờ chờ → "Thử lại" → 201: hai POST cùng thân, cùng key; một hoạt động',
      (tester) async {
        final server = _Server()..postReplies.add((_) => _timeout);
        await _open(tester, server: server);
        await _openSheet(tester);
        await _toSchedule(tester);
        await _submit(tester);
        expect(find.text(_vi.stateOfflineMessage), findsOneWidget);

        await _tap(tester, find.text(_vi.stateRetry));

        expect(server.count('POST'), 2);
        final (a, b) = (server.posts[0], server.posts[1]);
        expect(b.key, a.key);
        expect(
          (
            b.request.name,
            b.request.kind,
            b.request.date,
            b.request.startTime,
            b.request.endTime,
          ),
          (
            a.request.name,
            a.request.kind,
            a.request.date,
            a.request.startTime,
            a.request.endTime,
          ),
        );
        expect(b.request.itineraryVersion, a.request.itineraryVersion);
        expect(server.customs, hasLength(1));
        expect(_added, findsOneWidget);
      },
    );

    _test(
      'TC-17: hết giờ chờ, máy chủ đã lưu, đổi giờ rồi thêm → đọc lại, không POST thứ hai',
      (tester) async {
        final server = _Server();
        server.postReplies.add(server.savedButLost);
        await _open(tester, server: server);
        await _openSheet(tester);
        await _toSchedule(tester);
        await _submit(tester);

        await _tap(tester, find.byTooltip(_vi.scheduleLater));
        await _submit(tester);

        expect(server.count('POST'), 1);
        expect(server.customs, hasLength(1));
        expect(
          find.text(_vi.itineraryAddedEarlier(_name, '25 thg 12', '10:30')),
          findsOneWidget,
        );
      },
    );

    _test(
      'TC-19: 409 COMMON_IDEMPOTENCY_IN_PROGRESS khi gửi lại → banner, "Thử lại" cùng key, bản ghi còn',
      (tester) async {
        final server = _Server()
          ..postReplies.add((_) => _timeout)
          ..postReplies.add((_) => _inProgress);
        await _open(tester, server: server);
        await _openSheet(tester);
        await _toSchedule(tester);
        await _submit(tester);

        await _tap(tester, find.text(_vi.stateRetry));

        expect(find.text('Lần trước còn đang xử lý.'), findsOneWidget);
        expect(find.text(_vi.stateRetry), findsOneWidget);
        final container = ProviderScope.containerOf(tester.element(_sheet63m));
        expect(container.read(unclearSavesProvider(_tripA)), hasLength(1));
        await _tap(tester, find.text(_vi.stateRetry));

        expect(server.count('POST'), 3);
        expect({for (final p in server.posts) p.key}, hasLength(1));
        expect(server.customs, hasLength(1));
        expect(_added, findsOneWidget);
      },
    );

    _test(
      'TC-20: 409 ITINERARY_VERSION_CONFLICT → "Tải lại" → thêm lại: version mới, key mới',
      (tester) async {
        final server = _Server();
        server.postReplies.add((_) {
          server.current = server.current.copyWith(version: 7);
          return _conflict;
        });
        await _open(tester, server: server);
        await _openSheet(tester);
        await _toSchedule(tester);
        await _submit(tester);

        await _tap(tester, find.text(L10n.reload));
        await _submit(tester);

        expect(server.count('POST'), 2);
        expect(server.posts[0].request.itineraryVersion, 5);
        expect(server.posts[1].request.itineraryVersion, 7);
        expect(server.posts[1].key, isNot(server.posts[0].key));
        expect(_added, findsOneWidget);
      },
    );

    _test(
      'TC-36: hết giờ chờ → đóng RD-63m → đọc lại đã có → về RD-63, "Đã thêm vào {ngày}"',
      (tester) async {
        final server = _Server();
        server.postReplies.add(server.savedButLost);
        await _open(tester, server: server);
        await _openSheet(tester);
        await _toSchedule(tester);
        await _submit(tester);

        await _closeTop(tester);

        expect(find.text(_vi.placeSearchHint), findsNothing);
        expect(_nameField, findsNothing);
        expect(_added, findsOneWidget);
        expect(server.count('POST'), 1);
      },
    );

    _test(
      'TC-36: đọc lại lỗi → ở lại "Nhập thủ công", còn tên, "Chưa rõ…" kèm "Tải lại"; không POST thứ hai',
      (tester) async {
        final server = _Server()..postReplies.add((_) => _timeout);
        await _open(tester, server: server);
        await _openSheet(tester);
        await _toSchedule(tester);
        await _submit(tester);
        server.loads.add(() => const Err(OfflineFailure()));

        await _closeTop(tester);

        expect(_nameText(tester), _name);
        expect(find.text(_vi.itineraryAddUnclear(_name)), findsOneWidget);
        expect(find.text(L10n.reload), findsOneWidget);
        expect(server.count('POST'), 1);
      },
    );

    _test(
      'TC-37: đóng RD-63m rồi đóng RD-18 lúc đang đọc lại; đọc lỗi → "Tải lại" ở RD-63, lịch đã có',
      (tester) async {
        final server = _Server();
        server.postReplies.add(server.savedButLost);
        await _open(tester, server: server);
        await _openSheet(tester);
        await _toSchedule(tester);
        await _submit(tester);
        final gate = Completer<void>();
        server.loads.add(() async {
          await gate.future;
          return const Err(OfflineFailure());
        });

        await _closeTop(tester);
        await _closeTop(tester);
        gate.complete();
        await tester.pumpAndSettle();
        expect(find.text(_vi.itineraryAddUnclear(_name)), findsOneWidget);
        await _tap(tester, find.text(L10n.reload));

        expect(
          find.text(_vi.itineraryAddedEarlier(_name, '25 thg 12', '10:30')),
          findsOneWidget,
        );
        expect(server.count('POST'), 1);
      },
    );
  });

  _test(
    'TC-21: lịch có một nơi tự nhập → thêm nơi có sẵn: PUT còn đủ hoạt động tự nhập, đúng id và placeId',
    (tester) async {
      final server = _Server();
      server.apply((request: _request(), key: 'k'));
      final custom = server.customs.single;
      await _open(tester, server: server);
      await _openSheet(tester);

      await _tap(tester, find.text('Biển Mỹ Khê'));
      await _submit(tester);

      final kept = [
        for (final a in server.sent.single.days.expand((d) => d.activities))
          (a.id, a.placeId),
      ];
      expect(kept, contains((custom.id, custom.place.id)));
      expect(server.count('PUT'), 1);
      expect(server.count('POST'), 0);
    },
  );

  _test(
    'TC-25: chữ 1.3 trên 360×640, bàn phím mở → không tràn, "Chọn ngày và giờ" thấy được, vùng chạm ≥48dp',
    (tester) async {
      tester.view.viewInsets = const FakeViewPadding(bottom: 840);
      addTearDown(tester.view.resetViewInsets);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester);
      await _openSheet(tester);

      await _tap(tester, _footer);
      await _typeName(tester, _name);

      final area = tester.getRect(_choose);
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(area.height, greaterThanOrEqualTo(48));
      expect(area.bottom, lessThanOrEqualTo(screen.height - 280));
      expect(area.top, greaterThanOrEqualTo(0));
      for (final chip in [
        _vi.manualChipWalk,
        _vi.manualChipShop,
        _vi.manualChipFriends,
      ]) {
        expect(
          tester.getSize(find.widgetWithText(AppChip, chip)).height,
          greaterThanOrEqualTo(48),
          reason: chip,
        );
      }
      expect(tester.takeException(), isNull);
    },
    size: const Size(1080, 1920),
  );
}

CustomActivityRequest _request() => CustomActivityRequest(
  itineraryVersion: 5,
  name: 'Nhà người quen',
  kind: ActivityKind.attraction,
  date: _d2,
  startTime: 600,
  endTime: 660,
);
