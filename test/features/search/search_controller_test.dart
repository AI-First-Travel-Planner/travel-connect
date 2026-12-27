// TASK-125 · Trạng thái RD-04: ngừng gõ mới tìm, bỏ kết quả về muộn, tải trang tiếp, chặn, hết phiên (§3, §6, §10).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/search/domain/search_models.dart';
import 'package:travel_connect/features/search/domain/search_repository.dart';
import 'package:travel_connect/features/search/state/search_controller.dart';

import '../../support/fake_community_navigator.dart';

SearchHit _place(int i) => SearchHit(type: SearchType.place, id: 'x$i', title: 'Nơi $i');

/// Cổng điều khiển được: [hold] giữ lời gọi theo chữ tìm, [fail] làm hỏng lời gọi kế tiếp.
class _Repo implements SearchRepository {
  final queries = <String>[];
  final pages = <(SearchType, int)>[];
  final hold = <String, Completer<void>>{};
  Failure? fail;
  int total = 20;
  var recent = <SearchRecent>[];

  /// Trang hai lặp lại dòng cuối của trang đầu.
  bool overlap = false;

  @override
  Future<Result<SearchHome>> fetchHome() async =>
      fail != null ? Err(fail!) : Ok(SearchHome(recent: List.of(recent), suggestions: const []));

  @override
  Future<Result<List<SearchGroup>>> searchAll(String q) async {
    queries.add(q);
    await hold[q]?.future;
    if (fail case final f?) return Err(f);
    if (total == 0) return const Ok([]);
    return Ok([
      SearchGroup(type: SearchType.place, hits: [SearchHit(type: SearchType.place, id: q, title: q)], hasMore: total > 3),
    ]);
  }

  @override
  Future<Result<SearchPage>> searchType(String q, SearchType type, {int limit = 15, int offset = 0}) async {
    pages.add((type, offset));
    if (fail case final f?) return Err(f);
    final start = overlap && offset > 0 ? offset - 1 : offset;
    return Ok(SearchPage(hits: [for (var i = start; i < total && i < offset + limit; i++) _place(i)], total: total));
  }

  @override
  Future<Result<SearchRecent>> saveRecent(String q) async {
    if (fail case final f?) return Err(f);
    final saved = SearchRecent(id: 'r-$q', q: q, createdAt: DateTime.utc(2026, 12, 27));
    recent = [saved, ...recent];
    return Ok(saved);
  }

  @override
  Future<Result<void>> clearRecent() async {
    if (fail case final f?) return Err(f);
    recent = [];
    return const Ok(null);
  }
}

late _Repo _repo;
late ProviderContainer _container;

SearchController get _controller => _container.read(searchControllerProvider.notifier);
SearchState get _state => _container.read(searchControllerProvider);
List<String> get _recent => [for (final r in _state.home.requireValue.recent) r.q];

Future<void> _start(WidgetTester tester, {List<String> recent = const []}) async {
  _repo = _Repo()
    ..recent = [for (final q in recent) SearchRecent(id: 'r-$q', q: q, createdAt: DateTime.utc(2026, 12, 26))];
  _container = ProviderContainer(
    overrides: [
      ...communityOverrides(MockCommunityRepository(latency: Duration.zero), FakeCommunityNavigator()),
      searchRepositoryProvider.overrideWith((ref) {
        ref.watch(communitySessionProvider);
        return _repo;
      }),
    ],
    retry: (_, _) => null,
  );
  addTearDown(_container.dispose);
  _container.listen(searchControllerProvider, (_, _) {});
  await tester.pump();
}

/// Gõ rồi chờ hết 300 ms.
Future<void> _type(WidgetTester tester, String text) async {
  _controller.setText(text);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();
}

void main() {
  testWidgets('TC-T125-3: một ký tự thì không gọi, vẫn là phần chưa gõ', (tester) async {
    await _start(tester);
    await _type(tester, ' a ');
    expect(_repo.queries, isEmpty);
    expect(_state.query, isNull);
  });

  testWidgets('TC-T125-4: gõ tiếp trong 300 ms thì chỉ gọi một lần, với chữ cuối', (tester) async {
    await _start(tester);
    _controller.setText('mi q');
    await tester.pump(const Duration(milliseconds: 299));
    await _type(tester, 'mi quang ');
    expect(_repo.queries, ['mi quang']);
  });

  testWidgets('TC-T125-5: kết quả của lời tìm cũ về muộn thì bỏ', (tester) async {
    await _start(tester);
    final late = _repo.hold['da'] = Completer<void>();
    await _type(tester, 'da');
    await _type(tester, 'da nang');
    late.complete();
    await tester.pump();
    expect(_state.query, 'da nang');
    expect(_state.groups.requireValue.single.hits.single.title, 'da nang');
  });

  testWidgets('Xoá chữ khi đang chờ thì về phần chưa gõ, kết quả về muộn bị bỏ', (tester) async {
    await _start(tester);
    final late = _repo.hold['da nang'] = Completer<void>();
    await _type(tester, 'da nang');
    _controller.setText('');
    late.complete();
    await tester.pump();
    expect(_state.query, isNull);
  });

  testWidgets('Chạm chip thì tìm ngay; gõ chữ mới thì về thẻ Tất cả', (tester) async {
    await _start(tester);
    _controller.searchNow('Biển');
    await tester.pump();
    expect(_repo.queries, ['Biển']);
    _controller.selectType(SearchType.place);
    await tester.pump();
    expect(_state.type, SearchType.place);
    await _type(tester, 'da nang');
    expect(_state.type, isNull);
  });

  testWidgets('TC-T125-12: trang đầu 15 dòng, tải thêm 5, không trùng, hết thì không gọi nữa', (tester) async {
    await _start(tester);
    await _type(tester, 'da nang');
    _repo.overlap = true;
    _controller.selectType(SearchType.place);
    await tester.pump();
    expect(_state.list!.requireValue.hits, hasLength(15));
    expect(_state.list!.requireValue.hasMore, isTrue);
    await _controller.loadMore();
    final ids = [for (final h in _state.list!.requireValue.hits) h.id];
    expect(ids, [for (var i = 0; i < 20; i++) 'x$i']);
    expect(_state.list!.requireValue.hasMore, isFalse);
    await _controller.loadMore();
    expect(_repo.pages, [(SearchType.place, 0), (SearchType.place, 15)]);
  });

  testWidgets('TC-T125-13: trang hai lỗi thì giữ 15 dòng, thử lại đủ 20', (tester) async {
    await _start(tester);
    await _type(tester, 'da nang');
    _controller.selectType(SearchType.place);
    await tester.pump();
    _repo.fail = const NetworkFailure();
    await _controller.loadMore();
    expect(_state.list!.requireValue.hits, hasLength(15));
    expect(_state.list!.requireValue.moreFailure, isA<NetworkFailure>());
    _repo.fail = null;
    await _controller.loadMore();
    expect(_state.list!.requireValue.hits, hasLength(20));
    expect(_state.list!.requireValue.moreFailure, isNull);
  });

  testWidgets('TC-T125-6: mở kết quả thì lời tìm lên đầu, không lặp lời trùng khi bỏ dấu', (tester) async {
    await _start(tester, recent: ['Biển', 'Đà Nẵng']);
    await _type(tester, 'Da Nang');
    expect(_recent, ['Biển', 'Đà Nẵng']);
    await _controller.saveRecent();
    expect(_recent, ['Da Nang', 'Biển']);
  });

  testWidgets('Lưu lời tìm lỗi thì Tìm gần đây giữ nguyên', (tester) async {
    await _start(tester, recent: ['Biển']);
    await _type(tester, 'da nang');
    _repo.fail = const NetworkFailure();
    await _controller.saveRecent();
    expect(_recent, ['Biển']);
  });

  testWidgets('TC-T125-8: xoá hết; lỗi thì các lời cũ trở lại và trả về lỗi', (tester) async {
    await _start(tester, recent: ['Biển', 'Đà Nẵng']);
    _repo.fail = const OfflineFailure();
    final failed = _controller.clearRecent();
    expect(_recent, isEmpty);
    expect(await failed, isA<OfflineFailure>());
    expect(_recent, ['Biển', 'Đà Nẵng']);
    _repo.fail = null;
    expect(await _controller.clearRecent(), isNull);
    expect(_recent, isEmpty);
  });

  testWidgets('TC-T125-14: lỗi rồi Thử lại thì tìm lại đúng chữ', (tester) async {
    await _start(tester);
    _repo.fail = const OfflineFailure();
    await _type(tester, 'da nang');
    expect(_state.groups.error, isA<OfflineFailure>());
    _repo.fail = null;
    _controller.retry();
    await tester.pump();
    expect(_state.groups.requireValue, hasLength(1));
    expect(_repo.queries, ['da nang', 'da nang']);
  });

  testWidgets('Chặn người thì tải lại từ trang đầu với chữ và thẻ đang chọn; lỗi thì không giữ kết quả cũ', (tester) async {
    await _start(tester);
    await _type(tester, 'da nang');
    _controller.selectType(SearchType.place);
    await tester.pump();
    await _controller.loadMore();
    final interactions = _container.read(communityInteractionsProvider.notifier);
    await interactions.setBlocked('u-minh-anh', true);
    await tester.pump();
    expect(_state.type, SearchType.place);
    expect(_state.list!.requireValue.hits, hasLength(15));
    expect(_repo.queries, ['da nang', 'da nang']);
    _repo.fail = const NetworkFailure();
    await interactions.setBlocked('u-minh-anh', false);
    await tester.pump();
    expect(_state.groups.hasError, isTrue);
    expect(_state.groups.hasValue, isFalse);
  });

  testWidgets('Tải lại mà loại đang chọn không còn kết quả thì về Tất cả', (tester) async {
    await _start(tester);
    await _type(tester, 'da nang');
    _controller.selectType(SearchType.place);
    await tester.pump();
    _repo.total = 0;
    await _container.read(communityInteractionsProvider.notifier).setBlocked('u-minh-anh', true);
    await tester.pump();
    expect(_state.type, isNull);
    expect(_state.groups.requireValue, isEmpty);
  });

  testWidgets('Vào thẻ mà máy chủ không còn dòng nào thì bỏ nhóm, về Tất cả', (tester) async {
    await _start(tester);
    await _type(tester, 'da nang');
    _repo.total = 0;
    _controller.selectType(SearchType.place);
    await tester.pump();
    expect(_state.type, isNull);
    expect(_state.groups.requireValue, isEmpty);
  });

  testWidgets('TC-T125-19: hết phiên thì bỏ lời tìm và kết quả của người trước', (tester) async {
    await _start(tester, recent: ['Biển']);
    await _type(tester, 'da nang');
    _repo.recent = [];
    _container.invalidate(communitySessionProvider);
    await tester.pump();
    expect(_state.query, isNull);
    // Cho hết hẹn giờ làm mới (0 ms) Riverpod đặt sau `invalidate`.
    await tester.pump(const Duration(milliseconds: 1));
    expect(_recent, isEmpty);
  });
}
