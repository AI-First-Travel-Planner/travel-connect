// TASK-034 · RD-19 "Tour quanh {điểm đến}": AC-2 → AC-6, AC-10, AC-11.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/features/tour/presentation/tour_detail_screen.dart';
import 'package:travel_connect/features/tour/presentation/tour_list_screen.dart';

import '../../../support/fake_tour_repository.dart';
import 'tour_harness.dart';

const _one = TourListScreen(destinations: [(id: 'dn', name: 'Đà Nẵng')], initialDestinationId: 'dn');
const _two = TourListScreen(
  destinations: [(id: 'dn', name: 'Đà Nẵng'), (id: 'ha', name: 'Hội An')],
  initialDestinationId: 'dn',
);

Finder _card(String id) => find.byKey(ValueKey('rd19-tour-$id'));
Finder _in(String id, String text) => find.descendant(of: _card(id), matching: find.text(text, findRichText: true));

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC-2, 5, 6: thẻ có tên, thời lượng, giá, nhà cung cấp; thiếu thì ghi "chưa xác định", không hiện 0', (
    tester,
  ) async {
    final repo = FakeTourRepository(
      tours: [
        tourSummary('a', name: 'Bán đảo Sơn Trà nửa ngày', priceVnd: 455000),
        tourSummary('b', priceVnd: null, durationMinutes: null, providerName: null, isSample: false),
        tourSummary('c', priceVnd: 0, durationMinutes: 95),
      ],
    );
    await pumpTour(tester, _one, repo: repo);

    expect(find.text('Tour quanh Đà Nẵng'), findsOneWidget);
    expect(_in('a', 'Bán đảo Sơn Trà nửa ngày'), findsOneWidget);
    expect(_in('a', '4 giờ'), findsOneWidget);
    expect(_in('a', '455.000 đ mỗi khách'), findsOneWidget);
    expect(_in('a', 'Nhà cung cấp mẫu'), findsOneWidget);
    expect(_in('a', 'Dữ liệu mẫu'), findsOneWidget);

    expect(_in('b', 'Giá: chưa xác định'), findsOneWidget);
    expect(_in('b', 'Thời lượng: chưa xác định'), findsOneWidget);
    expect(_in('b', 'Nhà cung cấp: chưa xác định'), findsOneWidget);
    expect(_in('b', 'Dữ liệu mẫu'), findsNothing);

    expect(_in('c', 'Miễn phí'), findsOneWidget);
    expect(_in('c', '1 giờ 35 phút'), findsOneWidget);
    expect(find.textContaining('0 đ mỗi khách', findRichText: true), findsOneWidget, reason: 'chỉ của thẻ 455.000 đ');
    expect(repo.calls, [(destinationId: 'dn', q: null, limit: 20, offset: 0)]);
  });

  testWidgets('AC-11: không có nút thêm vào lịch, điểm đánh giá, đặt chỗ', (tester) async {
    await pumpTour(tester, _one, repo: FakeTourRepository(tours: [tourSummary('a')]));

    for (final text in ['Thêm', 'Đánh giá', 'Đặt', 'Sắp có']) {
      expect(find.textContaining(text), findsNothing, reason: text);
      expect(find.bySemanticsLabel(RegExp(text)), findsNothing, reason: text);
    }
  });

  testWidgets('AC-2: cuộn tới cuối thì tải trang sau; lỗi thì giữ thẻ đã có, Thử lại tải đúng trang đó', (
    tester,
  ) async {
    final repo = FakeTourRepository(tours: [for (var i = 0; i < 25; i++) tourSummary('$i')])
      ..failuresAt[20] = const OfflineFailure();
    await pumpTour(tester, _one, repo: repo, size: const Size(400, 800));
    expect(repo.calls, hasLength(1));

    await tester.scrollUntilVisible(find.text('Thử lại'), 600, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
    expect(_card('19'), findsOneWidget);
    expect([for (final c in repo.calls) c.offset], [0, 20]);

    repo.failuresAt.clear();
    await tester.ensureVisible(find.text('Thử lại'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(_card('24'), 600, scrollable: find.byType(Scrollable).last);
    expect([for (final c in repo.calls) c.offset], [0, 20, 20]);
    expect(find.text('Thử lại'), findsNothing);
  });

  testWidgets('AC-3: đổi điểm đến bằng chip, chữ đang tìm còn nguyên; chuyến một điểm đến không có chip', (
    tester,
  ) async {
    final repo = FakeTourRepository(
      tours: [
        tourSummary('a', name: 'Đảo Sơn Trà'),
        tourSummary('b', destinationId: 'ha', name: 'Đảo Cù Lao Chàm'),
        tourSummary('c', destinationId: 'ha', name: 'Phố cổ'),
      ],
    );
    await pumpTour(tester, _two, repo: repo);
    await _type(tester, 'đảo');
    expect(_card('a'), findsOneWidget);

    await tester.tap(find.widgetWithText(AppChip, 'Hội An'));
    await tester.pumpAndSettle();

    expect(find.text('Tour quanh Hội An'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'đảo');
    expect(_card('b'), findsOneWidget);
    expect(_card('c'), findsNothing);
    expect(repo.calls.last, (destinationId: 'ha', q: 'đảo', limit: 20, offset: 0));

    await pumpTour(tester, _one, repo: repo);
    expect(find.byType(AppChip), findsNothing);
  });

  testWidgets('AC-4: gửi chữ tìm sau 300 ms, bỏ khoảng trắng; ô trống hoặc toàn khoảng trắng thì không gửi `q`', (
    tester,
  ) async {
    final repo = FakeTourRepository(
      tours: [
        tourSummary('a', name: 'Thác Datanla'),
        tourSummary('b', name: 'Hồ'),
      ],
    );
    await pumpTour(tester, _one, repo: repo);

    await tester.enterText(find.byType(TextField), 'th');
    await tester.pump(const Duration(milliseconds: 200));
    await _type(tester, ' thác ');
    expect([for (final c in repo.calls) c.q], [null, 'thác']);
    expect(_card('a'), findsOneWidget);
    expect(_card('b'), findsNothing);

    await _type(tester, '   ');
    expect(repo.calls.last.q, isNull);
    expect(_card('b'), findsOneWidget);

    await _type(tester, 'zzz');
    expect(find.text('Không tìm thấy tour phù hợp quanh Đà Nẵng.'), findsOneWidget);
    await tester.tap(find.byTooltip('Xoá chữ đang tìm'));
    await tester.pumpAndSettle();
    expect(_card('a'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);

    await _type(tester, 'a' * 130);
    expect(repo.calls.last.q, hasLength(100));
  });

  testWidgets('AC-10: đang tải, rỗng, lỗi, mất mạng; Thử lại đọc lại', (tester) async {
    final repo = FakeTourRepository()..gate = Completer();
    await pumpTour(tester, _one, repo: repo, settle: false);
    expect(find.byType(Skeleton), findsOneWidget);

    repo.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Chưa có tour quanh Đà Nẵng.'), findsOneWidget);

    final broken = FakeTourRepository(tours: [tourSummary('a')])..failure = const OfflineFailure();
    await pumpTour(tester, _two, repo: broken);
    expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);

    broken.failure = const ServerFailure();
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Đã có lỗi xảy ra. Vui lòng thử lại.'), findsOneWidget);

    broken.failure = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(_card('a'), findsOneWidget);
  });

  testWidgets('AC-10: điểm đến không có trong danh mục, từ khoá không hợp lệ: hiện câu của máy chủ', (tester) async {
    final repo = FakeTourRepository(tours: [tourSummary('a')])
      ..failure = const ApiFailure(code: 'TRIP_DESTINATION_NOT_FOUND', messageVi: 'Không tìm thấy điểm đến.');
    await pumpTour(tester, _one, repo: repo);
    expect(find.text('Không tìm thấy điểm đến.'), findsOneWidget);

    repo.failure = const ApiFailure(code: 'TOUR_QUERY_INVALID', messageVi: 'Từ khoá tìm chưa hợp lệ.');
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Từ khoá tìm chưa hợp lệ.'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('chạm thẻ mở RD-19b của tour đó, quay lại thì danh sách còn nguyên chữ tìm', (tester) async {
    final repo = FakeTourRepository(
      tours: [tourSummary('a', name: 'Thác Datanla')],
      details: {'a': tourDetail('a', name: 'Thác Datanla')},
    );
    final catalog = FakeTourCatalog();
    await pumpTour(tester, _one, repo: repo, catalog: catalog);
    await _type(tester, 'thác');

    await tester.tap(_card('a'));
    await tester.pumpAndSettle();
    expect(tester.widget<TourDetailScreen>(find.byType(TourDetailScreen)).tourId, 'a');
    expect(find.text('Đà Nẵng'), findsOneWidget);
    expect(catalog.calls, 0, reason: 'đã biết tên điểm đến thì không đọc danh mục');

    await tester.tap(backButton);
    await tester.pumpAndSettle();
    expect(find.byType(TourDetailScreen), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'thác');
    expect(repo.calls, hasLength(2));
  });

  testWidgets('nơi mở chưa biết tên điểm đến: lấy tên ở danh mục', (tester) async {
    await pumpTour(
      tester,
      const TourListScreen(destinations: [(id: 'ha', name: null)], initialDestinationId: 'ha'),
      repo: FakeTourRepository(),
    );
    expect(find.text('Tour quanh Hội An'), findsOneWidget);
    expect(find.text('Chưa có tour quanh Hội An.'), findsOneWidget);
  });

  testWidgets('ảnh trên thẻ có nút ⓘ mở "Thông tin ảnh"; thẻ không ảnh thì không có nút', (tester) async {
    await pumpTour(
      tester,
      _one,
      repo: FakeTourRepository(
        tours: [
          tourSummary('a', cover: tourPhoto('Nguyễn A')),
          tourSummary('b'),
        ],
      ),
    );
    expect(find.byTooltip('Thông tin ảnh Tour b'), findsNothing);

    await tester.tap(find.byTooltip('Thông tin ảnh Tour a'));
    await tester.pumpAndSettle();
    expect(find.text('Nguyễn A'), findsOneWidget);
    expect(find.text('CC BY-SA 4.0'), findsOneWidget);
    expect(find.byType(TourDetailScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('trình đọc màn hình: cả thẻ là một nút, đọc tên, thời lượng, giá, nhà cung cấp', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpTour(tester, _one, repo: FakeTourRepository(tours: [tourSummary('a')]));

    final node = tester.getSemantics(_in('a', 'Tour a'));
    expect(node, isSemantics(isButton: true, hasTapAction: true));
    for (final text in ['Tour a', '4 giờ', '390.000 đ mỗi khách', 'Nhà cung cấp mẫu', 'Dữ liệu mẫu']) {
      expect(node.label, contains(text));
    }
    handle.dispose();
  });

  testWidgets('máy 360dp, chữ 130%: tên dài, hai chip, bàn phím không làm tràn', (tester) async {
    const long = 'Tham quan thác Datanla, hồ Tuyền Lâm, thiền viện Trúc Lâm và vườn hoa thành phố trọn một ngày';
    await pumpTour(
      tester,
      _two,
      repo: FakeTourRepository(
        tours: [
          tourSummary('a', name: long, providerName: long, cover: tourPhoto('A')),
          tourSummary('b', priceVnd: null, durationMinutes: null, providerName: null),
        ],
      ),
      size: const Size(360, 640),
      scale: 1.3,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.widgetWithText(AppChip, 'Hội An')).height, greaterThanOrEqualTo(48));

    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(_card('b'), 300, scrollable: find.byType(Scrollable).last);
    expect(tester.takeException(), isNull);
  });
}
