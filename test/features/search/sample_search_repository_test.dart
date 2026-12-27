// TASK-125 · Dữ liệu mẫu của RD-04: khớp không dấu, bỏ người đã chặn, Tìm gần đây (§6, §10).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/search/data/sample_search_repository.dart';
import 'package:travel_connect/features/search/domain/search_models.dart';

SampleSearchRepository _repo({Set<String> blocked = const {}, Set<String> blockedMe = const {}}) =>
    SampleSearchRepository(latency: Duration.zero, isBlocked: blocked.contains, blockedMeIds: blockedMe);

T _ok<T>(Result<T> result) => (result as Ok<T>).value;

Future<Map<SearchType, SearchGroup>> _all(SampleSearchRepository repo, String q) async =>
    {for (final g in _ok(await repo.searchAll(q))) g.type: g};

Future<List<String>> _ids(SampleSearchRepository repo, String q, SearchType type) async =>
    [for (final h in _ok(await repo.searchType(q, type)).hits) h.id];

void main() {
  test('TC-T125-2: "minh anh" ra người tên Minh Anh kèm tác giả', () async {
    final person = (await _all(_repo(), 'minh anh'))[SearchType.person]!.hits.single;
    expect(person.title, 'Minh Anh');
    expect(person.subtitle, '@minhanh');
    expect(person.author!.accountId, 'u-minh-anh');
  });

  test('TC-T125-20: ba cách gõ Đà Nẵng ra cùng kết quả, địa điểm có phụ đề Đà Nẵng', () async {
    final repo = _repo();
    List<String> flat(Map<SearchType, SearchGroup> groups) =>
        [for (final g in groups.values) for (final h in g.hits) '${h.type.name}:${h.id}'];
    final plain = await _all(repo, 'da nang');
    expect(flat(plain), isNotEmpty);
    expect(flat(await _all(repo, 'DA NANG')), flat(plain));
    expect(flat(await _all(repo, 'đà nẵng')), flat(plain));
    expect(plain[SearchType.place]!.hits.first.subtitle, contains('Đà Nẵng'));
  });

  test('TC-T125-21: "dem pho co" chỉ có một sự kiện', () async {
    final groups = await _all(_repo(), 'dem pho co');
    expect(groups.keys, [SearchType.event]);
    expect(groups[SearchType.event]!.hits.single.title, 'Đêm phố cổ thả đèn hoa đăng');
    expect(groups[SearchType.event]!.hasMore, isFalse);
  });

  test('"zzzz" không có nhóm nào', () async => expect(await _all(_repo(), 'zzzz'), isEmpty));

  test('Nhóm tối đa 3 dòng, còn nữa thì hasMore; vào loại thì đủ và có total', () async {
    final repo = _repo();
    final group = (await _all(repo, 'da nang'))[SearchType.post]!;
    expect(group.hits, hasLength(3));
    expect(group.hasMore, isTrue);
    final page = _ok(await repo.searchType('da nang', SearchType.post));
    expect(page.hits.length, page.total);
    expect(page.total, greaterThan(3));
    final second = _ok(await repo.searchType('da nang', SearchType.post, limit: 2, offset: 2));
    expect([for (final h in second.hits) h.id], [for (final h in page.hits.skip(2).take(2)) h.id]);
  });

  test('Địa điểm không lấy chỗ ở; sự kiện thiếu ngày ghi "Thời gian chưa xác định"', () async {
    final repo = _repo();
    expect(await _ids(repo, 'khu nghi hang dua', SearchType.place), isEmpty);
    final event = _ok(await repo.searchType('tuan le am thuc', SearchType.event)).hits.single;
    expect(event.subtitle, 'Thời gian chưa xác định');
  });

  test('TC-T125-11: chặn Minh Anh thì không còn người, bài p2, p5 và lịch trình t1', () async {
    final repo = _repo(blocked: {'u-minh-anh'});
    expect(await _all(repo, 'minh anh'), isEmpty);
    final posts = await _ids(repo, 'da nang', SearchType.post);
    expect(posts, isNot(anyOf(contains('p2'), contains('p5'))));
    expect(posts, contains('p1'));
    expect(await _ids(repo, 'da nang', SearchType.tripPost), isNot(contains('t1')));
  });

  test('TC-T125-23: Quốc Huy chặn mình thì cũng không thấy Quốc Huy, p1, p6', () async {
    final repo = _repo(blockedMe: {'u-quoc-huy'});
    expect((await _all(repo, 'quoc huy'))[SearchType.person], isNull);
    final posts = await _ids(repo, 'da nang', SearchType.post);
    expect(posts, isNot(anyOf(contains('p1'), contains('p6'))));
    expect(posts, contains('p2'));
  });

  test('TC-T125-6: lời trùng khi bỏ dấu không lặp, lời mới ở đầu, tối đa 20', () async {
    final repo = _repo();
    Future<List<String>> recent() async => [for (final r in _ok(await repo.fetchHome()).recent) r.q];
    await repo.saveRecent('Đà Nẵng');
    await repo.saveRecent('Biển');
    await repo.saveRecent('Da Nang');
    expect(await recent(), ['Da Nang', 'Biển']);
    for (var i = 0; i < 25; i++) {
      await repo.saveRecent('loi tim $i');
    }
    final many = await recent();
    expect(many, hasLength(20));
    expect(many.first, 'loi tim 24');
    await repo.clearRecent();
    expect(await recent(), isEmpty);
  });

  test('Lần đầu chưa có lời tìm cũ, có sáu gợi ý', () async {
    final home = _ok(await _repo().fetchHome());
    expect(home.recent, isEmpty);
    expect([for (final s in home.suggestions) s.label], ['Đà Nẵng', 'Hội An', 'Vũng Tàu', 'Cà phê', 'Bánh khọt', 'Biển']);
  });
}
