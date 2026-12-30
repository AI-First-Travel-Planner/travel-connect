// TASK-041 · TC-06 đến TC-12, TC-15, TC-17 đến TC-20: lối vào ở RD-63, tấm RD-16, màn RD-16b, tấm RD-16c.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/export/file_export_service.dart';
import 'package:travel_connect/core/export/pdf_document_builder.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_cost/domain/cost_estimate.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_sheet_mapper.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/itinerary/state/saved_itinerary_controller.dart';
import 'package:travel_connect/features/trip_export/presentation/a4_preview.dart';
import 'package:travel_connect/features/trip_export/presentation/itinerary_table_screen.dart';

import '../../support/sample_plan.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));
const _tripId = '01900000-0000-7000-8000-0000000b0041';

class _Repo extends Fake implements ItineraryRepository {
  _Repo(this.reply);

  Result<Itinerary> reply;
  var loads = 0;

  @override
  Future<Result<Itinerary>> load(String tripId) async {
    loads++;
    return reply;
  }
}

typedef _File = ({String name, Uint8List bytes, String mime});

/// Bản thay của dịch vụ tệp: ghi lại từng lượt, trả [saveReply] hoặc [shareReply].
class _Files implements FileExportService {
  final saves = <_File>[];
  final shares = <_File>[];
  Future<SaveOutcome> Function() saveReply = () async => const Saved('Lich-trinh-Da-Nang.pdf');
  Future<Result<void>> Function() shareReply = () async => const Ok(null);

  @override
  Future<SaveOutcome> save(String fileName, Uint8List bytes, String mimeType) {
    saves.add((name: fileName, bytes: bytes, mime: mimeType));
    return saveReply();
  }

  @override
  Future<Result<void>> share(String fileName, Uint8List bytes, String mimeType) {
    shares.add((name: fileName, bytes: bytes, mime: mimeType));
    return shareReply();
  }

  @override
  Future<Result<void>> shareFile(String path, String mimeType) => throw UnimplementedError('Màn này chia sẻ bằng bytes');
}

Itinerary _itinerary({int days = 2, int stops = 2, String first = 'Biển Mỹ Khê'}) => Itinerary(
  tripId: _tripId,
  version: 1,
  costEstimate: const CostEstimate(
    totalVnd: 700000,
    budgetVnd: 1000000,
    isOverBudget: false,
    overBudgetVnd: 0,
    isIncomplete: true,
    excludesIntercityTransport: true,
    travelerCountUsed: 2,
    isTravelerCountAssumed: false,
    groups: [CostGroup(category: CostCategory.contingency, amountVnd: 63000, status: CostStatus.known)],
  ),
  days: [
    for (var d = 0; d < days; d++)
      ItineraryDay(
        date: DateTime(2026, 12, 12 + d),
        dayIndex: d + 1,
        destinationId: 'd',
        legs: const [],
        activities: [
          for (var s = 0; s < stops; s++)
            ItineraryActivity(
              id: 'a-$d-$s',
              version: 1,
              position: s + 1,
              kind: ActivityKind.attraction,
              date: DateTime(2026, 12, 12 + d),
              startTime: 480 + 60 * s,
              endTime: 540 + 60 * s,
              durationMinutes: 60,
              place: ActivityPlace(
                id: 'p-$d-$s',
                origin: PlaceOrigin.catalog,
                type: ActivityKind.attraction,
                name: d == 0 && s == 0 ? first : 'Khu danh thắng Ngũ Hành Sơn $d.$s',
                destinationId: 'd',
                openingHours: const OpeningHours(status: DataStatus.unknown),
                price: s.isEven
                    ? const PlacePrice(status: DataStatus.known, amountVnd: 50000)
                    : const PlacePrice(status: DataStatus.unknown),
              ),
              isPinned: false,
              warnings: const [],
            ),
        ],
      ),
  ],
);

Widget _host(Widget home, {_Repo? repo, _Files? files, AppState? state, bool dark = false, double scale = 1}) =>
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        itineraryRepositoryProvider.overrideWithValue(repo ?? _Repo(Ok(_itinerary()))),
        fileExportServiceProvider.overrideWithValue(files ?? _Files()),
      ],
      child: AppScope(
        state: state ?? AppState(),
        child: MaterialApp(
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: home,
        ),
      ),
    );

const _server = ItineraryScreen.server(tripId: _tripId, title: 'Đà Nẵng 3 ngày', city: 'Đà Nẵng');

Widget _table({Itinerary? itinerary}) =>
    ItineraryTableScreen(sheet: itinerarySheetFrom(itinerary ?? _itinerary(), title: 'Đà Nẵng', city: 'Đà Nẵng'));

void _test(String description, Future<void> Function(WidgetTester) body, {Size size = const Size(800, 1000)}) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// PDF dựng ở isolate riêng nên cần thời gian thật; chờ tới khi [done].
Future<void> _until(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 500 && !done(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
  expect(done(), isTrue, reason: 'quá thời gian chờ');
  await tester.pump();
}

Finder _inPreview(String text) => find.descendant(of: find.byType(A4Preview), matching: find.text(text));
AppButton _button(WidgetTester tester, String label) => tester.widget(find.widgetWithText(AppButton, label));
Switch _switch(WidgetTester tester) => tester.widget(find.byType(Switch));

void _expectIdle(WidgetTester tester) {
  expect(_button(tester, 'Tải PDF').onPressed, isNotNull);
  expect(_button(tester, 'Tải PDF').busy, isFalse);
  expect(_button(tester, 'Gửi').onPressed, isNotNull);
  expect(_switch(tester).onChanged, isNotNull);
}

void _expectBusy(WidgetTester tester) {
  expect(_button(tester, 'Đang tạo PDF…').busy, isTrue);
  expect(_button(tester, 'Gửi').onPressed, isNull);
  expect(_switch(tester).onChanged, isNull);
}

Future<void> _openMenu(WidgetTester tester) => _tap(tester, find.byTooltip(_vi.itineraryTripOptions));

Future<void> _openTableFromTrip(WidgetTester tester) async {
  await _openMenu(tester);
  await _tap(tester, find.text('Xuất lịch trình'));
  await _tap(tester, find.text('Bảng lịch trình'));
}

Future<void> _shareToOtherApp(WidgetTester tester) async {
  await _tap(tester, find.text('Gửi'));
  await tester.tap(find.text('Ứng dụng khác'));
  await tester.pump();
}

void main() {
  tearDown(AppColors.reset);

  group('TC-06 · lối vào ở menu RD-63', () {
    _test('lịch trên máy chủ: có "Xuất lịch trình", bốn mục cũ còn nguyên', (tester) async {
      await tester.pumpWidget(_host(_server));
      await tester.pumpAndSettle();
      await _openMenu(tester);
      final items = tester.widgetList<PopupMenuItem<String>>(find.byType(PopupMenuItem<String>));
      expect([for (final i in items) (i.child! as Text).data], [
        _vi.itineraryMenuEstimate,
        _vi.itineraryMenuShare,
        _vi.itineraryMenuMembers,
        _vi.itineraryMenuManage,
        'Xuất lịch trình',
      ]);
    });

    _test('lịch cục bộ: không có mục xuất', (tester) async {
      final state = AppState();
      final draft = TripDraft(
        destinations: const [Destination(name: 'Hội An', province: 'Quảng Nam')],
        start: DateTime(2026, 12, 12),
        end: DateTime(2026, 12, 13),
      );
      final trip = state.addTrip(draft);
      state.savePlan(trip, samplePlan(draft).first);
      await tester.pumpWidget(_host(ItineraryScreen(trip: trip), state: state));
      await tester.pumpAndSettle();
      await _openMenu(tester);
      expect(find.text(_vi.itineraryMenuEstimate), findsOneWidget);
      expect(find.text('Xuất lịch trình'), findsNothing);
    });

    _test('chuyến chưa có lịch: không có menu', (tester) async {
      await tester.pumpWidget(
        _host(_server, repo: _Repo(const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND')))),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip(_vi.itineraryTripOptions), findsNothing);
      expect(find.text('Xuất lịch trình'), findsNothing);
    });
  });

  _test('TC-07 · mở bảng từ RD-63: công tắc bật, bảng đủ dòng, không đọc lại máy chủ', (tester) async {
    final repo = _Repo(Ok(_itinerary()));
    await tester.pumpWidget(_host(_server, repo: repo));
    await tester.pumpAndSettle();
    await _openTableFromTrip(tester);

    expect(find.widgetWithText(AppBar, 'Bảng lịch trình'), findsOneWidget);
    expect(find.text('Xuất lịch trình'), findsNothing, reason: 'tấm đã đóng');
    expect(_switch(tester).value, isTrue);
    expect(_inPreview('Lịch trình Đà Nẵng 3 ngày'), findsOneWidget);
    expect(_inPreview('12/12 – 13/12/2026 · 2 người'), findsOneWidget);
    expect(_inPreview('Ngày 1 · 12/12'), findsOneWidget);
    expect(_inPreview('100.000 đ'), findsNWidgets(2));
    expect(_inPreview('chưa gồm'), findsNWidgets(2));
    expect(tester.widget<Text>(_inPreview('chưa gồm').first).style!.fontStyle, FontStyle.italic);
    expect(_inPreview('Tổng ước tính 700.000 đ'), findsOneWidget);
    expect(_inPreview('Ước tính chưa đủ'), findsOneWidget);
    expect(find.bySemanticsLabel('Xem trước bảng lịch trình'), findsOneWidget);
    expect(repo.loads, 1);
  });

  _test('TC-08 · tắt công tắc: mất cột chi phí và phần cuối', (tester) async {
    await tester.pumpWidget(_host(_table()));
    expect(_inPreview('Chi phí ước tính'), findsOneWidget);
    await _tap(tester, find.byType(Switch));
    expect(_inPreview('Chi phí ước tính'), findsNothing);
    expect(_inPreview('Tổng ước tính 700.000 đ'), findsNothing);
    expect(_inPreview('Ước tính chưa đủ'), findsNothing);
    expect(_inPreview('Biển Mỹ Khê'), findsOneWidget);
    await _tap(tester, find.text('Gồm chi phí ước tính'));
    expect(_inPreview('Tổng ước tính 700.000 đ'), findsOneWidget);
  });

  _test('TC-09 · giao diện tối: giấy vẫn trắng, chữ đen', (tester) async {
    AppColors.apply(Brightness.dark);
    await tester.pumpWidget(_host(_table(), dark: true));
    final paper = tester.widget<Material>(
      find.descendant(of: find.byType(A4Preview), matching: find.byType(Material)).first,
    );
    expect(paper.color, Colors.white);
    expect(tester.widget<Text>(_inPreview('Biển Mỹ Khê')).style!.color, Colors.black);
  });

  group('TC-10, TC-12 · Tải PDF', () {
    _test('khoá khi đang tạo, xong báo "Đã lưu"', (tester) async {
      final gate = Completer<SaveOutcome>();
      final files = _Files()..saveReply = (() => gate.future);
      await tester.pumpWidget(_host(_table(), files: files));
      await tester.tap(find.text('Tải PDF'));
      await tester.pump();
      _expectBusy(tester);
      await _until(tester, () => files.saves.isNotEmpty);
      _expectBusy(tester);
      expect(find.byType(SnackBar), findsNothing);

      gate.complete(const Saved('Lich-trinh-Da-Nang.pdf'));
      await tester.pumpAndSettle();
      expect(find.text('Đã lưu "Lich-trinh-Da-Nang.pdf".'), findsOneWidget);
      final file = files.saves.single;
      expect(file.name, 'Lich-trinh-Da-Nang.pdf');
      expect(file.mime, 'application/pdf');
      expect(String.fromCharCodes(file.bytes.take(4)), '%PDF');
      _expectIdle(tester);
    });

    _test('ghi lỗi: báo lỗi, nút mở lại', (tester) async {
      final files = _Files()..saveReply = (() async => const SaveFailed());
      await tester.pumpWidget(_host(_table(), files: files));
      await tester.tap(find.text('Tải PDF'));
      await _until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
      expect(find.text(_vi.stateErrorMessage), findsOneWidget);
      expect(find.textContaining('Đã lưu'), findsNothing);
      _expectIdle(tester);
    });

    _test('AC-9 · không dựng được PDF: báo lỗi, nút mở lại, không mở hộp thoại lưu', (tester) async {
      final files = _Files();
      await tester.pumpWidget(_host(_table(), files: files));
      final messenger = tester.binding.defaultBinaryMessenger;
      // Không đọc được phông.
      messenger.setMockMessageHandler('flutter/assets', (_) async => null);
      addTearDown(() => messenger.setMockMessageHandler('flutter/assets', null));
      await tester.tap(find.text('Tải PDF'));
      await _until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
      expect(find.text(_vi.stateErrorMessage), findsOneWidget);
      expect(files.saves, isEmpty);
      _expectIdle(tester);
    });

    _test('AC-4 · tắt chi phí rồi lưu và gửi: tệp dựng theo bảng không chi phí', (tester) async {
      final files = _Files();
      await tester.pumpWidget(_host(_table(), files: files));
      await _tap(tester, find.byType(Switch));
      await tester.tap(find.text('Tải PDF'));
      await _until(tester, () => files.saves.isNotEmpty);
      await tester.pumpAndSettle();
      await _shareToOtherApp(tester);
      await _until(tester, () => files.shares.isNotEmpty);
      await tester.pumpAndSettle();

      Future<int> length({required bool includeCost}) async => (await tester.runAsync(
        () async => buildA4Pdf(
          itinerarySheetFrom(_itinerary(), title: 'Đà Nẵng', city: 'Đà Nẵng')
              .toPdfSpec(includeCost: includeCost, labels: itinerarySheetLabels(_vi)),
          await PdfFonts.load(),
        ),
      ))!.length;
      final without = await length(includeCost: false);
      expect(await length(includeCost: true), isNot(without));
      expect(files.saves.single.bytes.length, without);
      expect(files.shares.single.bytes.length, without);
    });

    _test('TC-12 · huỷ hộp thoại: không báo gì, nút mở lại', (tester) async {
      final files = _Files()..saveReply = (() async => const SaveCancelled());
      await tester.pumpWidget(_host(_table(), files: files));
      await tester.tap(find.text('Tải PDF'));
      await _until(tester, () => files.saves.isNotEmpty);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      _expectIdle(tester);
    });
  });

  group('TC-11, TC-20 · Gửi', () {
    _test('Ứng dụng khác: share nhận PDF, báo đã mở bảng chia sẻ', (tester) async {
      final files = _Files();
      await tester.pumpWidget(_host(_table(), files: files));
      await _tap(tester, find.text('Gửi'));
      expect(find.text('Gửi bảng lịch trình'), findsOneWidget);
      expect(find.text('Lich-trinh-Da-Nang.pdf'), findsOneWidget);
      await tester.tap(find.text('Ứng dụng khác'));
      await _until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
      expect(find.text('Đã mở bảng chia sẻ của điện thoại.'), findsOneWidget);
      expect(files.shares.single.name, 'Lich-trinh-Da-Nang.pdf');
      expect(files.shares.single.mime, 'application/pdf');
      expect(String.fromCharCodes(files.shares.single.bytes.take(4)), '%PDF');
      expect(files.saves, isEmpty);
      _expectIdle(tester);
    });

    _test('đóng tấm mà không chọn: không dựng gì', (tester) async {
      final files = _Files();
      await tester.pumpWidget(_host(_table(), files: files));
      await _tap(tester, find.text('Gửi'));
      await _tap(tester, find.byTooltip('Đóng'));
      expect(find.text('Gửi bảng lịch trình'), findsNothing);
      expect(files.shares, isEmpty);
      _expectIdle(tester);
    });

    _test('không mở được: báo lỗi, nút mở lại', (tester) async {
      final files = _Files()..shareReply = (() async => const Err(NetworkFailure()));
      await tester.pumpWidget(_host(_table(), files: files));
      await _shareToOtherApp(tester);
      await _until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
      expect(find.text(_vi.stateErrorMessage), findsOneWidget);
      _expectIdle(tester);
    });

    _test('TC-20 · đang dựng để gửi thì chạm "Tải PDF" không tạo thêm lượt', (tester) async {
      final gate = Completer<Result<void>>();
      final files = _Files()..shareReply = (() => gate.future);
      await tester.pumpWidget(_host(_table(), files: files));
      await _shareToOtherApp(tester);
      await tester.pump(const Duration(seconds: 1));
      _expectBusy(tester);
      await tester.tap(find.text('Đang tạo PDF…'));
      await _until(tester, () => files.shares.isNotEmpty);
      gate.complete(const Ok(null));
      await tester.pumpAndSettle();
      expect(files.shares, hasLength(1));
      expect(files.saves, isEmpty);
      _expectIdle(tester);
    });
  });

  _test('TC-15 · lịch đổi khi màn đang mở: xem trước, lưu, chia sẻ vẫn theo bản lúc mở', (tester) async {
    final opened = _itinerary();
    final repo = _Repo(Ok(opened));
    final files = _Files();
    await tester.pumpWidget(_host(_server, repo: repo, files: files));
    await tester.pumpAndSettle();
    await _openTableFromTrip(tester);

    final container = ProviderScope.containerOf(tester.element(find.byType(ItineraryTableScreen)), listen: false);
    final changed = _itinerary(days: 4, stops: 8, first: 'Bán đảo Sơn Trà');
    repo.reply = Ok(changed);
    await container.read(savedItineraryProvider(_tripId).notifier).reload();
    await tester.pumpAndSettle();
    expect(container.read(savedItineraryProvider(_tripId)).value, same(changed));
    expect(_inPreview('Biển Mỹ Khê'), findsOneWidget);
    expect(_inPreview('Bán đảo Sơn Trà'), findsNothing);

    await tester.tap(find.text('Tải PDF'));
    await _until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
    await tester.pumpAndSettle();
    await _shareToOtherApp(tester);
    await _until(tester, () => files.shares.isNotEmpty);
    await tester.pumpAndSettle();

    Future<int> length(Itinerary i) async => (await tester.runAsync(
      () async => buildA4Pdf(
        itinerarySheetFrom(i, title: 'Đà Nẵng 3 ngày', city: 'Đà Nẵng')
            .toPdfSpec(includeCost: true, labels: itinerarySheetLabels(_vi)),
        await PdfFonts.load(),
      ),
    ))!.length;
    final before = await length(opened);
    expect(await length(changed), isNot(before));
    expect(files.saves.single.bytes.length, before);
    expect(files.shares.single.bytes.length, before);
  });

  group('TC-17 · rời màn khi đang tạo', () {
    Future<_Files> leaveAfter(WidgetTester tester, Completer<SaveOutcome> gate, {required bool built}) async {
      final files = _Files()..saveReply = (() => gate.future);
      await tester.pumpWidget(_host(_server, files: files));
      await tester.pumpAndSettle();
      await _openTableFromTrip(tester);
      await tester.tap(find.text('Tải PDF'));
      await tester.pump();
      if (built) await _until(tester, () => files.saves.isNotEmpty);
      Navigator.of(tester.element(find.byType(ItineraryTableScreen))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(ItineraryTableScreen), findsNothing);
      return files;
    }

    _test('hộp thoại lưu đang mở: xong thì không báo gì, không ngoại lệ', (tester) async {
      final gate = Completer<SaveOutcome>();
      await leaveAfter(tester, gate, built: true);
      gate.complete(const Saved('a.pdf'));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);
    });

    _test('đang dựng: không mở hộp thoại lưu sau khi đã rời màn', (tester) async {
      final files = await leaveAfter(tester, Completer<SaveOutcome>(), built: false);
      await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
      await tester.pumpAndSettle();
      expect(files.saves, isEmpty);
      expect(tester.takeException(), isNull);
    });
  });

  _test('TC-17 · chữ 130% ở 360dp: không tràn ở màn, lúc đang tạo và hai tấm', size: const Size(360, 640), (tester) async {
    final gate = Completer<SaveOutcome>();
    final files = _Files()..saveReply = (() => gate.future);
    await tester.pumpWidget(_host(_server, files: files, scale: 1.3));
    await tester.pumpAndSettle();
    await _openTableFromTrip(tester);
    await _tap(tester, find.text('Gửi'));
    await _tap(tester, find.byTooltip('Đóng'));
    await tester.tap(find.text('Tải PDF'));
    await _until(tester, () => files.saves.isNotEmpty);
    _expectBusy(tester);
    gate.complete(const SaveCancelled());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  _test('TC-18 · 5 ngày, 30 hoạt động ở 360dp: không tràn, cuộn tới phần cuối, hai nút đứng yên', size: const Size(360, 640), (tester) async {
    await tester.pumpWidget(_host(_table(itinerary: _itinerary(days: 5, stops: 6))));
    final before = tester.getTopLeft(find.text('Tải PDF'));
    await tester.scrollUntilVisible(
      _inPreview('Ước tính chưa đủ'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(_inPreview('Tổng ước tính 700.000 đ').hitTestable(), findsOneWidget);
    expect(_inPreview('Ước tính chưa đủ').hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(find.text('Tải PDF')), before);
    expect(tester.takeException(), isNull);
  });

  _test('giấy cao tối thiểu theo tỉ lệ A4', (tester) async {
    await tester.pumpWidget(_host(_table(itinerary: _itinerary(days: 1, stops: 1))));
    final size = tester.getSize(find.descendant(of: find.byType(A4Preview), matching: find.byType(Material)).first);
    expect(size.height, closeTo(size.width * 297 / 210, 1));
  });

  _test('TC-19 · thiếu nơi đến: tên tệp là Lich-trinh.pdf', (tester) async {
    await tester.pumpWidget(_host(const ItineraryScreen.server(tripId: _tripId)));
    await tester.pumpAndSettle();
    await _openTableFromTrip(tester);
    expect(_inPreview('Lịch trình chưa xác định'), findsOneWidget);
    await _tap(tester, find.text('Gửi'));
    expect(find.text('Lich-trinh.pdf'), findsOneWidget);
  });
}
