// TASK-148 · TC-T148-15 đến 19, 21, 22 (tấm RD-06h), 25 và AC-T148-3, 4, 6: lưu địa điểm ở RD-06.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/saved/state/saved_controller.dart';
import 'package:travel_connect/features/place/domain/place_detail.dart';
import 'package:travel_connect/features/place/presentation/place_detail_screen.dart';
import 'package:travel_connect/features/place/state/place_detail_controller.dart';
import 'package:travel_connect/features/place/state/place_review_controller.dart';
import 'package:travel_connect/features/place/state/place_shared_trips_controller.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_place_repository.dart';
import '../../../support/fake_place_review_repository.dart';
import '../../../support/fake_place_shared_trip_repository.dart';
import '../../../support/fake_saved_repository.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _notFound = ApiFailure(code: 'COMMUNITY_PLACE_NOT_FOUND', messageVi: 'Không tìm thấy địa điểm.');

Future<void> _pump(
  WidgetTester tester,
  FakeSavedRepository saved, {
  FakePlaceRepository? places,
  double scale = 1,
  bool settle = true,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = const Size(400, 1800) * 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      placeRepositoryProvider.overrideWithValue(places ?? FakePlaceRepository()),
      placeReviewRepositoryProvider.overrideWithValue(FakePlaceReviewRepository()),
      placeSharedTripRepositoryProvider.overrideWithValue(FakePlaceSharedTripRepository()),
      ...communityOverrides(MockCommunityRepository(latency: Duration.zero), FakeCommunityNavigator()),
      placeUtcNowProvider.overrideWithValue(() => DateTime.utc(2027, 1, 4, 3)),
      savedRepositoryProvider.overrideWithValue(saved),
    ],
    retry: (_, _) => null,
    child: MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: const PlaceDetailScreen(placeId: 'p1', initialName: 'Chùa Cầu'),
    ),
  ));
  if (settle) await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openSheet(WidgetTester tester) => _tap(tester, find.byIcon(AppIcons.plus));

Finder get _note => find.byType(TextField);

String _noteText(WidgetTester tester) => tester.widget<TextField>(_note).controller!.text;

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(PlaceDetailScreen)));

/// Hai nơi tham quan gần: n1, n2.
FakePlaceRepository _withNearby() => FakePlaceRepository(nearbyByKind: {
      PlaceKind.attraction: [nearby('n1', 300), nearby('n2', 500)],
    });

void main() {
  group('nút "+" và tấm RD-06h', () {
    testWidgets('nút "+" chỉ hiện khi chi tiết nơi đã tải xong, có nhãn cho trình đọc', (tester) async {
      final places = FakePlaceRepository()..detailGate = Completer<void>();
      await _pump(tester, FakeSavedRepository(), places: places, settle: false);
      await tester.pump();
      expect(find.byIcon(AppIcons.plus), findsNothing);

      places.detailGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byIcon(AppIcons.plus), findsOneWidget);
      expect(find.bySemanticsLabel(_vi.placeSaveFab), findsOneWidget);
    });

    testWidgets('tấm có tiêu đề, tên, địa chỉ, ô ghi chú gợi ý; không có dòng "Thêm vào chuyến đi"', (tester) async {
      await _pump(tester, FakeSavedRepository());

      await _openSheet(tester);

      expect(find.text(_vi.placeSaveSheetTitle), findsOneWidget);
      expect(find.text(_vi.placeSaveNoteHint), findsOneWidget);
      expect(find.text('Nguyễn Thị Minh Khai, Hội An'), findsWidgets);
      expect(find.text('Thêm vào chuyến đi'), findsNothing);
    });

    testWidgets('TC-T148-15 · AC-T148-3 · chưa lưu: gõ ghi chú, "Lưu lại", tấm đóng, Hoàn tác thì DELETE', (tester) async {
      final repo = FakeSavedRepository(catalog: {'p1': savedPlace('p1', name: 'Chùa Cầu')});
      await _pump(tester, repo);
      await _openSheet(tester);
      expect(find.text(_vi.placeSaveAction), findsOneWidget);
      expect(find.text(_vi.placeSaveActionHint), findsOneWidget);

      await tester.enterText(_note, 'Ai giới thiệu');
      await _tap(tester, find.text(_vi.placeSaveAction));

      expect(repo.calls.last, 'put:p1:Ai giới thiệu');
      expect(find.text(_vi.placeSaveSheetTitle), findsNothing);
      expect(find.text(_vi.placeSavedSnack), findsOneWidget);
      expect(_container(tester).read(savedPlacesProvider).requireValue.of('p1')?.note, 'Ai giới thiệu');

      await _tap(tester, find.text(_vi.communityUndo));
      expect(repo.calls.last, 'delete:p1');
      expect(_container(tester).read(savedPlacesProvider).requireValue.of('p1'), isNull);
    });

    testWidgets('TC-T148-16 · AC-T148-4 · đã lưu với "A": ô có "A", dòng "Đã lưu"; sửa thành "B" thì "Lưu lại"', (tester) async {
      await _pump(tester, FakeSavedRepository(places: [savedPlace('p1', note: 'A')]));

      await _openSheet(tester);
      expect(_noteText(tester), 'A');
      expect(find.text(_vi.placeSavedAction), findsOneWidget);
      expect(find.text(_vi.placeSavedActionHint), findsOneWidget);

      await tester.enterText(_note, 'B');
      await tester.pump();
      expect(find.text(_vi.placeSaveAction), findsOneWidget);
      expect(find.text(_vi.placeSavedAction), findsNothing);
    });

    testWidgets('đã lưu, giữ ghi chú: chạm "Đã lưu" bỏ lưu, Hoàn tác gửi lại ghi chú cũ', (tester) async {
      final repo = FakeSavedRepository(places: [savedPlace('p1', note: 'A')]);
      await _pump(tester, repo);
      await _openSheet(tester);

      await _tap(tester, find.text(_vi.placeSavedAction));

      expect(repo.calls.last, 'delete:p1');
      expect(find.text(_vi.placeSaveSheetTitle), findsNothing);
      expect(find.text(_vi.savedRemoved), findsOneWidget);
      await _tap(tester, find.text(_vi.communityUndo));
      expect(repo.calls.last, 'put:p1:A');
    });

    testWidgets('đã lưu, sửa ghi chú: "Lưu lại" gửi ghi chú mới, báo "Đã lưu nơi này", không có Hoàn tác', (tester) async {
      final repo = FakeSavedRepository(places: [savedPlace('p1', note: 'A')]);
      await _pump(tester, repo);
      await _openSheet(tester);

      await tester.enterText(_note, 'B');
      await tester.pump();
      await _tap(tester, find.text(_vi.placeSaveAction));

      expect(repo.calls.last, 'put:p1:B');
      expect(find.text(_vi.placeSavedSnack), findsOneWidget);
      expect(find.text(_vi.communityUndo), findsNothing);
    });

    testWidgets('đang gửi: dòng hành động khoá, có vòng xoay', (tester) async {
      final repo = FakeSavedRepository()..gate = Completer<void>();
      await _pump(tester, repo);
      await _openSheet(tester);

      await tester.tap(find.text(_vi.placeSaveAction));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text(_vi.placeSaveAction), warnIfMissed: false);
      await tester.pump();
      expect(repo.calls.where((c) => c.startsWith('put:')), hasLength(1));

      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text(_vi.placeSaveSheetTitle), findsNothing);
    });

    testWidgets('TC-T148-17 · AC-T148-6 · PUT lỗi mạng: tấm vẫn mở, giữ chữ, báo lỗi', (tester) async {
      final repo = FakeSavedRepository()..saveFailure = const NetworkFailure();
      await _pump(tester, repo);
      await _openSheet(tester);

      await tester.enterText(_note, 'Món nên thử');
      await _tap(tester, find.text(_vi.placeSaveAction));

      expect(find.text(_vi.placeSaveSheetTitle), findsOneWidget);
      expect(_noteText(tester), 'Món nên thử');
      expect(find.text(_vi.communityActionFailed), findsOneWidget);
      expect(_container(tester).read(savedPlacesProvider).requireValue.of('p1'), isNull);
    });

    testWidgets('422 fieldErrors.note: hiện câu của máy chủ dưới ô ghi chú, tấm vẫn mở', (tester) async {
      final repo = FakeSavedRepository()
        ..saveFailure = const ApiFailure(
          code: 'COMMON_VALIDATION_FAILED',
          fieldErrors: [FieldError(field: 'note', code: 'too_long', messageVi: 'Ghi chú tối đa 200 ký tự.')],
        );
      await _pump(tester, repo);
      await _openSheet(tester);

      await tester.enterText(_note, 'Quá dài');
      await _tap(tester, find.text(_vi.placeSaveAction));

      expect(find.text('Ghi chú tối đa 200 ký tự.'), findsOneWidget);
      expect(find.text(_vi.placeSaveSheetTitle), findsOneWidget);
    });

    testWidgets('review B1 · danh sách đã lưu tải xong sau khi đã gõ: giữ chữ đã gõ', (tester) async {
      final repo = FakeSavedRepository(places: [savedPlace('p1', note: 'Ghi chú cũ')])..placesGate = Completer<void>();
      await _pump(tester, repo, settle: false);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.tap(find.byIcon(AppIcons.plus));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      await tester.enterText(_note, 'Minh Anh giới thiệu');
      repo.placesGate!.complete();
      await tester.pumpAndSettle();

      expect(_noteText(tester), 'Minh Anh giới thiệu');
    });

    testWidgets('review B1 · trạng thái lưu tải lỗi, gõ rồi "Thử lại": giữ chữ đã gõ', (tester) async {
      final repo = FakeSavedRepository(places: [savedPlace('p1', note: 'Ghi chú cũ')])
        ..placesFailure = const ServerFailure();
      await _pump(tester, repo);
      await _openSheet(tester);

      await tester.enterText(_note, 'Minh Anh giới thiệu');
      await _tap(tester, find.text(_vi.stateRetry));

      expect(_noteText(tester), 'Minh Anh giới thiệu');
    });

    testWidgets('review nit · lỗi 422 dưới ô mất khi sửa chữ', (tester) async {
      final repo = FakeSavedRepository()
        ..saveFailure = const ApiFailure(
          code: 'COMMON_VALIDATION_FAILED',
          fieldErrors: [FieldError(field: 'note', code: 'too_long', messageVi: 'Ghi chú tối đa 200 ký tự.')],
        );
      await _pump(tester, repo);
      await _openSheet(tester);
      await tester.enterText(_note, 'Quá dài');
      await _tap(tester, find.text(_vi.placeSaveAction));

      await tester.enterText(_note, 'Ngắn');
      await tester.pump();

      expect(find.text('Ghi chú tối đa 200 ký tự.'), findsNothing);
    });

    testWidgets('TC-T148-18 · trạng thái lưu tải lỗi: báo và "Thử lại", không có "Lưu lại"', (tester) async {
      final repo = FakeSavedRepository()..placesFailure = const ServerFailure();
      await _pump(tester, repo);
      await _openSheet(tester);

      expect(find.text(_vi.placeSaveStatusFailed), findsOneWidget);
      expect(find.text(_vi.placeSaveAction), findsNothing);

      await _tap(tester, find.text(_vi.stateRetry));
      expect(find.text(_vi.placeSaveAction), findsOneWidget);
    });

    testWidgets('TC-T148-21 · dán 250 ký tự: ô chỉ giữ 200', (tester) async {
      await _pump(tester, FakeSavedRepository());
      await _openSheet(tester);

      await tester.enterText(_note, 'a' * 250);
      await tester.pump();

      expect(_noteText(tester).length, 200);
    });

    testWidgets('TC-T148-22 · cỡ chữ 130%: tấm RD-06h không tràn', (tester) async {
      await _pump(tester, FakeSavedRepository(places: [savedPlace('p1', note: 'Đi buổi sáng')]), scale: 1.3);
      await _openSheet(tester);

      expect(find.text(_vi.placeSavedActionHint), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('TC-T148-25 · PUT trả 404 COMMUNITY_PLACE_NOT_FOUND: báo câu máy chủ, nơi không có trong danh sách', (tester) async {
      final repo = FakeSavedRepository()..saveFailure = _notFound;
      await _pump(tester, repo);
      await _openSheet(tester);

      await _tap(tester, find.text(_vi.placeSaveAction));

      expect(find.text('Không tìm thấy địa điểm.'), findsOneWidget);
      expect(_container(tester).read(savedPlacesProvider).requireValue.of('p1'), isNull);
    });
  });

  group('dấu trang trên thẻ nơi gần đó', () {
    testWidgets('AC-T148-4 · nơi gần đã lưu có dấu trang đặc, nơi chưa lưu dấu trang rỗng', (tester) async {
      await _pump(tester, FakeSavedRepository(places: [savedPlace('n1')]), places: _withNearby());

      expect(find.bySemanticsLabel(_vi.savedRemoveSemantics('Nơi n1')), findsOneWidget);
      expect(find.bySemanticsLabel(_vi.placeSaveSemantics('Nơi n2')), findsOneWidget);
      expect(find.byIcon(AppIcons.bookmarkSimpleFill), findsOneWidget);
      expect(find.byIcon(AppIcons.bookmarkSimple), findsOneWidget);
    });

    testWidgets('TC-T148-19 · chạm dấu trang nơi chưa lưu: đặc ngay, PUT không có note, báo "Đã lưu nơi này"', (tester) async {
      final repo = FakeSavedRepository()..gate = Completer<void>();
      await _pump(tester, repo, places: _withNearby());

      await tester.ensureVisible(find.byIcon(AppIcons.bookmarkSimple).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(AppIcons.bookmarkSimple).first);
      await tester.pump();
      expect(find.byIcon(AppIcons.bookmarkSimpleFill), findsOneWidget);

      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(repo.calls.last, 'put:n1:');
      expect(find.text(_vi.placeSavedSnack), findsOneWidget);
    });

    testWidgets('bỏ lưu từ thẻ: Hoàn tác gửi lại ghi chú cũ', (tester) async {
      final repo = FakeSavedRepository(places: [savedPlace('n1', note: 'Đi chiều')]);
      await _pump(tester, repo, places: _withNearby());

      await _tap(tester, find.byIcon(AppIcons.bookmarkSimpleFill));
      expect(repo.calls.last, 'delete:n1');
      expect(find.text(_vi.savedRemoved), findsOneWidget);

      await _tap(tester, find.text(_vi.communityUndo));
      expect(repo.calls.last, 'put:n1:Đi chiều');
      expect(find.byIcon(AppIcons.bookmarkSimpleFill), findsOneWidget);
    });

    testWidgets('lưu từ thẻ lỗi: trả lại rỗng, báo lỗi', (tester) async {
      final repo = FakeSavedRepository()..saveFailure = const NetworkFailure();
      await _pump(tester, repo, places: _withNearby());

      await _tap(tester, find.byIcon(AppIcons.bookmarkSimple).first);

      expect(find.byIcon(AppIcons.bookmarkSimpleFill), findsNothing);
      expect(find.text(_vi.communityActionFailed), findsOneWidget);
    });

    testWidgets('chưa biết trạng thái lưu (lỗi tải): nút khoá, không gọi máy chủ', (tester) async {
      final repo = FakeSavedRepository()..placesFailure = const ServerFailure();
      await _pump(tester, repo, places: _withNearby());

      await tester.ensureVisible(find.byIcon(AppIcons.bookmarkSimple).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(AppIcons.bookmarkSimple).first, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(repo.calls.where((c) => c.startsWith('put:')), isEmpty);
    });
  });
}
