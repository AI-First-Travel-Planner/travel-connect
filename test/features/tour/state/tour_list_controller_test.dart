// TASK-034 · AC-2: phân trang danh sách tour.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/features/tour/domain/tour.dart';
import 'package:travel_connect/features/tour/state/tour_controllers.dart';

import '../../../support/fake_tour_repository.dart';

const _query = (destinationId: 'dn', q: null);

Future<(ProviderContainer, FakeTourRepository)> _open(List<TourSummary> tours) async {
  final repo = FakeTourRepository(tours: tours);
  final container = ProviderContainer(overrides: [tourRepositoryProvider.overrideWithValue(repo)]);
  addTearDown(container.dispose);
  container.listen(tourListProvider(_query), (_, _) {});
  await container.read(tourListProvider(_query).future);
  return (container, repo);
}

void main() {
  test('trang sau nối tiếp trang trước, bỏ tour trùng, hết thì thôi', () async {
    final (container, repo) = await _open([for (var i = 0; i < 45; i++) tourSummary('$i')]);
    TourList list() => container.read(tourListProvider(_query)).requireValue;
    final controller = container.read(tourListProvider(_query).notifier);
    expect(list().items, hasLength(20));
    expect(list().hasMore, isTrue);

    // Đội dự án vừa chèn thêm tour lên đầu: trang sau trả lại tour cuối của trang trước.
    repo.tours = [tourSummary('mới'), ...repo.tours];
    await controller.loadMore();
    expect(list().items, hasLength(39));
    expect({for (final t in list().items) t.id}, hasLength(39));

    await controller.loadMore();
    expect(list().items, hasLength(45));
    expect(list().hasMore, isFalse);
    await controller.loadMore();
    expect([for (final c in repo.calls) c.offset], [0, 20, 40]);
  });

  test('hai lần gọi chồng nhau chỉ gửi một yêu cầu', () async {
    final (container, repo) = await _open([for (var i = 0; i < 30; i++) tourSummary('$i')]);
    final controller = container.read(tourListProvider(_query).notifier);
    repo.gate = Completer();

    final first = controller.loadMore();
    final second = controller.loadMore();
    expect(container.read(tourListProvider(_query)).requireValue.isLoadingMore, isTrue);
    repo.gate!.complete();
    await Future.wait([first, second]);

    expect(repo.calls, hasLength(2));
    expect(container.read(tourListProvider(_query)).requireValue.items, hasLength(30));
  });

  test('trang sau lỗi: giữ tour đã có, gọi lại đúng trang đó', () async {
    final (container, repo) = await _open([for (var i = 0; i < 30; i++) tourSummary('$i')]);
    final controller = container.read(tourListProvider(_query).notifier);
    repo.failuresAt[20] = const OfflineFailure();

    await controller.loadMore();
    final failed = container.read(tourListProvider(_query)).requireValue;
    expect(failed.items, hasLength(20));
    expect(failed.moreFailure, isA<OfflineFailure>());

    repo.failuresAt.clear();
    await controller.loadMore();
    final done = container.read(tourListProvider(_query)).requireValue;
    expect(done.items, hasLength(30));
    expect(done.moreFailure, isNull);
    expect([for (final c in repo.calls) c.offset], [0, 20, 20]);
  });

  test('đóng màn lúc trang sau còn đang tải thì không lỗi', () async {
    final (container, repo) = await _open([for (var i = 0; i < 30; i++) tourSummary('$i')]);
    repo.gate = Completer();
    final loading = container.read(tourListProvider(_query).notifier).loadMore();
    container.dispose();
    repo.gate!.complete();
    await loading;
  });
}
