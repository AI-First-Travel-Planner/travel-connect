import '../../../core/result/result.dart';
import 'itinerary.dart';

/// Đọc và sửa lịch trình đã lưu (`itinerary.md` §2.1, §2.4, §2.5, §2.6, §2.19).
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
}

/// Thân merge patch của §2.4: field vắng là giữ nguyên. Giờ là số phút sau nửa đêm.
class ActivityPatch {
  const ActivityPatch({required this.version, this.date, this.startTime, this.durationMinutes, this.isPinned});

  final int version;
  final DateTime? date;
  final int? startTime;
  final int? durationMinutes;
  final bool? isPinned;
}

/// Lịch của chuyến chưa lên máy chủ, ở dạng JSON giống `Itinerary` (§3.2).
/// Bỏ khi RD-63 đọc lịch qua repository nối backend (TASK-028 §11 Q5).
abstract interface class LocalItinerarySource {
  Map<String, Object?>? read(String tripId);

  void write(String tripId, Map<String, Object?> itinerary);
}
