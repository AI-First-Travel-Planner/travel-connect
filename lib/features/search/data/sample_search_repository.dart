import '../../../core/result/result.dart';
import '../../../core/shared/community/data/community_mock_data.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/utils/format.dart';
import '../domain/search_models.dart';
import '../domain/search_repository.dart';

/// Bản mẫu của RD-04, chỉ gắn ở bản dev và staging (`sample_overrides.dart`). Người, bài, lịch trình lấy từ dữ liệu mẫu
/// cộng đồng để mở đúng RD-08, 09, 10; chỗ ở, tour, sự kiện chép từ prototype (`man-63.js`, `man-04.js`).
/// Tìm gần đây giữ trong bộ nhớ. Xoá tệp này khi nối backend.
class SampleSearchRepository implements SearchRepository {
  SampleSearchRepository({
    this.latency = const Duration(milliseconds: 350),
    required this.isBlocked,
    this.blockedMeIds = const {},
  });

  final Duration latency;

  /// Mình đang chặn người này không; đọc ở mỗi lần tìm.
  final bool Function(String accountId) isBlocked;

  /// Người đang chặn mình.
  final Set<String> blockedMeIds;

  var _recent = <SearchRecent>[];
  var _nextId = 0;

  Future<Result<T>> _reply<T>(T Function() body) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return Ok(body());
  }

  @override
  Future<Result<SearchHome>> fetchHome() =>
      _reply(() => SearchHome(recent: List.of(_recent), suggestions: _suggestions));

  @override
  Future<Result<List<SearchGroup>>> searchAll(String q) => _reply(() => [
        for (final type in SearchType.values)
          if (_find(q, type) case final hits when hits.isNotEmpty)
            SearchGroup(type: type, hits: hits.take(3).toList(), hasMore: hits.length > 3),
      ]);

  @override
  Future<Result<SearchPage>> searchType(String q, SearchType type, {int limit = searchPageSize, int offset = 0}) =>
      _reply(() {
        final hits = _find(q, type);
        return SearchPage(hits: hits.skip(offset).take(limit).toList(), total: hits.length);
      });

  @override
  Future<Result<SearchRecent>> saveRecent(String q) => _reply(() {
        final saved = SearchRecent(id: 'recent-${_nextId++}', q: q, createdAt: DateTime.now().toUtc());
        _recent = mergeRecent([saved], _recent);
        return saved;
      });

  @override
  Future<Result<void>> clearRecent() => _reply(() => _recent = []);

  bool _shown(String accountId) => !isBlocked(accountId) && !blockedMeIds.contains(accountId);

  List<SearchHit> _find(String q, SearchType type) {
    final key = bare(q.trim());
    bool match(List<String> fields) => fields.any((f) => bare(f).contains(key));
    String name(String id) => mockPeople.firstWhere((p) => p.id == id).name;

    return switch (type) {
      SearchType.person => [
          for (final p in mockPeople)
            if (_shown(p.id) && match([p.name, p.username]))
              SearchHit(
                type: type,
                id: p.id,
                title: p.name,
                subtitle: '@${p.username}',
                author: AuthorRef(accountId: p.id, displayName: p.name, username: p.username),
              ),
        ],
      SearchType.post => [
          for (final c in mockCheckins)
            if (_shown(c.who) && match([c.place, c.city, c.address, name(c.who)]))
              SearchHit(
                type: type,
                id: c.id,
                title: c.place,
                subtitle: name(c.who),
                image: CommunityPhoto.asset(c.photos.first),
              ),
        ],
      SearchType.tripPost => [
          for (final t in mockTrips)
            if (_shown(t.who) && match([...t.places, name(t.who)]))
              SearchHit(
                type: type,
                id: t.id,
                title: t.places.join(', '),
                subtitle: '${t.days.length} ngày · ${name(t.who)}',
                image: CommunityPhoto.asset(t.photos.first),
              ),
        ],
      SearchType.place => [
          for (final c in mockCheckins)
            if (_placeKinds[c.id] case final kind? when match([c.place, c.city, c.address]))
              SearchHit(
                type: type,
                id: 'place-${c.id}',
                title: c.place,
                subtitle: '${c.city} · $kind',
                image: CommunityPhoto.asset(c.photos.first),
              ),
        ],
      SearchType.lodging => [
          for (final (i, (title, city)) in _lodgings.indexed)
            if (match([title, ?city]))
              SearchHit(
                type: type,
                id: 'lodging-$i',
                title: title,
                subtitle: city == null ? 'Chỗ ở' : '$city · Chỗ ở',
              ),
        ],
      SearchType.tour => [
          for (final (i, (title, photo, city)) in _tours.indexed)
            if (match([title, city]))
              SearchHit(type: type, id: 'tour-$i', title: title, subtitle: city, image: CommunityPhoto.asset(photo)),
        ],
      SearchType.event => [
          for (final (i, (title, photo, time, venue, city)) in _events.indexed)
            if (match([title, venue, city]))
              SearchHit(
                type: type,
                id: 'event-$i',
                title: title,
                subtitle: time ?? 'Thời gian chưa xác định',
                image: CommunityPhoto.asset(photo),
              ),
        ],
    };
  }
}

const _suggestions = [
  SearchSuggestion(label: 'Đà Nẵng', type: SearchType.place),
  SearchSuggestion(label: 'Hội An', type: SearchType.place),
  SearchSuggestion(label: 'Vũng Tàu', type: SearchType.place),
  SearchSuggestion(label: 'Cà phê', type: SearchType.place),
  SearchSuggestion(label: 'Bánh khọt', type: SearchType.place),
  SearchSuggestion(label: 'Biển', type: SearchType.place),
];

/// Loại nơi của từng bài check-in mẫu; `p8` là chỗ ở nên không có ở đây.
const _placeKinds = {
  'p1': 'Ăn uống',
  'p2': 'Ăn uống',
  'p3': 'Ăn uống',
  'p4': 'Ăn uống',
  'p5': 'Ăn uống',
  'p6': 'Bãi biển',
  'p7': 'Điểm đến',
};

/// Tên, thành phố.
const _lodgings = [
  ('Nhà vườn An Nhiên', 'Hội An'),
  ('Khách sạn Phố Hoài', 'Hội An'),
  ('Homestay Lá Dừa', 'Hội An'),
  ('Khách sạn Sóng Xanh', 'Vũng Tàu'),
  ('Homestay Gió Biển', 'Vũng Tàu'),
  ('Căn hộ Bãi Sau', 'Vũng Tàu'),
  ('Khách sạn trung tâm', null),
  ('Nhà nghỉ gần chợ', null),
  ('Homestay Yên', null),
];

/// Tên, ảnh, thành phố.
const _tours = [
  ('Bán đảo Sơn Trà nửa ngày', 'sontra', 'Đà Nẵng'),
  ('Phố cổ lúc lên đèn', 'hoianst', 'Hội An'),
  ('Đà Nẵng trong một ngày', 'danang', 'Đà Nẵng'),
  ('Hải đăng lúc mặt trời mọc', 'haidang', 'Vũng Tàu'),
  ('Chèo thuyền quanh Hòn Bà', 'honba', 'Vũng Tàu'),
];

/// Tên, ảnh, thời gian (`null` là nguồn chưa có), nơi tổ chức, thành phố.
const _events = [
  ('Cầu Rồng phun lửa', 'danang', '21:00 thứ bảy và chủ nhật', 'Cầu Rồng', 'Đà Nẵng'),
  ('Đêm phố cổ thả đèn hoa đăng', 'hoianst', 'Tối 14 âm lịch hằng tháng', 'Phố cổ', 'Hội An'),
  ('Ngắm bình minh trên Hải đăng', 'haidang', '5:30 sáng cuối tuần', 'Hải đăng', 'Vũng Tàu'),
  ('Tuần lễ ẩm thực biển', 'banhkhot', null, 'Bãi Sau', 'Vũng Tàu'),
  ('Đêm nhạc bên sông Hương', 'hue', null, 'Đại Nội', 'Huế'),
  ('Không gian đèn lồng sông Hoài', 'hoian', '07/12/2026 – 20/02/2027', 'Chùa Cầu', 'Hội An'),
];
