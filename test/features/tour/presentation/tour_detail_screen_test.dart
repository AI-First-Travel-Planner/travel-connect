// TASK-034 · RD-19b chi tiết tour: AC-5 → AC-8, AC-10, AC-11.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/links/external_link_opener.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/features/tour/presentation/tour_detail_screen.dart';

import '../../../support/fake_place_repository.dart' show FakeLinkOpener;
import '../../../support/fake_tour_repository.dart';
import 'tour_harness.dart';

const _screen = TourDetailScreen(tourId: 'a', destinationName: 'Đà Nẵng');

final _provider = Uri.parse('https://tour.example.com/son-tra?ref=x');

/// Mở trang chậm, để thử chạm hai lần liền.
class _SlowOpener implements ExternalLinkOpener {
  final opened = <Uri>[];
  final done = Completer<bool>();

  @override
  Future<bool> open(Uri uri) {
    opened.add(uri);
    return done.future;
  }
}

void main() {
  testWidgets('AC-7: đủ tên, nhà cung cấp, thời lượng, điểm đến, gồm và chưa gồm, giá ở chân màn', (tester) async {
    final repo = FakeTourRepository(
      details: {'a': tourDetail('a', name: 'Bán đảo Sơn Trà nửa ngày', priceVnd: 455000, durationMinutes: 210)},
    );
    await pumpTour(tester, _screen, repo: repo);

    for (final text in [
      'Bán đảo Sơn Trà nửa ngày',
      'Nhà cung cấp mẫu',
      'Dữ liệu mẫu',
      '3 giờ 30 phút',
      'Đà Nẵng',
      'Giá gồm những gì?',
      'Đã gồm',
      'Xe đưa đón, Hướng dẫn viên',
      'Chưa gồm',
      'Bữa trưa',
      '455.000 đ',
      'Ước tính mỗi khách',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(repo.detailCalls, ['a']);
  });

  testWidgets('AC-5, 7: thiếu dữ liệu thì ghi "chưa xác định", không hiện 0, không có dòng "Ước tính"', (tester) async {
    await pumpTour(
      tester,
      _screen,
      repo: FakeTourRepository(
        details: {
          'a': tourDetail(
            'a',
            providerName: null,
            priceVnd: null,
            durationMinutes: null,
            includes: const [],
            excludes: const [],
            isSample: false,
          ),
        },
      ),
    );

    expect(find.text('Giá: chưa xác định'), findsOneWidget);
    expect(find.text('Thời lượng: chưa xác định'), findsOneWidget);
    expect(find.text('Nhà cung cấp: chưa xác định'), findsOneWidget);
    expect(find.text('chưa xác định'), findsNWidgets(2), reason: 'Đã gồm và Chưa gồm');
    expect(find.text('Ước tính mỗi khách'), findsNothing);
    expect(find.text('Dữ liệu mẫu'), findsNothing);
    expect(find.textContaining('0 đ'), findsNothing);
  });

  testWidgets('giá 0 mà đã biết là "Miễn phí"', (tester) async {
    await pumpTour(tester, _screen, repo: FakeTourRepository(details: {'a': tourDetail('a', priceVnd: 0)}));
    expect(find.text('Miễn phí'), findsOneWidget);
    expect(find.text('Ước tính mỗi khách'), findsOneWidget);
  });

  testWidgets('AC-11: không có nút thêm vào lịch, đánh giá, đặt chỗ, khối chưa có dữ liệu', (tester) async {
    await pumpTour(
      tester,
      _screen,
      repo: FakeTourRepository(details: {'a': tourDetail('a', providerUrl: _provider)}),
    );
    for (final text in ['Thêm vào lịch', 'Đánh giá', 'Đặt tour', 'Thanh toán', 'Sắp có', 'Điểm nổi bật', 'Mô tả']) {
      expect(find.textContaining(text), findsNothing, reason: text);
    }
  });

  testWidgets('AC-7: vuốt ảnh thì dòng ghi công đổi theo, chạm dòng mở "Thông tin ảnh" và liên kết', (tester) async {
    final links = FakeLinkOpener();
    await pumpTour(
      tester,
      _screen,
      repo: FakeTourRepository(
        details: {
          'a': tourDetail('a', photos: [tourPhoto('Nguyễn A'), tourPhoto('Lê B', license: null)]),
        },
      ),
      links: links,
    );
    expect(find.bySemanticsLabel('Ảnh 1 trên 2, Tour a'), findsOneWidget);
    expect(find.text('Ảnh: Nguyễn A · CC BY-SA 4.0'), findsOneWidget);

    await tester.tap(find.text('Ảnh: Nguyễn A · CC BY-SA 4.0'));
    await tester.pumpAndSettle();
    expect(find.text('Thông tin ảnh'), findsOneWidget);
    await tester.tap(find.text('CC BY-SA 4.0'));
    await tester.pumpAndSettle();
    expect(links.opened, [Uri.parse('https://creativecommons.org/licenses/by-sa/4.0')]);

    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Ảnh: Lê B'), findsOneWidget);
    expect(find.text('Ảnh: Nguyễn A · CC BY-SA 4.0'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('không có ảnh thì không có dòng ghi công, không có trang ảnh', (tester) async {
    await pumpTour(tester, _screen, repo: FakeTourRepository(details: {'a': tourDetail('a')}));
    expect(find.byType(PageView), findsNothing);
    expect(find.textContaining('Ảnh:'), findsNothing);
  });

  testWidgets('AC-8: chạm hai lần liền chỉ mở trang nhà cung cấp một lần, đúng địa chỉ, có câu báo', (tester) async {
    final links = _SlowOpener();
    await pumpTour(
      tester,
      _screen,
      repo: FakeTourRepository(details: {'a': tourDetail('a', providerUrl: _provider)}),
      links: links,
    );
    final row = find.text('Xem trên trang nhà cung cấp');
    expect(find.text('Ứng dụng không đặt chỗ hay thanh toán.'), findsOneWidget);

    await tester.tap(row);
    await tester.tap(row);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(links.opened, [_provider]);
    expect(find.text('Đang mở trang nhà cung cấp'), findsOneWidget);

    links.done.complete(true);
    await tester.pumpAndSettle();
    expect(find.text('Không mở được trang này.'), findsNothing);
    await tester.tap(row);
    expect(links.opened, hasLength(2), reason: 'mở xong thì mở lại được');
  });

  testWidgets('AC-8: mở không được thì báo; rời màn lúc đang mở không lỗi', (tester) async {
    final links = FakeLinkOpener()..result = false;
    final repo = FakeTourRepository(details: {'a': tourDetail('a', providerUrl: _provider)});
    await pumpTour(tester, _screen, repo: repo, links: links);
    await tester.tap(find.text('Xem trên trang nhà cung cấp'));
    await tester.pumpAndSettle();
    expect(find.text('Không mở được trang này.'), findsOneWidget);
    expect(find.text('Đang mở trang nhà cung cấp'), findsNothing);

    final slow = _SlowOpener();
    await pumpTour(tester, _screen, repo: repo, links: slow);
    await tester.tap(find.text('Xem trên trang nhà cung cấp'));
    await tester.pump();
    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();
    slow.done.complete(false);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-8: `providerUrl` null thì ẩn dòng', (tester) async {
    await pumpTour(tester, _screen, repo: FakeTourRepository(details: {'a': tourDetail('a')}));
    expect(find.text('Xem trên trang nhà cung cấp'), findsNothing);
    expect(find.text('Ứng dụng không đặt chỗ hay thanh toán.'), findsNothing);
  });

  testWidgets('AC-10: đang tải, mất mạng, lỗi máy chủ; Thử lại đọc lại', (tester) async {
    final repo = FakeTourRepository(details: {'a': tourDetail('a')})..gate = Completer();
    await pumpTour(tester, _screen, repo: repo, settle: false);
    expect(find.byType(Skeleton), findsOneWidget);
    expect(find.byTooltip('Quay lại'), findsOneWidget);
    repo.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Tour a'), findsOneWidget);

    final broken = FakeTourRepository(details: {'a': tourDetail('a')})..detailFailure = const OfflineFailure();
    await pumpTour(tester, _screen, repo: broken);
    expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
    broken.detailFailure = const ServerFailure();
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Đã có lỗi xảy ra. Vui lòng thử lại.'), findsOneWidget);
    broken.detailFailure = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Tour a'), findsOneWidget);
    expect(broken.detailCalls, ['a', 'a', 'a']);
  });

  testWidgets('AC-10: tour không còn thì có câu của máy chủ và Quay lại, không có Thử lại', (tester) async {
    await pumpTour(tester, _screen, repo: FakeTourRepository());
    expect(find.text('Tour này không còn.'), findsOneWidget);
    expect(find.text('Thử lại'), findsNothing);
    await tester.tap(find.text('Quay lại'));
    await tester.pumpAndSettle();
    expect(find.byType(TourDetailScreen), findsNothing);
  });

  testWidgets('mở không kèm tên điểm đến: lấy ở danh mục; danh mục không có thì bỏ chip', (tester) async {
    final repo = FakeTourRepository(
      details: {'a': tourDetail('a', destinationId: 'ha'), 'b': tourDetail('b', destinationId: 'khac')},
    );
    await pumpTour(tester, const TourDetailScreen(tourId: 'a'), repo: repo);
    expect(find.text('Hội An'), findsOneWidget);

    await pumpTour(tester, const TourDetailScreen(tourId: 'b'), repo: repo);
    expect(find.text('4 giờ'), findsOneWidget);
    expect(find.text('Hội An'), findsNothing);
  });

  testWidgets('máy 360dp, chữ 130%: chữ dài không tràn, cuộn hết trang, nút đủ 48dp', (tester) async {
    const long = 'Tham quan thác Datanla, hồ Tuyền Lâm, thiền viện Trúc Lâm và vườn hoa thành phố trọn một ngày';
    await pumpTour(
      tester,
      _screen,
      repo: FakeTourRepository(
        details: {
          'a': tourDetail(
            'a',
            name: long,
            providerName: long,
            providerUrl: _provider,
            photos: [tourPhoto(long), tourPhoto('B')],
            includes: const [long, long],
            excludes: const [long],
            priceVnd: 12500000,
          ),
        },
      ),
      size: const Size(360, 640),
      scale: 1.3,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byTooltip('Quay lại')).shortestSide, greaterThanOrEqualTo(48));

    await tester.scrollUntilVisible(
      find.text('Xem trên trang nhà cung cấp'),
      200,
      scrollable: find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byTooltip('Quay lại').hitTestable(), findsOneWidget, reason: 'nút quay lại còn khi cuộn');
    expect(find.text('12.500.000 đ').hitTestable(), findsOneWidget, reason: 'giá luôn ở chân màn');
  });

  testWidgets('trình đọc màn hình: tên tour là tiêu đề, dòng nhà cung cấp là nút', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpTour(
      tester,
      _screen,
      repo: FakeTourRepository(details: {'a': tourDetail('a', providerUrl: _provider)}),
    );
    expect(tester.getSemantics(find.text('Tour a')), isSemantics(isHeader: true));
    expect(
      tester.getSemantics(find.text('Xem trên trang nhà cung cấp')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });
}
