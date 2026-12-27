import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/utils/format.dart';

/// `q`: 2 đến 80 ký tự sau khi bỏ khoảng trắng hai đầu (`search.md` §1.2).
const searchQueryMin = 2;
const searchQueryMax = 80;
const searchRecentMax = 20;
const searchPageSize = 15;

/// Bảy loại kết quả, xếp theo thứ tự thẻ ở RD-04.
enum SearchType { person, post, tripPost, place, lodging, tour, event }

/// `SearchHit` (`search.md` §3.1). [author] chỉ có ở [SearchType.person].
class SearchHit {
  const SearchHit({required this.type, required this.id, required this.title, this.subtitle, this.image, this.author});

  final SearchType type;
  final String id;
  final String title;
  final String? subtitle;
  final CommunityPhoto? image;
  final AuthorRef? author;
}

/// Kết quả cùng loại khi chưa lọc: tối đa 3 dòng, [hasMore] là còn nữa.
class SearchGroup {
  const SearchGroup({required this.type, required this.hits, this.hasMore = false});

  final SearchType type;
  final List<SearchHit> hits;
  final bool hasMore;
}

/// Một trang kết quả của một loại.
class SearchPage {
  const SearchPage({required this.hits, required this.total});

  final List<SearchHit> hits;
  final int total;
}

class SearchRecent {
  const SearchRecent({required this.id, required this.q, required this.createdAt});

  final String id;
  final String q;
  final DateTime createdAt;
}

class SearchSuggestion {
  const SearchSuggestion({required this.label, required this.type});

  final String label;
  final SearchType type;
}

class SearchHome {
  const SearchHome({required this.recent, required this.suggestions});

  final List<SearchRecent> recent;
  final List<SearchSuggestion> suggestions;
}

/// Ghép [first] lên trước [rest], bỏ lời trùng khi không tính dấu và hoa thường, giữ tối đa [searchRecentMax].
List<SearchRecent> mergeRecent(List<SearchRecent> first, List<SearchRecent> rest) {
  final seen = <String>{};
  return [...first, ...rest].where((r) => seen.add(bare(r.q.trim()))).take(searchRecentMax).toList();
}
