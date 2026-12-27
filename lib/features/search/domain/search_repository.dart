import '../../../core/result/result.dart';
import 'search_models.dart';

/// Cổng tìm tổng hợp theo `search.md` v0.1-draft. Kết quả đã bỏ người mình chặn, người chặn mình, cùng bài và lịch
/// trình của họ (AC-KP-65.4). Chữ tìm có thể là tên người: không ghi log (NFR-02).
abstract interface class SearchRepository {
  /// §2.1.
  Future<Result<SearchHome>> fetchHome();

  /// §2.2 chưa lọc loại; loại không có kết quả thì không có nhóm.
  Future<Result<List<SearchGroup>>> searchAll(String q);

  /// §2.2 theo một loại.
  Future<Result<SearchPage>> searchType(String q, SearchType type, {int limit = searchPageSize, int offset = 0});

  /// §2.3.
  Future<Result<SearchRecent>> saveRecent(String q);

  /// §2.5.
  Future<Result<void>> clearRecent();
}
