import '../../../core/result/result.dart';
import 'itinerary.dart';

/// Đọc và sửa lịch trình đã lưu (`itinerary.md` §2.1, §2.2, §2.4 → §2.6, §2.8, §2.19).
/// Mọi hàm trả [Result], không throw qua lớp.
abstract interface class ItineraryRepository {
  Future<Result<Itinerary>> load(String tripId);

  Future<Result<ItineraryEdit>> updateActivity(String tripId, String activityId, ActivityPatch patch);

  /// [items] là đủ hoạt động của ngày [date] theo thứ tự mới, kèm `version` app đang giữ.
  Future<Result<ItineraryEdit>> reorderDay(
    String tripId,
    DateTime date,
    List<({String activityId, int version})> items,
  );

  Future<Result<ItineraryEdit>> deleteActivity(String tripId, String activityId, int version);

  Future<Result<ItineraryEdit>> undo(String tripId, String undoToken);

  /// Nơi của chuyến để làm dự phòng (§2.2, `limit = 20`): chỉ dòng là nơi, dòng tour bỏ.
  Future<Result<List<PlaceCandidate>>> searchPlaces(String tripId, {ActivityKind? kind, String? destinationId});

  /// Đổi hoạt động sang nơi dự phòng, nơi cũ lui về dự phòng, giờ giữ nguyên (§2.8).
  Future<Result<ItineraryEdit>> swapBackup(String tripId, String activityId, int version);
}

/// Một dòng `PlaceSearchResult` là nơi (§3.4).
class PlaceCandidate {
  const PlaceCandidate({required this.kind, required this.place});

  final ActivityKind kind;
  final ActivityPlace place;
}

/// Field tuỳ chọn của merge patch: `null` là vắng (giữ nguyên), `(value: null)` là gửi `null` để xoá.
typedef PatchValue<T> = ({T? value});

/// Thân merge patch của §2.4: field vắng là giữ nguyên. Giờ là số phút sau nửa đêm.
class ActivityPatch {
  const ActivityPatch({
    required this.version,
    this.date,
    this.startTime,
    this.durationMinutes,
    this.isPinned,
    this.note,
    this.budgetVnd,
    this.backupPlaceId,
  });

  final int version;
  final DateTime? date;
  final int? startTime;
  final int? durationMinutes;
  final bool? isPinned;

  /// ≤ 500 ký tự; PII, không log nội dung.
  final PatchValue<String>? note;

  /// > 0; xoá thì chi phí dùng lại giá của nơi.
  final PatchValue<int>? budgetVnd;

  /// Nơi có trong §2.2, cùng loại, cùng điểm đến.
  final PatchValue<String>? backupPlaceId;

  /// Đổi ngày, giờ, thời lượng: lịch máy chủ gửi bằng `PUT` cả danh sách, không bằng `PATCH`.
  bool get changesTime => date != null || startTime != null || durationMinutes != null;

  /// [now] đã mang đúng cố định, ghi chú, ngân sách, dự phòng của lần gửi này.
  bool isReflectedIn(ItineraryActivity now) =>
      (isPinned == null || now.isPinned == isPinned) &&
      (note == null || now.note == note!.value) &&
      (budgetVnd == null || now.budgetVnd == budgetVnd!.value) &&
      (backupPlaceId == null || now.backup?.id == backupPlaceId!.value);
}

/// Lịch của chuyến chưa lên máy chủ, ở dạng JSON giống `Itinerary` (§3.2).
/// Bỏ khi RD-63 đọc lịch qua repository nối backend (TASK-028 §11 Q5).
abstract interface class LocalItinerarySource {
  Map<String, Object?>? read(String tripId);

  void write(String tripId, Map<String, Object?> itinerary);
}
