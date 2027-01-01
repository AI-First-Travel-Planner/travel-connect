// TASK-209 · TC-T209-4 đến 9: trạng thái các dòng La Cà theo chuyến (§6 quy tắc 1 đến 4, 12, 13).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/chat/domain/trip_assistant.dart';
import 'package:travel_connect/features/chat/state/trip_assistant_controller.dart';

import 'chat_harness.dart';

ProviderContainer _container(TripAssistantRepository? repo) {
  final container = ProviderContainer(
    overrides: [tripAssistantRepositoryProvider.overrideWithValue(repo)],
    retry: (_, _) => null,
  );
  addTearDown(container.dispose);
  container.listen(tripAssistantControllerProvider, (_, _) {});
  return container;
}

TripAssistantState _state(ProviderContainer c) => c.read(tripAssistantControllerProvider);
TripAssistantController _controller(ProviderContainer c) => c.read(tripAssistantControllerProvider.notifier);
List<String> _ids(ProviderContainer c) => [for (final t in _state(c).visible) t.tripId];
Future<void> _settle() => pumpEventQueue();
List<TripAssistant> _many(int n) => [for (var i = 0; i < n; i++) tripAssistant(i)];
List<(int, int)> _calls(TripRepo repo) => [for (final c in repo.calls) (c.limit, c.offset)];

void main() {
  test('TC-T209-4: 2, 3 chuyến thì hiện hết, không có nút; 5 chuyến hiện 3, chạm nút thì hiện 5', () async {
    for (final n in [2, 3]) {
      final c = _container(TripRepo(_many(n)));
      await _settle();
      expect(_ids(c), hasLength(n));
      expect(_state(c).canShowMore, isFalse, reason: '$n chuyến');
    }
    final repo = TripRepo(_many(5));
    final c = _container(repo);
    await _settle();
    expect(_ids(c), ['t-0', 't-1', 't-2']);
    expect(_state(c).canShowMore, isTrue);
    await _controller(c).showMore();
    expect(_ids(c), hasLength(5));
    expect(_state(c).canShowMore, isFalse);
    expect(_calls(repo), [(20, 0)]);
  });

  /// 25 dòng của máy chủ, trang sau có một dòng trùng trang đầu.
  TripRepo overlapping() => TripRepo([..._many(20), tripAssistant(3), for (var i = 20; i < 24; i++) tripAssistant(i)]);

  test('TC-T209-5: chạm lần đầu hiện hết phần đã tải, lần sau mới tải trang tiếp và bỏ dòng trùng', () async {
    final repo = overlapping();
    final c = _container(repo);
    await _settle();
    await _controller(c).showMore();
    expect(_ids(c), hasLength(20));
    expect(_state(c).canShowMore, isTrue);
    expect(_calls(repo), [(20, 0)]);
    await _controller(c).showMore();
    expect(_calls(repo), [(20, 0), (20, 20)]);
    expect(_ids(c), hasLength(24));
    expect(_ids(c).toSet(), hasLength(24));
    expect(_state(c).canShowMore, isFalse);
  });

  test('Trang đầu bỏ gần hết dòng hỏng mà máy chủ còn nữa thì một lần chạm là tải tiếp', () async {
    final repo = _Pages([
      TripAssistantPage(items: _many(1), total: 21, received: 20),
      TripAssistantPage(items: [tripAssistant(20)], total: 21),
    ]);
    final c = _container(repo);
    await _settle();
    expect(_state(c).canShowMore, isTrue);
    await _controller(c).showMore();
    expect(_ids(c), ['t-0', 't-20']);
    expect(repo.offsets, [0, 20]);
  });

  test('TC-T209-6: làm mới lấy lại đủ số dòng đã tải theo thứ tự mới, vẫn đang mở rộng', () async {
    final repo = overlapping();
    final c = _container(repo);
    await _settle();
    await _controller(c).showMore();
    await _controller(c).showMore();
    repo
      ..trips = [tripAssistant(23), ..._many(23)]
      ..calls.clear();
    expect(await _controller(c).refresh(), isNull);
    expect(_calls(repo), [(25, 0)]);
    expect(_ids(c), hasLength(24));
    expect(_ids(c).first, 't-23');
  });

  test('TC-T209-6: làm mới lúc lần tải đầu chưa xong: dùng lượt mới, bỏ lượt cũ về sau', () async {
    final repo = TripRepo(_many(1));
    final hold = repo.hold = Completer<void>();
    final c = _container(repo);
    repo
      ..hold = null
      ..trips = _many(2);
    await _controller(c).refresh();
    expect(_ids(c), hasLength(2));
    hold.complete();
    await _settle();
    expect(_ids(c), hasLength(2));
  });

  test('TC-T209-6: làm mới lỗi thì giữ dòng cũ và trả lỗi; chưa có dòng nào thì hiện lỗi', () async {
    final repo = TripRepo(_many(2));
    final c = _container(repo);
    await _settle();
    repo.fail = const OfflineFailure();
    expect(await _controller(c).refresh(), isA<OfflineFailure>());
    expect(_ids(c), hasLength(2));

    final hold = (repo..fail = null).hold = Completer<void>();
    final fresh = _container(repo);
    repo
      ..hold = null
      ..fail = const OfflineFailure();
    expect(await _controller(fresh).refresh(), isA<OfflineFailure>());
    hold.complete();
    await _settle();
    expect(_state(fresh).list, isA<AsyncError<Object?>>());
  });

  test('Đang tải thêm mà làm mới: bỏ trang dở; chạm nút lúc đang làm mới thì tải ngay sau khi làm mới xong', () async {
    final repo = TripRepo(_many(25));
    final c = _container(repo);
    await _settle();
    await _controller(c).showMore();
    final page = repo.hold = Completer<void>();
    final more = _controller(c).showMore();
    expect(_state(c).list!.value!.loadingMore, isTrue);
    final again = repo.hold = Completer<void>();
    final done = _controller(c).refresh();
    expect(_state(c).list!.value!.loadingMore, isFalse);
    page.complete();
    await more;
    expect(_ids(c), hasLength(20));

    repo.calls.clear();
    await _controller(c).showMore();
    expect(repo.calls, isEmpty);
    expect(_state(c).list!.value!.loadingMore, isTrue, reason: 'nút vẫn báo đang tải');
    repo.hold = null;
    again.complete();
    await done;
    await _settle();
    expect(_calls(repo), [(20, 20)]);
    expect(_ids(c), hasLength(25));
  });

  test('TC-T209-7: tải thêm lỗi thì giữ 20 dòng, thử lại ra thêm dòng', () async {
    final repo = TripRepo(_many(25))..failNextPage = const NetworkFailure();
    final c = _container(repo);
    await _settle();
    await _controller(c).showMore();
    await _controller(c).showMore();
    expect(_ids(c), hasLength(20));
    expect(_state(c).list!.value!.moreFailure, isA<NetworkFailure>());
    repo.failNextPage = null;
    await _controller(c).showMore();
    expect(_ids(c), hasLength(25));
    expect(_state(c).list!.value!.moreFailure, isNull);
  });

  test('TC-T209-8: hết phiên thì bỏ dòng của người trước, thu về ba dòng; kết quả cũ về muộn bị bỏ', () async {
    final repo = TripRepo(_many(5));
    final c = _container(repo);
    await _settle();
    await _controller(c).showMore();
    final late = repo.hold = Completer<void>();
    unawaited(_controller(c).refresh());
    repo
      ..hold = null
      ..trips = [for (var i = 10; i < 15; i++) tripAssistant(i)];
    c.invalidate(communitySessionProvider);
    expect(_ids(c), isEmpty);
    await _settle();
    expect(_ids(c), ['t-10', 't-11', 't-12']);
    late.complete();
    await _settle();
    expect(_ids(c), ['t-10', 't-11', 't-12']);
  });

  test('TC-T209-9: không có cổng thì không có khối, làm mới không lỗi', () async {
    final c = _container(null);
    await _settle();
    expect(_state(c).list, isNull);
    expect(_ids(c), isEmpty);
    expect(await _controller(c).refresh(), isNull);
    await _controller(c).showMore();
    expect(_state(c).list, isNull);
  });
}

/// Trả lần lượt các trang cho sẵn.
class _Pages extends TripRepo {
  _Pages(this.pages);

  final List<TripAssistantPage> pages;
  final offsets = <int>[];

  @override
  Future<Result<TripAssistantPage>> listTrips({int limit = tripAssistantPageSize, int offset = 0}) async {
    offsets.add(offset);
    return Ok(pages[offsets.length - 1]);
  }
}
