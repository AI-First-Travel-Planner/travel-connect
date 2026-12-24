import '../../../core/result/result.dart';
import 'itinerary.dart';

// Nền ghi lịch bằng `PUT …/itinerary/activities` (`itinerary-api.md` v0.11 §2.8). `PUT` thay toàn bộ danh sách:
// hoạt động vắng trong thân là bị xoá, nên bản nháp luôn dựng từ cả `Itinerary`, không dựng từ dữ liệu của màn.

/// Một hoạt động trong thân gửi đi; [id] `null` là hoạt động mới.
class DraftActivity {
  const DraftActivity({required this.id, required this.placeId, required this.startTime, required this.endTime});

  final String? id;
  final String placeId;
  final int startTime;
  final int endTime;
}

class DraftDay {
  const DraftDay({required this.date, required this.activities});

  final DateTime date;
  final List<DraftActivity> activities;
}

/// Bản nháp lịch để lưu: [version] đang giữ và mọi ngày, kể cả ngày trống.
class ItinerarySaveDraft {
  const ItinerarySaveDraft({required this.version, required this.days});

  factory ItinerarySaveDraft.from(Itinerary itinerary) => ItinerarySaveDraft(
    version: itinerary.version,
    days: [
      for (final day in itinerary.days)
        DraftDay(
          date: day.date,
          activities: [
            for (final activity in day.activities)
              DraftActivity(
                id: activity.id,
                placeId: activity.place.id,
                startTime: activity.startTime,
                endTime: activity.endTime,
              ),
          ],
        ),
    ],
  );

  final int version;
  final List<DraftDay> days;

  /// Thêm một hoạt động mới vào [date]. Ngày không có trong lịch là lỗi lập trình: lặng lẽ bỏ qua thì lần lưu
  /// vẫn "thành công" mà không thêm gì.
  ItinerarySaveDraft add({
    required DateTime date,
    required String placeId,
    required int startTime,
    required int endTime,
  }) {
    if (!days.any((d) => isSameDate(d.date, date))) throw ArgumentError.value(date, 'date', 'không có trong lịch');
    return ItinerarySaveDraft(
      version: version,
      days: [
        for (final day in days)
          if (isSameDate(day.date, date))
            DraftDay(
              date: day.date,
              activities: [
                ...day.activities,
                DraftActivity(id: null, placeId: placeId, startTime: startTime, endTime: endTime),
              ],
            )
          else
            day,
      ],
    );
  }
}

bool isSameDate(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Kết luận khi đối chiếu một lần lưu chưa rõ kết quả với lịch vừa đọc (TASK-032 §6 luật 6).
enum SaveCheck {
  /// Đã vào lịch.
  saved,

  /// Chưa vào, và `version` đã qua bản gốc nên lần gửi cũ không thể vào nữa.
  superseded,

  /// Chưa thấy, `version` còn bằng bản gốc: lần gửi cũ còn có thể tới muộn.
  pending,
}

/// Bản ghi tạo **trước khi** gửi `PUT`, để còn đối chiếu khi không nhận được câu trả lời.
class UnclearSave {
  const UnclearSave({
    required this.baseVersion,
    required this.baseActivityIds,
    required this.placeId,
    required this.placeName,
    required this.date,
    required this.startTime,
    required this.endTime,
  });

  factory UnclearSave.on(
    Itinerary base, {
    required String placeId,
    required String placeName,
    required DateTime date,
    required int startTime,
    required int endTime,
  }) => UnclearSave(
    baseVersion: base.version,
    baseActivityIds: {
      for (final day in base.days)
        for (final activity in day.activities) activity.id,
    },
    placeId: placeId,
    placeName: placeName,
    date: date,
    startTime: startTime,
    endTime: endTime,
  );

  final int baseVersion;
  final Set<String> baseActivityIds;
  final String placeId;
  final String placeName;
  final DateTime date;
  final int startTime;
  final int endTime;

  /// Chỉ tính là đã lưu khi có hoạt động **mới** trùng cả nơi, ngày, giờ bắt đầu và giờ kết thúc.
  SaveCheck checkAgainst(Itinerary current) {
    for (final day in current.days) {
      if (!isSameDate(day.date, date)) continue;
      for (final a in day.activities) {
        if (!baseActivityIds.contains(a.id) &&
            a.place.id == placeId &&
            a.startTime == startTime &&
            a.endTime == endTime) {
          return SaveCheck.saved;
        }
      }
    }
    return current.version > baseVersion ? SaveCheck.superseded : SaveCheck.pending;
  }
}

/// Lưu cả lịch kèm `version`. Phiếu sửa sau (xoá, đổi giờ, chuyển ngày) đi cùng đường này.
abstract interface class ItinerarySaveRepository {
  Future<Result<Itinerary>> saveActivities(String tripId, ItinerarySaveDraft draft);
}

/// Tìm nơi của một điểm đến (`place-api.md` v0.1 §2.1). [type] `null` là mọi loại.
abstract interface class PlaceSearchRepository {
  Future<Result<List<ActivityPlace>>> search(String destinationId, {ActivityKind? type, String? q});
}
